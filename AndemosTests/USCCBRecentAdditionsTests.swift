//
//  USCCBRecentAdditionsTests.swift
//  AndemosTests
//
//  The celebrations added to the General Roman Calendar and the calendar for
//  the United States in recent years, as the USCCB lists them at
//  https://www.usccb.org/prayer-worship/liturgical-year (checked December
//  2026): each is kept on its date, at its rank.
//

import Foundation
import Testing
@testable import Andemos

@Suite("USCCB recent additions to the calendar")
struct USCCBRecentAdditionsTests {

    private let calendar = LiturgicalCalendar(options: .unitedStatesTypical, national: .unitedStates)

    struct Addition: Sendable, CustomTestStringConvertible {
        let id: String
        let month: Int
        let day: Int
        let rank: LiturgicalRank
        var testDescription: String { id }
    }

    static let additions: [Addition] = [
        // General Roman Calendar
        Addition(id: "sanctoral.gregoryOfNarek", month: 2, day: 27, rank: .optionalMemorial),
        Addition(id: "sanctoral.johnOfAvila", month: 5, day: 10, rank: .optionalMemorial),
        Addition(id: "sanctoral.paulVI", month: 5, day: 29, rank: .optionalMemorial),
        Addition(id: "sanctoral.maryMagdalene", month: 7, day: 22, rank: .feast),
        Addition(id: "sanctoral.marthaMaryLazarus", month: 7, day: 29, rank: .memorial),
        Addition(id: "sanctoral.teresaOfCalcutta", month: 9, day: 5, rank: .optionalMemorial),
        Addition(id: "sanctoral.hildegard", month: 9, day: 17, rank: .optionalMemorial),
        Addition(id: "sanctoral.faustina", month: 10, day: 5, rank: .optionalMemorial),
        Addition(id: "sanctoral.johnHenryNewman", month: 10, day: 9, rank: .optionalMemorial),
        Addition(id: "sanctoral.johnXXIII", month: 10, day: 11, rank: .optionalMemorial),
        Addition(id: "sanctoral.johnPaulII", month: 10, day: 22, rank: .optionalMemorial),
        Addition(id: "sanctoral.ourLadyOfLoreto", month: 12, day: 10, rank: .optionalMemorial),
        // Proper to the United States
        Addition(id: "sanctoral.marianneCope", month: 1, day: 23, rank: .optionalMemorial),
        Addition(id: "sanctoral.kateriTekakwitha", month: 7, day: 14, rank: .memorial),
        Addition(id: "sanctoral.francisXavierSeelos", month: 10, day: 5, rank: .optionalMemorial),
    ]

    private func liturgicalDay(_ year: Int, _ month: Int, _ day: Int) throws -> LiturgicalDay {
        let date = try #require(Calendar.liturgical.date(from: DateComponents(year: year, month: month, day: day, hour: 12)))
        return try #require(calendar.day(for: date))
    }

    /// Sundays and Lent can displace a lesser celebration in a given year, so
    /// each is looked for across several years: it must be kept in at least
    /// one, always on its own date and at its own rank.
    @Test(arguments: additions)
    func keptOnItsDateAtItsRank(_ addition: Addition) throws {
        var kept = 0
        for year in 2026...2032 {
            let day = try liturgicalDay(year, addition.month, addition.day)
            let found = (day.celebrations + day.optionalMemorials).first { $0.id == addition.id }
            if let found {
                kept += 1
                #expect(found.rank == addition.rank, "\(addition.id) in \(year)")
            }
        }
        #expect(kept > 0, "\(addition.id) is never kept on \(addition.month)/\(addition.day)")
    }

    /// Mary, Mother of the Church: the Monday after Pentecost (May 17, 2027).
    @Test func maryMotherOfTheChurchFollowsPentecost() throws {
        let day = try liturgicalDay(2027, 5, 17)
        let mary = day.celebrations.first { $0.id == "ordinary.maryMotherOfTheChurch" }
        #expect(mary?.rank == .memorial)
        // Not the day before or after.
        for other in [try liturgicalDay(2027, 5, 16), try liturgicalDay(2027, 5, 18)] {
            #expect(!(other.celebrations + other.optionalMemorials).contains { $0.id == "ordinary.maryMotherOfTheChurch" })
        }
    }
}
