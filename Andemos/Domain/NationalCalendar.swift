//
//  NationalCalendar.swift
//  Andemos
//
//  The proper calendars of the bishops' conferences. Andemos's fixed cycle is the
//  calendar of the United States, checked day by day against the USCCB; any
//  other nation is that cycle with its own days added, moved, re-ranked, or
//  left out, and its own choice of which solemnities move to Sunday.
//
//  The data (`NationalCalendars+Data.swift`) is generated from GCatholic.org
//  by `Tools/gcatholic`. Only the United States is checked against its
//  conference's published calendar, and Canada against its Missal; every
//  other nation says, in the app, that it awaits that check.
//

import Foundation

nonisolated struct NationalCalendar: Identifiable, Sendable {
    /// A celebration the nation adds, or moves to a new date or rank.
    struct Addition: Sendable {
        let month: Int
        let day: Int
        let id: String
        let title: String
        let rank: LiturgicalRank
        let color: LiturgicalColor
        /// True when this is one of Andemos's own celebrations on another date or
        /// rank, so it keeps its story, patronage, and saint page.
        let moved: Bool

        init(_ month: Int, _ day: Int, _ id: String, _ title: String, _ rank: LiturgicalRank, _ color: LiturgicalColor, moved: Bool = false) {
            self.month = month
            self.day = day
            self.id = id
            self.title = title
            self.rank = rank
            self.color = color
            self.moved = moved
        }
    }

    /// "US", "MX", "GB-ENG", or "general" for the General Roman Calendar.
    let id: String
    let name: String
    /// ISO regions this calendar serves, for choosing it by country.
    let regions: [String]
    let options: LiturgicalCalendarOptions
    /// Andemos's celebrations this nation does not keep (or keeps on another date).
    let removed: Set<String>
    /// Andemos's celebrations this nation keeps at another rank.
    let ranked: [String: LiturgicalRank]
    let added: [Addition]

    /// Whether the calendar has been checked against what its conference
    /// publishes (the USCCB's calendar, or the Canadian Missal).
    var isCheckedAgainstConference: Bool { id == "US" || id == "CA" }

    /// The proper calendar of the United States: Andemos's own cycle, unchanged.
    static let unitedStates = NationalCalendar(
        id: "US", name: "United States", regions: ["US", "AS", "UM"],
        options: .unitedStatesTypical, removed: [], ranked: [:], added: []
    )

    /// Every calendar Andemos offers: the United States, its neighbors first, then
    /// every other nation by name, then the General Roman Calendar.
    static let all: [NationalCalendar] = {
        let neighbors = ["CA", "MX"]
        let others = published.filter { !neighbors.contains($0.id) && $0.id != "general" }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        return [unitedStates] + neighbors.compactMap { id in published.first { $0.id == id } } + others
            + published.filter { $0.id == "general" }
    }()

    static let general: NationalCalendar = published.first { $0.id == "general" } ?? unitedStates

    static func calendar(id: String) -> NationalCalendar {
        all.first { $0.id == id } ?? unitedStates
    }

    /// The calendar for a country, or the General Roman Calendar where Andemos
    /// has none of its own yet.
    static func calendar(forRegion region: String) -> NationalCalendar {
        all.first { $0.regions.contains(region) } ?? general
    }

    // MARK: Applying it

    /// The nation's celebrations by date, built once.
    private var addedByDate: [Int: [Addition]] {
        Dictionary(grouping: added, by: { $0.month * 100 + $0.day })
    }

    /// Andemos's celebration as this nation keeps it, or nil if it doesn't.
    func adjusting(_ celebration: Celebration) -> Celebration? {
        guard !removed.contains(celebration.id) else { return nil }
        if let rank = ranked[celebration.id] {
            return celebration.reRanked(to: rank)
        }
        return celebration
    }

    /// The nation's own (or moved) celebrations on a date.
    func additions(month: Int, day: Int, base: (String) -> Celebration?) -> [Celebration] {
        (NationalCalendar.index[id]?[month * 100 + day] ?? []).map { addition in
            if addition.moved, let original = base(addition.id) {
                return original.reRanked(to: addition.rank)
            }
            return Celebration(
                id: addition.id,
                title: addition.title,
                rank: addition.rank,
                color: addition.color,
                summary: String(localized: "Kept in the calendar of \(name)."),
                properTo: name
            )
        }
    }

    /// Additions by calendar and date, so a month grid looks them up.
    private static let index: [String: [Int: [Addition]]] = Dictionary(
        uniqueKeysWithValues: published.map { ($0.id, $0.addedByDate) }
    )
}

