//
//  PrototypeFeedback.swift
//  Andemos
//
//  Usability testing, built into the prototype (DesignProcess.md §3–4): one
//  task per area, a response for each tester, the validation bar, insights by
//  Apple's four themes, and a CSV export for affinity mapping.
//
//  Responses describe what happened in a session. They never hold a tester's
//  name, and they are never mixed with the reader's own practice or journal.
//

import Foundation

/// One area of the app, tested with one task.
nonisolated enum PrototypeArea: String, CaseIterable, Identifiable, Codable, Sendable {
    case home
    case practice
    case parish
    case give
    case learn
    case settings
    case seasonalColor

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: String(localized: "Home")
        case .practice: String(localized: "Practice")
        case .parish: String(localized: "Parish")
        case .give: String(localized: "Give")
        case .learn: String(localized: "Learn")
        case .settings: String(localized: "Settings")
        case .seasonalColor: String(localized: "Seasonal color")
        }
    }

    var symbolName: String {
        switch self {
        case .home: "house"
        case .practice: "checkmark.circle"
        case .parish: "building.2"
        case .give: "heart"
        case .learn: "book.closed"
        case .settings: "gearshape"
        case .seasonalColor: "paintpalette"
        }
    }

    /// The task, read to the tester exactly as written.
    var testTask: String {
        switch self {
        case .home: String(localized: "Find today’s liturgical day and pray with its Scripture.")
        case .practice: String(localized: "Record one practice for today, then undo it.")
        case .parish: String(localized: "Start a three-day visit to another parish, then return to your home parish.")
        case .give: String(localized: "Find how much of a gift reaches the parish.")
        case .learn: String(localized: "Open a saint or a virtue and add a suggested practice.")
        case .settings: String(localized: "Turn Quiet Mode on, confirm Home has no appeals, then turn it off.")
        case .seasonalColor: String(localized: "Preview Lent, Good Friday, Easter Time, and Pentecost. Is each one clear and still readable?")
        }
    }

    /// What should happen, for the observer — never read aloud.
    var expectedSteps: String {
        switch self {
        case .home: String(localized: "Home → read the Today in the Church card → tap it → Lectio Divina opens with the passage")
        case .practice: String(localized: "Practice → tap a practice (shows Recorded) → tap again (record removed)")
        case .parish: String(localized: "Parish → Change parish context → choose a parish and 3 days → the card shows the visit → Return to my home parish")
        case .give: String(localized: "Give → open a request → View funding breakdown → read the fee and net amount")
        case .learn: String(localized: "Learn → a virtue or saint → Add beside a suggested practice (shows Added) → it appears in Practice")
        case .settings: String(localized: "More → Quiet Mode → Home → More → Quiet Mode off")
        case .seasonalColor: String(localized: "More › Settings › Test with users › Preview → each occasion → browse two tabs", comment: "Expected steps the observer follows for the Seasonal color usability task.")
        }
    }
}

/// Apple's four themes for organizing usability findings.
nonisolated enum PrototypeIssueCategory: String, CaseIterable, Identifiable, Codable, Sendable {
    case interface
    case flow
    case navigation
    case usability

    var id: String { rawValue }

    var title: String {
        switch self {
        case .interface: String(localized: "Interface")
        case .flow: String(localized: "Flow")
        case .navigation: String(localized: "Navigation")
        case .usability: String(localized: "Usability")
        }
    }

    var meaning: String {
        switch self {
        case .interface: String(localized: "A control or symbol meant something else to the tester")
        case .flow: String(localized: "Too many steps, or steps in an unexpected order")
        case .navigation: String(localized: "They ended up somewhere they didn’t expect")
        case .usability: String(localized: "Hard to read, hard to reach, or covered up")
        }
    }

    /// The phase of the design cycle a finding in this theme sends you back to.
    var phaseToRevisit: String {
        switch self {
        case .flow: String(localized: "Discovery, then testing")
        case .interface, .navigation, .usability: String(localized: "Prototyping, then testing")
        }
    }
}

/// One tester's attempt at one task.
nonisolated struct PrototypeResponse: Identifiable, Codable, Equatable, Sendable {
    static let easeRange = 1...5
    static let maximumNoteLength = 1_000

    var id: UUID
    var recordedAt: Date
    var area: PrototypeArea
    var completedTask: Bool
    var hesitated: Bool
    /// 1 (very hard) to 5 (very easy).
    var ease: Int
    var issue: PrototypeIssueCategory?
    /// The liturgical color the app wore during the task.
    var colorShown: LiturgicalColor
    var note: String

    /// Validates and normalizes a response before it is stored.
    static func make(
        area: PrototypeArea,
        completedTask: Bool,
        hesitated: Bool,
        ease: Int,
        issue: PrototypeIssueCategory?,
        colorShown: LiturgicalColor,
        note: String,
        id: UUID = UUID(),
        at date: Date = Date()
    ) throws(PrototypeFeedbackError) -> PrototypeResponse {
        guard easeRange.contains(ease) else { throw .easeOutOfRange }
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count <= maximumNoteLength else { throw .noteTooLong }
        return PrototypeResponse(
            id: id, recordedAt: date, area: area, completedTask: completedTask,
            hesitated: hesitated, ease: ease, issue: issue, colorShown: colorShown, note: trimmed
        )
    }
}

