//
//  DevotionTests.swift
//  AndemosTests
//
//  Novenas begin on their own from the right feast, the seasonal prayers
//  follow the Church's year, every chaplet is written out in full, and every
//  prayer and saint can be found from Spotlight and Siri.
//

import Foundation
import Testing
@testable import Andemos

@Suite struct DevotionTests {
    private let calendar = Calendar.liturgical
    private let options = LiturgicalCalendarOptions.universal

    private func date(_ year: Int, _ month: Int, _ day: Int) throws -> Date {
        try #require(calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12)))
    }

    // MARK: Novenas

    @Test func christmasNovenaRunsDecember16To24() throws {
        let novena = DevotionLibrary.christmasNovena
        #expect(DevotionCalendar.novenaDay(of: novena, on: try date(2026, 12, 15), options: options) == nil)
        #expect(DevotionCalendar.novenaDay(of: novena, on: try date(2026, 12, 16), options: options) == 1)
        #expect(DevotionCalendar.novenaDay(of: novena, on: try date(2026, 12, 19), options: options) == 4)
        #expect(DevotionCalendar.novenaDay(of: novena, on: try date(2026, 12, 24), options: options) == 9)
        #expect(DevotionCalendar.novenaDay(of: novena, on: try date(2026, 12, 25), options: options) == nil)
    }

    /// Day 2 of the Christmas Novena is December 17, the first O Antiphon.
    @Test func christmasNovenaDaysCarryTheOAntiphons() throws {
        let novena = DevotionLibrary.christmasNovena
        #expect(novena.days.count == novena.length)
        let dayTwo = novena.steps(forDay: 2)
        #expect(dayTwo.first?.paragraphs.contains(OAntiphon.sapientia.english) == true)
    }

    /// The Novena to the Holy Spirit ends on the eve of Pentecost (Easter 2027: March 28).
    @Test func holySpiritNovenaEndsOnTheEveOfPentecost() throws {
        let novena = DevotionLibrary.holySpiritNovena
        let window = try #require(DevotionCalendar.window(of: novena, civilYear: 2027, options: options))
        let pentecost = try #require(LiturgicalYear(civilYear: 2027, options: options)?.pentecost)
        #expect(calendar.date(byAdding: .day, value: 1, to: window.upperBound) == pentecost)
        #expect(novena.days.count == 9)
    }

    /// The Divine Mercy Novena begins on Good Friday (March 26, 2027).
    @Test func divineMercyNovenaBeginsOnGoodFriday() throws {
        let novena = DevotionLibrary.divineMercyNovena
        let window = try #require(DevotionCalendar.window(of: novena, civilYear: 2027, options: options))
        let year = try #require(LiturgicalYear(civilYear: 2027, options: options))
        #expect(window.lowerBound == year.goodFriday)
        #expect(calendar.date(byAdding: .day, value: 1, to: window.upperBound) == year.divineMercySunday)
    }

    @Test func sacredHeartNovenaEndsTheDayBeforeTheSolemnity() throws {
        let novena = DevotionLibrary.sacredHeartNovena
        let window = try #require(DevotionCalendar.window(of: novena, civilYear: 2027, options: options))
        let year = try #require(LiturgicalYear(civilYear: 2027, options: options))
        #expect(calendar.date(byAdding: .day, value: 1, to: window.upperBound) == year.sacredHeart)
    }

    @Test func upcomingNovenasAreSoonestFirstAndInTheFuture() throws {
        let today = try date(2026, 12, 19)
        let upcoming = DevotionCalendar.upcomingNovenas(after: today, options: options)
        #expect(upcoming.count == DevotionLibrary.novenas.count)
        #expect(upcoming.allSatisfy { $0.start > today })
        #expect(upcoming.map(\.start) == upcoming.map(\.start).sorted())
        #expect(upcoming.first?.devotion.id == DevotionLibrary.stJosephNovena.id)
    }

