//
//  LiturgicalPaletteTests.swift
//  AndemosTests
//
//  The companion colors: every season and principal day has its own, and a
//  saint's day or feast is matched to the right kind of palette.
//

import Testing
@testable import Andemos

@Suite("Liturgical palettes")
struct LiturgicalPaletteTests {

    private func celebration(_ id: String, _ title: String, _ rank: LiturgicalRank = .memorial, _ color: LiturgicalColor = .white) -> Celebration {
        Celebration(id: id, title: title, rank: rank, color: color, summary: "")
    }

    @Test func everyOccasionHasAtLeastThreeCompanions() {
        for occasion in LiturgicalOccasion.allCases {
            #expect(LiturgicalPalette.forOccasion(occasion).colors.count >= 3, "\(occasion)")
        }
    }

    @Test func aSaintsNameIsNotReadAsAFeastOfTheLordOrOurLady() {
        let magallanes = celebration("sanctoral.christopherMagallanes", "Saint Christopher Magallanes, Priest, and Companions, Martyrs", .optionalMemorial, .red)
        #expect(LiturgicalPalette.kind(of: magallanes) == .martyr)
        let magdalene = celebration("sanctoral.maryMagdalene", "Saint Mary Magdalene", .feast)
        #expect(LiturgicalPalette.kind(of: magdalene) != .marian)
    }

    @Test func kindsFollowTheCelebration() {
        #expect(LiturgicalPalette.kind(of: celebration("x.lourdes", "Our Lady of Lourdes", .optionalMemorial)) == .marian)
        #expect(LiturgicalPalette.kind(of: celebration("x.holyFamily", "The Holy Family of Jesus, Mary and Joseph", .feastOfTheLord)) == .lord)
        #expect(LiturgicalPalette.kind(of: celebration("x.matthew", "Saint Matthew, Apostle and Evangelist", .feast, .red)) == .apostle)
        #expect(LiturgicalPalette.kind(of: celebration("x.aquinas", "Saint Thomas Aquinas, Priest and Doctor of the Church")) == .doctor)
        #expect(LiturgicalPalette.kind(of: celebration("x.lateran", "The Dedication of the Lateran Basilica", .feast)) == .dedication)
    }

    @Test func greatDaysHaveCompanionsOfTheirOwn() {
        let guadalupe = celebration("sanctoral.guadalupe", "Our Lady of Guadalupe", .feast)
        let marian = LiturgicalPalette.forKind(.marian)
        #expect(LiturgicalPalette.forCelebration(guadalupe) != marian)
    }

    /// A page honoring a celebration takes its palette; otherwise the season's.
    @Test func theSeasonIsTheFallback() {
        #expect(LiturgicalPalette.resolve(occasion: .advent, celebration: nil) == .forOccasion(.advent))
        let weekday = celebration("x.weekday", "Tuesday of the Fourth Week of Advent", .ferial, .violet)
        #expect(LiturgicalPalette.resolve(occasion: .advent, celebration: weekday) == .forOccasion(.advent))
    }
}
