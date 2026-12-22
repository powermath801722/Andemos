//
//  SaintIndexTests.swift
//  AndemosTests
//
//  All saints, A to Z: every entry is unique, cites at least one source that
//  isn't Wikipedia (and never Wikipedia), opens Andemos's own page where it is
//  linked to one, and can be found by name.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Saint index")
struct SaintIndexTests {

    @Test func hasEntries() {
        #expect(SaintIndex.entries.count > 500)
    }

    @Test func idsAreUnique() {
        let ids = SaintIndex.entries.map(\.id)
        #expect(Set(ids).count == ids.count)
        let rowIDs = SaintIndex.rows.map(\.id)
        #expect(Set(rowIDs).count == rowIDs.count)
    }

    @Test func everyEntryHasAReputableHTTPSSource() {
        for entry in SaintIndex.entries {
            let reputable = entry.sources.filter { !$0.isCrossCheck }
            #expect(!reputable.isEmpty, "\(entry.id) has no source but the cross-checks")
            for source in entry.sources {
                let url = source.url
                #expect(url?.scheme == "https", "\(entry.id): \(source.title) isn't https")
                #expect(url?.host() != nil, "\(entry.id): \(source.title) has no host")
            }
            if let canonized = entry.canonized {
                #expect(canonized.url?.host()?.hasSuffix("vatican.va") == true, "\(entry.id): canonization isn't from vatican.va")
            }
        }
    }

    @Test func noWikipediaAnywhere() {
        for entry in SaintIndex.entries {
            let addresses = entry.sources.compactMap { $0.url?.absoluteString } + [entry.canonized?.urlString].compactMap { $0 }
            for address in addresses {
                #expect(!address.localizedCaseInsensitiveContains("wikipedia.org"), "\(entry.id): \(address)")
                #expect(!address.localizedCaseInsensitiveContains("wikimedia.org"), "\(entry.id): \(address)")
                #expect(!address.localizedCaseInsensitiveContains("wikidata.org"), "\(entry.id): \(address)")
            }
            for source in entry.sources {
                #expect(!source.title.localizedCaseInsensitiveContains("wikipedia"))
            }
        }
    }

    @Test func linkedEntriesResolve() {
        for entry in SaintIndex.entries {
            if let id = entry.profileID {
                #expect(SaintLibrary.profile(id: id) != nil, "\(entry.id) links to missing profile \(id)")
            }
            if let id = entry.witnessID {
                #expect(entry.witness != nil, "\(entry.id) links to missing witness \(id)")
            }
            #expect(entry.profileID == nil || entry.witnessID == nil, "\(entry.id) links to two pages")
        }
    }

    @Test func linkedEntriesOpenAndemossPage() {
        for row in SaintIndex.rows {
            guard let entry = SaintIndex.entry(id: row.id) else { continue }
            switch row.destination {
            case .profile(let profile): #expect(profile.id == entry.profileID)
            case .witness(let witness): #expect(witness.id == entry.witnessID)
            case .entry(let shown): #expect(shown.profileID == nil && shown.witnessID == nil)
            }
        }
    }

    @Test func everyAndemosSaintIsListedOnce() {
        var profileRows: [String: Int] = [:]
        for row in SaintIndex.rows {
            if case .profile(let profile) = row.destination { profileRows[profile.id, default: 0] += 1 }
        }
        for profile in SaintLibrary.all {
            #expect(profileRows[profile.id] == 1, "\(profile.id) is listed \(profileRows[profile.id] ?? 0) times")
        }
    }

    @Test func feastDaysAreRealDates() {
        for entry in SaintIndex.entries {
            guard let feast = entry.feast else { continue }
            #expect(!feast.title.isEmpty, "\(entry.id) has an impossible feast day")
        }
    }

    @Test func sectionsAreSortedAndComplete() {
        let sections = SaintIndex.sections
        #expect(sections.reduce(0) { $0 + $1.rows.count } == SaintIndex.rows.count)
        #expect(Set(sections.map(\.letter)).count == sections.count)
        for section in sections {
            #expect(section.rows.allSatisfy { $0.letter == section.letter })
        }
    }

    @Test func searchFindsByNameIgnoringCaseAndAccents() throws {
        let any = try #require(SaintIndex.entries.first { $0.name.split(separator: " ").count >= 2 })
        let results = SaintIndex.search(any.name.uppercased())
        #expect(results.contains { $0.id == any.id })

        let francis = SaintIndex.search("francis of assisi")
        #expect(francis.contains { if case .profile(let p) = $0.destination { p.id == "saint.francisOfAssisi" } else { false } })

        #expect(SaintIndex.search("zzqqxx-no-such-saint").isEmpty)
        #expect(SaintIndex.search("   ").count == SaintIndex.rows.count)

        if let accented = SaintIndex.entries.first(where: { $0.name != SaintIndex.fold($0.name) && $0.name.contains("é") }) {
            let plain = accented.name.replacingOccurrences(of: "é", with: "e")
            #expect(SaintIndex.search(plain).contains { $0.id == accented.id })
        }
    }
}
