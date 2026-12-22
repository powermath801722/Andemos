//
//  SponsorshipAndGivingTests.swift
//  AndemosTests
//
//  The money that comes from others: a parish's sponsored codes, a gift at a
//  sacrament, and giving to a parish. Each is under the authority of someone
//  outside the app, and these tests keep it that way.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Sponsored codes and gifts")
struct SponsorshipTests {

    /// The team names offer codes by who pays; the app reads only the kind.
    @Test(arguments: [
        ("parish-st-brigid-2027", CodeSource.parish),
        ("SCHOOL-holy-family", .school),
        ("diocese-austin", .diocese),
        ("gift-confirmation", .gift),
        ("spring-promo", .other),
        ("", .other)
    ])
    func codesNameWhoGaveThem(offerID: String, source: CodeSource) {
        #expect(CodeSource(offerID: offerID) == source)
    }

    @Test func aPassWithNoOfferIsOther() {
        #expect(CodeSource(offerID: nil) == .other)
    }

    /// A sponsored code only ever unlocks study, and says so; and a sponsor
    /// never learns who redeemed one.
    @Test func sponsorshipIsExplainedAndPrivate() {
        #expect(SponsoredAccess.steps.count == 4)
        #expect(SponsoredAccess.steps.contains { $0.contains("never renews") })
        #expect(SponsoredAccess.privacy.contains("never who"))
        #expect(MembershipTier.parish.features.contains { $0.contains("Sponsor") })
    }

    @Test func everyOccasionSuggestsAPlanAndAMessage() {
        for occasion in GiftOccasion.allCases {
            #expect([MembershipTier.plus, .family].contains(occasion.suggestedTier), "\(occasion)")
            #expect(!occasion.title.isEmpty && !occasion.suggestedMessage.isEmpty, "\(occasion)")
        }
        #expect(GiftOccasion.baptism.suggestedTier == .family)
        #expect(GiftOccasion.confirmation.suggestedTier == .plus)
    }

    /// Gifts can't be sold until a gift service can deliver them.
    @Test func giftsWaitForTheirService() {
        #expect(!GiftAvailability.current.canSell)
        #expect(!GiftAvailability(fulfillmentServiceIsLive: true, productsAreApproved: false).canSell)
        #expect(!GiftAvailability(fulfillmentServiceIsLive: false, productsAreApproved: true).canSell)
        #expect(GiftAvailability(fulfillmentServiceIsLive: true, productsAreApproved: true).canSell)
    }
}

@Suite("Giving to a parish")
struct ParishGivingTests {

    private func signOff(_ authority: GivingAuthority, by name: String = "Signed") -> GivingSignOff {
        GivingSignOff(authority: authority, signedBy: name, signedAt: .now, reference: "ref")
    }

    /// Today nobody has signed, so giving is closed and waits on everyone.
    @Test func givingIsClosedUntilEveryoneSaysYes() {
        let preview = GivingActivation.preview
        #expect(!preview.isOpen)
        #expect(preview.waitingOn == GivingAuthority.allCases)
    }

    /// No one party — not even the parish — can open giving alone.
    @Test func noSinglePartyOpensGiving() {
        for authority in GivingAuthority.allCases {
            let activation = GivingActivation(signOffs: [signOff(authority)], dioceseRequiresApproval: true)
            #expect(!activation.isOpen, "\(authority) alone opened giving")
        }
    }

    @Test func everyRequiredYesOpensGiving() {
        let all = GivingActivation(signOffs: GivingAuthority.allCases.map { signOff($0) }, dioceseRequiresApproval: true)
        #expect(all.isOpen)
        // Where the diocese has no policy, its yes isn't asked for.
        let noPolicy = GivingActivation(signOffs: [signOff(.parish), signOff(.paymentProvider), signOff(.legalReview)], dioceseRequiresApproval: false)
        #expect(noPolicy.isOpen)
        #expect(!noPolicy.requiredAuthorities.contains(.diocese))
    }

    /// A sign-off with nobody's name on it isn't a yes.
    @Test func anUnsignedSignOffDoesNotCount() {
        var signOffs = GivingAuthority.allCases.map { signOff($0) }
        signOffs[0] = signOff(.parish, by: "  ")
        let activation = GivingActivation(signOffs: signOffs, dioceseRequiresApproval: true)
        #expect(activation.waitingOn == [.parish])
    }

    /// Covering the fee is the giver's choice, never preselected; either way
    /// the arithmetic is the same integer arithmetic as every donation.
    @Test func coveringTheFeeIsAChoice() throws {
        var plan = ParishGiftPlan(fund: .offertory, amountCents: 2_500, currencyCode: "USD", frequency: .weekly)
        #expect(!plan.coversFee)
        let deducted = try plan.quote()
        #expect(deducted.totalCents == 2_500 && deducted.beneficiaryCents == 2_475)
        plan.coversFee = true
        let added = try plan.quote()
        #expect(added.beneficiaryCents == 2_500 && added.totalCents == 2_525)
    }

    @Test func theYearlyTotalIsShownBeforeAgreeing() {
        let weekly = ParishGiftPlan(fund: .offertory, amountCents: 2_000, currencyCode: "USD", frequency: .weekly)
        #expect(weekly.yearlyTotalCents == 104_000)
        let bad = ParishGiftPlan(fund: .offertory, amountCents: 0, currencyCode: "USD", frequency: .monthly)
        #expect(bad.yearlyTotalCents == nil)
        let huge = ParishGiftPlan(fund: .offertory, amountCents: .max, currencyCode: "USD", frequency: .weekly)
        #expect(huge.yearlyTotalCents == nil)
    }

    /// Giving to a parish is never a plan feature.
    @Test func givingIsNeverGated() {
        #expect(MembershipPolicy.neverGated.contains { $0.contains("Giving") })
    }
}
