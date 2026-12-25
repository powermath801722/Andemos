//
//  RememberedFeasts.swift
//  Andemos
//
//  The feast days of the people the reader loves: a friend named for a saint,
//  a godchild, a mother. Each is a name and a saint's day, kept on this
//  device (and in its backup) and never sent to Andemos, shown on that date in the Calendar, and — if the reader asks — a
//  quiet reminder each year at the time they choose (Charter 1: passive,
//  never a sound, never a Focus).
//

import Foundation
import Observation
import UserNotifications

/// One person's feast day.
nonisolated struct RememberedFeast: Identifiable, Codable, Equatable, Sendable {
    var id = UUID()
    /// "Maria", "Fr. Tom", "My godson Luke".
    var person: String
    /// The saint or feast, e.g. "Saint Maria Goretti".
    var feastTitle: String
    var month: Int
    var day: Int
    /// The celebration it comes from, when there is one.
    var celebrationID: String?
    /// Minutes after midnight for the yearly reminder, or nil for none.
    var reminderMinutes: Int?

    /// "Maria’s feast day".
    var title: String {
        String(localized: "\(person.trimmingCharacters(in: .whitespacesAndNewlines))’s feast day")
    }

    var monthDay: MonthDay { MonthDay(month: month, day: day) }
}

extension MonthDay {
    /// "February 5". Laid on a leap year, so February 29 has a name too.
    nonisolated var title: String {
        guard let date = Calendar.current.date(from: DateComponents(year: 2000, month: month, day: day)) else { return "" }
        return date.formatted(.dateTime.month(.wide).day())
    }

    /// The fixed date a celebration is kept on in a nation's calendar: its
    /// own date there, or Andemos's. Nil for a movable feast, which has no one
    /// date to remember.
    nonisolated static func fixedDate(forCelebrationID id: String, in nation: NationalCalendar) -> MonthDay? {
        if let addition = nation.added.first(where: { $0.id == id }) {
            return MonthDay(month: addition.month, day: addition.day)
        }
        if let witness = NationalWitness.witness(forCelebrationID: id),
           let kept = witness.kept.first(where: { id.hasPrefix("national.\($0.calendarID.lowercased()).") }) ?? witness.kept.first {
            return MonthDay(month: kept.month, day: kept.day)
        }
        return SanctoralCalendar.fixedCelebrations.first { $0.celebration.id == id }
            .map { MonthDay(month: $0.month, day: $0.day) }
    }
}

@MainActor
@Observable
final class RememberedFeasts {
    static let shared = RememberedFeasts()

    nonisolated static let defaultsKey = "calendar.rememberedFeasts"
    /// Their own prefix, so rescheduling prayer reminders never removes them.
    nonisolated static let identifierPrefix = "rememberedFeast."
    /// Where the time picker starts; the reader chooses the hour.
    nonisolated static let suggestedReminderMinutes = 9 * 60

    private(set) var feasts: [RememberedFeast]
    /// True when the reader has declined notifications.
    private(set) var isDenied = false

    private let defaults: UserDefaults
    private let schedulesNotifications: Bool

    init(defaults: UserDefaults = .standard, schedulesNotifications: Bool = true) {
        self.defaults = defaults
        self.schedulesNotifications = schedulesNotifications
        feasts = Self.load(from: defaults)
    }

    /// In the order of the year.
    var byDate: [RememberedFeast] {
        feasts.sorted { ($0.month, $0.day, $0.person) < ($1.month, $1.day, $1.person) }
    }

    func feasts(month: Int, day: Int) -> [RememberedFeast] {
        byDate.filter { $0.month == month && $0.day == day }
    }

    /// Adds a feast, or replaces the one with the same id.
    func save(_ feast: RememberedFeast) {
        if let index = feasts.firstIndex(where: { $0.id == feast.id }) {
            feasts[index] = feast
        } else {
            feasts.append(feast)
        }
        persist()
    }

    func delete(_ id: RememberedFeast.ID) {
        feasts.removeAll { $0.id == id }
        persist()
    }

    /// Reads the feasts again, after "Delete all my data" removed them from
    /// storage. Their reminders are removed with every other notification.
    func reload() {
        feasts = Self.load(from: defaults)
    }

    private func persist() {
        if let data = try? JSONEncoder().encode(feasts) {
            defaults.set(data, forKey: Self.defaultsKey)
        }
        guard schedulesNotifications else { return }
        Task { await reschedule() }
    }

    private static func load(from defaults: UserDefaults) -> [RememberedFeast] {
        guard let data = defaults.data(forKey: defaultsKey),
              let feasts = try? JSONDecoder().decode([RememberedFeast].self, from: data)
        else { return [] }
        return feasts
    }

    // MARK: Reminders

    /// One yearly request for each feast with a reminder.
    nonisolated static func requests(for feasts: [RememberedFeast]) -> [UNNotificationRequest] {
        feasts.compactMap { feast in
            guard let minutes = feast.reminderMinutes else { return nil }
            let content = UNMutableNotificationContent()
            content.title = feast.title
            content.body = feast.feastTitle
            // Shows quietly in Notification Center; never lights up a Focus.
            content.interruptionLevel = .passive
            let trigger = UNCalendarNotificationTrigger(
                dateMatching: DateComponents(month: feast.month, day: feast.day, hour: minutes / 60, minute: minutes % 60),
                repeats: true
            )
            return UNNotificationRequest(identifier: identifierPrefix + feast.id.uuidString, content: content, trigger: trigger)
        }
    }

    /// Replaces every pending feast-day reminder with the ones asked for.
    func reschedule() async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests()
        center.removePendingNotificationRequests(
            withIdentifiers: pending.map(\.identifier).filter { $0.hasPrefix(Self.identifierPrefix) })

        let requests = Self.requests(for: feasts)
        guard !requests.isEmpty else { return }
        let granted = (try? await center.requestAuthorization(options: [.alert])) ?? false
        isDenied = !granted
        guard granted else { return }
        for request in requests {
            try? await center.add(request)
        }
    }
}
