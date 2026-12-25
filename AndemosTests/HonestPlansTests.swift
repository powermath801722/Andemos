//
//  HonestPlansTests.swift
//  AndemosTests
//
//  What the Plans page, the Charter, and Give say about money has to be
//  exactly true: the auto-renewal terms, a trial only for those who get one,
//  one published fee, planned plans marked planned, no paid feature that
//  everyone already has, and one promise stated the same way everywhere.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Subscription disclosure")
struct SubscriptionDisclosureTests {

    @Test func theRenewalTermsNameThePriceAndPeriod() throws {
        let monthly = MembershipPolicy.priceTerm(price: "$5.99", period: .month)
        let annual = MembershipPolicy.priceTerm(price: "$49.99", period: .year)
        #expect(monthly == "$5.99/month")
        #expect(annual == "$49.99/year")

        let text = try #require(MembershipPolicy.renewalDisclosure(planName: "Andemos Plus", prices: [monthly, annual]))
        #expect(text.contains("renews automatically"))
        #expect(text.contains("$5.99/month"))
        #expect(text.contains("$49.99/year"))
        #expect(text.contains("24 hours"))
        #expect(text.contains("Apple Account"))
        #expect(text.contains("Settings › Apple Account › Subscriptions"))
    }

    /// No prices from the App Store, no terms to state — and no buttons.
    @Test func noPricesNoRenewalLine() {
        #expect(MembershipPolicy.renewalDisclosure(planName: "Andemos Plus", prices: []) == nil)
    }

    @Test func theGeneralDisclosureSaysItRenews() {
        #expect(MembershipPolicy.disclosure.contains("renew automatically"))
        #expect(MembershipPolicy.disclosure.contains("24 hours"))
    }

    /// Trial wording appears only when the App Store says this person is
    /// eligible, and then names what it becomes.
    @Test func theTrialIsShownOnlyWhenEligible() throws {
        let week = BillingPeriod(value: 1, unit: .week)
        #expect(MembershipPolicy.trialDisclosure(trial: week, isEligible: false, price: "$49.99", period: .year) == nil)
        #expect(MembershipPolicy.trialDisclosure(trial: nil, isEligible: true, price: "$49.99", period: .year) == nil)

        let text = try #require(MembershipPolicy.trialDisclosure(trial: week, isEligible: true, price: "$49.99", period: .year))
        #expect(text.contains("1 week"))
        #expect(text.contains("$49.99/year"))
        #expect(text.contains("24 hours before it ends"))
    }

    @Test func periodsReadNaturally() {
        #expect(BillingPeriod(value: 1, unit: .week).length == "1 week")
        #expect(BillingPeriod(value: 2, unit: .week).length == "2 weeks")
        #expect(BillingPeriod(value: 3, unit: .month).perPhrase == "3 months")
    }

    @Test func theLegalLinksAreOneConstantEach() {
        #expect(MembershipPolicy.privacyPolicyURL.absoluteString == "https://github.com/powermath801722/Andemos/blob/main/docs/PRIVACY.md")
        #expect(MembershipPolicy.supportURL.absoluteString == "https://github.com/powermath801722/Andemos/issues")
        // The support page is public, and the label says so.
        #expect(MembershipPolicy.supportLinkTitle.contains("public"))
        #expect(MembershipPolicy.supportPrivacyNote.contains("public"))
    }
}

@Suite("Plans say only what is true")
struct HonestPlanFeatureTests {

    /// Organization plans can't be activated yet, so each is marked planned.
    @Test func organizationPlansArePlanned() {
        for tier in MembershipTier.organizations {
            #expect(tier.isPlanned, "\(tier)")
            #expect(!tier.isPurchasable, "\(tier)")
        }
        for tier in MembershipTier.personal {
            #expect(!tier.isPlanned, "\(tier)")
        }
        #expect(SponsoredAccess.status.contains("Planned"))
        #expect(SponsoredAccess.status.contains("App Store approval"))
    }

