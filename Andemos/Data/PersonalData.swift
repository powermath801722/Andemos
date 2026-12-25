//
//  PersonalData.swift
//  Andemos
//
//  The one list of everything Andemos keeps in `UserDefaults` about the
//  reader, so "Export my data" and "Delete all my data" read from the same
//  place and can't drift apart. A new key that holds anything the reader
//  chose or wrote belongs here; `PersonalDataTests` checks that every store's
//  keys are listed.
//
//  SwiftData models are exported and deleted by `AccountStore`; the
//  examination-of-conscience file by `ConscienceStore`.
//

import Foundation
import UserNotifications
import WebKit
import WidgetKit

enum PersonalData {

    /// Keys that had no named constant elsewhere, kept here so the views
    /// that bind to them with `@AppStorage` and this list share one spelling.
    enum Key {
        // The calendar the reader follows, and a visit abroad.
        static let nationalCalendar = "calendar.nation"
        static let visitingCalendar = "calendar.visitingNation"
        static let visitingUntil = "calendar.visitingUntil"
        static let transfersSolemnities = "calendar.transfersSolemnitiesToSunday"

        static let stateOfLife = "conscience.stateOfLife"
        static let completedCourseSessions = "courses.completedSessions"
        static let markReadingPlan = "formation.scripture.markPlan"

        static let patronSaint = "member.patronSaintID"
        static let savedPrayers = "member.savedPrayerIDs"
        static func readingPlanDays(_ plan: ReadingPlan) -> String { "member.readingPlan.\(plan.rawValue).completedDays" }

        // Tester tools (`AppDistribution.showsTesterTools`).
        static let usabilityResponses = "prototype.feedback.responses"
        static let reviewerName = "review.reviewerName"
        static let reviewerCredentials = "review.credentials"

        // Preferences: how the app looks and starts, not what the reader wrote.
        static let matchesAppIconToDay = "appearance.matchesAppIconToDay"
        static let onboardingCompleted = "onboarding.completed"
    }

    enum Kind {
        /// What the reader chose, wrote, or recorded.
        case personal
        /// Usability answers and teaching reviews, recorded only with the
        /// tester tools of development and TestFlight builds.
        case tester
        /// Display and appearance settings.
        case preference
    }

    struct Entry {
        let key: String
        /// The name in the exported JSON.
        let name: String
        let kind: Kind
        /// The stored value as readable JSON — names and ISO dates rather
        /// than encoded bytes. Nil when nothing is stored.
        let read: (UserDefaults) -> Any?
    }

