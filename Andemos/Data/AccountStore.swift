//
//  AccountStore.swift
//  Andemos
//
//  The local profile, and the reader's control over their own data: export
//  everything, or delete everything. Both are things a subscription may never
//  gate (`MembershipPolicy.neverGated`).
//

import Foundation
import SwiftData

nonisolated enum AccountStoreError: Error, Equatable {
    case invalid(AccountValidationError)
    case saveFailed(String)
    /// Someone is already signed in on this device.
    case alreadySignedIn
    /// An email account with this address already exists on this device.
    case accountExists
    /// The email and password don't match an account on this device.
    case incorrectCredentials
    case credentialStoreFailed
}

@Observable
final class AccountStore {
    /// See `PracticeEngine.revision`.
    private(set) var revision: Int = 0

    private let context: ModelContext
    private let vault: CredentialVault

    init(context: ModelContext, vault: CredentialVault = KeychainCredentialVault()) {
        self.context = context
        self.vault = vault
    }

    // MARK: - Profile

    /// The signed-in profile, or nil when signed out.
    func profile() throws(AccountStoreError) -> AccountProfile? {
        guard let account = try storedAccount(), account.isSignedIn else { return nil }
        return account.profile
    }

    /// The Sign in with Apple user identifier of the signed-in account, so the
    /// app can ask the system whether the credential is still valid.
    func signedInAppleUserID() throws(AccountStoreError) -> String? {
        guard let account = try storedAccount(), account.isSignedIn,
              account.methodRaw == SignInMethod.apple.rawValue
        else { return nil }
        return account.appleUserID
    }

    /// Updates the signed-in profile's name, and an Apple account's contact email.
    func saveProfile(name: String, email: String) throws(AccountStoreError) {
        let validName: String
        let validEmail: String?
        do {
            validName = try AccountValidation.validatedName(name)
            let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
            validEmail = trimmed.isEmpty ? nil : try AccountValidation.validatedEmail(trimmed)
        } catch {
            throw .invalid(error)
        }

        guard let existing = try storedAccount(), existing.isSignedIn else {
            throw .incorrectCredentials
        }
        existing.displayName = validName
        // An email account signs in with its address, so that address is
        // fixed; only an Apple account's contact email can change here.
        if existing.methodRaw != SignInMethod.email.rawValue {
            existing.email = validEmail
        }
        try save()
    }

    // MARK: - Email

    /// Creates an email account on this device and signs in.
    func signUp(name: String, email: String, password: String) throws(AccountStoreError) {
        let validName: String
        let validEmail: String
        let validPassword: String
        do {
            validName = try AccountValidation.validatedName(name)
            validEmail = try AccountValidation.validatedEmail(email)
            validPassword = try AccountValidation.validatedPassword(password)
        } catch {
            throw .invalid(error)
        }

        if let existing = try storedAccount() {
            if existing.isSignedIn { throw .alreadySignedIn }
            if existing.email == validEmail, vault.hasPassword(for: validEmail) { throw .accountExists }
            // A signed-out account for someone else gives way to the new one.
            // Saved before inserting, so the unique row is never doubled.
            try forget(existing)
            try save()
        }

        try vault.setPassword(validPassword, for: validEmail)
        context.insert(
            StoredAccount(
                displayName: validName,
                email: validEmail,
                method: .email,
                appleUserID: nil,
                createdAt: Date()
            )
        )
        try save()
    }

    /// Signs back in to the email account on this device.
    func signIn(email: String, password: String) throws(AccountStoreError) {
        let validEmail: String
        do {
            validEmail = try AccountValidation.validatedEmail(email)
        } catch {
            throw .invalid(error)
        }
        guard let existing = try storedAccount(),
              existing.methodRaw == SignInMethod.email.rawValue,
              existing.email == validEmail,
              vault.verifyPassword(password, for: validEmail)
        else { throw .incorrectCredentials }
        existing.isSignedIn = true
        try save()
    }

    // MARK: - Sign in with Apple

    /// Signs in with a credential from Sign in with Apple.
    ///
    /// Apple shares the name and email only the first time a person signs in
    /// to Andemos, so a returning user keeps the name already stored.
    func signInWithApple(userID: String, name: PersonNameComponents?, email: String?) throws(AccountStoreError) {
        let givenName = name.map { PersonNameComponentsFormatter().string(from: $0) }?
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let validEmail = email.flatMap { try? AccountValidation.validatedEmail($0) }

        if let existing = try storedAccount() {
            if existing.appleUserID == userID {
                existing.isSignedIn = true
                if let givenName, !givenName.isEmpty { existing.displayName = String(givenName.prefix(AccountValidation.maximumNameLength)) }
                if let validEmail { existing.email = validEmail }
                try save()
                return
            }
            if existing.isSignedIn { throw .alreadySignedIn }
            try forget(existing)
            try save()
        }

        let displayName = (givenName?.isEmpty == false ? givenName : nil)
            ?? validEmail?.split(separator: "@").first.map(String.init)
            ?? String(localized: "Friend")
        context.insert(
            StoredAccount(
                displayName: String(displayName.prefix(AccountValidation.maximumNameLength)),
                email: validEmail,
                method: .apple,
                appleUserID: userID,
                createdAt: Date()
            )
        )
        try save()
    }

    // MARK: - Signing out

    /// Signs out. The profile stays on this device for signing back in, and
    /// practices, journal, and intentions are untouched.
    func signOut() throws(AccountStoreError) {
        if let existing = try storedAccount(), existing.isSignedIn {
            existing.isSignedIn = false
            try save()
        }
    }

