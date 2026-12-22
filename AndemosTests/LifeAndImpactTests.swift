//
//  LifeAndImpactTests.swift
//  AndemosTests
//
//  The saint library, the Give filters, Impact, and Settings search.
//

import Foundation
import SwiftData
import Testing
@testable import Andemos

@Suite("Saint library")
struct SaintLibraryTests {

    /// Every person the USCCB calendar remembers — memorials and optional
    /// memorials alike — has a story in the Cloud of Witnesses.
    @Test func everySaintlyCelebrationHasAProfile() {
        let nonPersonal: Set<String> = [
            "sanctoral.presentation", "sanctoral.transfiguration", "sanctoral.exaltationOfTheCross",
            "sanctoral.allSaints", "sanctoral.allSouls", "sanctoral.lateran", "sanctoral.nativity",
            "sanctoral.holyNameOfJesus", "sanctoral.dayOfPrayerForTheUnborn"
        ]
        let missing = SanctoralCalendar.fixedCelebrations
            .map(\.celebration.id)
            .filter { !nonPersonal.contains($0) }
            .filter { SaintLibrary.profiles(forCelebrationID: $0).isEmpty }
        #expect(missing.isEmpty, "No saint story for: \(missing)")
    }

    @Test func profilesAreUniqueAndComplete() {
        let ids = SaintLibrary.all.map(\.id)
        #expect(Set(ids).count == ids.count)
        for saint in SaintLibrary.all {
            #expect(!saint.story.isEmpty, "\(saint.name) has no story")
            #expect(!saint.habits.isEmpty, "\(saint.name) has no habits")
            #expect(!saint.keyWorks.isEmpty, "\(saint.name) has no key works")
            #expect(!saint.prayer.text.isEmpty, "\(saint.name) has no prayer")
            #expect(!saint.reflection.isEmpty, "\(saint.name) has no reflection")
        }
    }

    @Test func everyVirtueLinkResolves() {
        for saint in SaintLibrary.all {
            #expect(saint.virtues.count == saint.virtueIDs.count, "\(saint.name) links to a missing virtue")
        }
    }

    @Test func libraryPrayerLinksResolve() {
        for saint in SaintLibrary.all {
            if let id = saint.prayer.libraryPrayerID {
                #expect(PrayerLibrary.prayer(id: id) != nil, "\(saint.name) links to a missing prayer")
            }
        }
    }

    @Test func teresaIsTheWitnessOnHerFeast() throws {
        let calendar = Calendar(identifier: .gregorian)
        let date = try #require(calendar.date(from: DateComponents(year: 2026, month: 10, day: 15)))
        let day = LiturgicalCalendar().day(for: date)
        #expect(SaintLibrary.witness(for: day, date: date)?.id == "saint.teresaOfAvila")
    }
}

@Suite("Give filters")
struct FundingFilterTests {

    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func request(
        _ title: String,
        scope: FundingScope,
        categories: [FundingCategory],
        status: FundingStatus = .funding,
        closesInDays: Int? = nil
    ) -> FundingRequest {
        FundingRequest(
            id: UUID(), organizationID: UUID(), organizationName: "Test", parishID: nil,
            title: title, summary: "", goalCents: 1_000, raisedCents: 100, currencyCode: "USD",
            status: status, verification: .parishConfirmed, approvedAt: nil,
            expiresAt: closesInDays.map { now.addingTimeInterval(Double($0) * 86_400) },
            publicBeneficiaryDescription: "", feeBasisPoints: 100, feeDisposition: .addedToPayment,
            isTaxDeductible: nil, surplusPolicy: "", scope: scope, categories: categories
        )
    }

    @Test func filtersByScopeAndCategory() {
        let all = [
            request("Pantry", scope: .parish, categories: [.food]),
            request("Shelter", scope: .diocese, categories: [.families]),
            request("Well", scope: .beyond, categories: [.mission])
        ]
        #expect(FundingFilter.apply(all, scope: .diocese, category: nil, closingSoonOnly: false, at: now).map(\.title) == ["Shelter"])
        #expect(FundingFilter.apply(all, scope: nil, category: .mission, closingSoonOnly: false, at: now).map(\.title) == ["Well"])
    }

    @Test func closingSoonIsDefinedByDateAlone() {
        let all = [
            request("Soon", scope: .parish, categories: [], closesInDays: 5),
            request("Later", scope: .parish, categories: [], closesInDays: 40),
            request("Open-ended", scope: .parish, categories: [])
        ]
        #expect(FundingFilter.apply(all, scope: nil, category: nil, closingSoonOnly: true, at: now).map(\.title) == ["Soon"])
    }

    @Test func hiddenRequestsNeverAppear() {
        let all = [request("Under review", scope: .parish, categories: [], status: .pendingReview)]
        #expect(FundingFilter.apply(all, scope: nil, category: nil, closingSoonOnly: false, at: now).isEmpty)
    }

    @Test func orderIsByDeadlineNotAppeal() {
        let all = [
            request("B", scope: .parish, categories: [], closesInDays: 20),
            request("A", scope: .parish, categories: [], closesInDays: 3),
            request("Done", scope: .parish, categories: [], status: .funded)
        ]
        #expect(FundingFilter.apply(all, scope: nil, category: nil, closingSoonOnly: false, at: now).map(\.title) == ["A", "B", "Done"])
    }
}

@Suite("Impact", .serialized)
@MainActor
struct ImpactTests {

    private var calendar: Calendar { TestStore.calendar() }

    private var today: Date {
        calendar.date(from: DateComponents(year: 2026, month: 10, day: 14, hour: 9))!
    }

