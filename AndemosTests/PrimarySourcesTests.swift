//
//  PrimarySourcesTests.swift
//  AndemosTests
//
//  The index of the Church's own texts: complete, in order, and linking only
//  to the Vatican. (Every address was also checked live against vatican.va
//  when it was added.)
//

import Foundation
import Testing
@testable import Andemos

@Suite("Primary sources")
struct PrimarySourcesTests {

    @Test func thereAreTwentyOneCouncilsInOrder() {
        let councils = PrimarySources.councils
        #expect(councils.count == 21)
        #expect(councils.map(\.number) == Array(1...21))
        #expect(councils.first?.name == "First Council of Nicaea")
        #expect(councils.last?.name == "Second Vatican Council")
    }

    @Test func vaticanIIHasSixteenDocuments() {
        #expect(PrimarySources.vaticanII.count == 16)
        #expect(Set(PrimarySources.vaticanII.map(\.id)).count == 16)
    }

    /// A council the Vatican doesn't publish says where its link goes:
    /// councils 1–7 open their decrees at New Advent, 8–19 the Catholic
    /// Encyclopedia's article, and the two Vatican Councils the Vatican's own.
    @Test func everyCouncilSaysWhereItsLinkGoes() {
        for council in PrimarySources.councils {
            let host = council.url?.host()
            if council.number >= 20 {
                #expect(host == "www.vatican.va", "\(council.name)")
            } else {
                #expect(host == "www.newadvent.org", "\(council.name)")
                #expect(council.note != nil, "\(council.name)")
                #expect(council.documents.isEmpty, "\(council.name)")
            }
        }
    }

    /// Every link is the Vatican's own, except the early councils, which
    /// open the Church's texts and histories at New Advent.
    @Test func everyLinkIsTheVaticansOrNewAdvents() {
        let links = PrimarySources.allLinks
        #expect(links.count > 80)
        for url in links {
            #expect(url.scheme == "https" && ["www.vatican.va", "www.newadvent.org"].contains(url.host() ?? ""), "\(url)")
        }
        #expect(links.filter { $0.host() == "www.newadvent.org" }.count == 19)
    }

    @Test func everyFatherLinksToAnAudience() {
        #expect(PrimarySources.fathers.count == 30)
        for father in PrimarySources.fathers {
            #expect(father.url?.path().contains("/benedict-xvi/en/audiences/") == true, "\(father.title)")
        }
    }

    @Test func idsAreUnique() {
        let all = PrimarySources.vaticanII + PrimarySources.vaticanI + PrimarySources.encyclicalIndexes
            + PrimarySources.landmarkEncyclicals + PrimarySources.fathers + PrimarySources.foundations
        #expect(Set(all.map(\.id)).count == all.count)
    }

    /// Church history is promised as "coming" in Formation and Formation Plus,
    /// and nowhere else claims it.
    @Test func churchHistoryIsComing() {
        #expect(MembershipTier.plus.comingFeatures.contains { $0.contains("Church history") })
        #expect(MembershipTier.plus.comingFeatures.contains { $0.contains("archives") })
        #expect(MembershipTier.free.comingFeatures.isEmpty)
    }
}
