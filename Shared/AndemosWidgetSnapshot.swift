//
//  AndemosWidgetSnapshot.swift
//  Shared by Andemos and AndemosWidgetsExtension
//
//  What the widgets show, written by the app into the App Group. The app
//  computes two weeks of liturgical days ahead, so the widgets stay right
//  across midnight without running the calendar themselves.
//
//  Only what is fit for a Lock Screen is here: the day, its saint, how many
//  practices are recorded, and the titles of a few not yet done — which can
//  be the reader's own words, so the privacy text says so. Never the
//  journal, intentions, or giving (Charter 5).
//

import Foundation
import SwiftUI

nonisolated struct AndemosWidgetSnapshot: Codable, Equatable, Sendable {

    /// One liturgical day.
    struct Day: Codable, Equatable, Sendable {
        /// Midnight at the start of the day, in the device's calendar.
        var date: Date
        var title: String
        var season: String
        /// A `LiturgicalColor` raw value: green, violet, white, red, rose, gold, black.
        var colorName: String
        var colorTitle: String
        var saintName: String?
        var saintEpithet: String?
    }

    var days: [Day]
    /// The day the practice counts below belong to.
    var practiceDay: Date
    var practicesDone: Int
    var practicesTotal: Int
    /// A few practices not yet recorded, for the larger widget.
    var remainingPractices: [String]

    /// "group." plus the app's bundle identifier, as in the entitlements
    /// (`group.$(ANDEMOS_APP_BUNDLE_ID)`), so any signing team can build Andemos.
    /// The widget's identifier is the app's with ".AndemosWidgets" added.
    static let appGroup: String = {
        let identifier = Bundle.main.bundleIdentifier ?? "com.jacoblain.catholic"
        let suffix = ".AndemosWidgets"
        let app = identifier.hasSuffix(suffix) ? String(identifier.dropLast(suffix.count)) : identifier
        return "group." + app
    }()
    private static let key = "widget.snapshot"

    /// The day covering `date`, if the snapshot reaches that far.
    func day(for date: Date, calendar: Calendar = .current) -> Day? {
        days.first { calendar.isDate($0.date, inSameDayAs: date) }
    }

    /// Practice counts for `date`. A new day starts with nothing recorded.
    func practices(on date: Date, calendar: Calendar = .current) -> (done: Int, total: Int, remaining: [String]) {
        if calendar.isDate(practiceDay, inSameDayAs: date) {
            return (practicesDone, practicesTotal, remainingPractices)
        }
        return (0, practicesTotal, [])
    }

    // MARK: Storage

    static func load() -> AndemosWidgetSnapshot? {
        guard let data = UserDefaults(suiteName: appGroup)?.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(AndemosWidgetSnapshot.self, from: data)
    }

    func save() {
        guard let data = try? JSONEncoder().encode(self) else { return }
        UserDefaults(suiteName: Self.appGroup)?.set(data, forKey: Self.key)
    }

    /// Removes the snapshot, for "Delete all my data". The widgets show the
    /// placeholder until the app publishes a fresh one.
    static func clear() {
        UserDefaults(suiteName: appGroup)?.removeObject(forKey: key)
    }

    /// Shown in the widget gallery and before the app has run.
    static let placeholder = AndemosWidgetSnapshot(
        days: [
            Day(date: Calendar.current.startOfDay(for: Date()),
                title: "Thursday of the Thirty-Second Week in Ordinary Time",
                season: "Ordinary Time", colorName: "green", colorTitle: "Green",
                saintName: "Saint Josaphat", saintEpithet: "Martyr for unity")
        ],
        practiceDay: Calendar.current.startOfDay(for: Date()),
        practicesDone: 2,
        practicesTotal: 5,
        remainingPractices: ["Evening Examen", "Read the Gospel of the day", "Pray for the dead"]
    )
}

/// The app's liturgical palette, for the widgets, which don't link the app's
/// design system. Mirrors `LiturgicalTheme` (emphasis surface and its text).
nonisolated enum WidgetLiturgicalPalette {
    static func surface(_ colorName: String) -> Color {
        switch colorName {
        case "violet": dynamic(light: (60, 42, 78), dark: (44, 32, 58))
        case "white": dynamic(light: (225, 221, 211), dark: (230, 227, 219))
        case "red": dynamic(light: (106, 30, 29), dark: (74, 26, 25))
        case "rose": dynamic(light: (126, 64, 82), dark: (88, 46, 58))
        case "gold": dynamic(light: (102, 76, 20), dark: (68, 51, 16))
        case "black": dynamic(light: (34, 34, 34), dark: (26, 26, 26))
        default: dynamic(light: (35, 61, 49), dark: (30, 48, 40))
        }
    }

    static func onSurface(_ colorName: String) -> Color {
        switch colorName {
        case "violet": dynamic(light: (243, 238, 248), dark: (234, 228, 240))
        case "white": dynamic(light: (30, 29, 26), dark: (28, 27, 24))
        case "red": dynamic(light: (252, 240, 238), dark: (245, 228, 226))
        case "rose": dynamic(light: (253, 243, 245), dark: (248, 234, 238))
        case "gold": dynamic(light: (254, 248, 232), dark: (249, 240, 216))
        case "black": dynamic(light: (242, 242, 242), dark: (232, 232, 232))
        default: dynamic(light: (250, 249, 244), dark: (236, 238, 232))
        }
    }

    private static func dynamic(light: (Double, Double, Double), dark: (Double, Double, Double)) -> Color {
        Color(UIColor { traits in
            let (r, g, b) = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: r / 255, green: g / 255, blue: b / 255, alpha: 1)
        })
    }
}
