//
//  AndemosClockTests.swift
//  AndemosTests
//
//  The tester's date: the real time of day, on the chosen day. Tested through
//  the pure function, so no test changes the app-wide clock under another.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Test date clock")
struct AndemosClockTests {
    private var calendar: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        return calendar
    }

    @Test func withoutATestDateItIsTheRealNow() {
        let real = Date(timeIntervalSince1970: 1_800_000_000)
        #expect(AndemosClock.time(onTestDate: nil, real: real, calendar: calendar) == real)
    }

    @Test func keepsTheTimeOfDayOnTheTestDate() throws {
        let real = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 22, hour: 15, minute: 40)))
        let goodFriday = try #require(calendar.date(from: DateComponents(year: 2027, month: 3, day: 26)))
        let shown = AndemosClock.time(onTestDate: goodFriday, real: real, calendar: calendar)
        let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: shown)
        #expect(parts == DateComponents(year: 2027, month: 3, day: 26, hour: 15, minute: 40))
    }

    /// The shortcuts land on the days they name.
    @Test func shortcutsLandOnTheirDays() throws {
        let start = try #require(calendar.date(from: DateComponents(year: 2026, month: 12, day: 22, hour: 12)))
        let liturgical = LiturgicalCalendar(options: .unitedStatesTypical)
        let shortcuts = TestDateShortcut.all(around: start, calendar: liturgical)
        #expect(shortcuts.count == 7)
        for shortcut in shortcuts {
            #expect(liturgical.day(for: shortcut.date) != nil, "\(shortcut.title)")
        }
        let easter = try #require(shortcuts.first { $0.title == "Easter Sunday" })
        let parts = Calendar.liturgical.dateComponents([.year, .month, .day], from: easter.date)
        #expect(parts == DateComponents(year: 2027, month: 3, day: 28))
    }
}
