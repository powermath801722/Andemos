//
//  MemberFeatureTests.swift
//  AndemosTests
//
//  What signing in and each plan add: which plans include which reading
//  plans, that every plan covers its whole text exactly once, and the
//  member store's persistence and clearing.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Reading plans")
struct ReadingPlanTests {

    @Test func theNewTestamentHas260Chapters() {
        #expect(NewTestament.books.count == 27)
        #expect(NewTestament.chapterCount == 260)
        #expect(ReadingPlan.newTestamentInAYear.dayCount == 260)
    }

    @Test func theGospelsTakeEightyNineDaysAndALookBack() throws {
        let plan = ReadingPlan.gospelsIn90Days
        #expect(try #require(plan.assignment(forDay: 1)).title == "Matthew 1")
        #expect(try #require(plan.assignment(forDay: 29)).title == "Mark 1")
        #expect(try #require(plan.assignment(forDay: 89)).title == "John 21")
        #expect(try #require(plan.assignment(forDay: 90)).url == nil)
        #expect(plan.assignment(forDay: 0) == nil && plan.assignment(forDay: 91) == nil)
    }

    @Test func everyChapterLinksToTheNABRE() throws {
        let plan = ReadingPlan.newTestamentInAYear
        let last = try #require(plan.assignment(forDay: 260))
        #expect(last.title == "Revelation 22")
        #expect(last.url?.absoluteString == "https://bible.usccb.org/bible/revelation/22")
        // The Gospels are 89 chapters and Acts 28, so Acts begins on day 90
        // and Romans on day 118.
        #expect(try #require(plan.assignment(forDay: 90)).title == "Acts 1")
        #expect(try #require(plan.assignment(forDay: 118)).url?.absoluteString == "https://bible.usccb.org/bible/romans/1")
    }

    /// Every paragraph 1–2865 is read exactly once, in order.
    @Test func theCatechismIsCoveredExactlyOnce() throws {
        let plan = ReadingPlan.catechismInAYear
        var next = 1
        for day in 1...plan.dayCount {
            let detail = try #require(plan.assignment(forDay: day)).detail
            let numbers = detail.split(whereSeparator: { !$0.isNumber }).compactMap { Int($0) }
            let first = try #require(numbers.first)
            let last = try #require(numbers.last)
            #expect(first == next, "Day \(day) starts at \(first), expected \(next)")
            #expect(last >= first)
            next = last + 1
        }
        #expect(next == 2_866)
    }
}

@Suite("Plan entitlements")
struct PlanEntitlementTests {

    /// Scripture and the Compendium are free; the Gospels, the New Testament,
    /// and the Catechism plans come with a plan.
    @Test func freeIncludesOnlyTheFreePlans() {
        for plan in ReadingPlan.allCases {
            #expect(MembershipTier.free.includes(plan) == (plan.library == .free), "\(plan)")
        }
        #expect([ReadingPlan.salvationHistory, .psalmsIn30Days, .wisdomBooks, .compendiumInAYear].allSatisfy { MembershipTier.free.includes($0) })
    }

    @Test func everyPaidPlanIncludesEveryReadingPlan() {
        for tier in MembershipTier.allCases where tier != .free {
            #expect(ReadingPlan.allCases.allSatisfy { tier.includes($0) }, "\(tier)")
        }
    }

    /// Reading plans are formation, never prayer or the sacraments.
    @Test func nothingNeverGatedIsAPlanFeature() {
        let planWords = ReadingPlan.allCases.map(\.title).joined(separator: " ").lowercased()
        #expect(!planWords.contains("prayer") && !planWords.contains("sacrament"))
    }
}

@MainActor
@Suite("Member store", .serialized)
struct MemberStoreTests {

    private func makeDefaults() throws -> (UserDefaults, String) {
        let suite = "andemos-tests-members-\(UUID().uuidString)"
        return (try #require(UserDefaults(suiteName: suite)), suite)
    }

    @Test func progressPersistsAndWaitsAtTheNextUnreadDay() throws {
        let (defaults, suite) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = MemberStore(defaults: defaults)
        #expect(store.nextDay(in: .gospelsIn90Days) == 1)
        store.setComplete(true, plan: .gospelsIn90Days, day: 1)
        store.setComplete(true, plan: .gospelsIn90Days, day: 2)
        store.setComplete(true, plan: .gospelsIn90Days, day: 4)

        let reopened = MemberStore(defaults: defaults)
        #expect(reopened.nextDay(in: .gospelsIn90Days) == 3)
        #expect(reopened.progress(in: .gospelsIn90Days) == 3.0 / 90.0)
        reopened.setComplete(true, plan: .gospelsIn90Days, day: 500)   // outside the plan: ignored
        #expect(reopened.progress(in: .gospelsIn90Days) == 3.0 / 90.0)
    }

    @Test func savedPrayersToggle() throws {
        let (defaults, suite) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = MemberStore(defaults: defaults)
        let angelus = try #require(PrayerLibrary.prayer(id: "prayer.angelus"))
        store.toggleSaved(angelus)
        #expect(MemberStore(defaults: defaults).isSaved(angelus))
        store.toggleSaved(angelus)
        #expect(!MemberStore(defaults: defaults).isSaved(angelus))
    }

    @Test func thePatronIsGreetedOnlyOnTheirFeast() throws {
        let (defaults, suite) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = MemberStore(defaults: defaults)
        let saint = try #require(SaintLibrary.all.first { $0.feast != nil })
        let feast = try #require(saint.feast)
        store.setPatronSaint(saint)

        let calendar = TestStore.calendar()
        let onFeast = try #require(calendar.date(from: DateComponents(year: 2027, month: feast.month, day: feast.day, hour: 10)))
        #expect(store.patronFeastToday(onFeast, calendar: calendar)?.id == saint.id)
        let dayAfter = try #require(calendar.date(byAdding: .day, value: 1, to: onFeast))
        #expect(store.patronFeastToday(dayAfter, calendar: calendar) == nil)
    }

    /// Deleting the account removes the patron and saved prayers; reading
    /// progress stays with the device. Deleting all data removes everything.
    @Test func clearingRespectsWhatBelongsToTheAccount() throws {
        let (defaults, suite) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = MemberStore(defaults: defaults)
        store.setPatronSaint(SaintLibrary.all.first)
        store.toggleSaved(try #require(PrayerLibrary.prayer(id: "prayer.angelus")))
        store.setComplete(true, plan: .catechismInAYear, day: 1)

        store.clearAccountData()
        #expect(store.patronSaintID == nil && store.savedPrayerIDs.isEmpty)
        #expect(store.isComplete(.catechismInAYear, day: 1))

        store.clearAll()
        #expect(!MemberStore(defaults: defaults).isComplete(.catechismInAYear, day: 1))
    }

    @Test func theExportIncludesMemberData() throws {
        let (defaults, suite) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }

        let store = MemberStore(defaults: defaults)
        store.setComplete(true, plan: .newTestamentInAYear, day: 7)
        let plans = try #require(store.exportDictionary["readingPlans"] as? [String: [Int]])
        #expect(plans["newTestamentInAYear"] == [7])
    }
}
