//
//  Parish.swift
//  Andemos
//
//  Home parish, temporary visits, and exploration. See CatholicProductCharter.md,
//  "Parish context".
//

import Foundation

/// How much confidence the app may claim about a piece of parish information.
///
/// The interface renders the level it is given and must never upgrade it. A
/// platform review and a diocesan endorsement are not the same thing.
nonisolated enum VerificationLevel: String, Codable, Sendable, Comparable {
    /// Submitted by a user or scraped. Must be labelled as unverified.
    case unverified
    /// Andemos checked that the organization exists and controls its contact details.
    case platformReviewed
    /// The parish itself confirmed this information.
    case parishConfirmed
    /// The diocese confirmed this information.
    case dioceseConfirmed

    private var rank: Int {
        switch self {
        case .unverified: 0
        case .platformReviewed: 1
        case .parishConfirmed: 2
        case .dioceseConfirmed: 3
        }
    }

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rank < rhs.rank }

    /// The exact words the interface is permitted to use for this level.
    var displayLabel: String {
        switch self {
        case .unverified: String(localized: "Unverified")
        case .platformReviewed: String(localized: "Reviewed by Andemos")
        case .parishConfirmed: String(localized: "Confirmed by the parish")
        case .dioceseConfirmed: String(localized: "Confirmed by the diocese")
        }
    }

    /// What the label actually means, shown wherever the label is shown.
    var explanation: String {
        switch self {
        case .unverified:
            String(localized: "This information has not been checked. Contact the parish before relying on it.")
        case .platformReviewed:
            String(localized: "Andemos confirmed that this organization exists and controls the contact details shown. Andemos has not endorsed its activities.")
        case .parishConfirmed:
            String(localized: "A representative of the parish confirmed this information.")
        case .dioceseConfirmed:
            String(localized: "The diocese confirmed this information.")
        }
    }

    var symbolName: String {
        switch self {
        case .unverified: "questionmark.circle"
        case .platformReviewed: "checkmark.circle"
        case .parishConfirmed: "checkmark.shield"
        case .dioceseConfirmed: "checkmark.seal"
        }
    }
}

/// Where a parish record came from.
///
/// Shown beside every record, so a reader always knows whether they are looking
/// at a live directory listing or illustrative prototype data.
nonisolated enum ParishSource: String, Codable, Sendable {
    /// Bundled prototype fixture. Not a real parish.
    case illustrative
    /// A live Apple Maps listing, cached when the user chose it.
    case appleMaps

    var displayLabel: String {
        switch self {
        case .illustrative: String(localized: "Sample parish")
        case .appleMaps: String(localized: "Listing from Apple Maps")
        }
    }

    var explanation: String {
        switch self {
        case .illustrative:
            String(localized: "A sample parish for trying Andemos out.")
        case .appleMaps:
            String(localized: "Name, address, phone, and website come from Apple Maps. Andemos has not confirmed them with the parish or diocese. Check the parish’s own website or bulletin for Mass times and announcements.")
        }
    }
}

/// A canonical reference to a parish.
nonisolated struct ParishReference: Identifiable, Codable, Equatable, Sendable, Hashable {
    let id: UUID
    var name: String
    var dioceseName: String?
    var city: String
    var region: String
    var verification: VerificationLevel
    /// When the authoritative record was last refreshed from its source.
    var updatedAt: Date

    var source: ParishSource
    var country: String?
    var address: String?
    var phoneNumber: String?
    var website: URL?
    var latitude: Double?
    var longitude: Double?
    var timeZoneIdentifier: String?

    init(
        id: UUID = UUID(),
        name: String,
        dioceseName: String? = nil,
        city: String,
        region: String,
        verification: VerificationLevel = .unverified,
        updatedAt: Date = Date(),
        source: ParishSource = .illustrative,
        country: String? = nil,
        address: String? = nil,
        phoneNumber: String? = nil,
        website: URL? = nil,
        latitude: Double? = nil,
        longitude: Double? = nil,
        timeZoneIdentifier: String? = nil
    ) {
        self.id = id
        self.name = name
        self.dioceseName = dioceseName
        self.city = city
        self.region = region
        self.verification = verification
        self.updatedAt = updatedAt
        self.source = source
        self.country = country
        self.address = address
        self.phoneNumber = phoneNumber
        self.website = website
        self.latitude = latitude
        self.longitude = longitude
        self.timeZoneIdentifier = timeZoneIdentifier
    }

    /// "City, Region", without dangling separators when either part is missing.
    var locationDescription: String {
        [city, region, country ?? ""]
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
            .reduce(into: [String]()) { parts, part in
                // Drop a part that repeats the previous one, e.g. "Singapore, Singapore".
                if parts.last != part { parts.append(part) }
            }
            .joined(separator: ", ")
    }

    var hasCoordinate: Bool { latitude != nil && longitude != nil }
}