nonisolated enum PrototypeFeedbackError: Error, Equatable {
    case easeOutOfRange
    case noteTooLong
    case saveFailed
}

/// How one area is doing against the validation bar (DesignProcess.md §4.4).
nonisolated struct PrototypeAreaSummary: Identifiable, Equatable, Sendable {
    static let minimumResponses = 5
    static let minimumCompletionRate = 0.8
    static let minimumAverageEase = 4.0

    let area: PrototypeArea
    let responseCount: Int
    let completedCount: Int
    let hesitatedCount: Int
    let averageEase: Double?

    var id: PrototypeArea { area }

    var completionRate: Double? {
        responseCount == 0 ? nil : Double(completedCount) / Double(responseCount)
    }

    /// At least five responses, at least 80% finished without help, and an
    /// average ease of 4 or better.
    var meetsValidationBar: Bool {
        guard responseCount >= Self.minimumResponses,
              let completionRate, let averageEase
        else { return false }
        return completionRate >= Self.minimumCompletionRate && averageEase >= Self.minimumAverageEase
    }

    init(area: PrototypeArea, responses: [PrototypeResponse]) {
        let mine = responses.filter { $0.area == area }
        self.area = area
        self.responseCount = mine.count
        self.completedCount = mine.filter(\.completedTask).count
        self.hesitatedCount = mine.filter(\.hesitated).count
        self.averageEase = mine.isEmpty ? nil : Double(mine.map(\.ease).reduce(0, +)) / Double(mine.count)
    }

    /// One summary for every area, including areas with no responses, so gaps
    /// in coverage are visible.
    static func all(from responses: [PrototypeResponse]) -> [PrototypeAreaSummary] {
        PrototypeArea.allCases.map { PrototypeAreaSummary(area: $0, responses: responses) }
    }
}

/// Findings counted by theme, most frequent first.
nonisolated struct PrototypeInsight: Identifiable, Equatable, Sendable {
    let category: PrototypeIssueCategory
    let count: Int
    /// The areas where testers met this theme, most affected first.
    let areas: [PrototypeArea]

    var id: PrototypeIssueCategory { category }

    static func ranked(from responses: [PrototypeResponse]) -> [PrototypeInsight] {
        PrototypeIssueCategory.allCases.compactMap { category in
            let matching = responses.filter { $0.issue == category }
            guard !matching.isEmpty else { return nil }
            let byArea = Dictionary(grouping: matching, by: \.area)
            let areas = PrototypeArea.allCases
                .filter { byArea[$0] != nil }
                .sorted { (byArea[$0]?.count ?? 0) > (byArea[$1]?.count ?? 0) }
            return PrototypeInsight(category: category, count: matching.count, areas: areas)
        }
        // Ties keep the order of the four themes.
        .enumerated()
        .sorted { $0.element.count != $1.element.count ? $0.element.count > $1.element.count : $0.offset < $1.offset }
        .map(\.element)
    }
}

/// Comma-separated values, one row per response, for a spreadsheet or an
/// affinity-mapping board.
nonisolated enum PrototypeFeedbackCSV {
    static let header = ["recorded_at", "area", "completed_task", "hesitated", "ease", "issue", "color_shown", "note"]

    static func export(_ responses: [PrototypeResponse]) -> String {
        let iso = ISO8601DateFormatter()
        let rows = responses
            .sorted { $0.recordedAt < $1.recordedAt }
            .map { response in
                [
                    iso.string(from: response.recordedAt),
                    response.area.rawValue,
                    response.completedTask ? "yes" : "no",
                    response.hesitated ? "yes" : "no",
                    String(response.ease),
                    response.issue?.rawValue ?? "",
                    response.colorShown.rawValue,
                    response.note
                ]
            }
        return ([header] + rows)
            .map { $0.map(escape).joined(separator: ",") }
            .joined(separator: "\r\n") + "\r\n"
    }

    /// RFC 4180: a field with a comma, quote, or line break is quoted, and its
    /// quotes doubled. A leading =, +, -, or @ is prefixed with an apostrophe
    /// so a spreadsheet never runs a note as a formula.
    static func escape(_ field: String) -> String {
        var value = field
        if let first = value.first, "=+-@".contains(first) {
            value = "'" + value
        }
        guard value.contains(where: { $0 == "," || $0 == "\"" || $0.isNewline }) else { return value }
        return "\"" + value.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }
}