    /// A novena day is never a failure to keep: any day can be prayed.
    @Test func everyNovenaDayCanBePrayed() {
        for novena in DevotionLibrary.novenas {
            #expect(novena.anchor != nil, "\(novena.id)")
            for day in 1...novena.length {
                #expect(novena.steps(forDay: day).count == novena.steps.count + 1, "\(novena.id) day \(day)")
            }
        }
    }

    // MARK: The Church's year

    @Test func oAntiphonsFollowDecember17To23() throws {
        #expect(OAntiphon.of(try date(2026, 12, 16)) == nil)
        #expect(OAntiphon.of(try date(2026, 12, 17)) == .sapientia)
        #expect(OAntiphon.of(try date(2026, 12, 23)) == .emmanuel)
        #expect(OAntiphon.of(try date(2026, 12, 24)) == nil)
        // E-R-O C-R-A-S, read from the last to the first.
        let initials = OAntiphon.allCases.reversed().map { $0.latin.dropFirst(2).prefix(1) }.joined()
        #expect(initials == "EROCRAS")
    }

    @Test func marianAntiphonFollowsTheSeasons() throws {
        func antiphon(_ y: Int, _ m: Int, _ d: Int) throws -> String? {
            DevotionCalendar.marianAntiphon(on: try date(y, m, d), options: options)?.id
        }
        #expect(try antiphon(2026, 12, 19) == "prayer.alma-redemptoris")
        #expect(try antiphon(2027, 1, 20) == "prayer.alma-redemptoris")
        #expect(try antiphon(2027, 2, 20) == "prayer.ave-regina-caelorum")
        #expect(try antiphon(2027, 4, 10) == "prayer.regina-caeli")
        #expect(try antiphon(2027, 8, 1) == "prayer.hail-holy-queen")
    }

    @Test func adventWreathCountsTheWeeks() throws {
        // Advent 2026 began on November 29.
        #expect(DevotionCalendar.adventWeek(on: try date(2026, 11, 28), options: options) == nil)
        #expect(DevotionCalendar.adventWeek(on: try date(2026, 11, 29), options: options) == 1)
        #expect(DevotionCalendar.adventWeek(on: try date(2026, 12, 19), options: options) == 3)
        #expect(DevotionCalendar.adventWeek(on: try date(2026, 12, 24), options: options) == 4)
        #expect(DevotionCalendar.adventWeek(on: try date(2026, 12, 25), options: options) == nil)
    }

    @Test func todayInLateAdventLeadsWithTheOAntiphon() throws {
        let today = DevotionCalendar.today(try date(2026, 12, 19), liturgicalDay: nil, options: options)
        let ids = today.map(\.id)
        #expect(ids.first == "o-antiphon")
        #expect(ids.contains("novena.\(DevotionLibrary.christmasNovena.id)"))
        #expect(ids.contains("novena.\(DevotionLibrary.stAndrewChristmas.id)"))
        #expect(ids.contains("advent-wreath"))
        #expect(ids.last == "month")
    }

    @Test func everyMonthHasADevotion() {
        #expect(MonthDedication.all.map(\.month) == Array(1...12))
        for month in MonthDedication.all {
            if let id = month.prayerID {
                #expect(PrayerLibrary.prayer(id: id) != nil, "\(month.title) links to a missing prayer")
            }
        }
    }

    // MARK: The whole year, not only Advent

    @Test func everySeasonHasAGuide() {
        #expect(SeasonGuide.all.map(\.season) == LiturgicalSeason.allCases)
        for guide in SeasonGuide.all {
            #expect(guide.prayers.count == guide.prayerIDs.count, "\(guide.season) links to a missing prayer")
            #expect(!guide.devotions.isEmpty, "\(guide.season) has no chaplet or novena")
            #expect(!guide.customs.isEmpty && !guide.intention.isEmpty)
        }
    }

