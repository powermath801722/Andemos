//
//  WitnessSources.swift
//  Andemos
//
//  The Cloud of Witnesses in the sources' own words. For each celebration of
//  the calendar, passages quoted exactly — never summarized or rewritten —
//  from the Catholic Encyclopedia (1907–1914, public domain, on New Advent)
//  or, for saints it predates, from the Holy See's own texts (canonization
//  homilies and biographies, papal audiences, encyclicals) on vatican.va.
//
//  The passages live in Resources/WitnessSources.json, built by a script
//  that copies them from the downloaded pages and checks every word.
//

import Foundation

nonisolated enum WitnessSources {

    /// The sourced passages for a celebration, in order; empty when there are none yet.
    static func passages(for celebrationID: String) -> [SourcedQuotation] {
        table[celebrationID] ?? []
    }

    /// The sourced passages for several celebrations (a saint kept on more than
    /// one day), without repeating a passage.
    static func passages(for celebrationIDs: [String]) -> [SourcedQuotation] {
        var seen = Set<SourcedQuotation>()
        return celebrationIDs.flatMap(passages(for:)).filter { seen.insert($0).inserted }
    }

    /// Every celebration or index entry with at least one passage.
    static var celebrationIDs: Set<String> { Set(table.keys) }

    private struct Entry: Decodable {
        let text: String
        let citation: String
        let url: String
    }

    /// The days of the calendar (WitnessSources.json), and the saints of the
    /// A-to-Z index, keyed by their entry (EncyclopediaSaints.json, written by
    /// Tools/saints/encyclopedia.py).
    private static let table: [String: [SourcedQuotation]] = {
        var table: [String: [SourcedQuotation]] = [:]
        for file in ["WitnessSources", "EncyclopediaSaints"] {
            guard let url = Bundle.main.url(forResource: file, withExtension: "json"),
                  let data = try? Data(contentsOf: url),
                  let decoded = try? JSONDecoder().decode([String: [Entry]].self, from: data)
            else { continue }
            table.merge(decoded.mapValues { entries in
                entries.map { SourcedQuotation(text: $0.text, citation: $0.citation, urlString: $0.url) }
            }, uniquingKeysWith: { first, _ in first })
        }
        return table
    }()
}
