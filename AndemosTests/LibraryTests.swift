//
//  LibraryTests.swift
//  AndemosTests
//
//  The Library gathers what Andemos already has and invents nothing: every
//  shelf is there and full, every link is one Andemos already holds, and search
//  reaches across all of them, the saints included.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Library")
struct LibraryTests {

    @Test func everyShelfIsThereAndNoneIsEmpty() {
        #expect(AndemosLibrary.sections.map(\.kind) == LibrarySection.Kind.allCases)
        for section in AndemosLibrary.sections {
            #expect(!section.items.isEmpty, "\(section.kind) is empty")
        }
    }

    @Test func shelvesHoldEveryEntryOfTheirIndex() {
        #expect(AndemosLibrary.section(.doctors)?.count == DoctorsOfTheChurch.all.count)
        #expect(AndemosLibrary.section(.fathers)?.count == PrimarySources.fathers.count)
        #expect(AndemosLibrary.section(.councils)?.count
                == PrimarySources.councils.count + PrimarySources.vaticanII.count + PrimarySources.vaticanI.count)
        #expect(AndemosLibrary.section(.encyclicals)?.count
                == PrimarySources.encyclicalIndexes.count + PrimarySources.landmarkEncyclicals.count)
        #expect(AndemosLibrary.section(.courses)?.count == CourseLibrary.all.count)
        #expect(AndemosLibrary.section(.readingPlans)?.count == ReadingPlan.allCases.count)
        #expect(AndemosLibrary.section(.catechismTopics)?.count == CatechismStudy.topics.count)
        #expect(AndemosLibrary.section(.generousLife)?.count == CatechismStudy.generousLife.count)
        #expect(AndemosLibrary.section(.organizations)?.count == OrganizationDirectory.all.count)
        #expect(AndemosLibrary.section(.saints)?.count == SaintIndex.rows.count)
        // The Bible, then each of its 73 books.
        #expect(AndemosLibrary.section(.scripture)?.count == 74)
    }

    /// No link is new: each one is already in an index Andemos checked.
    @Test func everyLinkIsOneAndemosAlreadyHas() {
        let books = (NewTestament.books + OldTestament.salvationHistory.map(\.book)
                     + OldTestament.wisdomBooks.map(\.book) + [OldTestament.psalms])
            .compactMap { OldTestament.url($0, 1) }
        let studySources: [StudySource] = ScriptureStudy.sources + PrayerStudy.sources + VirtueCatalog.sources
            + Sacrament.sources + CharityStudy.sources + MissionStudy.sources + FaithStage.sources
            + LiturgicalColorGuide.sources + SaintLibrary.sources + CatechismStudy.sources
        let canonLawParts = CourseLibrary.all.flatMap(\.sessions).compactMap(\.source?.url)
        let known = Set(PrimarySources.allLinks + DoctorsOfTheChurch.all.compactMap(\.url)
                        + studySources.compactMap(\.url) + books + canonLawParts)

        for item in AndemosLibrary.sections.flatMap(\.items) {
            if let url = item.url {
                #expect(known.contains(url), "\(item.id) links to \(url), which no index holds")
            }
        }
    }

    @Test func identifiersAreUnique() {
        let ids = AndemosLibrary.sections.flatMap(\.items).map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    @Test func searchReachesEveryKindOfShelf() {
        let augustine = AndemosLibrary.search("augustine")
        #expect(augustine.contains { $0.kind == .doctors })
        #expect(augustine.contains { $0.kind == .fathers })
        #expect(augustine.contains { $0.kind == .saints })

        // The encyclical itself, and the course that reads it.
        let rerum = AndemosLibrary.search("Rerum Novarum")
        #expect(rerum.first?.kind == .encyclicals)
        #expect(rerum.first?.items.first?.id == "enc.rerum-novarum")

        // Accents and case don't matter.
        #expect(AndemosLibrary.search("LAUDATO SI").contains { $0.kind == .encyclicals })
        #expect(AndemosLibrary.search("genesis").first?.kind == .scripture)

        #expect(AndemosLibrary.search("zzzz-nothing").isEmpty)
        #expect(AndemosLibrary.search("  ").count == AndemosLibrary.sections.count)
    }

    @Test func saintResultsAreCapped() {
        let saints = AndemosLibrary.search("saint").first { $0.kind == .saints }
        #expect((saints?.items.count ?? 0) <= AndemosLibrary.maximumSaintResults + 2)
    }
}