    @Test func monthIntervalStartsOnTheFirst() {
        let interval = ImpactPeriod.month.interval(endingAt: today, calendar: calendar)
        #expect(calendar.component(.day, from: interval.start) == 1)
        #expect(interval.contains(today))
    }

    @Test func seasonIntervalStaysInOneSeason() {
        let liturgical = LiturgicalCalendar(calendar: calendar)
        let interval = ImpactPeriod.season.interval(endingAt: today, calendar: calendar, liturgical: liturgical)
        #expect(liturgical.day(for: interval.start)?.season == .ordinaryTime)
        let dayBefore = calendar.date(byAdding: .day, value: -1, to: interval.start)!
        #expect(liturgical.day(for: dayBefore)?.season != .ordinaryTime)
    }

    @Test func pointsAppearOnlyWhenAskedFor() throws {
        let container = try TestStore.makeContainer()
        let engine = PracticeEngine(context: container.mainContext, calendar: calendar)
        try engine.addHabit(title: "Pray", detail: "", category: .prayer)
        let habit = try #require(try engine.habits().first)
        try engine.recordPractice(habitID: habit.id, on: today)
        try engine.recordFormationSession(.rosary, title: "Joyful Mysteries", at: today)

        let off = try engine.impact(for: .month, at: today, includesVirtuePoints: false)
        #expect(off.virtuePoints == nil)
        #expect(off.practicesRecorded == 1)

        let on = try engine.impact(for: .month, at: today, includesVirtuePoints: true)
        // One chosen practice and one completed formation session.
        #expect(on.virtuePoints == 2)
    }

    @Test func giftsAndServiceNeverEarnPoints() throws {
        let container = try TestStore.makeContainer()
        let engine = PracticeEngine(context: container.mainContext, calendar: calendar)
        try engine.addContribution(.gift, quantity: 5_000, currencyCode: "USD", note: "Pantry", on: today)
        try engine.addContribution(.service, quantity: 90, note: "Sorting", on: today)
        try engine.addContribution(.workOfMercy, quantity: 1, note: "Visit the sick", on: today)

        let summary = try engine.impact(for: .month, at: today, includesVirtuePoints: true)
        #expect(summary.virtuePoints == 0)
        #expect(summary.giftTotal?.cents == 5_000)
        #expect(summary.serviceMinutes == 90)
        #expect(summary.worksOfMercy == 1)
        #expect(summary.participation.litHallWindows == 2)
    }

    @Test func formationSessionsAreOncePerDay() throws {
        let container = try TestStore.makeContainer()
        let engine = PracticeEngine(context: container.mainContext, calendar: calendar)
        try engine.recordFormationSession(.guidedPrayer, title: "The Daily Examen", at: today)
        try engine.recordFormationSession(.guidedPrayer, title: "The Daily Examen", at: today.addingTimeInterval(3_600))
        let sessions = try engine.formationSessions(in: ImpactPeriod.week.interval(endingAt: today, calendar: calendar))
        #expect(sessions.count == 1)
    }

    @Test func participationIsCapped() {
        let lens = ParishParticipation(practicesRecorded: 500, serviceMinutes: 6_000, giftsRecorded: 40, worksOfMercy: 90, formationSessions: 9, openIntentions: 30)
        #expect(lens.litChurchWindows == 3)
        #expect(lens.litHallWindows == 3)
        #expect(lens.pantryBaskets == 3)
        #expect(lens.courtyardFigures == 5)
        #expect(lens.votiveCandles == 7)
    }
}

@Suite("Settings")
struct SettingsTests {

    @Test func searchFindsPanesByKeyword() {
        #expect(SettingsPane.search("virtue points") == [.practice])
        #expect(SettingsPane.search("export").contains(.privacy))
        #expect(SettingsPane.search("").count == SettingsPane.allCases.count)
    }

    /// Every pane appears exactly once: in the Settings list or in the More tab.
    @Test func everyPaneHasOnePlace() {
        let grouped = SettingsSection.allCases.flatMap(\.panes)
        #expect(Set(grouped).isDisjoint(with: SettingsPane.shownInMore))
        #expect(Set(grouped).union(SettingsPane.shownInMore) == Set(SettingsPane.allCases))
        #expect(grouped.count + SettingsPane.shownInMore.count == SettingsPane.allCases.count)
    }
}

@Suite("Localization-safe phrasing")
struct LocalizationPhrasingTests {

    /// Each decade's eyebrow is one whole string, never assembled from parts.
    @Test func rosaryDecadeTitlesAreWholeStrings() {
        #expect(RosaryMysterySet.joyful.decadeTitle(1) == "The First Joyful Mystery")
        #expect(RosaryMysterySet.glorious.decadeTitle(5) == "The Fifth Glorious Mystery")
        #expect(RosaryMysterySet.sorrowful.shortTitle == "Sorrowful")
        let titles = RosaryMysterySet.allCases.flatMap { set in (1...5).map { set.decadeTitle($0) } }
        #expect(Set(titles).count == 20)
    }

    /// A counted phrase splits into its number and the rest, so the number can
    /// stand large while the noun still agrees with it.
    @Test func countedFigureSplitsNumberFromNoun() {
        let one = CountedFigure(count: 1, phrase: "1 work of mercy")
        #expect(one.number == "1")
        #expect(one.label == "work of mercy")
        let many = CountedFigure(count: 12, phrase: "12 prácticas")
        #expect(many.number == "12")
        #expect(many.label == "prácticas")
    }
}
