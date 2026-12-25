//
//  DonationRules.swift
//  Andemos
//
//  Fee arithmetic in integer minor units.
//
//  IMPORTANT: This file illustrates and validates a calculation. It is not payment
//  authorization and not settlement. The production server must independently
//  validate the amount, the fee policy, the beneficiary, and the payment status.
//  See CatholicProductCharter.md, "Money".
//

import Foundation

/// A fee breakdown the interface can display.
///
/// `totalCents` is always what the donor is charged and `beneficiaryCents` is
/// always what the request is credited, whichever way the fee is applied.
nonisolated struct DonationQuote: Equatable, Sendable {
    let totalCents: Int64
    let platformFeeCents: Int64
    let beneficiaryCents: Int64
    let currencyCode: String
    let disposition: PlatformFeeDisposition

    /// Payment-provider fees are charged separately by the provider and are not
    /// modelled here. The donor-facing screen must not imply this is the whole cost.
    var excludesPaymentProviderFees: Bool { true }
}

nonisolated enum DonationQuoteError: Error, Equatable {
    case invalidAmount
    case invalidFeeBasisPoints
}

/// Basis points in one whole unit. 100 basis points = 1%.
private nonisolated let basisPointScale: Int64 = 10_000

/// Rounds `amount * basisPoints / 10_000` to the nearest minor unit, half up,
/// detecting overflow at every step.
private nonisolated func feeCents(
    on amountCents: Int64,
    feeBasisPoints: Int64
) throws(DonationQuoteError) -> Int64 {
    let product = amountCents.multipliedReportingOverflow(by: feeBasisPoints)
    guard !product.overflow else { throw .invalidAmount }

    // Add half of the scale so integer division rounds half up rather than down.
    let rounded = product.partialValue.addingReportingOverflow(basisPointScale / 2)
    guard !rounded.overflow else { throw .invalidAmount }

    return rounded.partialValue / basisPointScale
}

private nonisolated func validate(
    amountCents: Int64,
    feeBasisPoints: Int64
) throws(DonationQuoteError) {
    guard amountCents > 0 else { throw .invalidAmount }
    guard (0...basisPointScale).contains(feeBasisPoints) else {
        throw .invalidFeeBasisPoints
    }
}

/// Builds a quote where the platform fee is **deducted from** the donor's
/// authorized total.
///
/// The donor pays `totalCents`; the beneficiary receives the remainder.
/// For a $25.00 donation with a 2% fee: `makeDonationQuote(totalCents: 2_500, feeBasisPoints: 200)`
/// yields a $0.50 fee and $24.50 to the beneficiary.
nonisolated func makeDonationQuote(
    totalCents: Int64,
    feeBasisPoints: Int64,
    currencyCode: String = "USD"
) throws(DonationQuoteError) -> DonationQuote {
    try validate(amountCents: totalCents, feeBasisPoints: feeBasisPoints)

    let fee = try feeCents(on: totalCents, feeBasisPoints: feeBasisPoints)
    guard fee <= totalCents else { throw .invalidFeeBasisPoints }

    return DonationQuote(
        totalCents: totalCents,
        platformFeeCents: fee,
        beneficiaryCents: totalCents - fee,
        currencyCode: currencyCode,
        disposition: .deductedFromDonation
    )
}

/// Builds a quote where the platform fee is **added to** the donor's payment.
///
/// The beneficiary receives the full `donationCents`; the donor pays more than that.
nonisolated func makeDonationQuoteAddingFee(
    donationCents: Int64,
    feeBasisPoints: Int64,
    currencyCode: String = "USD"
) throws(DonationQuoteError) -> DonationQuote {
    try validate(amountCents: donationCents, feeBasisPoints: feeBasisPoints)

    let fee = try feeCents(on: donationCents, feeBasisPoints: feeBasisPoints)

    let total = donationCents.addingReportingOverflow(fee)
    guard !total.overflow else { throw .invalidAmount }

    return DonationQuote(
        totalCents: total.partialValue,
        platformFeeCents: fee,
        beneficiaryCents: donationCents,
        currencyCode: currencyCode,
        disposition: .addedToPayment
    )
}

/// Builds the quote appropriate to a request's own declared fee arrangement, so a
/// view never has to choose between the two functions above.
///
/// `coversFee` is the giver's own choice to pay the fee on top, which always
/// wins over the request's default (Charter, Principle 3).
nonisolated func makeDonationQuote(
    forDonationOf amountCents: Int64,
    to request: FundingRequest,
    coversFee: Bool = false
) throws(DonationQuoteError) -> DonationQuote {
    switch coversFee ? .addedToPayment : request.feeDisposition {
    case .deductedFromDonation:
        try makeDonationQuote(
            totalCents: amountCents,
            feeBasisPoints: request.feeBasisPoints,
            currencyCode: request.currencyCode
        )
    case .addedToPayment:
        try makeDonationQuoteAddingFee(
            donationCents: amountCents,
            feeBasisPoints: request.feeBasisPoints,
            currencyCode: request.currencyCode
        )
    }
}

/// The states a donation moves through. The server owns every transition; the app
/// displays them.
///
/// Authorized is deliberately distinct from settled so that an interrupted session
/// or a later chargeback cannot be mistaken for money the beneficiary has.
nonisolated enum DonationLifecycleState: String, Codable, Sendable {
    case authorized
    case settled
    case failed
    case refundInitiated
    case refundCompleted
    case chargebackReceived
    case payoutCompleted

    /// Whether this state may count toward a campaign's displayed balance.
    var countsTowardRaisedBalance: Bool {
        switch self {
        case .settled, .payoutCompleted: true
        case .authorized, .failed, .refundInitiated, .refundCompleted, .chargebackReceived: false
        }
    }
}

nonisolated extension DonationLifecycleState {

    /// The order a successful gift moves through, for explanation.
    static let happyPath: [DonationLifecycleState] = [.authorized, .settled, .payoutCompleted]

    /// States a gift can fall into instead.
    static let exceptions: [DonationLifecycleState] = [.failed, .refundInitiated, .refundCompleted, .chargebackReceived]

    var title: String {
        switch self {
        case .authorized: String(localized: "Authorized")
        case .settled: String(localized: "Settled")
        case .failed: String(localized: "Failed")
        case .refundInitiated: String(localized: "Refund started")
        case .refundCompleted: String(localized: "Refunded")
        case .chargebackReceived: String(localized: "Disputed")
        case .payoutCompleted: String(localized: "Paid out")
        }
    }

    var explanation: String {
        switch self {
        case .authorized: String(localized: "Your bank has approved the payment, but no money has moved yet. It does not count toward the goal.")
        case .settled: String(localized: "The money has arrived with the payment provider. Only now does it count toward the goal.")
        case .failed: String(localized: "The payment did not go through. Nothing was charged and nothing is counted.")
        case .refundInitiated: String(localized: "A refund has been requested and the gift no longer counts toward the goal.")
        case .refundCompleted: String(localized: "The money has been returned to you.")
        case .chargebackReceived: String(localized: "The payment was disputed with the bank. It is removed from the balance while it is resolved.")
        case .payoutCompleted: String(localized: "The funds have been transferred to the parish or organization.")
        }
    }

    var symbolName: String {
        switch self {
        case .authorized: "creditcard"
        case .settled: "checkmark.circle"
        case .failed: "xmark.circle"
        case .refundInitiated: "arrow.uturn.backward"
        case .refundCompleted: "arrow.uturn.backward.circle"
        case .chargebackReceived: "exclamationmark.triangle"
        case .payoutCompleted: "building.columns"
        }
    }
}
