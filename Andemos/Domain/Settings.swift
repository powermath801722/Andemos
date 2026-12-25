//
//  Settings.swift
//  Andemos
//
//  The map of everything a reader can configure, in one place, so the Settings
//  screen, its search, and any deep link agree on what exists.
//
//  Where each value is stored:
//  - Reflection preferences and Quiet Mode: `StoredUserSettings` (SwiftData).
//  - Parish context: `StoredUserSettings`, through `ParishContextStore` — set
//    in the Parish tab, which is its one home.
//  - Profile: `StoredAccount`, through `AccountStore`.
//  - Calendar transfers: `UserDefaults`, through `AppEnvironment`.
//  - Home Screen icon matching: `UserDefaults`, through `AppEnvironment`.
//  - Sign-in: `StoredAccount`, with an email password's hash in the Keychain.
//  - Membership: never stored — read from StoreKit (`MembershipStore`).
//  - Prototype feedback: `UserDefaults`, through `PrototypeFeedbackStore`.
//  - Display, text, and haptics: `UserDefaults`, through `DisplayPreferences`
//    and `@AppStorage`; applied at the root by `andemosDisplayPreferences()`.
//

import Foundation

/// One area of Settings.
nonisolated enum SettingsPane: String, CaseIterable, Identifiable, Hashable, Sendable {
    case account
    case language
    case display
    case practice
    case worship
    case calendar
    case privacy
    case testing
    case review
    case about

    var id: String { rawValue }

    var title: String {
        switch self {
        case .account: String(localized: "Account")
        case .language: String(localized: "Language")
        case .display: String(localized: "Display, text, and haptics")
        case .practice: String(localized: "Practice and reflection")
        case .worship: String(localized: "Quiet Mode & Mass Mode")
        case .calendar: String(localized: "Liturgical calendar")
        case .privacy: String(localized: "Privacy and your data")
        case .testing: String(localized: "Test with users")
        case .review: String(localized: "Review the teaching")
        case .about: String(localized: "About Andemos")
        }
    }

    var subtitle: String {
        switch self {
        case .account: String(localized: "Profile, sign-in, and plans")
        case .language: String(localized: "App language")
        case .display: String(localized: "Appearance, text size, letter color, and haptics")
        case .practice: String(localized: "Virtue Points and prayer reminders")
        case .worship: String(localized: "Quiet during prayer and Mass")
        case .calendar: String(localized: "Feast days, icon, and drawings")
        case .privacy: String(localized: "Export or delete everything")
        case .testing: String(localized: "Run a usability test and record results")
        case .review: String(localized: "For priests and theologians")
        case .about: String(localized: "Version, principles, and sources")
        }
    }

    var symbolName: String {
        switch self {
        case .account: "person.crop.circle"
        case .language: "globe"
        case .display: "textformat.size"
        case .practice: "checkmark.circle"
        case .worship: "moon.stars"
        case .calendar: "calendar"
        case .privacy: "lock.shield"
        case .testing: "testtube.2"
        case .review: "checkmark.seal"
        case .about: "info.circle"
        }
    }

    /// Words a reader might search for.
    var keywords: [String] {
        switch self {
        case .account: ["profile", "name", "email", "sign in", "sign out", "apple", "password", "subscription", "membership", "plan", "formation", "family", "restore"]
        case .language: ["language", "translation", "español", "français", "português", "italiano", "deutsch", "polski", "tiếng việt", "tagalog", "한국어", "中文"]
        case .display: ["display", "appearance", "dark mode", "light mode", "dark", "light", "theme", "text size", "font size", "font", "larger text", "dynamic type", "bold", "bold text", "letter color", "text color", "ink", "warm", "sepia", "contrast", "accent", "color", "tint", "haptics", "vibration", "vibrate", "rosary", "beads", "motion", "animation", "reduce motion", "accessibility", "reset"]
        case .practice: ["virtue points", "points", "streak", "impact", "rule of life", "suggestions", "reminder", "notification", "angelus", "examen", "morning offering"]
        case .worship: ["mass", "quiet", "silence", "notifications", "focus"]
        case .calendar: ["epiphany", "ascension", "corpus christi", "sunday", "feast", "saints", "icon", "app icon", "appearance", "drawings", "artwork", "background"]
        case .privacy: ["export", "delete", "data", "privacy", "journal"]
        case .testing: ["prototype", "usability", "feedback", "csv", "preview", "season", "validation", "tester"]
        case .review: ["review", "theologian", "priest", "imprimatur", "nihil obstat", "approve", "teaching", "doctrine"]
        case .about: ["charter", "version", "principles"]
        }
    }

    /// How the index groups panes.
    var section: SettingsSection {
        switch self {
        case .account, .language, .display: .you
        case .practice, .worship, .calendar: .life
        case .privacy, .about: .trust
        case .testing, .review: .team
        }
    }

    /// Panes the More tab shows directly, above the Settings row: Quiet Mode
    /// and Mass Mode, and the account. They are not repeated in the Settings
    /// list, though search still finds them.
    static let shownInMore: [SettingsPane] = [.worship, .account]

    /// Whether the Settings list shows this pane.
    var isListedInSettings: Bool { !Self.shownInMore.contains(self) }

    /// Usability testing and teaching review, for the people building and
    /// reviewing Andemos: shown in development and TestFlight builds only
    /// (`AppDistribution.showsTesterTools`).
    var isTesterTool: Bool { section == .team }

    /// Whether this pane exists at all in a build that does, or doesn't,
    /// include the tester tools.
    func isAvailable(showsTesterTools: Bool) -> Bool {
        showsTesterTools || !isTesterTool
    }

    static func search(_ query: String) -> [SettingsPane] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else { return allCases }
        return allCases.filter { pane in
            ([pane.title, pane.subtitle] + pane.keywords).joined(separator: " ")
                .range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }
}

nonisolated enum SettingsSection: String, CaseIterable, Identifiable, Sendable {
    case you
    case life
    /// Tools for the people testing and reviewing Andemos, kept apart from a
    /// reader's own settings.
    case team
    case trust

    var id: String { rawValue }

    var title: String {
        switch self {
        case .you: String(localized: "You")
        case .life: String(localized: "Prayer and practice")
        case .trust: String(localized: "Privacy and about")
        case .team: String(localized: "For testers and reviewers")
        }
    }

    /// The panes the Settings list shows in this section; may be empty when
    /// every pane of a section lives in the More tab.
    var panes: [SettingsPane] { SettingsPane.allCases.filter { $0.section == self && $0.isListedInSettings } }
}
