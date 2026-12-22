//
//  LiturgicalPalette.swift
//  Andemos
//
//  The colors that keep company with the liturgical color: not only the
//  vestment's violet in Advent, but the midnight of the long nights, the gold
//  of the wreath's candles, and the evergreen of its boughs. Each season and
//  principal day has its companions, and so does each kind of feast — a
//  martyr's palm and blood, Our Lady's blue mantle and silver, the angels'
//  sky — and a few great days have their own: Guadalupe's rose tunic and
//  blue-green mantle, the Epiphany's gold and myrrh.
//
//  These are decoration, not teaching: they tint the glow behind a page, its
//  faint pattern, and the tab bar's glass. What a color *means* is said only
//  in the color guide, in the Church's own words. Text never sits on these
//  colors at full strength; every use is a low-opacity wash.
//

import SwiftUI
import UIKit

/// The companion colors of a season, a principal day, or a celebration.
nonisolated struct LiturgicalPalette: Equatable, Sendable {
    /// Companions in order of prominence; always at least three.
    let colors: [Color]

    var primary: Color { colors[0] }
    var secondary: Color { colors[1 % colors.count] }
    var tertiary: Color { colors[2 % colors.count] }

    /// The palette for a page: the celebration it honors, if any, otherwise
    /// the season or principal day.
    static func resolve(occasion: LiturgicalOccasion?, celebration: Celebration?) -> LiturgicalPalette {
        if let celebration, let palette = forCelebration(celebration) {
            return palette
        }
        return forOccasion(occasion ?? .ordinaryTime)
    }

    // MARK: Seasons and principal days

    static func forOccasion(_ occasion: LiturgicalOccasion) -> LiturgicalPalette {
        switch occasion {
        case .advent: LiturgicalPalette(colors: [Tone.violet, Tone.midnight, Tone.candleGold, Tone.evergreen])
        case .gaudeteSunday: LiturgicalPalette(colors: [Tone.rose, Tone.candleGold, Tone.violet, Tone.dawn])
        case .christmasDay, .christmasSeason: LiturgicalPalette(colors: [Tone.gold, Tone.crimson, Tone.evergreen, Tone.ivory])
        case .ordinaryTime: LiturgicalPalette(colors: [Tone.green, Tone.wheat, Tone.olive, Tone.sky])
        case .ashWednesday: LiturgicalPalette(colors: [Tone.violet, Tone.ash, Tone.thorn])
        case .lent: LiturgicalPalette(colors: [Tone.violet, Tone.sand, Tone.ash, Tone.thorn])
        case .laetareSunday: LiturgicalPalette(colors: [Tone.rose, Tone.sand, Tone.violet])
        case .palmSunday: LiturgicalPalette(colors: [Tone.crimson, Tone.palm, Tone.sand])
        case .holyThursday: LiturgicalPalette(colors: [Tone.gold, Tone.wine, Tone.ivory, Tone.wheat])
        case .goodFriday: LiturgicalPalette(colors: [Tone.crimson, Tone.thorn, Tone.ash])
        case .holySaturday: LiturgicalPalette(colors: [Tone.midnight, Tone.ash, Tone.candleGold])
        case .easterSunday, .easterSeason: LiturgicalPalette(colors: [Tone.gold, Tone.lilyGreen, Tone.dawn, Tone.sky])
        case .pentecost: LiturgicalPalette(colors: [Tone.crimson, Tone.flame, Tone.gold])
        case .allSouls: LiturgicalPalette(colors: [Tone.ash, Tone.violet, Tone.silver])
        case .solemnity: LiturgicalPalette(colors: [Tone.gold, Tone.ivory, Tone.crimson])
        }
    }

    // MARK: Saints and feasts

    /// The kind of celebration a palette is chosen by.
    enum Kind: Equatable, Sendable {
        case lord, marian, angels, apostle, martyr, doctor, virgin, pastor, holy, dedication
    }

    /// Great days with companions of their own, by celebration identifier.
    private static let proper: [String: [Color]] = [
        // The rose of her tunic, the blue-green of her starred mantle, its gold.
        "sanctoral.guadalupe": [Tone.rose, Tone.guadalupe, Tone.gold],
        "sanctoral.immaculateConception": [Tone.marian, Tone.ivory, Tone.silver],
        "sanctoral.assumption": [Tone.marian, Tone.gold, Tone.sky],
        "sanctoral.ourLadyOfSorrows": [Tone.marian, Tone.violet, Tone.silver],
        "sanctoral.ourLadyOfMountCarmel": [Tone.thorn, Tone.ivory, Tone.marian],
        "sanctoral.ourLadyOfTheRosary": [Tone.marian, Tone.rose, Tone.gold],
        // Gold, frankincense, and myrrh, and the star over the night.
        "christmas.epiphany": [Tone.gold, Tone.wine, Tone.midnight],
        "christmas.baptismOfTheLord": [Tone.sky, Tone.ivory, Tone.gold],
        "sanctoral.presentation": [Tone.candleGold, Tone.ivory, Tone.sky],
        "sanctoral.transfiguration": [Tone.ivory, Tone.sky, Tone.gold],
        "sanctoral.exaltationOfTheCross": [Tone.crimson, Tone.gold, Tone.thorn],
        "sanctoral.allSaints": [Tone.gold, Tone.crimson, Tone.sky, Tone.ivory],
        "sanctoral.joseph": [Tone.lilyGreen, Tone.wheat, Tone.thorn],
        "sanctoral.josephTheWorker": [Tone.thorn, Tone.wheat, Tone.lilyGreen],
        "sanctoral.peterAndPaul": [Tone.crimson, Tone.gold, Tone.silver],
        "sanctoral.chairOfPeter": [Tone.gold, Tone.silver, Tone.crimson],
        "sanctoral.birthOfJohnBaptist": [Tone.sky, Tone.wheat, Tone.gold],
        "sanctoral.holyInnocents": [Tone.crimson, Tone.ivory, Tone.dawn],
        "ordinary.sacredHeart": [Tone.crimson, Tone.flame, Tone.gold],
        "ordinary.immaculateHeart": [Tone.marian, Tone.rose, Tone.gold],
        "ordinary.christTheKing": [Tone.gold, Tone.crimson, Tone.violet],
        "ordinary.corpusChristi": [Tone.gold, Tone.wheat, Tone.wine],
        "ordinary.trinity": [Tone.gold, Tone.sky, Tone.ivory],
        "easter.ascension": [Tone.sky, Tone.gold, Tone.ivory],
        "easter.divineMercy": [Tone.crimson, Tone.sky, Tone.ivory],
        "sanctoral.archangels": [Tone.sky, Tone.silver, Tone.gold],
        "sanctoral.guardianAngels": [Tone.sky, Tone.silver, Tone.gold],
        "sanctoral.allSouls": [Tone.ash, Tone.violet, Tone.silver]
    ]

    /// The palette for a celebration, or nil to keep the season's.
    static func forCelebration(_ celebration: Celebration) -> LiturgicalPalette? {
        if let colors = proper[celebration.id] {
            return LiturgicalPalette(colors: colors)
        }
        return kind(of: celebration).map(forKind)
    }

    static func forKind(_ kind: Kind) -> LiturgicalPalette {
        switch kind {
        case .lord: LiturgicalPalette(colors: [Tone.gold, Tone.ivory, Tone.crimson])
        case .marian: LiturgicalPalette(colors: [Tone.marian, Tone.ivory, Tone.silver])
        case .angels: LiturgicalPalette(colors: [Tone.sky, Tone.silver, Tone.gold])
        case .apostle: LiturgicalPalette(colors: [Tone.crimson, Tone.gold, Tone.sky])
        case .martyr: LiturgicalPalette(colors: [Tone.crimson, Tone.palm, Tone.gold])
        case .doctor: LiturgicalPalette(colors: [Tone.wine, Tone.gold, Tone.sand])
        case .virgin: LiturgicalPalette(colors: [Tone.lilyGreen, Tone.silver, Tone.dawn])
        case .pastor: LiturgicalPalette(colors: [Tone.gold, Tone.crimson, Tone.violet])
        case .holy: LiturgicalPalette(colors: [Tone.gold, Tone.wheat, Tone.sky])
        case .dedication: LiturgicalPalette(colors: [Tone.sand, Tone.gold, Tone.ivory])
        }
    }

    /// Reads the kind of celebration from its title and color, as the
    /// Missal's commons are chosen.
    static func kind(of celebration: Celebration) -> Kind? {
        let title = celebration.title
        if title.contains("Dedication") { return .dedication }
        // A saint's own name can contain "Christ" or "Mary" — Saint
        // Christopher Magallanes, Saint Mary Magdalene — so saints first.
        let honorsASaint = ["Saint ", "Saints ", "Blessed ", "Ss. "].contains { title.hasPrefix($0) }
        if !honorsASaint {
            if title.contains("Angel") { return .angels }
            // The Lord before Our Lady: the Holy Family of Jesus, Mary and Joseph.
            if title.contains("of the Lord") || title.contains("Jesus") || title.contains("Christ") { return .lord }
            if title.contains("Our Lady") || title.contains("Blessed Virgin") || title.contains("Mary") { return .marian }
        }
        if title.contains("Apostle") || title.contains("Evangelist") { return .apostle }
        if let reading = SaintsCommon.reading(of: celebration) {
            switch reading.common {
            case .martyr, .martyrs: return .martyr
            case .doctor: return .doctor
            case .virgin: return .virgin
            case .bishop: return .pastor
            case .holy, .holyMany: return .holy
            }
        }
        return celebration.rank >= .feastOfTheLord ? .lord : nil
    }

    // MARK: Tones

    /// The named companion colors. Each is a little lighter in the dark,
    /// where it glows rather than stains.
    enum Tone {
        static let violet = dynamic(light: rgb(108, 62, 152), dark: rgb(170, 128, 214))
        static let midnight = dynamic(light: rgb(38, 56, 118), dark: rgb(108, 134, 212))
        static let candleGold = dynamic(light: rgb(214, 166, 60), dark: rgb(232, 194, 100))
        static let evergreen = dynamic(light: rgb(34, 98, 66), dark: rgb(96, 170, 122))
        static let rose = dynamic(light: rgb(216, 118, 150), dark: rgb(236, 156, 182))
        static let dawn = dynamic(light: rgb(232, 150, 140), dark: rgb(240, 170, 160))
        static let gold = dynamic(light: rgb(196, 150, 52), dark: rgb(226, 188, 100))
        static let crimson = dynamic(light: rgb(170, 32, 44), dark: rgb(226, 96, 102))
        static let ivory = dynamic(light: rgb(222, 206, 160), dark: rgb(236, 224, 190))
        static let green = dynamic(light: rgb(46, 125, 72), dark: rgb(96, 178, 120))
        static let wheat = dynamic(light: rgb(212, 180, 108), dark: rgb(222, 196, 132))
        static let olive = dynamic(light: rgb(112, 122, 52), dark: rgb(164, 174, 94))
        static let sky = dynamic(light: rgb(92, 146, 204), dark: rgb(132, 178, 224))
        static let ash = dynamic(light: rgb(118, 114, 110), dark: rgb(156, 152, 146))
        static let sand = dynamic(light: rgb(196, 162, 112), dark: rgb(212, 182, 134))
        static let thorn = dynamic(light: rgb(112, 78, 54), dark: rgb(176, 134, 102))
        static let palm = dynamic(light: rgb(72, 122, 60), dark: rgb(122, 176, 104))
        static let wine = dynamic(light: rgb(122, 36, 62), dark: rgb(200, 104, 132))
        static let lilyGreen = dynamic(light: rgb(98, 152, 92), dark: rgb(132, 192, 122))
        static let flame = dynamic(light: rgb(226, 112, 40), dark: rgb(242, 146, 76))
        static let silver = dynamic(light: rgb(150, 158, 172), dark: rgb(190, 198, 210))
        static let marian = dynamic(light: rgb(52, 98, 172), dark: rgb(122, 162, 224))
        static let guadalupe = dynamic(light: rgb(36, 120, 116), dark: rgb(92, 182, 170))

        private static func rgb(_ r: Double, _ g: Double, _ b: Double) -> UIColor {
            UIColor(red: r / 255, green: g / 255, blue: b / 255, alpha: 1)
        }

        private static func dynamic(light: UIColor, dark: UIColor) -> Color {
            Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? dark : light })
        }
    }
}

// MARK: - Environment

private nonisolated struct LiturgicalPaletteKey: EnvironmentKey {
    static let defaultValue = LiturgicalPalette.forOccasion(.ordinaryTime)
}

extension EnvironmentValues {
    /// Today's companion colors: the honored celebration's, or the season's.
    nonisolated var liturgicalPalette: LiturgicalPalette {
        get { self[LiturgicalPaletteKey.self] }
        set { self[LiturgicalPaletteKey.self] = newValue }
    }
}
