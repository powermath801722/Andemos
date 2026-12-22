//
//  AndemosClock.swift
//  Andemos
//
//  What day Andemos thinks it is.
//
//  Normally the real date. In a usability session the observer can set a test
//  date (Settings › Test with users › Test date), and every part of the app
//  that asks "what day is it?" — the season and its colors, the saint of the
//  day, the Rosary's mysteries, the novenas under way, fasting and abstinence,
//  holy days, practices — follows that day instead, at the real time of day.
//
//  The test date is never saved: reopening Andemos returns to today. The Home
//  Screen icon and the widgets always follow the real date, and records keep
//  their real timestamps except practices, which are kept for the day shown.
//

import Foundation
import os

nonisolated enum AndemosClock {
    private static let testDay = OSAllocatedUnfairLock<Date?>(initialState: nil)

    /// Now, on the test date if one is set, otherwise the real now.
    static var now: Date {
        time(onTestDate: testDay.withLock { $0 }, real: Date())
    }

    /// The real time of day, moved onto the test date if there is one.
    static func time(onTestDate day: Date?, real: Date, calendar: Calendar = .current) -> Date {
        guard let day else { return real }
        let time = calendar.dateComponents([.hour, .minute, .second], from: real)
        return calendar.date(
            bySettingHour: time.hour ?? 12,
            minute: time.minute ?? 0,
            second: time.second ?? 0,
            of: day
        ) ?? day
    }

    /// The day being tested, if any.
    static var testDate: Date? { testDay.withLock { $0 } }

    /// Sets or clears the test date. Only `AppEnvironment.testDate` calls it.
    static func setTestDate(_ date: Date?) {
        testDay.withLock { $0 = date.map { Calendar.current.startOfDay(for: $0) } }
    }
}
