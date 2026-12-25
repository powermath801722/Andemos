//
//  PrayerReminders.swift
//  Andemos
//
//  Gentle reminders to pray, set the way one sets a reminder — a prayer (or
//  one's own intention), a time, and the days it repeats. No prayer comes
//  with a fixed hour: people keep night shifts, early shifts, and every
//  other kind of day, so the reader always chooses the time. Nothing is set until the reader adds it. Every
//  reminder is passive (no sound, never breaking through a Focus) and an
//  invitation to pray — never a streak, a count, or a nudge about a missed
//  day (Charter 1).
//

import Foundation
import UserNotifications

/// What a prayer time invites the reader to pray.
nonisolated enum PrayerReminder: String, CaseIterable, Identifiable, Codable, Sendable {
    case morningOffering
    case angelus
    case rosary
    case divineMercy
    case examen
    case nightPrayer
    /// A prayer of the reader's own: "Pray for Mom", "Thank God for today".
    case ownPrayer

    var id: String { rawValue }

    var title: String {
        switch self {
        case .morningOffering: String(localized: "Morning Offering")
        case .angelus: String(localized: "The Angelus")
        case .rosary: String(localized: "The Rosary")
        case .divineMercy: String(localized: "The Hour of Mercy")
        case .examen: String(localized: "The Examen")
        case .nightPrayer: String(localized: "Night prayer")
        case .ownPrayer: String(localized: "A prayer of my own")
        }
    }

    var body: String {
        switch self {
        case .morningOffering: String(localized: "Offer this day to God before it begins.")
        case .angelus: String(localized: "The angel of the Lord declared unto Mary…")
        case .rosary: String(localized: "A few decades with Mary, wherever you are.")
        case .divineMercy: String(localized: "Jesus, I trust in You.")
        case .examen: String(localized: "A few quiet minutes to look back on the day with God.")
        case .nightPrayer: String(localized: "Into your hands, Lord, I commend my spirit.")
        case .ownPrayer: String(localized: "A moment to pray.")
        }
    }

    var symbolName: String {
        switch self {
        case .morningOffering: "sunrise"
        case .angelus: "bell"
        case .rosary: "circle.dotted"
        case .divineMercy: "heart"
        case .examen: "moon.stars"
        case .nightPrayer: "moon"
        case .ownPrayer: "hands.and.sparkles"
        }
    }
}

/// One reminder to pray.
nonisolated struct PrayerTime: Identifiable, Codable, Equatable, Sendable {
    var id = UUID()
    var prayer: PrayerReminder
    /// The reader's own words, for a prayer of their own.
    var note: String = ""
    /// Minutes after midnight.
    var minutes: Int
    /// Days it repeats, 1 = Sunday … 7 = Saturday, as in `Calendar`.
    var weekdays: Set<Int> = Set(1...7)
    var isOn = true

    /// What the reminder says: the reader's own words, or the prayer.
    var title: String {
        let note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        return prayer == .ownPrayer && !note.isEmpty ? note : prayer.title
    }

    var hour: Int { minutes / 60 }
    var minute: Int { minutes % 60 }

    /// "Every day", "Weekdays", "Weekends", or "Sun, Wed, Fri".
    var repeatDescription: String {
        switch weekdays {
        case Set(1...7): return String(localized: "Every day")
        case Set(2...6): return String(localized: "Weekdays")
        case [1, 7]: return String(localized: "Weekends")
        case []: return String(localized: "Never")
        default:
            let symbols = Calendar.current.shortWeekdaySymbols
            return weekdays.sorted().map { symbols[$0 - 1] }.joined(separator: ", ")
        }
    }
}

enum PrayerReminders {
    static let defaultsKey = "reminders.prayerTimes"
    private static let identifierPrefix = "prayerTime."

    static func times(in defaults: UserDefaults = .standard) -> [PrayerTime] {
        guard let data = defaults.data(forKey: defaultsKey),
              let times = try? JSONDecoder().decode([PrayerTime].self, from: data)
        else { return [] }
        return times.sorted { $0.minutes < $1.minutes }
    }

    static func save(_ times: [PrayerTime], in defaults: UserDefaults = .standard) {
        if let data = try? JSONEncoder().encode(times) {
            defaults.set(data, forKey: defaultsKey)
        }
    }

    /// The reader's reminder for one prayer, such as the nightly Examen, if
    /// they have set one.
    static func time(for prayer: PrayerReminder, in defaults: UserDefaults = .standard) -> PrayerTime? {
        times(in: defaults).first { $0.prayer == prayer }
    }

    /// Sets the one reminder for a prayer at the time the reader chose, or
    /// removes it when `minutes` is nil. Other reminders are left alone, and
    /// the days and switch of an existing reminder are kept.
    @discardableResult
    static func setTime(
        for prayer: PrayerReminder,
        minutes: Int?,
        in defaults: UserDefaults = .standard
    ) -> [PrayerTime] {
        var all = times(in: defaults)
        if let minutes {
            let clamped = min(max(minutes, 0), 24 * 60 - 1)
            if let index = all.firstIndex(where: { $0.prayer == prayer }) {
                all[index].minutes = clamped
            } else {
                all.append(PrayerTime(prayer: prayer, minutes: clamped))
            }
        } else {
            all.removeAll { $0.prayer == prayer }
        }
        save(all, in: defaults)
        return times(in: defaults)
    }

    /// Pauses or resumes the reminder for a prayer without forgetting its time.
    static func setOn(_ isOn: Bool, for prayer: PrayerReminder, in defaults: UserDefaults = .standard) {
        var all = times(in: defaults)
        guard let index = all.firstIndex(where: { $0.prayer == prayer }) else { return }
        all[index].isOn = isOn
        save(all, in: defaults)
    }

    /// The notification requests for a set of prayer times: one per day for
    /// a time that repeats on some days, one daily request for every day.
    static func requests(for times: [PrayerTime]) -> [UNNotificationRequest] {
        times.filter(\.isOn).flatMap { time -> [UNNotificationRequest] in
            let content = UNMutableNotificationContent()
            content.title = time.title
            content.body = time.prayer == .ownPrayer ? String(localized: "A moment to pray.") : time.prayer.body
            // Shows quietly in Notification Center; never lights up a Focus.
            content.interruptionLevel = .passive

            if time.weekdays == Set(1...7) {
                let trigger = UNCalendarNotificationTrigger(
                    dateMatching: DateComponents(hour: time.hour, minute: time.minute), repeats: true)
                return [UNNotificationRequest(identifier: identifierPrefix + time.id.uuidString, content: content, trigger: trigger)]
            }
            return time.weekdays.sorted().map { weekday in
                let trigger = UNCalendarNotificationTrigger(
                    dateMatching: DateComponents(hour: time.hour, minute: time.minute, weekday: weekday), repeats: true)
                return UNNotificationRequest(identifier: identifierPrefix + "\(time.id.uuidString).\(weekday)", content: content, trigger: trigger)
            }
        }
    }

    /// Replaces every pending prayer time with the ones turned on. Returns
    /// false when the reader has declined notifications.
    @discardableResult
    static func reschedule(defaults: UserDefaults = .standard) async -> Bool {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        center.removePendingNotificationRequests(
            withIdentifiers: pending.map(\.identifier).filter { $0.hasPrefix(identifierPrefix) })

        let requests = requests(for: times(in: defaults))
        guard !requests.isEmpty else { return true }
        let granted = (try? await center.requestAuthorization(options: [.alert])) ?? false
        guard granted else { return false }
        for request in requests {
            try? await center.add(request)
        }
        return true
    }
}
