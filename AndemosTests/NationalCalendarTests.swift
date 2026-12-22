//
//  NationalCalendarTests.swift
//  AndemosTests
//
//  The bishops' conferences' own calendars: the neighbors' known days land
//  where their conferences put them, the United States is unchanged, and
//  every country in the world reaches a calendar.
//

import Foundation
import Testing
@testable import Andemos

@Suite("National calendars")
struct NationalCalendarTests {

    private func day(_ id: String, _ year: Int, _ month: Int, _ dayOfMonth: Int) throws -> LiturgicalDay {
        let nation = NationalCalendar.calendar(id: id)
        let calendar = LiturgicalCalendar(options: nation.options, national: nation)
        let date = try #require(Calendar.liturgical.date(from: DateComponents(year: year, month: month, day: dayOfMonth)))
        return try #require(calendar.day(for: date))
    }

    private func ids(_ day: LiturgicalDay) -> [String] {
        (day.celebrations + day.optionalMemorials).map(\.id)
    }

    @Test func theUnitedStatesIsUnchanged() throws {
        let nation = NationalCalendar.unitedStates
        #expect(nation.removed.isEmpty && nation.ranked.isEmpty && nation.added.isEmpty)
        #expect(ids(try day("US", 2027, 1, 4)).contains("sanctoral.elizabethAnnSeton"))
    }

    @Test func mexicoKeepsGuadalupeAsASolemnity() throws {
        let guadalupe = try day("MX", 2028, 12, 12)
        #expect(guadalupe.primaryCelebration?.id == "sanctoral.guadalupe")
        #expect(guadalupe.rank == .solemnity)
    }

    @Test func mexicoKeepsPhilipOfJesusAndMovesAgatha() throws {
        let philip = try day("MX", 2027, 2, 5)
        #expect(philip.primaryCelebration?.title.contains("Philip of Jesus") == true)
        #expect(philip.primaryCelebration?.rank == .feast)
        #expect(ids(try day("MX", 2027, 2, 4)).contains("sanctoral.agatha"))
        #expect(!ids(philip).contains("sanctoral.agatha"))
    }

    @Test func mexicoLeavesOutTheUnitedStatesOwnSaints() throws {
        #expect(!ids(try day("MX", 2027, 1, 4)).contains("sanctoral.elizabethAnnSeton"))
        #expect(!ids(try day("MX", 2027, 7, 14)).contains("sanctoral.kateriTekakwitha"))
    }

    /// Checked against the Canadian Missal (2011, 2016).
    @Test func canadaKeepsItsOwnDays() throws {
        let kateri = try day("CA", 2027, 4, 17)
        #expect(ids(kateri).contains("sanctoral.kateriTekakwitha"))
        let martyrs = try day("CA", 2028, 9, 26)
        #expect(martyrs.primaryCelebration?.id == "sanctoral.northAmericanMartyrs")
        #expect(martyrs.primaryCelebration?.rank == .feast)
        #expect(ids(try day("CA", 2027, 1, 7)).contains("sanctoral.andreBessette"))
        #expect(ids(try day("CA", 2027, 1, 12)).contains { $0.hasPrefix("national.ca.") })
    }

    @Test func theGeneralCalendarHasNoCountrysOwnDays() throws {
        #expect(!ids(try day("general", 2027, 1, 4)).contains("sanctoral.elizabethAnnSeton"))
        let general = NationalCalendar.general
        #expect(general.options == .universal)
        #expect(general.added.allSatisfy { !$0.id.hasPrefix("national.") })
    }

    @Test func eachCalendarHasUniqueAdditions() {
        #expect(Set(NationalCalendar.all.map(\.id)).count == NationalCalendar.all.count)
        for nation in NationalCalendar.all {
            let keys = nation.added.map { "\($0.id)@\($0.month)/\($0.day)" }
            #expect(Set(keys).count == keys.count, "\(nation.name)")
            for addition in nation.added {
                #expect((1...12).contains(addition.month) && (1...31).contains(addition.day), "\(nation.name): \(addition.title)")
            }
        }
    }

    /// Every country in the world reaches a calendar — its own, a
    /// neighbor's it shares, or the General Roman Calendar.
    @Test func everyCountryHasACalendar() {
        let regions = Locale.Region.isoRegions.map(\.identifier).filter { $0.count == 2 }
        #expect(regions.count > 200)
        for region in regions {
            #expect(!NationalCalendar.calendar(forRegion: region).name.isEmpty, "\(region)")
        }
        #expect(NationalCalendar.calendar(forRegion: "MX").id == "MX")
        #expect(NationalCalendar.calendar(forRegion: "TD").id == "general")
        #expect(NationalCalendar.all.count >= 80)
    }

    @Test func neighborsComeFirst() {
        #expect(NationalCalendar.all.prefix(3).map(\.id) == ["US", "CA", "MX"])
        #expect(NationalCalendar.all.last?.id == "general")
    }
}
