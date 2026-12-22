//
//  AndemosTests.swift
//  AndemosTests
//
//  Created by Jacob Ignatius Lain on 10/14/26.
//
//  Charter rules are enforced in code, and these tests fail if the enforcement is
//  removed. See CatholicProductCharter.md.
//

import Foundation
import Testing
@testable import Andemos

// MARK: - Charter Principle 1 · Grace is not a score

@Suite("Virtue point policy")
struct VirtuePointPolicyTests {

    @Test("An ordinary chosen practice records one point", arguments: PracticeCategory.allCases)
    func chosenPracticeIsEligible(category: PracticeCategory) {
        let kind = PracticeEventKind.chosenPractice(category)
        #expect(VirtuePointPolicy.isEligible(kind))
        #expect(VirtuePointPolicy.points(for: kind) == 1)
    }

    @Test("No sacrament ever records points", arguments: Sacrament.allCases)
    func sacramentsAreNeverEligible(sacrament: Sacrament) {
        let kind = PracticeEventKind.sacramentalParticipation(sacrament)
        #expect(!VirtuePointPolicy.isEligible(kind))
        #expect(VirtuePointPolicy.points(for: kind) == 0)
    }

    @Test("Mass attendance is recorded without a reward")
    func massAttendanceIsNeverEligible() {
        #expect(!VirtuePointPolicy.isEligible(.massAttendance))
        #expect(VirtuePointPolicy.points(for: .massAttendance) == 0)
    }

    @Test("Donations never record points")
    func donationsAreNeverEligible() {
        #expect(!VirtuePointPolicy.isEligible(.donation))
        #expect(VirtuePointPolicy.points(for: .donation) == 0)
    }

    @Test("A missed practice carries no penalty")
    func missedPracticeHasNoPenalty() {
        #expect(VirtuePointPolicy.penaltyForMissedPractice() == 0)
    }

    @Test("Ineligible events contribute nothing to a mixed total")
    func mixedTotalCountsOnlyEligibleEvents() {
        let events: [PracticeEventKind] = [
            .chosenPractice(.prayer),
            .chosenPractice(.charity),
            .donation,
            .massAttendance,
            .sacramentalParticipation(.eucharist),
            .formationLesson
        ]
        // Three eligible: two practices and one lesson.
        #expect(VirtuePointPolicy.points(for: events) == 3)
    }

    @Test("Points and streaks are off until the user asks for them")
    func reflectionPreferencesDefaultToOff() {
        let defaults = ReflectionPreferences.default
        #expect(!defaults.recordsVirtuePoints)
        #expect(!defaults.showsStreaks)
    }

    @Test("Streaks stay hidden when points are off")
    func streaksRequirePoints() {
        let preferences = ReflectionPreferences(
            recordsVirtuePoints: false,
            showsStreaks: true
        )
        #expect(!preferences.effectivelyShowsStreaks)
    }
}

// MARK: - Money

@Suite("Donation quotes")
struct DonationQuoteTests {

    @Test("A 2% fee on $25.00 is $0.50")
    func twoPercentFeeOnTwentyFiveDollars() throws {
        let quote = try makeDonationQuote(totalCents: 2_500, feeBasisPoints: 200)
        #expect(quote.totalCents == 2_500)
        #expect(quote.platformFeeCents == 50)
        #expect(quote.beneficiaryCents == 2_450)
    }

    @Test("A 1% fee on $14.99 rounds half up to $0.15")
    func onePercentFeeRoundsToNearestCent() throws {
        let quote = try makeDonationQuote(totalCents: 1_499, feeBasisPoints: 100)
        #expect(quote.platformFeeCents == 15)
        #expect(quote.beneficiaryCents == 1_484)
    }

    @Test("The fee and the beneficiary amount always reconstruct the total")
    func quoteAlwaysBalances() throws {
        for amount in stride(from: Int64(1), through: 5_000, by: 37) {
            let quote = try makeDonationQuote(totalCents: amount, feeBasisPoints: 250)
            #expect(quote.platformFeeCents + quote.beneficiaryCents == quote.totalCents)
        }
    }

