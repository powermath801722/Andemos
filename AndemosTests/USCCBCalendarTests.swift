//
//  USCCBCalendarTests.swift
//  AndemosTests
//
//  The computed calendar, checked day by day against the USCCB's published
//  Liturgical Calendar for the Dioceses of the United States (see
//  Tools/usccb/README.md), and against the rules for years nobody has
//  published yet.
//

import Foundation
import Testing
@testable import Andemos

@Suite("USCCB published calendar")
struct USCCBCalendarTests {

    private struct PublishedDay {
        let date: Date
        let key: String
        /// The day's own color first; "or" gives permitted alternatives.
        let colors: Set<String>
        let rank: String
        let title: String
        let optionalMemorials: [String]
    }

    private static let gregorian: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        return calendar
    }()

    /// The USCCB book prints the Ascension on Thursday (with a note for the
    /// provinces that move it), and Epiphany and Corpus Christi on Sunday.
    private static let printedOptions = LiturgicalCalendarOptions(
        ascensionTransferredToSunday: false,
        epiphanyTransferredToSunday: true,
        corpusChristiTransferredToSunday: true
    )

    private static let published: [PublishedDay] = USCCBCalendarFixture.days
        .split(separator: "\n")
        .compactMap { line in
            let fields = line.trimmingCharacters(in: .whitespaces).split(separator: "|", omittingEmptySubsequences: false).map(String.init)
            guard fields.count == 5 else { return nil }
            let parts = fields[0].split(separator: "-").compactMap { Int($0) }
            guard parts.count == 3,
                  let date = gregorian.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 12))
            else { return nil }
            let ownColors = fields[1].components(separatedBy: "/").first ?? fields[1]
            return PublishedDay(
                date: date,
                key: fields[0],
                colors: Set(ownColors.components(separatedBy: " or ")),
                rank: fields[2],
                title: fields[3],
                optionalMemorials: fields[4].split(separator: ";").map(String.init)
                    .filter { $0 != "BVM" && !$0.contains("Independence") && !$0.contains("Thanksgiving") }
            )
        }

    private var calendar: LiturgicalCalendar {
        LiturgicalCalendar(options: Self.printedOptions, calendar: Self.gregorian)
    }

    @Test("The fixture covers every day of every published year")
    func fixtureIsComplete() throws {
        let first = try #require(Self.published.first)
        let last = try #require(Self.published.last)
        let span = try #require(Self.gregorian.dateComponents([.day], from: first.date, to: last.date).day)
        #expect(Self.published.count == span + 1, "The fixture skips days")
        #expect(USCCBCalendarFixture.publishedYears.count >= 3)
    }

    @Test("The app's verified range is exactly the fixture's range")
    func appCoverageMatchesFixture() {
        #expect(PublishedCalendars.usccb.firstDate == USCCBCalendarFixture.firstDate)
        #expect(PublishedCalendars.usccb.lastDate == USCCBCalendarFixture.lastDate)
        #expect(PublishedCalendars.usccb.lastYear == USCCBCalendarFixture.publishedYears.max())
    }

    @Test("Every published day has the USCCB's liturgical color")
    func colorsMatch() throws {
        var differences: [String] = []
        for published in Self.published {
            let day = try #require(calendar.day(for: published.date))
            if !published.colors.contains(day.color.rawValue) {
                differences.append("\(published.key) \(published.title): USCCB \(published.colors.sorted()), Andemos \(day.color.rawValue)")
            }
        }
        #expect(differences.isEmpty, "\(differences.count) days differ:\n\(differences.joined(separator: "\n"))")
    }

    @Test("Every published solemnity, feast, and memorial is kept at its rank")
    func ranksMatch() throws {
        // Days whose rank the book does not print, or prints differently by design.
        let unranked = ["SUNDAY", "Ash Wednesday", "Passion of the Lord", "Holy Saturday", "Holy Thursday",
                        "Faithful Departed", "Day of Prayer"]
        var differences: [String] = []
        for published in Self.published where !unranked.contains(where: published.title.contains) {
            let day = try #require(calendar.day(for: published.date))
            let ours: String = switch day.primaryCelebration?.rank {
            case .solemnity: "Solemnity"
            case .feast, .feastOfTheLord: "Feast"
            case .memorial: "Memorial"
            default: ""
            }
            if ours != published.rank {
                differences.append("\(published.key) \(published.title): USCCB “\(published.rank)”, Andemos “\(ours)” \(day.primaryCelebration?.displayTitle ?? "")")
            }
        }
        #expect(differences.isEmpty, "\(differences.count) days differ:\n\(differences.joined(separator: "\n"))")
    }

    @Test("Every published optional memorial is offered on its day")
    func optionalMemorialsMatch() throws {
        var differences: [String] = []
        for published in Self.published {
            let day = try #require(calendar.day(for: published.date))
            if day.optionalMemorials.count != published.optionalMemorials.count {
                differences.append("\(published.key): USCCB \(published.optionalMemorials), Andemos \(day.optionalMemorials.map(\.displayTitle))")
            }
        }
        #expect(differences.isEmpty, "\(differences.count) days differ:\n\(differences.joined(separator: "\n"))")
    }

    // MARK: Beyond the published years

    private func day(_ year: Int, _ month: Int, _ dayOfMonth: Int) throws -> LiturgicalDay {
        let date = try #require(Self.gregorian.date(from: DateComponents(year: year, month: month, day: dayOfMonth, hour: 12)))
        return try #require(calendar.day(for: date))
    }

    @Test("Impeded solemnities move by the same rules in any year", arguments: [
        // 2008: Saint Joseph fell in Holy Week and was kept on the Saturday before.
        (2008, 3, 15, "sanctoral.joseph"),
        // 2024: the Annunciation fell in Holy Week and moved past the Easter Octave.
        (2024, 4, 8, "sanctoral.annunciation"),
        // 2024: the Immaculate Conception fell on the Second Sunday of Advent.
        (2024, 12, 9, "sanctoral.immaculateConception"),
        // 2022: the Nativity of John the Baptist yielded to the Sacred Heart.
        (2022, 6, 23, "sanctoral.birthOfJohnBaptist"),
        // 2034: 22 January is a Sunday, so the Day of Prayer for the Unborn is the 23rd.
        (2034, 1, 23, "sanctoral.dayOfPrayerForTheUnborn")
    ])
    func transfers(year: Int, month: Int, dayOfMonth: Int, id: String) throws {
        let resolved = try day(year, month, dayOfMonth)
        #expect(resolved.celebrations.contains { $0.id == id }, "\(id) should be kept on \(year)-\(month)-\(dayOfMonth)")
    }

    @Test("Every day from 2029 through 2040 resolves to a coherent day")
    func futureYearsResolve() throws {
        let start = try #require(Self.gregorian.date(from: DateComponents(year: 2029, month: 1, day: 1, hour: 12)))
        let end = try #require(Self.gregorian.date(from: DateComponents(year: 2040, month: 12, day: 31, hour: 12)))
        let count = try #require(Self.gregorian.dateComponents([.day], from: start, to: end).day) + 1
        let days = calendar.days(from: start, count: count)
        #expect(days.count == count)

        var christmases = 0
        for day in days {
            #expect(!day.title.isEmpty)
            // A Sunday of Lent is always violet or rose; nothing replaces it.
            if day.season == .lent, day.isSunday {
                #expect(day.color == .violet || day.color == .rose || day.title.contains("Palm"), "\(day.date)")
            }
            if day.primaryCelebration?.id == "sanctoral.nativity" { christmases += 1 }
        }
        #expect(christmases == 12)
    }
}