    @Test func seasonsFollowTheCalendar() throws {
        func season(_ y: Int, _ m: Int, _ d: Int) throws -> LiturgicalSeason? {
            DevotionCalendar.season(on: try date(y, m, d), options: options)
        }
        // Easter 2027 is March 28.
        #expect(try season(2026, 12, 19) == .advent)
        #expect(try season(2026, 12, 25) == .christmas)
        #expect(try season(2027, 1, 5) == .christmas)
        #expect(try season(2027, 1, 20) == .ordinaryTime)
        #expect(try season(2027, 2, 10) == .lent)          // Ash Wednesday
        #expect(try season(2027, 3, 26) == .paschalTriduum) // Good Friday
        #expect(try season(2027, 4, 20) == .easter)
        #expect(try season(2027, 7, 15) == .ordinaryTime)
    }

    /// The chalk on the door carries the year just beginning, never a fixed one.
    @Test func epiphanyInscriptionFollowsTheYear() throws {
        #expect(PrayerLibrary.epiphanyYear(for: try date(2026, 12, 19)) == 2027)
        #expect(PrayerLibrary.epiphanyYear(for: try date(2027, 1, 6)) == 2027)
        #expect(PrayerLibrary.epiphanyYear(for: try date(2031, 7, 1)) == 2031)
        #expect(PrayerLibrary.epiphanyInscription(year: 2028) == "20 ✝ C ✝ M ✝ B ✝ 28")
        let blessing = try #require(PrayerLibrary.prayer(id: "prayer.epiphany-blessing"))
        #expect(blessing.text.contains(PrayerLibrary.epiphanyInscription(year: PrayerLibrary.epiphanyYear(for: .now))))
    }

    @Test func everyDayOfTheWeekHasADedication() {
        #expect(WeekdayDedication.all.map(\.weekday) == Array(1...7))
        #expect(WeekdayDedication.all.allSatisfy { $0.prayer != nil })
    }

    @Test func ordinaryTimeHasPrayerEveryDay() throws {
        for day in 12...18 {
            let ids = DevotionCalendar.today(try date(2027, 7, day), liturgicalDay: nil, options: options).map(\.id)
            #expect(ids.contains("weekday"))
        }
    }

    @Test func theTriduumAndEasterHaveTheirOwnPrayers() throws {
        func prayers(_ y: Int, _ m: Int, _ d: Int) throws -> [String] {
            DevotionCalendar.today(try date(y, m, d), liturgicalDay: nil, options: options).compactMap {
                if case .prayer(let prayer) = $0.destination { prayer.id } else { nil }
            }
        }
        #expect(try prayers(2027, 2, 10).contains("prayer.miserere"))          // Ash Wednesday
        #expect(try prayers(2027, 3, 25).contains("prayer.pange-lingua"))      // Holy Thursday
        #expect(try prayers(2027, 3, 26).contains("prayer.good-friday-cross")) // Good Friday
        #expect(try prayers(2027, 3, 27).contains("prayer.stabat-mater"))      // Holy Saturday
        #expect(try prayers(2027, 3, 28).contains("prayer.victimae-paschali")) // Easter Sunday
        #expect(try prayers(2027, 5, 16).contains("prayer.veni-sancte-spiritus")) // Pentecost
        #expect(try prayers(2026, 12, 25).contains("prayer.adeste-fideles"))   // Christmas
        #expect(try prayers(2027, 1, 6).contains("prayer.epiphany-blessing") || prayers(2027, 1, 3).contains("prayer.epiphany-blessing"))
        // The weekday cycle is set aside in the Triduum.
        let goodFriday = DevotionCalendar.today(try date(2027, 3, 26), liturgicalDay: nil, options: options).map(\.id)
        #expect(!goodFriday.contains("weekday"))
        #expect(goodFriday.contains("stations"))
    }

