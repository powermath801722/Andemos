//
//  ParishStaffPosts.swift
//  Andemos
//
//  The prototype of Andemos for Parishes: parish staff post their own Mass,
//  Confession, and Adoration times. Posts are stored on this device only,
//  and every one is shown as Unverified, "posted by parish staff — awaiting
//  verification", until a server can confirm who posted it and share it with
//  other readers. Nothing here pretends to be confirmed.
//

import Foundation

nonisolated enum ParishStaffPosts {
    static let defaultsKey = "parish.staffPosts"
    static let sourceNote = String(localized: "Posted by parish staff — awaiting verification")

    /// Every post, by parish.
    static func all(in defaults: UserDefaults = .standard) -> [UUID: [LiturgicalSchedule]] {
        guard let data = defaults.data(forKey: defaultsKey),
              let decoded = try? JSONDecoder().decode([UUID: [LiturgicalSchedule]].self, from: data)
        else { return [:] }
        return decoded
    }

    static func posts(for parishID: UUID, in defaults: UserDefaults = .standard) -> [LiturgicalSchedule] {
        all(in: defaults)[parishID] ?? []
    }

    /// Adds a post. It is always unverified: posting is not confirming.
    static func post(
        _ kind: LiturgicalSchedule.Kind,
        days: String,
        times: String,
        for parishID: UUID,
        timeZoneIdentifier: String = TimeZone.current.identifier,
        in defaults: UserDefaults = .standard
    ) {
        let days = days.trimmingCharacters(in: .whitespacesAndNewlines)
        let times = times.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !days.isEmpty, !times.isEmpty else { return }
        var everything = all(in: defaults)
        everything[parishID, default: []].append(LiturgicalSchedule(
            kind: kind,
            dayDescription: days,
            timeDescription: times,
            timeZoneIdentifier: timeZoneIdentifier,
            verification: .unverified,
            sourceNote: sourceNote
        ))
        save(everything, in: defaults)
    }

    static func remove(_ id: UUID, for parishID: UUID, in defaults: UserDefaults = .standard) {
        var everything = all(in: defaults)
        everything[parishID]?.removeAll { $0.id == id }
        save(everything, in: defaults)
    }

    private static func save(_ everything: [UUID: [LiturgicalSchedule]], in defaults: UserDefaults) {
        if let data = try? JSONEncoder().encode(everything) {
            defaults.set(data, forKey: defaultsKey)
        }
    }
}