    /// Every key, in the order the export lists them.
    static var entries: [Entry] {
        var list: [Entry] = [
            Entry(key: GivingStore.planKey, name: "givingPlan", kind: .personal) { defaults in
                stored(GivingStore.planKey, in: defaults) { json(GivingStore.plan(in: $0)) }
            },
            Entry(key: GivingStore.recordsKey, name: "giftRecords", kind: .personal) { defaults in
                stored(GivingStore.recordsKey, in: defaults) { json(GivingStore.records(in: $0)) }
            },
            Entry(key: GivingStore.remindersKey, name: "givingReminders", kind: .personal) { defaults in
                stored(GivingStore.remindersKey, in: defaults) { json(GivingStore.reminders(in: $0)) }
            },
            Entry(key: PrayerReminders.defaultsKey, name: "prayerReminders", kind: .personal) { defaults in
                stored(PrayerReminders.defaultsKey, in: defaults) { json(PrayerReminders.times(in: $0)) }
            },
            Entry(key: RememberedFeasts.defaultsKey, name: "rememberedFeasts", kind: .personal) { defaults in
                decoded([RememberedFeast].self, RememberedFeasts.defaultsKey, in: defaults)
            },
            Entry(key: Key.stateOfLife, name: "stateOfLife", kind: .personal) { $0.string(forKey: Key.stateOfLife) },
            Entry(key: PenanceAge.storageKey, name: "penanceAgeRange", kind: .personal) { $0.string(forKey: PenanceAge.storageKey) },
            Entry(key: ParishStaffPosts.defaultsKey, name: "parishStaffPosts", kind: .personal) { defaults in
                stored(ParishStaffPosts.defaultsKey, in: defaults) {
                    json(Dictionary(uniqueKeysWithValues: ParishStaffPosts.all(in: $0).map { ($0.key.uuidString, $0.value) }))
                }
            },
            Entry(key: Key.completedCourseSessions, name: "completedCourseSessions", kind: .personal) { defaults in
                defaults.string(forKey: Key.completedCourseSessions).map { $0.split(separator: "\n").map(String.init) }
            },
            Entry(key: Key.markReadingPlan, name: "gospelOfMarkDaysRead", kind: .personal) { defaults in
                defaults.string(forKey: Key.markReadingPlan).map { $0.split(separator: ",").compactMap { Int($0) } }
            },
            Entry(key: Key.patronSaint, name: "patronSaint", kind: .personal) { defaults in
                defaults.string(forKey: Key.patronSaint).map { SaintLibrary.profile(id: $0)?.name ?? $0 }
            },
            Entry(key: Key.savedPrayers, name: "savedPrayers", kind: .personal) { defaults in
                defaults.stringArray(forKey: Key.savedPrayers).map { ids in ids.map { PrayerLibrary.prayer(id: $0)?.title ?? $0 } }
            },
            Entry(key: Key.nationalCalendar, name: "calendarCountry", kind: .personal) { $0.string(forKey: Key.nationalCalendar) },
            Entry(key: Key.visitingCalendar, name: "calendarVisitingCountry", kind: .personal) { $0.string(forKey: Key.visitingCalendar) },
            Entry(key: Key.visitingUntil, name: "calendarVisitingUntil", kind: .personal) { defaults in
                (defaults.object(forKey: Key.visitingUntil) as? Date).map { iso.string(from: $0) }
            },
            Entry(key: Key.transfersSolemnities, name: "calendarMovesSolemnitiesToSunday", kind: .personal) {
                $0.object(forKey: Key.transfersSolemnities) as? Bool
            },

            Entry(key: Key.usabilityResponses, name: "usabilityTestResponses", kind: .tester) { defaults in
                decoded([PrototypeResponse].self, Key.usabilityResponses, in: defaults)
            },
            Entry(key: Key.reviewerName, name: "teachingReviewerName", kind: .tester) { $0.string(forKey: Key.reviewerName) },
            Entry(key: Key.reviewerCredentials, name: "teachingReviewerCredentials", kind: .tester) { $0.string(forKey: Key.reviewerCredentials) },
            Entry(key: ContentReviewRecords.defaultsKey, name: "teachingReviews", kind: .tester) { defaults in
                stored(ContentReviewRecords.defaultsKey, in: defaults) { json(ContentReviewRecords.all(in: $0)) }
            },

            Entry(key: Key.matchesAppIconToDay, name: "matchesAppIconToDay", kind: .preference) { $0.object(forKey: Key.matchesAppIconToDay) as? Bool },
            Entry(key: SeasonalArtwork.settingKey, name: "showsSeasonalArtwork", kind: .preference) { $0.object(forKey: SeasonalArtwork.settingKey) as? Bool },
            Entry(key: Key.onboardingCompleted, name: "onboardingCompleted", kind: .preference) { $0.object(forKey: Key.onboardingCompleted) as? Bool }
        ]
        // Each reading plan keeps its days under its own key.
        let plans = ReadingPlan.allCases.map { plan in
            Entry(key: Key.readingPlanDays(plan), name: "readingPlan.\(plan.rawValue).daysRead", kind: .personal) {
                $0.array(forKey: Key.readingPlanDays(plan)) as? [Int]
            }
        }
        list.insert(contentsOf: plans, at: list.firstIndex { $0.key == Key.nationalCalendar } ?? list.endIndex)
        list += DisplayPreferences.Key.all.map { key in
            Entry(key: key, name: key, kind: .preference) { $0.object(forKey: key) }
        }
        return list
    }

