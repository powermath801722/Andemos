//
//  ParishGiving.swift
//  Andemos
//
//  The groundwork for giving to a parish: its funds, a recurring gift, the
//  fee, and — above all — who must say yes before any money can move.
//
//  Nothing here moves money. Giving opens for a parish only when every third
//  party with authority over it has signed off, and the app cannot sign for
//  any of them:
//  - the parish itself, confirmed by its pastor or the person he names,
//    enrolls and chooses its funds;
//  - a licensed payment provider has onboarded the parish as the merchant,
//    so the money goes from the giver to the parish, never through the app's
//    own accounts;
//  - qualified counsel has reviewed fundraising registration, tax receipts,
//    refunds, and chargebacks for the parish's jurisdiction;
//  - where the diocese has a policy on online giving, the diocese agrees.
//  Until then the Donate button stays off and says which party it's waiting
//  for (CatholicProductCharter.md, "Money").
//
//  Giving is never behind a plan, never earns points, and is never shown to
//  anyone but the giver (Charter, Principles 1, 3, and 5).
//

import Foundation

/// A fund a parish collects for.
nonisolated enum ParishFund: String, CaseIterable, Identifiable, Codable, Sendable {
    case offertory
    case specialCollection
    case buildingAndMaintenance
    case poorBox
    case religiousEducation
    case missions

    var id: String { rawValue }

    var title: String {
        switch self {
        case .offertory: String(localized: "Sunday offertory")
        case .specialCollection: String(localized: "This week’s special collection")
        case .buildingAndMaintenance: String(localized: "Building and maintenance")
        case .poorBox: String(localized: "The poor box")
        case .religiousEducation: String(localized: "Religious education")
        case .missions: String(localized: "The missions")
        }
    }
}

/// How often a gift repeats.
nonisolated enum GiftFrequency: String, CaseIterable, Identifiable, Codable, Sendable {
    case once
    case weekly
    case monthly

    var id: String { rawValue }

    /// Gifts in a year, for the yearly total a giver sees before agreeing.
    var timesPerYear: Int {
        switch self {
        case .once: 1
        case .weekly: 52
        case .monthly: 12
        }
    }
}

/// A gift as the giver sets it up. Amounts are integer minor units, never
/// floating point (Charter, "Money").
nonisolated struct ParishGiftPlan: Equatable, Sendable {
    var fund: ParishFund
    var amountCents: Int64
    var currencyCode: String
    var frequency: GiftFrequency
    /// The giver chose to cover the fee so the parish receives the whole
    /// gift. Never preselected: covering it is the giver's choice.
    var coversFee = false

    /// What the giver agrees to over a year, shown before they confirm.
    var yearlyTotalCents: Int64? {
        let (total, overflow) = amountCents.multipliedReportingOverflow(by: Int64(frequency.timesPerYear))
        return overflow || amountCents <= 0 ? nil : total
    }

    /// The fee breakdown for one gift, through the same arithmetic as every
    /// other donation (`DonationRules.swift`).
    func quote(feeBasisPoints: Int64 = ParishGivingTerms.platformFeeBasisPoints) throws(DonationQuoteError) -> DonationQuote {
        coversFee
            ? try makeDonationQuoteAddingFee(donationCents: amountCents, feeBasisPoints: feeBasisPoints, currencyCode: currencyCode)
            : try makeDonationQuote(totalCents: amountCents, feeBasisPoints: feeBasisPoints, currencyCode: currencyCode)
    }
}

/// The terms every parish is offered alike.
///
/// Planned, not yet available: no money moves through Andemos today, and the
/// fee itself is subject to legal review and App Store approval before any
/// giving opens (see `GivingActivation`). These are the one set of terms
/// every gift uses — a parish gift plan, a funding request, and the fee
/// example in Give — so the app never states two different fees.
nonisolated enum ParishGivingTerms {
    /// The platform's share of a gift: 1%, published, and the same for every
    /// parish. The payment provider's own fee is separate and shown separately.
    static let platformFeeBasisPoints: Int64 = 100

    /// How the fee is applied unless the giver chooses otherwise: taken from
    /// the gift. Covering it, so the parish receives the whole gift, is always
    /// the giver's choice and never preselected (Charter, Principle 3).
    static let feeDisposition: PlatformFeeDisposition = .deductedFromDonation

    /// The published rate as a fraction, for display (0.01 for 1%).
    static var platformFeeFraction: Double { Double(platformFeeBasisPoints) / 10_000 }
}

// MARK: - Who must say yes

/// A party with authority over whether a parish can receive gifts here.
nonisolated enum GivingAuthority: String, CaseIterable, Identifiable, Codable, Sendable {
    case parish
    case paymentProvider
    case legalReview
    case diocese

    var id: String { rawValue }

    var title: String {
        switch self {
        case .parish: String(localized: "The parish’s enrollment, confirmed by the pastor")
        case .paymentProvider: String(localized: "A payment provider that pays the parish directly")
        case .legalReview: String(localized: "Legal review of fundraising, receipts, and refunds")
        case .diocese: String(localized: "The diocese’s policy on online giving")
        }
    }
}

/// One party's yes, with who gave it and when. Created only from a server
/// record the party itself made — never on the device.
nonisolated struct GivingSignOff: Equatable, Codable, Sendable {
    let authority: GivingAuthority
    /// The person or organization who signed, e.g. "Rev. John Doe, pastor".
    let signedBy: String
    let signedAt: Date
    /// The provider's merchant account, the review's file number, and so on.
    let reference: String
}

/// Whether a parish can receive gifts, and if not, who it's waiting on.
nonisolated struct GivingActivation: Equatable, Sendable {
    let signOffs: [GivingSignOff]
    /// Whether the parish's diocese has a policy that needs its own yes.
    let dioceseRequiresApproval: Bool

    /// Every party whose yes is needed for this parish.
    var requiredAuthorities: [GivingAuthority] {
        GivingAuthority.allCases.filter { $0 != .diocese || dioceseRequiresApproval }
    }

    /// The parties that haven't signed, in the order they're asked.
    var waitingOn: [GivingAuthority] {
        let signed = Set(signOffs.filter { !$0.signedBy.trimmingCharacters(in: .whitespaces).isEmpty }.map(\.authority))
        return requiredAuthorities.filter { !signed.contains($0) }
    }

    /// Open only when every required party has said yes.
    var isOpen: Bool { waitingOn.isEmpty }

    /// Today, before any server exists: nobody has signed, so nothing opens.
    static let preview = GivingActivation(signOffs: [], dioceseRequiresApproval: true)
}
