//
//  FaithStageTests.swift
//  AndemosTests
//
//  Growing in faith, age by age: every stage is complete, every prayer in the
//  library has a place, and nothing in the guide gates anything.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Faith stages")
struct FaithStageTests {

    @Test func everyStageIsComplete() {
        for stage in FaithStage.allCases {
            #expect(!stage.title.isEmpty && !stage.ages.isEmpty && !stage.milestone.isEmpty, "\(stage)")
            #expect(!stage.prayer.isEmpty && !stage.scripture.isEmpty && !stage.mass.isEmpty, "\(stage)")
            #expect(!stage.teaching.isEmpty && !stage.inAndemos.isEmpty, "\(stage)")
        }
    }

    /// The first sacraments follow canon law: the age of reason, and
    /// confession before First Communion.
    @Test func firstSacramentsCiteCanonLaw() {
        let milestone = FaithStage.firstSacraments.milestone
        #expect(milestone.contains("c. 97") && milestone.contains("c. 914"))
        #expect(FaithStage.confirmationYears.milestone.contains("c. 891"))
    }

    /// Every prayer in the library is placed, and only real prayers are.
    @Test func everyLibraryPrayerHasAStage() {
        for prayer in PrayerLibrary.all {
            #expect(FaithStage.whereOftenLearned(prayerID: prayer.id) != nil, "\(prayer.id)")
        }
        #expect(FaithStage.whereOftenLearned(prayerID: "prayer.not-a-prayer") == nil)
    }

    /// The guide names the children whose path differs.
    @Test func otherPathsAreNamed() {
        let paths = FaithStage.otherPaths.joined(separator: " ")
        #expect(paths.contains("Eastern Catholic"))
        #expect(paths.contains("restored order"))
        #expect(paths.contains("disabilities"))
        #expect(paths.contains("after infancy"))
    }

    @Test func firstPrayersComeFirst() {
        #expect(FaithStage.whereOftenLearned(prayerID: "prayer.our-father") == .littleOnes)
        #expect(FaithStage.whereOftenLearned(prayerID: "prayer.act-of-contrition") == .firstSacraments)
        #expect(FaithStage.whereOftenLearned(prayerID: "prayer.come-holy-spirit") == .confirmationYears)
    }

    @Test func readingPlansGrowWithTheReader() {
        #expect(FaithStage.suggestedStart(for: .gospelsIn90Days) < FaithStage.suggestedStart(for: .newTestamentInAYear))
        #expect(FaithStage.suggestedStart(for: .newTestamentInAYear) < FaithStage.suggestedStart(for: .catechismInAYear))
    }

    /// Readiness, not ratings: parents decide, and no child's name or birthday is asked for.
    @Test func theGuideNeverGates() {
        let principles = FaithStage.principles.joined(separator: " ")
        #expect(principles.contains("you decide"))
        #expect(principles.contains("not a minimum"))
        #expect(FaithStage.agesAreSuggestions.contains("never minimums"))
        #expect(principles.contains("never asks for a child’s name or birthday"))
        #expect(!FaithStage.sources.isEmpty)
    }
}
