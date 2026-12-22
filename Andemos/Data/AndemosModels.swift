//
//  AndemosModels.swift
//  Andemos
//
//  SwiftData persistence. Private reflections are a separate model from anything
//  that could be addressed to a parish (Charter, Principle 5).
//

import Foundation
import SwiftData

/// A practice the user has added to their personal rule of life.
@Model
final class StoredHabit {
    #Unique<StoredHabit>([\.habitID])

    var habitID: UUID = UUID()
    var title: String = ""
    var detail: String = ""
    /// `PracticeCategory.rawValue`. Stored as a string so an unknown future
    /// category cannot fail to decode the whole store.
    var categoryRaw: String = PracticeCategory.prayer.rawValue
    var sortIndex: Int = 0
    /// Archived rather than deleted, so historical records keep their meaning.
    var isArchived: Bool = false
    var createdAt: Date = Date()

    init(
        habitID: UUID = UUID(),
        title: String,
        detail: String,
        category: PracticeCategory,
        sortIndex: Int,
        isArchived: Bool = false,
        createdAt: Date = Date()
    ) {
        self.habitID = habitID
        self.title = title
        self.detail = detail
        self.categoryRaw = category.rawValue
        self.sortIndex = sortIndex
        self.isArchived = isArchived
        self.createdAt = createdAt
    }

    var category: PracticeCategory {
        PracticeCategory(rawValue: categoryRaw) ?? .prayer
    }

    var asHabit: Habit {
        Habit(
            id: habitID,
            title: title,
            detail: detail,
            category: category,
            sortIndex: sortIndex
        )
    }
}

/// One recorded practice event.
///
/// The compound unique constraint is the structural guarantee that a repeated tap
/// or a retried request cannot create two events for the same practice on the same
/// day. `PracticeEngine` enforces the same rule before writing, because CloudKit
/// cannot enforce unique constraints if this store is ever synced.
@Model
final class StoredPracticeEntry {
    #Unique<StoredPracticeEntry>([\.habitID, \.dayKey])
    #Index<StoredPracticeEntry>([\.dayKey], [\.habitID, \.dayKey])

    /// Stable identity for this event, assigned once at insert.
    ///
    /// Persisted rather than generated on read, so the `PracticeRecord` handed to
    /// a view keeps the same `id` across reads and `ForEach` can diff it.
    var entryID: UUID = UUID()
    var habitID: UUID = UUID()
    /// Local calendar day, encoded `yyyyMMdd`.
    var dayKey: Int = 0
    var recordedAt: Date = Date()
    var categoryRaw: String = PracticeCategory.prayer.rawValue

    init(
        entryID: UUID = UUID(),
        habitID: UUID,
        dayKey: Int,
        recordedAt: Date,
        category: PracticeCategory
    ) {
        self.entryID = entryID
        self.habitID = habitID
        self.dayKey = dayKey
        self.recordedAt = recordedAt
        self.categoryRaw = category.rawValue
    }

    var category: PracticeCategory {
        PracticeCategory(rawValue: categoryRaw) ?? .prayer
    }

    var asRecord: PracticeRecord {
        PracticeRecord(
            id: entryID,
            habitID: habitID,
            dayKey: dayKey,
            recordedAt: recordedAt,
            category: category
        )
    }
}

/// A private reflection.
///
/// Deliberately holds no parish identifier, no author name, and no sharing flag.
/// There is no code path that can address this model to a parish administrator
/// (Charter, Principle 5).
@Model
final class StoredReflection {
    var reflectionID: UUID = UUID()
    var dayKey: Int = 0
    var createdAt: Date = Date()
    var body: String = ""

    init(
        reflectionID: UUID = UUID(),
        dayKey: Int,
        createdAt: Date = Date(),
        body: String
    ) {
        self.reflectionID = reflectionID
        self.dayKey = dayKey
        self.createdAt = createdAt
        self.body = body
    }
}

/// A parish record cached locally for offline display.
@Model
final class StoredParish {
    #Unique<StoredParish>([\.parishID])