/// A published Mass or confession time.
///
/// Carries its own time zone and source. A schedule shown without its time zone is
/// a bug waiting to happen for anyone who is travelling — which is precisely the
/// person most likely to be reading it.
nonisolated struct LiturgicalSchedule: Identifiable, Codable, Equatable, Sendable {
    enum Kind: String, Codable, Sendable {
        case mass
        case confession
        case adoration

        var title: String {
            switch self {
            case .mass: String(localized: "Mass")
            case .confession: String(localized: "Confession")
            case .adoration: String(localized: "Adoration")
            }
        }
    }

    let id: UUID
    var kind: Kind
    var dayDescription: String
    var timeDescription: String
    var timeZoneIdentifier: String
    var verification: VerificationLevel
    var sourceNote: String?

    init(
        id: UUID = UUID(),
        kind: Kind,
        dayDescription: String,
        timeDescription: String,
        timeZoneIdentifier: String,
        verification: VerificationLevel = .unverified,
        sourceNote: String? = nil
    ) {
        self.id = id
        self.kind = kind
        self.dayDescription = dayDescription
        self.timeDescription = timeDescription
        self.timeZoneIdentifier = timeZoneIdentifier
        self.verification = verification
        self.sourceNote = sourceNote
    }
}

/// Errors produced when constructing a temporary visit.
nonisolated enum ParishVisitError: Error, Equatable {
    case endsBeforeItStarts
    case visitingHomeParish
}

/// A time-boxed browsing context for a parish that is not the user's home parish.
nonisolated struct ParishVisit: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    let parishID: UUID
    let startedAt: Date
    let endsAt: Date

    init(
        id: UUID = UUID(),
        parishID: UUID,
        startedAt: Date,
        endsAt: Date
    ) throws(ParishVisitError) {
        guard endsAt > startedAt else { throw .endsBeforeItStarts }
        self.id = id
        self.parishID = parishID
        self.startedAt = startedAt
        self.endsAt = endsAt
    }

    /// Whether the visit covers a given instant. The end is exclusive, so a
    /// fourteen-day visit beginning at noon ends exactly fourteen days later.
    func isActive(at date: Date) -> Bool {
        startedAt <= date && date < endsAt
    }

    func hasExpired(at date: Date) -> Bool {
        date >= endsAt
    }

    /// Whole days remaining, rounded up, so the last partial day still reads as "1 day left".
    func daysRemaining(at date: Date, in calendar: Calendar = .current) -> Int {
        guard date < endsAt else { return 0 }
        let days = calendar.dateComponents([.day], from: date, to: endsAt).day ?? 0
        let remainder = calendar.dateComponents([.hour], from: date, to: endsAt).hour ?? 0
        return remainder % 24 == 0 ? days : days + 1
    }
}

/// Preset lengths offered during onboarding, plus a custom range.
nonisolated enum VisitDuration: Int, CaseIterable, Identifiable, Sendable {
    case week = 7
    case fortnight = 14
    case month = 30

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .week: String(localized: "7 days")
        case .fortnight: String(localized: "14 days")
        case .month: String(localized: "30 days")
        }
    }

    func endDate(from start: Date, in calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: rawValue, to: start) ?? start
    }
}

/// Which parish the app is currently showing, and why.
nonisolated enum ActiveParishContext: Equatable, Sendable {
    /// No parish chosen yet.
    case none
    /// The user's own parish.
    case home(parishID: UUID)
    /// A temporary visit that is currently in effect.
    case visiting(parishID: UUID, visit: ParishVisit)

    var parishID: UUID? {
        switch self {
        case .none: nil
        case .home(let id): id
        case .visiting(let id, _): id
        }
    }

    var isVisit: Bool {
        if case .visiting = self { return true }
        return false
    }
}

/// The user's parish relationships.
///
/// Resolution is computed from the stored visit's dates rather than from a flag
/// that something has to remember to clear. A visit therefore expires correctly
/// even if the app was not running when it lapsed.
nonisolated struct ParishContext: Codable, Equatable, Sendable {
    var homeParishID: UUID?
    var activeVisit: ParishVisit?

    static let empty = ParishContext(homeParishID: nil, activeVisit: nil)

    /// The parish the app should show at a given instant.
    func resolved(at date: Date) -> ActiveParishContext {
        if let visit = activeVisit, visit.isActive(at: date) {
            return .visiting(parishID: visit.parishID, visit: visit)
        }
        if let homeParishID {
            return .home(parishID: homeParishID)
        }
        return .none
    }

    /// Convenience matching the resolution above.
    func currentParishID(at date: Date) -> UUID? {
        resolved(at: date).parishID
    }

    /// Begins a temporary visit. Visiting your own home parish is meaningless, so
    /// it is refused rather than silently stored.
    mutating func beginVisit(
        to parishID: UUID,
        from start: Date,
        until end: Date
    ) throws(ParishVisitError) {
        guard parishID != homeParishID else { throw .visitingHomeParish }
        activeVisit = try ParishVisit(parishID: parishID, startedAt: start, endsAt: end)
    }

    /// Returns to the home parish immediately.
    mutating func endVisit() {
        activeVisit = nil
    }

    /// Drops a visit that has already lapsed. Safe to call on every launch.
    ///
    /// Returns `true` when something was actually discarded, so a caller can avoid
    /// a pointless write.
    @discardableResult
    mutating func pruneExpiredVisit(at date: Date) -> Bool {
        guard let visit = activeVisit, visit.hasExpired(at: date) else { return false }
        activeVisit = nil
        return true
    }

    /// Changing the home parish is a membership-shaped action, so it clears any
    /// visit rather than leaving the user in two contexts at once.
    mutating func setHomeParish(_ parishID: UUID?) {
        homeParishID = parishID
        if let parishID, activeVisit?.parishID == parishID {
            activeVisit = nil
        }
    }
}
