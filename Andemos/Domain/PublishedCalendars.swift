//
//  PublishedCalendars.swift
//  Andemos
//
//  Which stretch of the computed calendar has been checked, day by day, against
//  a calendar published by the competent authority.
//
//  Andemos computes every year from the Church's norms, so it plans indefinitely
//  into the past and the future. The USCCB publishes its Liturgical Calendar
//  for the Dioceses of the United States one year at a time; each year that
//  appears becomes a test fixture (see Tools/usccb/README.md) and the range
//  below grows to cover it.
//

import Foundation

nonisolated enum PublishedCalendars {

    /// A span of days checked against a published calendar.
    struct Coverage: Sendable {
        let publisher: String
        let title: String
        /// First and last checked days, as yyyy-MM-dd.
        let firstDate: String
        let lastDate: String

        /// Whether a day falls inside the checked span.
        func contains(_ date: Date, calendar: Calendar = .liturgical) -> Bool {
            let key = Self.key(for: date, calendar: calendar)
            return key >= firstDate && key <= lastDate
        }

        var lastYear: Int { Int(lastDate.prefix(4)) ?? 0 }

        private static func key(for date: Date, calendar: Calendar) -> String {
            let parts = calendar.dateComponents([.year, .month, .day], from: date)
            return String(format: "%04d-%02d-%02d", parts.year ?? 0, parts.month ?? 0, parts.day ?? 0)
        }
    }

    /// The USCCB calendars for 2026, 2027, and 2028. Kept equal to the test
    /// fixture's range by `USCCBCalendarTests`.
    static let usccb = Coverage(
        publisher: "USCCB",
        title: "Liturgical Calendar for the Dioceses of the United States of America",
        firstDate: "2025-11-30",
        lastDate: "2028-12-31"
    )
}
