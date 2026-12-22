//
//  Funding.swift
//  Andemos
//
//  Funding requests. See CatholicProductCharter.md, "Money" and Principle 3.
//

import Foundation

/// The controlled lifecycle of a funding request.
///
/// Only the server may advance this. The client decodes it.
nonisolated enum FundingStatus: String, Codable, Sendable {
    case draft
    case pendingReview
    case approved
    case funding
    case funded
    case closed
    case rejected

    /// Whether a request in this state may be shown to donors at all.
    var isPubliclyVisible: Bool {
        switch self {
        case .draft, .pendingReview, .rejected: false
        case .approved, .funding, .funded, .closed: true
        }
    }

    /// Whether a request in this state may accept new donations.
    var acceptsDonations: Bool {
        switch self {
        case .approved, .funding: true
        case .draft, .pendingReview, .funded, .closed, .rejected: false
        }
    }

    var title: String {
        switch self {
        case .draft: String(localized: "Draft")
        case .pendingReview: String(localized: "Under review")
        case .approved: String(localized: "Approved")
        case .funding: String(localized: "Funding")
        case .funded: String(localized: "Funded")
        case .closed: String(localized: "Closed")
        case .rejected: String(localized: "Not approved")
        }
    }
}

/// How the platform fee reaches the platform. These are materially different
/// arrangements and the donor must be told which one applies.
nonisolated enum PlatformFeeDisposition: String, Codable, Sendable {
    /// The donor's authorized total is split; the beneficiary receives less.
    case deductedFromDonation
    /// The donor pays the fee on top; the beneficiary receives the full amount.
    case addedToPayment

    var donorExplanation: String {
        switch self {
        case .deductedFromDonation:
            "The platform fee is deducted from your donation."
        case .addedToPayment:
            "The platform fee is added to your payment, so the full donation reaches the beneficiary."
        }
    }
}

/// A published funding request.
///
/// Every property is a `let`. The client decodes this type from the server and has
/// no code path that can increment `raisedCents` — a cancelled payment or an
/// interrupted session therefore cannot inflate a campaign balance locally
/// (Charter, Principle 3).
///
/// Incomplete for production. A production request additionally needs request
/// versioning, approval history, source documentation, payment reconciliation,
/// refund records, and payout state.
nonisolated struct FundingRequest: Identifiable, Codable, Equatable, Sendable {
    let id: UUID
    let organizationID: UUID
    let organizationName: String
    let parishID: UUID?
    let title: String
    let summary: String
    let goalCents: Int64
    let raisedCents: Int64
    let currencyCode: String
    let status: FundingStatus
    let verification: VerificationLevel
    let approvedAt: Date?
    let expiresAt: Date?
    /// A privacy-preserving description of who benefits — "Parish Family Assistance
    /// Fund", not a family's name or medical history (Charter, Principle 3).
    let publicBeneficiaryDescription: String
    let feeBasisPoints: Int64
    let feeDisposition: PlatformFeeDisposition
    /// Set only where tax deductibility is legally established for this request.
    let isTaxDeductible: Bool?
    /// The parish's or organization's own statement about surplus funds.
    let surplusPolicy: String
    /// How far the need reaches.
    let scope: FundingScope
    /// What the need is for, for filtering.
    let categories: [FundingCategory]
    /// What the organization will do the day the goal is met.
    let whenFullyFunded: String

    init(
        id: UUID,
        organizationID: UUID,
        organizationName: String,
        parishID: UUID?,
        title: String,
        summary: String,
        goalCents: Int64,
        raisedCents: Int64,
        currencyCode: String,
        status: FundingStatus,
        verification: VerificationLevel,
        approvedAt: Date?,
        expiresAt: Date?,
        publicBeneficiaryDescription: String,
        feeBasisPoints: Int64,
        feeDisposition: PlatformFeeDisposition,
        isTaxDeductible: Bool?,
        surplusPolicy: String,
        scope: FundingScope = .parish,
        categories: [FundingCategory] = [],
        whenFullyFunded: String = "The organization has not yet said what happens when the goal is met."
    ) {
        self.id = id
        self.organizationID = organizationID
        self.organizationName = organizationName
        self.parishID = parishID
        self.title = title
        self.summary = summary
        self.goalCents = goalCents
        self.raisedCents = raisedCents
        self.currencyCode = currencyCode
        self.status = status
        self.verification = verification
        self.approvedAt = approvedAt
        self.expiresAt = expiresAt
        self.publicBeneficiaryDescription = publicBeneficiaryDescription
        self.feeBasisPoints = feeBasisPoints
        self.feeDisposition = feeDisposition
        self.isTaxDeductible = isTaxDeductible
        self.surplusPolicy = surplusPolicy
        self.scope = scope
        self.categories = categories
        self.whenFullyFunded = whenFullyFunded
    }

    /// Objective, not emotional: open, and closing within `FundingFilter.closingSoonDays`.
    func isClosingSoon(at date: Date) -> Bool {
        guard status.acceptsDonations, let expiresAt else { return false }
        return expiresAt > date && expiresAt.timeIntervalSince(date) <= Double(FundingFilter.closingSoonDays) * 86_400
    }

    func daysRemaining(at date: Date, calendar: Calendar = .current) -> Int? {
        guard let expiresAt, expiresAt > date else { return nil }
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: expiresAt)).day
    }

    var remainingCents: Int64 {
        max(0, goalCents - raisedCents)
    }

    /// Clamped to 1 so an over-funded campaign does not render a broken progress bar.
    var progress: Double {
        guard goalCents > 0 else { return 0 }
        return min(1, Double(raisedCents) / Double(goalCents))
    }

    var isFullyFunded: Bool {
        raisedCents >= goalCents
    }
}