    static var keys: Set<String> { Set(entries.map(\.key)) }

    /// Keys Andemos stores that are deliberately left by "Delete all my
    /// data": the language the app is shown in (iOS's own setting for this
    /// app), and a stamp saying the public prayers and saints are already in
    /// Spotlight. Neither says anything about the reader.
    static let keptKeys: Set<String> = ["AppleLanguages", "language.chosen", "spotlight.indexStamp"]

    // MARK: Export

    /// What the export adds from `UserDefaults`: the reader's own data at the
    /// top level, display settings under "preferences", and tester data —
    /// when there is any — under "testerData".
    static func export(from defaults: UserDefaults) -> [String: Any] {
        var document: [String: Any] = [:]
        var preferences: [String: Any] = [:]
        var tester: [String: Any] = [:]
        for entry in entries {
            guard let value = entry.read(defaults) else { continue }
            switch entry.kind {
            case .personal: document[entry.name] = value
            case .tester: tester[entry.name] = value
            case .preference: preferences[entry.name] = value
            }
        }
        if !preferences.isEmpty { document["preferences"] = preferences }
        if !tester.isEmpty { document["testerData"] = tester }
        return document
    }

    // MARK: Delete

    /// Removes every listed key. Tester data stays only when asked — in
    /// builds with tester tools, whose observers reset the app between
    /// testers and must not lose the round's answers.
    static func deleteAll(in defaults: UserDefaults, keepingTesterData: Bool) {
        for entry in entries where !(keepingTesterData && entry.kind == .tester) {
            defaults.removeObject(forKey: entry.key)
        }
    }

    // MARK: Private

    private static let iso = ISO8601DateFormatter()

    /// `value` only when something is stored under `key`, so a typed reader
    /// that falls back to an empty value isn't mistaken for data.
    private static func stored(_ key: String, in defaults: UserDefaults, _ value: (UserDefaults) -> Any?) -> Any? {
        defaults.object(forKey: key) == nil ? nil : value(defaults)
    }

    private static func decoded<T: Codable>(_ type: T.Type, _ key: String, in defaults: UserDefaults) -> Any? {
        guard let data = defaults.data(forKey: key), let value = try? JSONDecoder().decode(type, from: data) else { return nil }
        return json(value)
    }

    /// A Codable value as JSON objects, with ISO 8601 dates.
    static func json<T: Encodable>(_ value: T) -> Any? {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        guard let data = try? encoder.encode(value) else { return nil }
        return try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed])
    }
}

// MARK: - Outside the app's own storage

/// What "Delete all my data" clears outside UserDefaults, SwiftData, and the
/// conscience file: things iOS keeps on Andemos's behalf. A protocol so tests
/// can check each is asked for without touching the device.
protocol SystemDataClearing {
    /// Every pending and delivered notification Andemos scheduled — prayer,
    /// giving, and feast-day reminders. Andemos schedules no others.
    func removeAllNotifications()
    /// The widgets' snapshot in the App Group, then a redraw.
    func clearWidgets()
    /// Website data left by the in-app browser. It uses a non-persistent
    /// store now; this clears anything an earlier version kept on disk.
    func removeWebsiteData() async
}

struct DeviceSystemData: SystemDataClearing {
    func removeAllNotifications() {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }

    func clearWidgets() {
        AndemosWidgetSnapshot.clear()
        WidgetCenter.shared.reloadAllTimelines()
    }

    func removeWebsiteData() async {
        let store = WKWebsiteDataStore.default()
        await store.removeData(ofTypes: WKWebsiteDataStore.allWebsiteDataTypes(), modifiedSince: .distantPast)
    }
}
