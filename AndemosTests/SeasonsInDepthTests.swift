//
//  SeasonsInDepthTests.swift
//  AndemosTests
//
//  Every season of today's calendar is told, with the older times kept in the
//  tradition; every word is quoted with its source; and the sources are the
//  Catholic Encyclopedia on New Advent and the Universal Norms.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Seasons in depth")
struct SeasonsInDepthTests {

    @Test func everySeasonOfTodaysCalendarIsTold() {
        let told = Set(SeasonsInDepth.seasons.compactMap(\.season))
        #expect(told == [.advent, .christmas, .ordinaryTime, .lent, .paschalTriduum, .easter])
    }

    @Test func theOlderTimesAreThere() {
        let ids = Set(SeasonsInDepth.traditions.map(\.id))
        #expect(ids == ["preLent", "rogation", "ember", "octaves"])
        // None of them is presented as a season of today's calendar.
        #expect(SeasonsInDepth.traditions.allSatisfy { $0.season == nil && $0.calendarNote != nil })
    }

    @Test func everyEntryQuotesItsHistoryWithASource() {
        for entry in SeasonsInDepth.all {
            #expect(!entry.history.isEmpty, "\(entry.id)")
            for quotation in entry.history {
                #expect(quotation.citation.hasPrefix("The Catholic Encyclopedia"), "\(entry.id)")
                #expect(quotation.url?.host() == "www.newadvent.org", "\(entry.id)")
            }
            for quotation in entry.today {
                #expect(quotation.citation.hasPrefix("Universal Norms"), "\(entry.id)")
                #expect(quotation.url?.host() == "www.liturgyoffice.org.uk", "\(entry.id)")
            }
        }
    }

    /// Every season has the days and weeks kept inside it, and each belongs to
    /// exactly one season.
    @Test func everySeasonHasItsDaysAndWeeks() {
        for season in [LiturgicalSeason.advent, .christmas, .ordinaryTime, .lent, .paschalTriduum, .easter] {
            #expect(!SeasonsInDepth.timesWithin(season).isEmpty, "\(season)")
        }
        let within = SeasonsInDepth.all.filter { $0.kind == .within }
        #expect(within.allSatisfy { $0.within != nil && $0.season == nil })
        #expect(SeasonsInDepth.all.filter { $0.kind != .within }.allSatisfy { $0.within == nil })
        let ids = Set(within.map(\.id))
        for id in ["gaudete", "lastDaysOfAdvent", "candlemas", "laetare", "holyWeek", "tenebrae",
                   "goodFriday", "easterOctave", "ascensionToPentecost", "whitsuntide"] {
            #expect(ids.contains(id), "\(id)")
        }
    }

    @Test func idsAreUnique() {
        let ids = SeasonsInDepth.all.map(\.id)
        #expect(Set(ids).count == ids.count)
    }

    /// Spot checks against the published texts, word for word.
    @Test func quotationsAreWordForWord() {
        let preLent = SeasonsInDepth.all.first { $0.id == "preLent" }
        #expect(preLent?.history.first?.text.hasPrefix("Septuagesima is the ninth Sunday before Easter, the third before Lent") == true)
        let ordinary = SeasonsInDepth.all.first { $0.season == .ordinaryTime }
        #expect(ordinary?.today.first?.text.hasSuffix("This period is known as Ordinary Time.") == true)
        let lastDays = SeasonsInDepth.all.first { $0.id == "lastDaysOfAdvent" }
        #expect(lastDays?.today.first?.text.hasPrefix("The weekdays from 17 December up to and including 24 December") == true)
    }
}