    var parishID: UUID = UUID()
    var name: String = ""
    var dioceseName: String?
    var city: String = ""
    var region: String = ""
    var verificationRaw: String = VerificationLevel.unverified.rawValue
    var updatedAt: Date = Date()

    // Added for worldwide search. Every new attribute is optional or defaulted,
    // so an existing store migrates without a custom migration plan.
    var sourceRaw: String = ParishSource.illustrative.rawValue
    var country: String?
    var address: String?
    var phoneNumber: String?
    var websiteString: String?
    var latitude: Double?
    var longitude: Double?
    var timeZoneIdentifier: String?

    init(
        parishID: UUID,
        name: String,
        dioceseName: String?,
        city: String,
        region: String,
        verification: VerificationLevel,
        updatedAt: Date
    ) {
        self.parishID = parishID
        self.name = name
        self.dioceseName = dioceseName
        self.city = city
        self.region = region
        self.verificationRaw = verification.rawValue
        self.updatedAt = updatedAt
    }

    convenience init(reference: ParishReference) {
        self.init(
            parishID: reference.id,
            name: reference.name,
            dioceseName: reference.dioceseName,
            city: reference.city,
            region: reference.region,
            verification: reference.verification,
            updatedAt: reference.updatedAt
        )
        apply(details: reference)
    }

    /// Copies everything except identity from a reference.
    func apply(_ reference: ParishReference) {
        name = reference.name
        dioceseName = reference.dioceseName
        city = reference.city
        region = reference.region
        verificationRaw = reference.verification.rawValue
        updatedAt = reference.updatedAt
        apply(details: reference)
    }

    private func apply(details reference: ParishReference) {
        sourceRaw = reference.source.rawValue
        country = reference.country
        address = reference.address
        phoneNumber = reference.phoneNumber
        websiteString = reference.website?.absoluteString
        latitude = reference.latitude
        longitude = reference.longitude
        timeZoneIdentifier = reference.timeZoneIdentifier
    }

    var verification: VerificationLevel {
        VerificationLevel(rawValue: verificationRaw) ?? .unverified
    }

    var asReference: ParishReference {
        ParishReference(
            id: parishID,
            name: name,
            dioceseName: dioceseName,
            city: city,
            region: region,
            verification: verification,
            updatedAt: updatedAt,
            source: ParishSource(rawValue: sourceRaw) ?? .illustrative,
            country: country,
            address: address,
            phoneNumber: phoneNumber,
            website: websiteString.flatMap(URL.init(string:)),
            latitude: latitude,
            longitude: longitude,
            timeZoneIdentifier: timeZoneIdentifier
        )
    }
}

/// A private prayer intention.
///
/// Like `StoredReflection`, it holds no parish identifier and no sharing flag
/// (Charter, Principle 5).
@Model
final class StoredIntention {
    #Unique<StoredIntention>([\.intentionID])

    var intentionID: UUID = UUID()
    var text: String = ""
    var createdAt: Date = Date()
    /// Set when the user marks the intention as answered, to give thanks.
    var answeredAt: Date?

    init(intentionID: UUID = UUID(), text: String, createdAt: Date = Date()) {
        self.intentionID = intentionID
        self.text = text
        self.createdAt = createdAt
    }
}

/// The signed-in profile, if any. A single row.
///
/// Holds no password and no token: Sign in with Apple keeps its credential with
/// the system, and an email account's password hash is in the Keychain
/// (`CredentialVault`) until a server exists.
@Model
final class StoredAccount {
    #Unique<StoredAccount>([\.isSingleton])

    var isSingleton: Bool = true
    var displayName: String = ""
    var email: String?
    var methodRaw: String = SignInMethod.email.rawValue
    /// The stable Sign in with Apple user identifier, used to check credential state.
    var appleUserID: String?
    var createdAt: Date = Date()
    /// False after signing out. The row stays so signing back in restores the
    /// same profile; deleting the account removes it.
    var isSignedIn: Bool = true

    init(displayName: String, email: String?, method: SignInMethod, appleUserID: String?, createdAt: Date) {
        self.displayName = displayName
        self.email = email
        self.methodRaw = method.rawValue
        self.appleUserID = appleUserID
        self.createdAt = createdAt
    }