    @Test("A zero donation is rejected")
    func zeroDonationIsRejected() {
        #expect(throws: DonationQuoteError.invalidAmount) {
            try makeDonationQuote(totalCents: 0, feeBasisPoints: 200)
        }
    }

    @Test("A negative donation is rejected")
    func negativeDonationIsRejected() {
        #expect(throws: DonationQuoteError.invalidAmount) {
            try makeDonationQuote(totalCents: -100, feeBasisPoints: 200)
        }
    }

    @Test("A negative fee is rejected")
    func negativeFeeIsRejected() {
        #expect(throws: DonationQuoteError.invalidFeeBasisPoints) {
            try makeDonationQuote(totalCents: 2_500, feeBasisPoints: -1)
        }
    }

    @Test("A fee above 100% is rejected")
    func feeAboveOneHundredPercentIsRejected() {
        #expect(throws: DonationQuoteError.invalidFeeBasisPoints) {
            try makeDonationQuote(totalCents: 2_500, feeBasisPoints: 10_001)
        }
    }

    @Test("Overflow is detected rather than wrapping")
    func overflowIsDetected() {
        #expect(throws: DonationQuoteError.invalidAmount) {
            try makeDonationQuote(totalCents: .max, feeBasisPoints: 200)
        }
    }

    @Test("An added fee leaves the beneficiary whole and charges the donor more")
    func addedFeeChargesTheDonor() throws {
        let quote = try makeDonationQuoteAddingFee(
            donationCents: 2_500,
            feeBasisPoints: 200
        )
        #expect(quote.beneficiaryCents == 2_500)
        #expect(quote.platformFeeCents == 50)
        #expect(quote.totalCents == 2_550)
        #expect(quote.disposition == .addedToPayment)
    }

    @Test("A request's own fee arrangement decides which quote is produced")
    func requestDispositionSelectsTheQuote() throws {
        let deducted = try #require(
            SampleContent.fundingRequests.first {
                $0.feeDisposition == .deductedFromDonation
            }
        )
        let added = try #require(
            SampleContent.fundingRequests.first {
                $0.feeDisposition == .addedToPayment
            }
        )

        let deductedQuote = try makeDonationQuote(forDonationOf: 2_500, to: deducted)
        #expect(deductedQuote.beneficiaryCents < 2_500)
        #expect(deductedQuote.totalCents == 2_500)

        let addedQuote = try makeDonationQuote(forDonationOf: 2_500, to: added)
        #expect(addedQuote.beneficiaryCents == 2_500)
        #expect(addedQuote.totalCents > 2_500)
    }

    @Test("A zero fee leaves the donation untouched")
    func zeroFeeIsAllowed() throws {
        let quote = try makeDonationQuote(totalCents: 2_500, feeBasisPoints: 0)
        #expect(quote.platformFeeCents == 0)
        #expect(quote.beneficiaryCents == 2_500)
    }
}

@Suite("Funding request rules")
struct FundingRequestTests {

    private func request(
        goal: Int64,
        raised: Int64,
        status: FundingStatus = .funding
    ) -> FundingRequest {
        FundingRequest(
            id: UUID(),
            organizationID: UUID(),
            organizationName: "Test",
            parishID: nil,
            title: "Test",
            summary: "Test",
            goalCents: goal,
            raisedCents: raised,
            currencyCode: "USD",
            status: status,
            verification: .platformReviewed,
            approvedAt: nil,
            expiresAt: nil,
            publicBeneficiaryDescription: "Test Fund",
            feeBasisPoints: 200,
            feeDisposition: .deductedFromDonation,
            isTaxDeductible: nil,
            surplusPolicy: "Test"
        )
    }

    @Test("Progress is clamped so an over-funded request cannot exceed 100%")
    func progressIsClamped() {
        #expect(request(goal: 1_000, raised: 2_500).progress == 1)
        #expect(request(goal: 1_000, raised: 0).progress == 0)
    }

    @Test("A zero goal does not divide by zero")
    func zeroGoalIsSafe() {
        #expect(request(goal: 0, raised: 500).progress == 0)
    }

    @Test("Remaining never goes negative")
    func remainingIsNeverNegative() {
        #expect(request(goal: 1_000, raised: 2_500).remainingCents == 0)
    }

    @Test("Only approved or funding requests accept donations")
    func donationEligibilityFollowsStatus() {
        #expect(FundingStatus.approved.acceptsDonations)
        #expect(FundingStatus.funding.acceptsDonations)
        #expect(!FundingStatus.draft.acceptsDonations)
        #expect(!FundingStatus.pendingReview.acceptsDonations)
        #expect(!FundingStatus.rejected.acceptsDonations)
        #expect(!FundingStatus.funded.acceptsDonations)
        #expect(!FundingStatus.closed.acceptsDonations)
    }