    /// Working offline and private journals are free for everyone, so no paid
    /// plan may list them as something it adds.
    @Test func noPaidPlanSellsWhatEveryoneHas() {
        for tier in MembershipTier.allCases where tier != .free {
            for feature in tier.features {
                #expect(!feature.localizedCaseInsensitiveContains("offline"), "\(tier): \(feature)")
                #expect(!feature.localizedCaseInsensitiveContains("journal"), "\(tier): \(feature)")
            }
        }
    }

    /// Family Sharing covers only the auto-renewing Family plans, so nothing
    /// says the one-year pass covers a household.
    @Test func theFamilyPassClaimsNoHousehold() {
        #expect(MembershipTier.family.tagline.contains("Family Sharing"))
        #expect(!MembershipTier.family.tagline.contains("up to six people"))
    }
}

@Suite("One published fee")
struct OnePublishedFeeTests {

    @Test func theRateIsOnePercent() {
        #expect(ParishGivingTerms.platformFeeBasisPoints == 100)
        #expect(ParishGivingTerms.platformFeeFraction == 0.01)
        #expect(ParishGivingTerms.feeDisposition == .deductedFromDonation)
    }

    /// Every sample request uses the one published rate, applied the same way.
    @Test func everySampleRequestUsesThePublishedFee() {
        #expect(!SampleContent.fundingRequests.isEmpty)
        for request in SampleContent.fundingRequests {
            #expect(request.feeBasisPoints == ParishGivingTerms.platformFeeBasisPoints, "\(request.title)")
            #expect(request.feeDisposition == ParishGivingTerms.feeDisposition, "\(request.title)")
        }
    }

    /// A funding request and a parish gift plan charge the same fee on the
    /// same gift, whether the giver covers it or not.
    @Test func requestsAndParishGiftsAgree() throws {
        let request = try #require(SampleContent.fundingRequests.first)
        var plan = ParishGiftPlan(fund: .offertory, amountCents: 2_500, currencyCode: "USD", frequency: .once)
        #expect(try makeDonationQuote(forDonationOf: 2_500, to: request) == plan.quote())
        plan.coversFee = true
        #expect(try makeDonationQuote(forDonationOf: 2_500, to: request, coversFee: true) == plan.quote())
    }
}

@Suite("The promise, stated once")
struct ThePromiseTests {

    @Test func thePromiseNamesWhatIsFree() {
        let free = MembershipPolicy.freeForEveryone
        for part in ["every prayer", "sacraments", "calendar", "saints", "Catechism"] {
            #expect(free.localizedCaseInsensitiveContains(part), "\(part)")
        }
        #expect(MembershipPolicy.promise.hasPrefix(free))
        #expect(MembershipPolicy.promise.hasSuffix(MembershipPolicy.paidPlansAdd))
    }

    /// The old, broader wording promised more than the code keeps (paid
    /// courses do touch the sacraments), so it must not come back.
    @Test func theOverbroadWordingIsGone() {
        let everything = MembershipPolicy.neverGated + [MembershipPolicy.freeForEveryone, MembershipPolicy.paidPlansAdd]
        for line in everything {
            #expect(!line.contains("Anything to do with the sacraments"), "\(line)")
        }
    }

    /// The list item by item covers the same ground as the sentence.
    @Test func theListMatchesTheSentence() {
        let list = MembershipPolicy.neverGated.joined(separator: " ")
        for part in ["prayer", "sacraments", "calendar", "saints", "Catechism"] {
            #expect(list.localizedCaseInsensitiveContains(part), "\(part)")
        }
    }

    /// What the promise says is free, the code keeps free: the Catechism
    /// topics, every reading plan and course the free plan lists, and every
    /// prayer or sacrament course.
    @Test func whatThePromiseFreesIsFree() {
        for course in CourseLibrary.all where course.subject != .study {
            #expect(course.library == .free, "\(course.title)")
        }
        #expect(ReadingPlan.compendiumInAYear.library == .free)
    }
}