extension Celebration {
    /// The same celebration kept at another rank, up or down.
    nonisolated func reRanked(to rank: LiturgicalRank) -> Celebration {
        Celebration(
            id: id, title: title, shortTitle: shortTitle, rank: rank, color: color,
            summary: summary, patronage: patronage, virtue: virtue, properTo: properTo,
            keptOnSunday: keptOnSunday
        )
    }
}

// MARK: - Saints of the nations

/// A saint or feast that only national calendars keep. Andemos doesn't tell
/// their story yet; their page says where and when they are kept, and opens
/// their life at GCatholic.org and, where its feast day matches, at Catholic
/// Online.
nonisolated struct NationalWitness: Identifiable, Hashable, Sendable {
    struct Kept: Hashable, Sendable {
        let calendarID: String
        let month: Int
        let day: Int
        let rank: LiturgicalRank

        init(_ calendarID: String, _ month: Int, _ day: Int, _ rank: LiturgicalRank) {
            self.calendarID = calendarID
            self.month = month
            self.day = day
            self.rank = rank
        }

        var calendarName: String { NationalCalendar.calendar(id: calendarID).name }
    }

    let id: String
    let name: String
    let title: String
    let kept: [Kept]
    let gcatholicPath: String?
    let catholicOnlineID: Int?

    var gcatholicURL: URL? { gcatholicPath.flatMap { URL(string: "https://gcatholic.org/" + $0) } }
    var catholicOnlineURL: URL? { catholicOnlineID.flatMap(CatholicOnline.url(for:)) }

    static func witness(forCelebrationID id: String) -> NationalWitness? {
        guard let witnessID = NationalCalendar.witnessByCelebration[id] else { return nil }
        return byID[witnessID]
    }

    private static let byID: [String: NationalWitness] = Dictionary(
        uniqueKeysWithValues: NationalCalendar.witnesses.map { ($0.id, $0) }
    )

    /// The celebrations, one per country that keeps this witness, sorted so
    /// their sourced passages always come in the same order.
    var celebrationIDs: [String] { Self.celebrationsByWitness[id] ?? [] }

    private static let celebrationsByWitness: [String: [String]] = Dictionary(
        grouping: NationalCalendar.witnessByCelebration, by: \.value
    ).mapValues { $0.map(\.key).sorted() }

    static func search(_ query: String) -> [NationalWitness] {
        let text = query.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return [] }
        return NationalCalendar.witnesses.filter {
            $0.title.localizedCaseInsensitiveContains(text)
                || $0.kept.contains { $0.calendarName.localizedCaseInsensitiveContains(text) }
        }
    }
}

nonisolated enum CatholicOnline {
    static func url(for id: Int) -> URL? {
        URL(string: "https://www.catholic.org/saints/saint.php?saint_id=\(id)")
    }
}

extension SaintProfile {
    /// The saint's life at Catholic Online, where its feast day agrees with Andemos's.
    nonisolated var catholicOnlineURL: URL? {
        SaintLibrary.catholicOnlineIDs[id].flatMap(CatholicOnline.url(for:))
    }
}

// MARK: - Around the world

extension NationalCalendar {
    /// One country's own celebration on a date.
    struct Elsewhere: Identifiable, Sendable {
        let calendar: NationalCalendar
        let title: String
        let rank: LiturgicalRank
        let celebrationID: String

        var id: String { calendar.id + celebrationID }
    }

    /// What other countries keep on a date that this calendar doesn't: their
    /// own saints, and the feasts they raise to a feast or a solemnity.
    func elsewhere(month: Int, day: Int) -> [Elsewhere] {
        var result: [Elsewhere] = []
        for other in NationalCalendar.all where other.id != id {
            for addition in NationalCalendar.index[other.id]?[month * 100 + day] ?? [] where !addition.moved {
                result.append(Elsewhere(calendar: other, title: addition.title, rank: addition.rank, celebrationID: addition.id))
            }
        }
        // The highest ranks first, then by country.
        return result.sorted {
            $0.rank != $1.rank ? $0.rank > $1.rank : $0.calendar.name.localizedStandardCompare($1.calendar.name) == .orderedAscending
        }
    }
}