/// How far a need reaches: from the parish next door to the Church abroad.
nonisolated enum FundingScope: String, Codable, CaseIterable, Identifiable, Sendable {
    case parish
    case diocese
    case beyond

    var id: String { rawValue }

    var title: String {
        switch self {
        case .parish: String(localized: "Local needs")
        case .diocese: String(localized: "Diocese-wide")
        case .beyond: String(localized: "Beyond your diocese")
        }
    }

    var detail: String {
        switch self {
        case .parish: String(localized: "Your parish and its neighbors")
        case .diocese: String(localized: "Shared works of the local Church")
        case .beyond: String(localized: "Mission dioceses and the Church abroad")
        }
    }

    var symbolName: String {
        switch self {
        case .parish: "house"
        case .diocese: "building.columns"
        case .beyond: "globe.americas"
        }
    }
}

/// What a need is for.
nonisolated enum FundingCategory: String, Codable, CaseIterable, Identifiable, Sendable {
    case youth
    case families
    case food
    case facilities
    case education
    case mission

    var id: String { rawValue }

    var title: String {
        switch self {
        case .youth: String(localized: "Youth")
        case .families: String(localized: "Families")
        case .food: String(localized: "Food")
        case .facilities: String(localized: "Facilities")
        case .education: String(localized: "Education")
        case .mission: String(localized: "Mission")
        }
    }

    var symbolName: String {
        switch self {
        case .youth: "figure.2"
        case .families: "figure.2.and.child.holdinghands"
        case .food: "fork.knife"
        case .facilities: "hammer"
        case .education: "graduationcap"
        case .mission: "globe.americas"
        }
    }
}

/// Selection rules for the Give screen, kept out of the view.
///
/// "Closing soon" is the only time-based filter, and it is defined by a date,
/// not by how urgent a request can be made to sound (Charter, Principle 3).
nonisolated enum FundingFilter {
    static let closingSoonDays = 14

    static func apply(
        _ requests: [FundingRequest],
        scope: FundingScope?,
        category: FundingCategory?,
        closingSoonOnly: Bool,
        at date: Date
    ) -> [FundingRequest] {
        requests.filter { request in
            guard request.status.isPubliclyVisible else { return false }
            if let scope, request.scope != scope { return false }
            if let category, !request.categories.contains(category) { return false }
            if closingSoonOnly, !request.isClosingSoon(at: date) { return false }
            return true
        }
        // Open requests first, then by deadline, then by title — never by appeal.
        .sorted { lhs, rhs in
            if lhs.status.acceptsDonations != rhs.status.acceptsDonations { return lhs.status.acceptsDonations }
            switch (lhs.expiresAt, rhs.expiresAt) {
            case let (l?, r?) where l != r: return l < r
            case (_?, nil): return true
            case (nil, _?): return false
            default: return lhs.title < rhs.title
            }
        }
    }
}

/// Currency formatting that respects the fact that not every currency uses two
/// decimal places.
nonisolated enum MoneyFormatter {
    static func string(cents: Int64, currencyCode: String) -> String {
        let fractionDigits = Self.fractionDigits(for: currencyCode)
        let divisor = pow(10.0, Double(fractionDigits))
        let amount = Double(cents) / divisor
        // Whole amounts read as "$11,200", not "$11,200.00".
        let isWhole = cents % Int64(divisor) == 0
        return amount.formatted(
            .currency(code: currencyCode)
                .precision(.fractionLength(isWhole ? 0 : fractionDigits))
        )
    }

    /// Minor-unit exponent for a currency. Falls back to 2, which is correct for
    /// most currencies but must be replaced by an authoritative table before the
    /// app accepts money in currencies it has not been tested with.
    static func fractionDigits(for currencyCode: String) -> Int {
        switch currencyCode.uppercased() {
        case "JPY", "KRW", "VND", "CLP", "ISK", "UGX": 0
        case "BHD", "JOD", "KWD", "OMR", "TND": 3
        default: 2
        }
    }
}
