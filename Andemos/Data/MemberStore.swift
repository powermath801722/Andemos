//
//  MemberStore.swift
//  Andemos
//
//  A signed-in reader's patron saint and saved prayers, and progress through
//  the reading plans. Kept in `UserDefaults` on this device, apart from the
//  versioned SwiftData store, and included in the data export.
//
//  Nothing here records a sacrament (Charter 2).
//

import Foundation

@Observable
final class MemberStore {
    private enum Key {
        static let patron = "member.patronSaintID"
        static let savedPrayers = "member.savedPrayerIDs"
        static func completedDays(_ plan: ReadingPlan) -> String { "member.readingPlan.\(plan.rawValue).completedDays" }
    }

    private let defaults: UserDefaults

    private(set) var patronSaintID: String?
    private(set) var savedPrayerIDs: [String]
    private(set) var completedDays: [ReadingPlan: Set<Int>]

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        patronSaintID = defaults.string(forKey: Key.patron)
        savedPrayerIDs = defaults.stringArray(forKey: Key.savedPrayers) ?? []
        completedDays = Dictionary(uniqueKeysWithValues: ReadingPlan.allCases.map { plan in
            (plan, Set((defaults.array(forKey: Key.completedDays(plan)) as? [Int]) ?? []))
        })
    }

    // MARK: Patron saint

    var patronSaint: SaintProfile? { patronSaintID.flatMap(SaintLibrary.profile(id:)) }

    func setPatronSaint(_ saint: SaintProfile?) {
        patronSaintID = saint?.id
        defaults.set(saint?.id, forKey: Key.patron)
    }

    /// The patron saint, when today is their feast.
    func patronFeastToday(_ date: Date = AndemosClock.now, calendar: Calendar = .current) -> SaintProfile? {
        guard let saint = patronSaint, let next = saint.nextFeast(after: date, calendar: calendar),
              calendar.isDate(next, inSameDayAs: date)
        else { return nil }
        return saint
    }

    // MARK: Saved prayers

    var savedPrayers: [Prayer] { savedPrayerIDs.compactMap(PrayerLibrary.prayer(id:)) }

    func isSaved(_ prayer: Prayer) -> Bool { savedPrayerIDs.contains(prayer.id) }

    func toggleSaved(_ prayer: Prayer) {
        if let index = savedPrayerIDs.firstIndex(of: prayer.id) {
            savedPrayerIDs.remove(at: index)
        } else {
            savedPrayerIDs.append(prayer.id)
        }
        defaults.set(savedPrayerIDs, forKey: Key.savedPrayers)
    }

    // MARK: Reading plans

    func isComplete(_ plan: ReadingPlan, day: Int) -> Bool { completedDays[plan, default: []].contains(day) }

    /// The first day not yet read, or nil when the plan is finished.
    func nextDay(in plan: ReadingPlan) -> Int? {
        (1...plan.dayCount).first { !isComplete(plan, day: $0) }
    }

    func progress(in plan: ReadingPlan) -> Double {
        Double(completedDays[plan, default: []].count) / Double(plan.dayCount)
    }

    func setComplete(_ isComplete: Bool, plan: ReadingPlan, day: Int) {
        guard (1...plan.dayCount).contains(day) else { return }
        var days = completedDays[plan, default: []]
        if isComplete { days.insert(day) } else { days.remove(day) }
        completedDays[plan] = days
        defaults.set(days.sorted(), forKey: Key.completedDays(plan))
    }

    func restart(_ plan: ReadingPlan) {
        completedDays[plan] = []
        defaults.removeObject(forKey: Key.completedDays(plan))
    }

    // MARK: Your data

    /// What the export adds for this store.
    var exportDictionary: [String: Any] {
        [
            "patronSaint": patronSaint?.name ?? "",
            "savedPrayers": savedPrayers.map(\.title),
            "readingPlans": ReadingPlan.allCases.reduce(into: [String: [Int]]()) { result, plan in
                result[plan.rawValue] = completedDays[plan, default: []].sorted()
            }
        ]
    }

    /// The patron and saved prayers belong to the account; reading progress
    /// stays with the device's plans.
    func clearAccountData() {
        setPatronSaint(nil)
        savedPrayerIDs = []
        defaults.removeObject(forKey: Key.savedPrayers)
    }

    func clearAll() {
        clearAccountData()
        ReadingPlan.allCases.forEach(restart)
    }
}
