//
//  AdorationGuideTests.swift
//  AndemosTests
//
//  The Adoration guide prays only what the library holds, quotes only with a
//  citation, links only to vetted hosts, and keeps the times it suggests.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Eucharistic Adoration guide")
struct AdorationGuideTests {

    @Test func everyPrayerItNamesIsInTheLibrary() {
        var ids = AdorationGuide.Reason.allCases.flatMap(\.prayerIDs)
        ids += AdorationGuide.Length.allCases.flatMap { $0.steps.flatMap(\.prayerIDs) }
        ids += [LiturgicalSeason.advent, .christmas, .ordinaryTime, .lent, .paschalTriduum, .easter]
            .flatMap(AdorationGuide.seasonalPrayerIDs)
        for id in Set(ids) {
            #expect(PrayerLibrary.prayer(id: id) != nil, "\(id)")
        }
    }

    @Test func everyQuotationIsCitedAndLinksOnlyToVettedHosts() {
        var quotations = AdorationGuide.why
        quotations += AdorationGuide.Reason.allCases.map(\.verse)
        quotations += AdorationGuide.Length.allCases.flatMap { $0.steps.flatMap(\.verses) }
        for quotation in quotations {
            #expect(!quotation.text.isEmpty && !quotation.citation.isEmpty)
            if let url = quotation.url {
                #expect(url.scheme == "https" && url.host() == "www.vatican.va", "\(url)")
            }
        }
    }

    /// The suggested minutes add up to what each length promises.
    @Test func timesAddUpToTheLengthChosen() {
        #expect((5...15).contains(AdorationGuide.Length.visit.suggestedMinutes ?? 0))
        #expect(AdorationGuide.Length.halfHour.suggestedMinutes == 30)
        #expect(AdorationGuide.Length.holyHour.suggestedMinutes == 60)
        #expect(AdorationGuide.Length.openEnded.suggestedMinutes == nil)
    }

    /// Every length begins by arriving and makes room for why you came.
    @Test func everyLengthBeginsWithArrivingAndIncludesYourReason() {
        for length in AdorationGuide.Length.allCases {
            #expect(length.steps.first?.title == AdorationStep.arrive(nil).title, "\(length)")
            #expect(length.steps.contains { if case .yourReason = $0 { true } else { false } }, "\(length)")
        }
    }

    /// The Holy Hour carries the verse it is named for.
    @Test func theHolyHourQuotesGethsemane() {
        #expect(AdorationGuide.Length.holyHour.verse?.text.hasSuffix("Could you not watch one hour with me?") == true)
    }
}
