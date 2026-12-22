//
//  RememberedFeastTests.swift
//  AndemosTests
//
//  Remembered feast days are kept, found on their date, deleted, and remind
//  once a year, quietly, under their own prefix. The saints of the nations
//  are found by their celebrations, and other countries' days by date.
//

import Foundation
import Testing
import UserNotifications
@testable import Andemos

@MainActor
@Suite("Remembered feast days")
struct RememberedFeastTests {

    private func defaults() throws -> UserDefaults {
        try #require(UserDefaults(suiteName: "RememberedFeastTests.\(UUID().uuidString)"))
    }

    private func maria(reminder: Int? = nil) -> RememberedFeast {
        RememberedFeast(person: "Maria", feastTitle: "Saint Maria Goretti", month: 7, day: 6,
                        celebrationID: "sanctoral.mariaGoretti", reminderMinutes: reminder)
    }

    @Test func savesAndReloads() throws {
        let defaults = try defaults()
        let book = RememberedFeasts(defaults: defaults, schedulesNotifications: false)
        book.save(maria())
        let reloaded = RememberedFeasts(defaults: defaults, schedulesNotifications: false)
        #expect(reloaded.feasts.count == 1)
        #expect(reloaded.feasts(month: 7, day: 6).first?.title == "Maria’s feast day")
        #expect(reloaded.feasts(month: 7, day: 7).isEmpty)
    }

    @Test func editingReplacesRatherThanAdds() throws {
        let book = RememberedFeasts(defaults: try defaults(), schedulesNotifications: false)
        var feast = maria()
        book.save(feast)
        feast.person = "Maria José"
        book.save(feast)
        #expect(book.feasts.count == 1)
        #expect(book.feasts.first?.person == "Maria José")
    }

    @Test func deletes() throws {
        let defaults = try defaults()
        let book = RememberedFeasts(defaults: defaults, schedulesNotifications: false)
        let feast = maria()
        book.save(feast)
        book.delete(feast.id)
        #expect(book.feasts.isEmpty)
        #expect(RememberedFeasts(defaults: defaults, schedulesNotifications: false).feasts.isEmpty)
    }

    @Test func listsInTheOrderOfTheYear() throws {
        let book = RememberedFeasts(defaults: try defaults(), schedulesNotifications: false)
        book.save(maria())
        book.save(RememberedFeast(person: "Luke", feastTitle: "Saint Luke", month: 10, day: 18))
        book.save(RememberedFeast(person: "Agnes", feastTitle: "Saint Agnes", month: 1, day: 21))
        #expect(book.byDate.map(\.person) == ["Agnes", "Maria", "Luke"])
    }

    @Test func remindsOnceAYearQuietly() throws {
        let feast = maria(reminder: 9 * 60 + 30)
        let requests = RememberedFeasts.requests(for: [feast, maria()])
        #expect(requests.count == 1)
        let request = try #require(requests.first)
        #expect(request.identifier == RememberedFeasts.identifierPrefix + feast.id.uuidString)
        #expect(!request.identifier.hasPrefix("prayerTime."))
        #expect(request.content.title == "Maria’s feast day")
        #expect(request.content.body == "Saint Maria Goretti")
        #expect(request.content.interruptionLevel == .passive)
        let trigger = try #require(request.trigger as? UNCalendarNotificationTrigger)
        #expect(trigger.repeats)
        #expect(trigger.dateComponents.month == 7)
        #expect(trigger.dateComponents.day == 6)
        #expect(trigger.dateComponents.hour == 9)
        #expect(trigger.dateComponents.minute == 30)
        #expect(trigger.dateComponents.year == nil)
    }

    @Test func movableFeastsHaveNoDateToRemember() {
        #expect(MonthDay.fixedDate(forCelebrationID: "sanctoral.agatha", in: .unitedStates) == MonthDay(month: 2, day: 5))
        // Mexico keeps Saint Agatha on February 4.
        #expect(MonthDay.fixedDate(forCelebrationID: "sanctoral.agatha", in: .calendar(id: "MX")) == MonthDay(month: 2, day: 4))
        #expect(MonthDay.fixedDate(forCelebrationID: "national.mx.philipJesus", in: .unitedStates) == MonthDay(month: 2, day: 5))
        #expect(MonthDay.fixedDate(forCelebrationID: "easter.sunday", in: .unitedStates) == nil)
    }
}

@Suite("Saints of the nations")
struct NationalWitnessTests {

    @Test func findsAWitnessByCelebration() throws {
        let philip = try #require(NationalWitness.witness(forCelebrationID: "national.mx.philipJesus"))
        #expect(philip.name == "Saint Philip of Jesus")
        #expect(philip.kept.contains { $0.calendarID == "MX" && $0.month == 2 && $0.day == 5 && $0.rank == .feast })
        #expect(philip.gcatholicURL != nil)
        #expect(NationalWitness.witness(forCelebrationID: "sanctoral.agatha") == nil)
    }

    @Test func searchFindsByNameAndCountry() {
        #expect(NationalWitness.search("Philip of Jesus").contains { $0.id == "witness.philipJesus" })
        #expect(NationalWitness.search("Mexico").contains { $0.id == "witness.philipJesus" })
        #expect(NationalWitness.search("  ").isEmpty)
    }

    @Test func plainRanksSayMemorialForAFeastOfOurLady() {
        #expect(NationalWitness.plainTitle(for: .optionalMemorial, title: "Saint Philip of Jesus") == LiturgicalRank.optionalMemorial.plainTitle)
        #expect(NationalWitness.plainTitle(for: .memorial, title: "Our Lady of Aparecida") == "Memorial")
        #expect(NationalWitness.plainTitle(for: .solemnity, title: "Our Lady of Aparecida") == LiturgicalRank.solemnity.plainTitle)
    }

    @Test func elsewhereShowsOtherCountriesDays() {
        let fromHome = NationalCalendar.unitedStates.elsewhere(month: 2, day: 5)
        #expect(fromHome.contains { $0.calendar.id == "MX" && $0.celebrationID == "national.mx.philipJesus" && $0.rank == .feast })
        // Highest ranks first.
        #expect(zip(fromHome, fromHome.dropFirst()).allSatisfy { $0.rank >= $1.rank })
        // A country's own days aren't "elsewhere" from there.
        #expect(!NationalCalendar.calendar(id: "MX").elsewhere(month: 2, day: 5).contains { $0.calendar.id == "MX" })
    }

    @Test func monthDayTitlesIncludeLeapDay() {
        #expect(!MonthDay(month: 2, day: 29).title.isEmpty)
    }
}
