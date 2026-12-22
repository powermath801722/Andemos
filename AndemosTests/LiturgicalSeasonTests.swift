//
//  LiturgicalSeasonTests.swift
//  AndemosTests
//
//  Which color themes the app — and the Home Screen icon — on each season and
//  principal day of the year. See DesignProcess.md, §1.6.
//

import Foundation
import Testing
@testable import Andemos

@Suite("Liturgical occasions")
struct LiturgicalOccasionTests {

    private func day(_ year: Int, _ month: Int, _ dayOfMonth: Int) throws -> LiturgicalDay {
        let gregorian = Calendar(identifier: .gregorian)
        // Noon keeps the date clear of any midnight boundary.
        let date = try #require(gregorian.date(from: DateComponents(year: year, month: month, day: dayOfMonth, hour: 12)))
        return try #require(LiturgicalCalendar().day(for: date))
    }

    @Test("Principal days theme the whole app in their own color", arguments: [
        (2026, 11, 2, LiturgicalOccasion.allSouls, LiturgicalColor.black),
        (2026, 12, 13, .gaudeteSunday, .rose),
        (2026, 12, 25, .christmasDay, .white),
        (2027, 2, 10, .ashWednesday, .violet),
        (2027, 3, 7, .laetareSunday, .rose),
        (2027, 3, 21, .palmSunday, .red),
        (2027, 3, 25, .holyThursday, .white),
        (2027, 3, 26, .goodFriday, .red),
        (2027, 3, 27, .holySaturday, .white),
        (2027, 3, 28, .easterSunday, .white),
        (2027, 5, 16, .pentecost, .red),
        (2027, 6, 29, .solemnity, .red)
    ])
    func principalDays(year: Int, month: Int, dayOfMonth: Int, occasion: LiturgicalOccasion, color: LiturgicalColor) throws {
        let day = try day(year, month, dayOfMonth)
        #expect(day.occasion == occasion)
        #expect(day.occasion.isPrincipalDay)
        #expect(day.themeColor == color)
    }

    @Test("Christmas and Easter are seasons: white throughout, not only on the feast", arguments: [
        (2026, 12, 30, LiturgicalOccasion.christmasSeason),
        (2027, 1, 5, .christmasSeason),
        (2027, 4, 6, .easterSeason),
        (2027, 5, 5, .easterSeason)
    ])
    func christmasAndEasterAreSeasons(year: Int, month: Int, dayOfMonth: Int, occasion: LiturgicalOccasion) throws {
        let day = try day(year, month, dayOfMonth)
        #expect(day.occasion == occasion)
        #expect(day.occasion.group == .season)
        #expect(day.themeColor == .white)
    }

    @Test("Seasons, the Triduum, and principal days are grouped correctly")
    func occasionGroups() {
        #expect(LiturgicalOccasion.Group.season.occasions == [.advent, .christmasSeason, .ordinaryTime, .lent, .easterSeason])
        #expect(LiturgicalOccasion.Group.paschalTriduum.occasions == [.holyThursday, .goodFriday, .holySaturday])
        #expect(LiturgicalOccasion.Group.allCases.flatMap(\.occasions).count == LiturgicalOccasion.allCases.count)
        #expect(LiturgicalOccasion.Group.season.occasions.allSatisfy { !$0.isPrincipalDay })
    }

    @Test("A memorial keeps the season's theme but is still marked in its own color")
    func memorialKeepsSeasonTheme() throws {
        // Saint Teresa of Jesus: a white memorial in green Ordinary Time.
        let teresa = try day(2026, 10, 15)
        #expect(teresa.color == .white)
        #expect(teresa.themeColor == .green)
        #expect(teresa.hasFeastColor)
    }

    @Test("A feast inside a season keeps the season's theme")
    func feastInsideSeason() throws {
        // The Holy Innocents: red, inside the white Christmas season.
        let innocents = try day(2026, 12, 28)
        #expect(innocents.occasion == .christmasSeason)
        #expect(innocents.themeColor == .white)
        #expect(innocents.hasFeastColor)
    }

    @Test("An ordinary weekday shows no feast marker")
    func ordinaryWeekday() throws {
        let weekday = try day(2026, 10, 21)
        #expect(weekday.occasion == .ordinaryTime)
        #expect(weekday.themeColor == .green)
        #expect(!weekday.hasFeastColor)
    }

    @Test("The Home Screen icon has a set for every color today can take")
    func homeScreenIconCoversEveryColor() throws {
        #expect(SeasonalAppIcon.iconName(for: .green) == nil, "Ordinary Time uses the primary icon")
        for color in LiturgicalColor.allCases where color != .green {
            let name = try #require(SeasonalAppIcon.iconName(for: color))
            #expect(SeasonalAppIcon.alternateNames.contains(name))
        }
        // Teresa's memorial keeps the season's green, so the icon stays primary.
        #expect(SeasonalAppIcon.iconName(for: try day(2026, 10, 15).themeColor) == nil)
        #expect(SeasonalAppIcon.iconName(for: try day(2027, 3, 26).themeColor) == "AppIcon-Red")
    }

    @Test("Every occasion offered in the preview has a title and a real color")
    func everyOccasionIsDescribed() {
        for occasion in LiturgicalOccasion.allCases {
            #expect(!occasion.title.isEmpty)
            #expect(LiturgicalColor.allCases.contains(occasion.color))
        }
    }
}