    /// Removes the account and its password. Practices, journal, and
    /// intentions stay.
    func deleteAccount() throws(AccountStoreError) {
        if let existing = try storedAccount() {
            try forget(existing)
            try save()
        }
    }

    // MARK: - Your data

    /// What Andemos keeps in SwiftData, as readable JSON. `AppEnvironment.exportAllData`
    /// adds everything kept elsewhere.
    ///
    /// - Parameter additional: What other stores keep, such as reading plans,
    ///   added at the top level.
    func exportJSON(at date: Date = Date(), additional: [String: Any] = [:]) throws(AccountStoreError) -> String {
        let iso = ISO8601DateFormatter()

        let habits = try fetch(FetchDescriptor<StoredHabit>()).map {
            ["title": $0.title, "detail": $0.detail, "category": $0.categoryRaw,
             "archived": $0.isArchived ? "yes" : "no", "created": iso.string(from: $0.createdAt)]
        }
        let records = try fetch(FetchDescriptor<StoredPracticeEntry>()).map {
            ["day": String($0.dayKey), "category": $0.categoryRaw, "recorded": iso.string(from: $0.recordedAt)]
        }
        let reflections = try fetch(FetchDescriptor<StoredReflection>()).map {
            ["written": iso.string(from: $0.createdAt), "text": $0.body]
        }
        let intentions = try fetch(FetchDescriptor<StoredIntention>()).map {
            ["text": $0.text, "created": iso.string(from: $0.createdAt),
             "answered": $0.answeredAt.map(iso.string(from:)) ?? ""]
        }
        let parishes = try fetch(FetchDescriptor<StoredParish>()).map {
            ["name": $0.name, "city": $0.city, "source": $0.sourceRaw]
        }
        let contributions = try fetch(FetchDescriptor<StoredContribution>()).map {
            ["kind": $0.kindRaw, "quantity": String($0.quantity), "currency": $0.currencyCode ?? "",
             "note": $0.note, "date": iso.string(from: $0.date)]
        }
        let sessions = try fetch(FetchDescriptor<StoredFormationSession>()).map {
            ["kind": $0.kindRaw, "title": $0.title, "completed": iso.string(from: $0.completedAt)]
        }
        // Home parish, a visit, and reflection and Quiet Mode choices.
        let parishNames = Dictionary(try fetch(FetchDescriptor<StoredParish>()).map { ($0.parishID, $0.name) },
                                     uniquingKeysWith: { first, _ in first })
        let settings: [String: String] = try fetch(FetchDescriptor<StoredUserSettings>()).first.map { row in
            [
                "homeParish": row.homeParishID.map { parishNames[$0] ?? $0.uuidString } ?? "",
                "visitParish": row.visitParishID.map { parishNames[$0] ?? $0.uuidString } ?? "",
                "visitStarted": row.visitStartedAt.map(iso.string(from:)) ?? "",
                "visitEnds": row.visitEndsAt.map(iso.string(from:)) ?? "",
                "recordsVirtuePoints": row.recordsVirtuePoints ? "yes" : "no",
                "showsStreaks": row.showsStreaks ? "yes" : "no",
                "quietMode": row.quietModeEnabled ? "on" : "off"
            ]
        } ?? [:]
        // The sign-in method, but never the password hash or the Apple identifier.
        let account = try storedAccount().map {
            ["name": $0.displayName, "email": $0.email ?? "", "signIn": $0.methodRaw]
        } ?? [:]

        var document: [String: Any] = [
            "exportedAt": iso.string(from: date),
            "app": "Andemos",
            "profile": account,
            "practices": habits,
            "practiceRecords": records,
            "reflections": reflections,
            "intentions": intentions,
            "cachedParishes": parishes,
            "contributions": contributions,
            "formationSessions": sessions,
            "settings": settings
        ]
        document.merge(additional) { current, _ in current }

        do {
            let data = try JSONSerialization.data(withJSONObject: document, options: [.prettyPrinted, .sortedKeys])
            return String(decoding: data, as: UTF8.self)
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
    }

    /// Deletes every model Andemos stores. The caller re-seeds a fresh start.
    func deleteAllData() throws(AccountStoreError) {
        do {
            try context.delete(model: StoredHabit.self)
            try context.delete(model: StoredPracticeEntry.self)
            try context.delete(model: StoredReflection.self)
            try context.delete(model: StoredIntention.self)
            try context.delete(model: StoredAccount.self)
            try context.delete(model: StoredUserSettings.self)
            try context.delete(model: StoredParish.self)
            try context.delete(model: StoredContribution.self)
            try context.delete(model: StoredFormationSession.self)
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
        vault.removeAll()
        try save()
    }

    // MARK: - Private

    /// Deletes an account row and its password hash, without saving.
    private func forget(_ account: StoredAccount) throws(AccountStoreError) {
        if let email = account.email { vault.removePassword(for: email) }
        context.delete(account)
    }

    private func storedAccount() throws(AccountStoreError) -> StoredAccount? {
        var descriptor = FetchDescriptor<StoredAccount>(
            predicate: #Predicate { $0.isSingleton == true }
        )
        descriptor.fetchLimit = 1
        descriptor.includePendingChanges = true
        return try fetch(descriptor).first
    }

    private func fetch<T: PersistentModel>(
        _ descriptor: FetchDescriptor<T>
    ) throws(AccountStoreError) -> [T] {
        _ = revision
        do {
            return try context.fetch(descriptor)
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
    }

    private func save() throws(AccountStoreError) {
        do {
            try context.save()
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
        revision += 1
    }
}
