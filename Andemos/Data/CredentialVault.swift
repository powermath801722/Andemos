//
//  CredentialVault.swift
//  Andemos
//
//  Where an email account's password check lives: a salted PBKDF2 hash in the
//  Keychain, never the password itself, and never in SwiftData or an export.
//
//  Until Andemos has a server, an email account exists on this device only, so the
//  vault is what lets a person sign out and back in. A server will replace it
//  with real email verification and password reset.
//

import CommonCrypto
import Foundation
import Security

/// Stores and checks password hashes, keyed by email address.
protocol CredentialVault: AnyObject {
    func setPassword(_ password: String, for email: String) throws(AccountStoreError)
    func verifyPassword(_ password: String, for email: String) -> Bool
    func hasPassword(for email: String) -> Bool
    func removePassword(for email: String)
    func removeAll()
}

/// A salted, iterated hash of a password.
nonisolated struct PasswordHash: Codable, Equatable, Sendable {
    static let iterations: UInt32 = 210_000
    static let keyLength = 32

    let salt: Data
    let hash: Data
    let iterations: UInt32

    /// Hashes with a fresh random salt.
    static func make(for password: String) throws(AccountStoreError) -> PasswordHash {
        var salt = Data(count: 16)
        let status = salt.withUnsafeMutableBytes { buffer in
            SecRandomCopyBytes(kSecRandomDefault, 16, buffer.baseAddress!)
        }
        guard status == errSecSuccess else { throw .credentialStoreFailed }
        guard let hash = derive(password, salt: salt, iterations: iterations) else { throw .credentialStoreFailed }
        return PasswordHash(salt: salt, hash: hash, iterations: iterations)
    }

    func matches(_ password: String) -> Bool {
        guard let candidate = Self.derive(password, salt: salt, iterations: iterations),
              candidate.count == hash.count
        else { return false }
        // Constant time, so the comparison reveals nothing about how much matched.
        return zip(candidate, hash).reduce(UInt8(0)) { $0 | ($1.0 ^ $1.1) } == 0
    }

    private static func derive(_ password: String, salt: Data, iterations: UInt32) -> Data? {
        let passwordBytes = Array(password.utf8)
        var derived = Data(count: keyLength)
        let status = derived.withUnsafeMutableBytes { derivedBuffer in
            salt.withUnsafeBytes { saltBuffer in
                CCKeyDerivationPBKDF(
                    CCPBKDFAlgorithm(kCCPBKDF2),
                    passwordBytes.map { Int8(bitPattern: $0) }, passwordBytes.count,
                    saltBuffer.bindMemory(to: UInt8.self).baseAddress, salt.count,
                    CCPseudoRandomAlgorithm(kCCPRFHmacAlgSHA256), iterations,
                    derivedBuffer.bindMemory(to: UInt8.self).baseAddress, keyLength
                )
            }
        }
        return status == kCCSuccess ? derived : nil
    }
}

/// The app's vault: generic-password items in the Keychain, available only
/// on this device after first unlock and never synced.
final class KeychainCredentialVault: CredentialVault {
    private let service = "andemos.account.email"

    func setPassword(_ password: String, for email: String) throws(AccountStoreError) {
        let record = try PasswordHash.make(for: password)
        let data: Data
        do {
            data = try JSONEncoder().encode(record)
        } catch {
            throw .credentialStoreFailed
        }
        removePassword(for: email)
        let attributes: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: email,
            kSecAttrAccessible as String: kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly,
            kSecValueData as String: data
        ]
        guard SecItemAdd(attributes as CFDictionary, nil) == errSecSuccess else {
            throw .credentialStoreFailed
        }
    }

    func verifyPassword(_ password: String, for email: String) -> Bool {
        record(for: email)?.matches(password) ?? false
    }

    func hasPassword(for email: String) -> Bool {
        record(for: email) != nil
    }

    func removePassword(for email: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: email
        ]
        SecItemDelete(query as CFDictionary)
    }

    func removeAll() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        SecItemDelete(query as CFDictionary)
    }

    private func record(for email: String) -> PasswordHash? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: email,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: CFTypeRef?
        guard SecItemCopyMatching(query as CFDictionary, &result) == errSecSuccess,
              let data = result as? Data
        else { return nil }
        return try? JSONDecoder().decode(PasswordHash.self, from: data)
    }
}

/// A vault that forgets everything when the app quits, for tests and previews.
final class InMemoryCredentialVault: CredentialVault {
    private var records: [String: PasswordHash] = [:]

    func setPassword(_ password: String, for email: String) throws(AccountStoreError) {
        records[email] = try PasswordHash.make(for: password)
    }

    func verifyPassword(_ password: String, for email: String) -> Bool {
        records[email]?.matches(password) ?? false
    }

    func hasPassword(for email: String) -> Bool { records[email] != nil }

    func removePassword(for email: String) { records[email] = nil }

    func removeAll() { records.removeAll() }
}