    var profile: AccountProfile {
        AccountProfile(
            displayName: displayName,
            email: email,
            method: SignInMethod(rawValue: methodRaw) ?? .email,
            createdAt: createdAt
        )
    }
}

/// The user's parish relationships and reflection preferences.
///
/// A single row. `isSingleton` exists so the row can be fetched by predicate
/// without relying on "the first one you find".
@Model
final class StoredUserSettings {
    #Unique<StoredUserSettings>([\.isSingleton])

    var isSingleton: Bool = true
    var homeParishID: UUID?
    var visitParishID: UUID?
    var visitStartedAt: Date?
    var visitEndsAt: Date?
    var recordsVirtuePoints: Bool = false
    var showsStreaks: Bool = false
    var quietModeEnabled: Bool = false

    init() {}

    /// Rebuilds the domain context. A malformed visit (missing dates, or an end at
    /// or before its start) resolves to no visit rather than crashing or trapping.
    var parishContext: ParishContext {
        var context = ParishContext(homeParishID: homeParishID, activeVisit: nil)
        if let visitParishID, let visitStartedAt, let visitEndsAt {
            context.activeVisit = try? ParishVisit(
                parishID: visitParishID,
                startedAt: visitStartedAt,
                endsAt: visitEndsAt
            )
        }
        return context
    }

    func apply(_ context: ParishContext) {
        homeParishID = context.homeParishID
        visitParishID = context.activeVisit?.parishID
        visitStartedAt = context.activeVisit?.startedAt
        visitEndsAt = context.activeVisit?.endsAt
    }

    var reflectionPreferences: ReflectionPreferences {
        get {
            ReflectionPreferences(
                recordsVirtuePoints: recordsVirtuePoints,
                showsStreaks: showsStreaks
            )
        }
        set {
            recordsVirtuePoints = newValue.recordsVirtuePoints
            showsStreaks = newValue.showsStreaks
        }
    }
}

/// Something done for others that the reader chose to note: time, a gift, or a
/// work of mercy. Private, unverified, and never compared (see `Impact.swift`).
@Model
final class StoredContribution {
    #Unique<StoredContribution>([\.contributionID])

    var contributionID: UUID = UUID()
    var kindRaw: String = ContributionKind.workOfMercy.rawValue
    var quantity: Int = 1
    var currencyCode: String?
    var note: String = ""
    var date: Date = Date()

    init(kind: ContributionKind, quantity: Int, currencyCode: String?, note: String, date: Date) {
        self.kindRaw = kind.rawValue
        self.quantity = quantity
        self.currencyCode = currencyCode
        self.note = note
        self.date = date
    }

    var asContribution: Contribution {
        Contribution(
            id: contributionID,
            kind: ContributionKind(rawValue: kindRaw) ?? .workOfMercy,
            quantity: quantity,
            currencyCode: currencyCode,
            note: note,
            date: date
        )
    }
}

/// A completed prayer or study session the app recognized: a Rosary prayed to
/// the end, a guided prayer finished, a chapter read, a saint reflection saved.
@Model
final class StoredFormationSession {
    var sessionID: UUID = UUID()
    var kindRaw: String = FormationSessionKind.guidedPrayer.rawValue
    var title: String = ""
    var completedAt: Date = Date()

    init(kind: FormationSessionKind, title: String, completedAt: Date) {
        self.kindRaw = kind.rawValue
        self.title = title
        self.completedAt = completedAt
    }

    var asSession: FormationSession {
        FormationSession(
            id: sessionID,
            kind: FormationSessionKind(rawValue: kindRaw) ?? .guidedPrayer,
            title: title,
            completedAt: completedAt
        )
    }
}

/// Every model the app persists, in one place, so the container and the tests
/// cannot drift apart.
nonisolated enum AndemosSchema {
    static let models: [any PersistentModel.Type] = [
        StoredHabit.self,
        StoredPracticeEntry.self,
        StoredReflection.self,
        StoredParish.self,
        StoredUserSettings.self,
        StoredIntention.self,
        StoredAccount.self,
        StoredContribution.self,
        StoredFormationSession.self
    ]
}
