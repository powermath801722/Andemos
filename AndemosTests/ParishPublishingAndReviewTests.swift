//
//  ParishPublishingAndReviewTests.swift
//  AndemosTests
//
//  Parish staff posts are never shown as confirmed, and a theological review
//  is recorded, exported, and cleared without ever touching the content.
//

import Foundation
import Testing
import UserNotifications
@testable import Andemos

@Suite("Parish staff posts")
struct ParishStaffPostTests {

    private func freshDefaults() throws -> UserDefaults {
        let name = "ParishStaffPostTests.\(UUID().uuidString)"
        return try #require(UserDefaults(suiteName: name))
    }

    @Test func aPostIsNeverConfirmed() throws {
        let defaults = try freshDefaults()
        let parish = UUID()
        ParishStaffPosts.post(.confession, days: "Saturday", times: "3:30–4:30 PM", for: parish, in: defaults)
        let posts = ParishStaffPosts.posts(for: parish, in: defaults)
        #expect(posts.count == 1)
        #expect(posts.first?.verification == .unverified)
        #expect(posts.first?.sourceNote == ParishStaffPosts.sourceNote)
        #expect(posts.first?.kind == .confession)
    }

    @Test func emptyPostsAreIgnored() throws {
        let defaults = try freshDefaults()
        let parish = UUID()
        ParishStaffPosts.post(.mass, days: "  ", times: "9 AM", for: parish, in: defaults)
        ParishStaffPosts.post(.mass, days: "Sunday", times: "", for: parish, in: defaults)
        #expect(ParishStaffPosts.posts(for: parish, in: defaults).isEmpty)
    }

    @Test func postsStayWithTheirParishAndCanBeRemoved() throws {
        let defaults = try freshDefaults()
        let first = UUID(), second = UUID()
        ParishStaffPosts.post(.mass, days: "Sunday", times: "9 AM", for: first, in: defaults)
        ParishStaffPosts.post(.adoration, days: "Friday", times: "7 PM", for: second, in: defaults)
        #expect(ParishStaffPosts.posts(for: first, in: defaults).count == 1)
        let id = try #require(ParishStaffPosts.posts(for: first, in: defaults).first?.id)
        ParishStaffPosts.remove(id, for: first, in: defaults)
        #expect(ParishStaffPosts.posts(for: first, in: defaults).isEmpty)
        #expect(ParishStaffPosts.posts(for: second, in: defaults).count == 1)
    }
}

@Suite("Theological review")
struct ContentReviewTests2 {

    private func freshDefaults() throws -> UserDefaults {
        try #require(UserDefaults(suiteName: "ContentReviewTests.\(UUID().uuidString)"))
    }

    @Test func theLatestVerdictWins() throws {
        let defaults = try freshDefaults()
        let earlier = Date(timeIntervalSince1970: 1_000)
        let later = Date(timeIntervalSince1970: 2_000)
        ContentReviewRecords.record(ReviewRecord(area: .prayer, reviewerName: "Fr. A", credentials: "Priest", verdict: .changesRequested, notes: "Fix 2.", date: earlier), in: defaults)
        ContentReviewRecords.record(ReviewRecord(area: .prayer, reviewerName: "Fr. A", credentials: "Priest", verdict: .approved, notes: "", date: later), in: defaults)
        #expect(ContentReviewRecords.latest(for: .prayer, in: defaults)?.verdict == .approved)
        #expect(ContentReviewRecords.latest(for: .saints, in: defaults) == nil)
    }

    @Test func theExportQuotesEveryField() throws {
        let defaults = try freshDefaults()
        ContentReviewRecords.record(ReviewRecord(area: .virtue, reviewerName: "Sr. B", credentials: "STL", verdict: .changesRequested, notes: "Say \"habitual\", not \"usual\", in 1803", date: Date()), in: defaults)
        let csv = ContentReviewRecords.export(in: defaults)
        let lines = csv.split(separator: "\n")
        #expect(lines.first == "area,verdict,reviewer,credentials,date,notes")
        #expect(lines.count == 2)
        #expect(csv.contains("\"\"habitual\"\""))
    }

    /// Recording a review never changes what the app presents as teaching:
    /// that waits on Andemos's team applying it in the content.
    @Test func aVerdictDoesNotPublishTheContent() throws {
        let defaults = try freshDefaults()
        let before = StudyNotes.mayBePresentedAsTeaching
        ContentReviewRecords.record(ReviewRecord(area: .prayer, reviewerName: "Fr. A", credentials: "Priest", verdict: .approved, notes: "", date: Date()), in: defaults)
        #expect(StudyNotes.mayBePresentedAsTeaching == before)
        ContentReviewRecords.deleteAll(in: defaults)
        #expect(ContentReviewRecords.all(in: defaults).isEmpty)
    }
}

@Suite("Prayer times")
struct PrayerTimeTests {

    @Test func everyDayIsOneDailyReminder() throws {
        let time = PrayerTime(prayer: .angelus, minutes: 12 * 60 + 5)
        let requests = PrayerReminders.requests(for: [time])
        #expect(requests.count == 1)
        let trigger = try #require(requests.first?.trigger as? UNCalendarNotificationTrigger)
        #expect(trigger.dateComponents.hour == 12)
        #expect(trigger.dateComponents.minute == 5)
        #expect(trigger.dateComponents.weekday == nil)
        #expect(requests.first?.content.interruptionLevel == .passive)
    }

    @Test func chosenDaysAreOneReminderEach() {
        let time = PrayerTime(prayer: .rosary, minutes: 19 * 60, weekdays: [1, 4, 6])
        let requests = PrayerReminders.requests(for: [time])
        let weekdays = requests.compactMap { ($0.trigger as? UNCalendarNotificationTrigger)?.dateComponents.weekday }
        #expect(Set(weekdays) == [1, 4, 6])
        #expect(Set(requests.map(\.identifier)).count == 3)
    }

    @Test func aTimeTurnedOffSendsNothing() {
        var time = PrayerTime(prayer: .examen, minutes: 21 * 60)
        time.isOn = false
        #expect(PrayerReminders.requests(for: [time]).isEmpty)
    }

    @Test func repeatDescriptionsReadNaturally() {
        #expect(PrayerTime(prayer: .angelus, minutes: 0).repeatDescription == "Every day")
        #expect(PrayerTime(prayer: .angelus, minutes: 0, weekdays: Set(2...6)).repeatDescription == "Weekdays")
        #expect(PrayerTime(prayer: .angelus, minutes: 0, weekdays: [1, 7]).repeatDescription == "Weekends")
    }
}