    @Test("Unapproved requests are never publicly visible")
    func unapprovedRequestsAreHidden() {
        #expect(!FundingStatus.draft.isPubliclyVisible)
        #expect(!FundingStatus.pendingReview.isPubliclyVisible)
        #expect(!FundingStatus.rejected.isPubliclyVisible)
    }

    @Test("Only settled money counts toward a displayed balance")
    func onlySettledMoneyCounts() {
        #expect(DonationLifecycleState.settled.countsTowardRaisedBalance)
        #expect(DonationLifecycleState.payoutCompleted.countsTowardRaisedBalance)
        // An authorized-but-unsettled payment must not inflate the total.
        #expect(!DonationLifecycleState.authorized.countsTowardRaisedBalance)
        #expect(!DonationLifecycleState.failed.countsTowardRaisedBalance)
        #expect(!DonationLifecycleState.refundInitiated.countsTowardRaisedBalance)
        #expect(!DonationLifecycleState.refundCompleted.countsTowardRaisedBalance)
        #expect(!DonationLifecycleState.chargebackReceived.countsTowardRaisedBalance)
    }

    @Test("Verification levels are ordered, so a platform review never reads as diocesan")
    func verificationIsOrdered() {
        #expect(VerificationLevel.unverified < .platformReviewed)
        #expect(VerificationLevel.platformReviewed < .parishConfirmed)
        #expect(VerificationLevel.parishConfirmed < .dioceseConfirmed)
        #expect(!(VerificationLevel.platformReviewed >= .dioceseConfirmed))
    }

    @Test("Platform review is not described as an endorsement")
    func platformReviewLabelIsHonest() {
        #expect(VerificationLevel.platformReviewed.displayLabel == "Reviewed by Andemos")
        #expect(!VerificationLevel.platformReviewed.displayLabel.contains("Diocese"))
    }

    @Test("Currencies without two decimal places are formatted correctly")
    func minorUnitsRespectTheCurrency() {
        #expect(MoneyFormatter.fractionDigits(for: "USD") == 2)
        #expect(MoneyFormatter.fractionDigits(for: "JPY") == 0)
        #expect(MoneyFormatter.fractionDigits(for: "KWD") == 3)
        #expect(MoneyFormatter.fractionDigits(for: "jpy") == 0)
    }

    @Test("The featured request is chosen by transparent, stated criteria")
    func featuredRequestIsOpenAndParishConfirmed() throws {
        let featured = try #require(SampleContent.featuredFundingRequest)
        #expect(featured.status.acceptsDonations)
        #expect(featured.verification >= .parishConfirmed)
    }
}

// MARK: - Charter Principle 4 · Catholic teaching is reviewed

@Suite("Content review pipeline")
struct ContentReviewTests {

    @Test("Only published items may be presented as teaching")
    func onlyPublishedIsTeaching() {
        #expect(ReviewState.published.mayBePresentedAsTeaching)
        #expect(!ReviewState.draft.mayBePresentedAsTeaching)
        #expect(!ReviewState.underReview.mayBePresentedAsTeaching)
        #expect(!ReviewState.approved.mayBePresentedAsTeaching)
        #expect(!ReviewState.withdrawn.mayBePresentedAsTeaching)
    }

    private func item(
        state: ReviewState,
        reviewer: String?,
        reviewedAt: Date?,
        sources: [SourceReference]
    ) -> FormationItem {
        FormationItem(
            id: "test",
            title: "Test",
            summary: "Test",
            attribution: "Test",
            languageCode: "en",
            audience: "Test",
            reviewerName: reviewer,
            reviewedAt: reviewedAt,
            contentVersion: 1,
            reviewState: state,
            sources: sources,
            corrections: [],
            nextReviewDue: nil,
            requiresSubscription: false
        )
    }

    private var aSource: [SourceReference] {
        [SourceReference(work: "Catechism of the Catholic Church", locator: "1")]
    }

    @Test("A fully reviewed item is presentable")
    func reviewedItemIsPresentable() {
        let subject = item(
            state: .published,
            reviewer: "A Reviewer",
            reviewedAt: Date(),
            sources: aSource
        )
        #expect(subject.isPresentable)
    }

