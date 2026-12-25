//
//  PrototypeFeedbackStore.swift
//  Andemos
//
//  Usability responses, kept in `UserDefaults` as JSON, apart from the
//  reader's own SwiftData records. Nothing is uploaded; the observer exports
//  a CSV from More › Settings › Test with users.
//

import Foundation

@Observable
final class PrototypeFeedbackStore {
    private static let key = PersonalData.Key.usabilityResponses

    private let defaults: UserDefaults

    /// Every response, oldest first.
    private(set) var responses: [PrototypeResponse] = []

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        if let data = defaults.data(forKey: Self.key),
           let stored = try? JSONDecoder().decode([PrototypeResponse].self, from: data) {
            responses = stored.sorted { $0.recordedAt < $1.recordedAt }
        }
    }

    var summaries: [PrototypeAreaSummary] { PrototypeAreaSummary.all(from: responses) }
    var insights: [PrototypeInsight] { PrototypeInsight.ranked(from: responses) }
    var csv: String { PrototypeFeedbackCSV.export(responses) }

    func responses(for area: PrototypeArea) -> [PrototypeResponse] {
        responses.filter { $0.area == area }
    }

    func record(_ response: PrototypeResponse) throws(PrototypeFeedbackError) {
        try write(responses + [response])
    }

    func delete(_ id: PrototypeResponse.ID) throws(PrototypeFeedbackError) {
        try write(responses.filter { $0.id != id })
    }

    func deleteAll() {
        defaults.removeObject(forKey: Self.key)
        responses = []
    }

    private func write(_ updated: [PrototypeResponse]) throws(PrototypeFeedbackError) {
        do {
            defaults.set(try JSONEncoder().encode(updated), forKey: Self.key)
        } catch {
            throw .saveFailed
        }
        responses = updated.sorted { $0.recordedAt < $1.recordedAt }
    }
}
