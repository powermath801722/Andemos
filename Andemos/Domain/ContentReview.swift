//
//  ContentReview.swift
//  Andemos
//
//  The record of a theological review, area by area (Charter 4).
//
//  A priest or qualified theologian reads each area in the app and records a
//  verdict here. The record is exported and sent to Andemos's team, who apply it
//  in the content itself (`StudyNotes.reviewer`, `FormationItem.reviewerName`).
//  A verdict recorded on one device never turns content into teaching by
//  itself: who reviewed, and with what authority, must be checked first.
//

import Foundation

/// An area of Andemos's study content, reviewed as a whole.
nonisolated enum ReviewArea: String, CaseIterable, Identifiable, Codable, Sendable {
    case prayer, scripture, virtue, sacraments, charity, mission, saints, courses, calendar

    var id: String { rawValue }

    var title: String {
        switch self {
        case .prayer: String(localized: "Prayer: forms, rhythm, guided prayers, and the prayer library")
        case .scripture: String(localized: "Scripture: the canon, the senses, reading plans")
        case .virtue: String(localized: "Virtue: the virtues, vices, fruits, and Beatitudes")
        case .sacraments: String(localized: "Sacramental life and the Confession guide")
        case .charity: String(localized: "Charity: the works of mercy and social teaching")
        case .mission: String(localized: "Mission and its patrons")
        case .saints: String(localized: "The saints: every life in the Cloud of Witnesses")
        case .courses: String(localized: "Courses, retreats, guides, and family tracks")
        case .calendar: String(localized: "The calendar’s summaries and the liturgical colors")
        }
    }
}

nonisolated struct ReviewRecord: Identifiable, Codable, Equatable, Sendable {
    enum Verdict: String, Codable, Sendable, CaseIterable {
        case approved, changesRequested

        var title: String {
            switch self {
            case .approved: String(localized: "Approved")
            case .changesRequested: String(localized: "Changes needed")
            }
        }
    }

    var id: UUID = UUID()
    let area: ReviewArea
    let reviewerName: String
    /// E.g. "Priest of the Archdiocese of Miami" or "STL, Catholic theology".
    let credentials: String
    let verdict: Verdict
    let notes: String
    let date: Date
}

nonisolated enum ContentReviewRecords {
    static let defaultsKey = "review.records"

    static func all(in defaults: UserDefaults = .standard) -> [ReviewRecord] {
        guard let data = defaults.data(forKey: defaultsKey),
              let records = try? JSONDecoder().decode([ReviewRecord].self, from: data)
        else { return [] }
        return records
    }

    /// The most recent verdict for an area.
    static func latest(for area: ReviewArea, in defaults: UserDefaults = .standard) -> ReviewRecord? {
        all(in: defaults).filter { $0.area == area }.max { $0.date < $1.date }
    }

    static func record(_ record: ReviewRecord, in defaults: UserDefaults = .standard) {
        var records = all(in: defaults)
        records.append(record)
        if let data = try? JSONEncoder().encode(records) {
            defaults.set(data, forKey: defaultsKey)
        }
    }

    static func deleteAll(in defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: defaultsKey)
    }

    /// The whole review, for sending to Andemos's team.
    static func export(in defaults: UserDefaults = .standard) -> String {
        let formatter = ISO8601DateFormatter()
        let header = "area,verdict,reviewer,credentials,date,notes"
        let rows = all(in: defaults).map { record in
            [record.area.rawValue, record.verdict.rawValue, record.reviewerName, record.credentials,
             formatter.string(from: record.date), record.notes]
                .map { "\"" + $0.replacingOccurrences(of: "\"", with: "\"\"") + "\"" }
                .joined(separator: ",")
        }
        return ([header] + rows).joined(separator: "\n")
    }
}
