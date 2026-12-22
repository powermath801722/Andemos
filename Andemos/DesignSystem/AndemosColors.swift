//
//  AndemosColors.swift
//  Andemos
//
//  "Quiet Architecture" palette.
//
//  Brand values are fixed. Everything the interface actually uses is a *semantic*
//  token that resolves differently in light and dark appearances — forest on
//  limestone is a strong pairing, forest on ink is unreadable, so the accent
//  lightens in the dark.
//

import SwiftUI
import UIKit

nonisolated enum AndemosColors {

    // MARK: - Brand values

    static let ink = color(23, 32, 29)
    static let forest = color(35, 61, 49)
    static let limestone = color(250, 249, 244)
    static let brass = color(185, 149, 82)
    static let mutedInk = color(102, 115, 109)
    static let border = color(217, 222, 216)
    static let terracotta = color(186, 122, 87)

    // MARK: - Semantic tokens

    /// The neutral page, used only where no liturgical day applies. Screens use
    /// `seasonalBackground` through `andemosScreenBackground()`.
    static let background = dynamic(
        light: uiColor(250, 249, 244),
        dark: uiColor(16, 22, 20)
    )

    /// Cards, list rows, and raised surfaces: a parchment tinted with the
    /// season's color — green-white in Ordinary Time, violet-white in Advent
    /// and Lent — never the system's plain white.
    static let surface = Color(SeasonalColor(role: .surface))

    // The tokens below follow `LiturgicalDay.themeColor` (see
    // `LiturgicalOccasion`): the brand forest in Ordinary Time; violet in Advent
    // and Lent; white — pearl and pewter, never gold — through Christmas Time
    // and Easter Time; and the day's own color on principal days — red for Palm
    // Sunday, Good Friday, and Pentecost, rose for Gaudete and Laetare, black
    // for All Souls. Cards take a parchment tinted with the season; body text
    // deliberately stays fixed.

    /// The deep editorial block used for the daily invitation.
    static let emphasisSurface = Color(SeasonalColor(role: .emphasisSurface))

    /// Text on `emphasisSurface`.
    static let onEmphasisSurface = Color(SeasonalColor(role: .onEmphasisSurface))

    /// The accent, for tints and filled controls.
    static let accent = Color(SeasonalColor(role: .accent))

    /// Text and symbols drawn on top of `accent`.
    static let onAccent = Color(SeasonalColor(role: .onAccent))

    /// A quiet seasonal wash, safe behind body text.
    static let seasonalWash = Color(SeasonalColor(role: .wash))

    /// The season's full-screen background: what every page sits on.
    static let seasonalBackground = Color(SeasonalColor(role: .background))

    /// The accent of today's own celebration, which can differ from the season:
    /// brass for St. Teresa's memorial in green Ordinary Time. Use it only on
    /// components about the day itself.
    static let feastAccent = Color(SeasonalColor(role: .feastAccent))

    // Text follows the reader's chosen ink (Settings › Display, text, and
    // haptics); see `ReadingColor`.

    /// Eyebrows, disclosures, and citations: quieter than body text, still
    /// readable. Unlike the brand `mutedInk`, it lightens in the dark.
    static let mutedText = Color(ReadingColor(role: .muted))

    /// Hairlines and card edges.
    static let hairline = dynamic(
        light: uiColor(217, 222, 216),
        dark: uiColor(54, 66, 61)
    )

    // MARK: - Status

    static let success = dynamic(
        light: uiColor(45, 97, 63),
        dark: uiColor(126, 184, 143)
    )

    static let warning = dynamic(
        light: uiColor(140, 95, 30),
        dark: uiColor(214, 164, 86)
    )

    static let danger = dynamic(
        light: uiColor(150, 58, 54),
        dark: uiColor(224, 136, 131)
    )

    // MARK: - Illustration

    /// Fixed illustration values. These sit inside an artwork frame rather than
    /// behind text, so they do not change between appearances.
    enum Illustration {
        static let skyTop = color(224, 227, 207)
        static let skyBottom = color(247, 235, 209)
        static let ground = color(178, 196, 163)
        static let groundShadow = color(154, 175, 141)
        static let stone = color(240, 227, 194)
        static let roof = color(35, 61, 49)
        static let hall = color(186, 122, 87)
        static let timber = color(110, 87, 69)
        static let foliage = color(44, 74, 55)
        static let litWindow = color(243, 204, 121)
    }

    // MARK: - Construction

    private static func color(_ red: Double, _ green: Double, _ blue: Double) -> Color {
        Color(red: red / 255, green: green / 255, blue: blue / 255)
    }

    private static func uiColor(_ red: Double, _ green: Double, _ blue: Double) -> UIColor {
        UIColor(red: red / 255, green: green / 255, blue: blue / 255, alpha: 1)
    }

    private static func dynamic(light: UIColor, dark: UIColor) -> Color {
        Color(
            uiColor: UIColor { traits in
                traits.userInterfaceStyle == .dark ? dark : light
            }
        )
    }
}

nonisolated enum AndemosSpacing {
    static let xSmall: CGFloat = 4
    static let small: CGFloat = 8
    static let medium: CGFloat = 12
    static let standard: CGFloat = 16
    static let large: CGFloat = 24
    static let xLarge: CGFloat = 32
    static let section: CGFloat = 48
}

nonisolated enum AndemosRadius {
    static let small: CGFloat = 12
    static let medium: CGFloat = 16
    static let large: CGFloat = 20
    static let xLarge: CGFloat = 24
}

nonisolated enum AndemosLayout {
    /// Reading width cap, so the editorial voice survives on iPad and Mac.
    static let readingWidth: CGFloat = 700
}

/// Durations from the motion system. Each is short and purposeful; none of them
/// gates a user action.
nonisolated enum AndemosMotion {
    static let practiceCompletion: Double = 0.18
    static let parishStateChange: Double = 0.3
    static let quietModeEntry: Double = 0.25
    /// The navigation bar sliding away or back as the reader scrolls.
    static let mastheadSlide: Double = 0.22
}
