//
//  LiturgicalColorGuideTests.swift
//  AndemosTests
//
//  The colors as the Roman Missal names them (GIRM 346), and the reasons
//  given for real days of the 2026–27 calendar.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Liturgical color guide")
struct LiturgicalColorGuideTests {

    private func day(_ year: Int, _ month: Int, _ dayOfMonth: Int) throws -> LiturgicalDay {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "America/New_York")!
        let date = try #require(calendar.date(from: DateComponents(year: year, month: month, day: dayOfMonth, hour: 12)))
        return try #require(LiturgicalCalendar(options: .unitedStatesTypical).day(for: date))
    }

    /// Six colors, as in GIRM 346 — gold is a festive vestment, not a color.
    @Test func theMissalNamesSixColors() {
        let colors = LiturgicalColorGuide.colors.map(\.color)
        #expect(colors.count == 6)
        #expect(Set(colors) == [.violet, .rose, .white, .red, .green, .black])
        #expect(!colors.contains(.gold))
        #expect(LiturgicalColorGuide.note(for: .gold)?.color == .white)
    }

    @Test func namesFollowTheMissal() {
        #expect(LiturgicalColorGuide.name(of: .violet) == "Violet or purple")
        #expect(LiturgicalColorGuide.name(of: .rose).hasPrefix("Rose"))
        #expect(LiturgicalColorGuide.name(of: .black).hasPrefix("Black"))
    }

    @Test func everyColorSaysWhenAndWhy() {
        for note in LiturgicalColorGuide.colors {
            #expect(!note.worn.isEmpty && !note.why.isEmpty && !note.signifies.isEmpty, "\(note.color)")
        }
    }

    /// Saint Josaphat, martyr, November 12: red, because he was a martyr.
    @Test func aMartyrsDayIsRedForTheMartyrs() throws {
        let josaphat = try day(2026, 11, 12)
        #expect(josaphat.color == .red)
        #expect(LiturgicalColorGuide.reason(for: josaphat).contains("martyrs"))
    }

    @Test func gaudeteSundayIsRose() throws {
        let gaudete = try day(2026, 12, 13)
        #expect(gaudete.color == .rose)
        #expect(LiturgicalColorGuide.reason(for: gaudete).localizedCaseInsensitiveContains("rose"))
    }

    @Test func aLentenWeekdayIsVioletForLent() throws {
        let weekday = try day(2027, 2, 17)
        #expect(weekday.color == .violet)
        #expect(LiturgicalColorGuide.reason(for: weekday).contains("Lent"))
    }

    @Test func everyOccasionDescribesItsDrawing() {
        for occasion in LiturgicalOccasion.allCases {
            #expect(!occasion.artworkDescription.isEmpty, "\(occasion)")
        }
    }
}