    @Test func saintsDaysGetTheRightCollect() throws {
        func celebration(_ id: String) throws -> Celebration {
            try #require(SanctoralCalendar.fixedCelebrations.first { $0.celebration.id == "sanctoral.\(id)" }?.celebration)
        }
        #expect(SaintsCommon.reading(of: try celebration("scholastica"))?.common == .virgin)
        #expect(SaintsCommon.reading(of: try celebration("perpetuaFelicity"))?.common == .martyrs)
        #expect(SaintsCommon.reading(of: try celebration("bonaventure"))?.common == .doctor)
        #expect(SaintsCommon.reading(of: try celebration("philipNeri"))?.common == .holy)
        #expect(SaintsCommon.reading(of: try celebration("archangels")) == nil)
        #expect(SaintsCommon.reading(of: try celebration("maryMotherOfGod")) == nil)

        let prayer = try #require(SaintsCommon.prayer(for: try celebration("scholastica")))
        #expect(prayer.text.contains("blessed Scholastica, thy Virgin"))
        #expect(prayer.text.contains("Saint Scholastica, pray for us."))
        // Every saint in the calendar can be prayed for without a stray "N.".
        for fixed in SanctoralCalendar.fixedCelebrations {
            if let prayer = SaintsCommon.prayer(for: fixed.celebration) {
                #expect(!prayer.text.contains(" N."), "\(fixed.id)")
            }
        }
    }

    // MARK: Written out in full

    @Test func everyDevotionIsWrittenOutAndSourced() {
        #expect(Set(DevotionLibrary.all.map(\.id)).count == DevotionLibrary.all.count)
        for devotion in DevotionLibrary.all {
            #expect(!devotion.steps.isEmpty, "\(devotion.id)")
            #expect(!devotion.source.isEmpty, "\(devotion.id)")
            for step in devotion.steps {
                #expect(step.paragraphs.allSatisfy { !$0.isEmpty }, "\(devotion.id): \(step.title) has an empty prayer")
                #expect(!step.paragraphs.joined().contains("etc."), "\(devotion.id): \(step.title) is not written out")
            }
        }
    }

    @Test func divineMercyChapletHasFiveDecadesOfTen() {
        let decades = DevotionLibrary.divineMercy.steps.filter { $0.count == 10 }
        #expect(decades.count == 5)
        #expect(DevotionLibrary.divineMercy.source.contains("Marians of the Immaculate Conception"))
    }

    @Test func stationsHaveFourteenStationsEachWithAStabatVerse() {
        let stations = DevotionLibrary.stationsOfTheCross.steps.filter { $0.title.hasSuffix("Station") }
        #expect(stations.count == 14)
        for (offset, station) in stations.enumerated() {
            #expect(station.paragraphs.contains(PrayerLibrary.stabatMaterVerses[offset]))
        }
    }

    @Test func preciousBloodChapletHasThirtyThreeOurFathers() {
        let ourFathers = DevotionLibrary.preciousBlood.steps
            .filter { $0.title.hasSuffix("Our Fathers") }
            .map(\.count)
            .reduce(0, +)
        #expect(ourFathers == 33)
    }

    // MARK: Prayer library

    @Test func prayerIDsAreUniqueAndSourced() {
        #expect(Set(PrayerLibrary.all.map(\.id)).count == PrayerLibrary.all.count)
        for prayer in PrayerLibrary.traditional {
            #expect(prayer.source != nil, "\(prayer.id) names no edition")
        }
    }

    // MARK: Spotlight and Siri

    @Test func everyPrayerAndDevotionResolvesAsAnEntity() {
        let entities = PrayerEntity.all
        #expect(entities.count == PrayerLibrary.all.count + DevotionLibrary.all.count)
        for entity in entities {
            #expect(PrayerEntity.entity(id: entity.id)?.title == entity.title)
            #expect(!entity.fullText.isEmpty, "\(entity.id) has nothing to read aloud")
        }
    }

    @Test func saintsResolveByTheirIndexID() throws {
        let row = try #require(SaintIndex.rows.first)
        #expect(SaintIndex.row(id: row.id)?.name == row.name)
        #expect(SaintEntity(row: row).row?.id == row.id)
    }
}