    @Test("An item marked published without a reviewer is still refused")
    func publishedWithoutReviewerIsRefused() {
        // Guards against a bad migration or a hand-edited content file that sets
        // `.published` on something nobody actually reviewed.
        let noReviewer = item(
            state: .published,
            reviewer: nil,
            reviewedAt: Date(),
            sources: aSource
        )
        #expect(!noReviewer.isPresentable)

        let emptyReviewer = item(
            state: .published,
            reviewer: "",
            reviewedAt: Date(),
            sources: aSource
        )
        #expect(!emptyReviewer.isPresentable)
    }

    @Test("An item without a review date is refused")
    func missingReviewDateIsRefused() {
        let subject = item(
            state: .published,
            reviewer: "A Reviewer",
            reviewedAt: nil,
            sources: aSource
        )
        #expect(!subject.isPresentable)
    }

    @Test("An item without a source reference is refused")
    func missingSourcesIsRefused() {
        let subject = item(
            state: .published,
            reviewer: "A Reviewer",
            reviewedAt: Date(),
            sources: []
        )
        #expect(!subject.isPresentable)
    }

    @Test("Unreviewed sample content is withheld from readers")
    func unreviewedSampleContentIsWithheld() {
        let presentable = SampleContent.presentableFormationItems
        #expect(presentable.allSatisfy { $0.isPresentable })
        #expect(!SampleContent.itemsAwaitingReview.isEmpty)
        #expect(SampleContent.itemsAwaitingReview.allSatisfy { !$0.isPresentable })
    }

    @Test("The daily invitation is always a reviewed one, and stable for a day")
    func dailyInvitationIsReviewedAndStable() throws {
        let day = Date(timeIntervalSince1970: 1_760_000_000)
        let first = try #require(DailyInvitationLibrary.invitation(for: day))
        let second = try #require(DailyInvitationLibrary.invitation(for: day))

        #expect(first.id == second.id)
        #expect(first.isPresentable)
    }

    @Test("Every invitation in the library is reviewed")
    func everyInvitationIsReviewed() {
        #expect(DailyInvitationLibrary.all.allSatisfy { $0.isPresentable })
    }
}

// MARK: - Practice day keys

@Suite("Practice day keys")
struct PracticeDayTests {

    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar
    }

    @Test("A day key encodes the local calendar date as yyyyMMdd")
    func keyEncodesLocalDate() throws {
        let date = try #require(
            calendar.date(from: DateComponents(year: 2026, month: 10, day: 14, hour: 9))
        )
        #expect(PracticeDay.key(for: date, in: calendar) == 20_261_014)
    }

    @Test("Two instants on the same local day share a key")
    func sameDaySharesAKey() throws {
        let morning = try #require(
            calendar.date(from: DateComponents(year: 2026, month: 10, day: 14, hour: 1))
        )
        let night = try #require(
            calendar.date(from: DateComponents(year: 2026, month: 10, day: 14, hour: 23))
        )
        #expect(
            PracticeDay.key(for: morning, in: calendar)
                == PracticeDay.key(for: night, in: calendar)
        )
    }

    @Test("Crossing local midnight changes the key")
    func midnightChangesTheKey() throws {
        let lateNight = try #require(
            calendar.date(from: DateComponents(year: 2026, month: 10, day: 14, hour: 23, minute: 59))
        )
        let justAfter = lateNight.addingTimeInterval(120)
        #expect(
            PracticeDay.key(for: lateNight, in: calendar)
                != PracticeDay.key(for: justAfter, in: calendar)
        )
    }

    @Test("A day key round-trips back to the start of its day")
    func keyRoundTrips() throws {
        let date = try #require(
            calendar.date(from: DateComponents(year: 2026, month: 2, day: 28, hour: 15))
        )
        let key = PracticeDay.key(for: date, in: calendar)
        let start = try #require(PracticeDay.startOfDay(forKey: key, in: calendar))
        #expect(PracticeDay.key(for: start, in: calendar) == key)
    }

    @Test("A malformed key does not produce a date")
    func malformedKeyIsRejected() {
        #expect(PracticeDay.startOfDay(forKey: 20_261_399, in: calendar) == nil)
        #expect(PracticeDay.startOfDay(forKey: 0, in: calendar) == nil)
    }
}
