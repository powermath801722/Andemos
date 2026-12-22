//
//  LiturgicalTheme.swift
//  Andemos
//
//  The interface takes its colors from the liturgical day, as the USCCB's
//  calendar assigns them.
//
//  Every screen's background is the season's color — sage through Ordinary
//  Time, violet in Advent and Lent, white through Christmas and Easter Time —
//  or a principal day's own (red on Pentecost, rose on Gaudete and Laetare).
//  On the day of a saint or a feast, a gold halo is laid over that background
//  in the celebration's color: the secondary background that honors them.
//
//  White is white. It is drawn as a darker shade of white — pearl cards on a
//  linen page, with pewter controls — so it reads as white without vanishing.
//  Gold is a separate liturgical color with its own palette, and is called gold.
//  Body text stays ink on every background. Every accent, used as text, is
//  at least 4.5:1 against its page, its wash, and a card, in light and dark —
//  and against its own 8% tint, where info sheets set notes on it.
//

import SwiftUI
import UIKit

/// A resolved palette for one liturgical color.
nonisolated struct LiturgicalTheme: Equatable, Sendable {
    let color: LiturgicalColor

    /// The accent for tints, filled controls, and the tab bar.
    let accent: Color
    /// Text and symbols drawn on `accent`.
    let onAccent: Color
    /// The deep editorial block used for the daily invitation.
    let emphasisSurface: Color
    /// Text drawn on `emphasisSurface`.
    let onEmphasisSurface: Color
    /// A quiet wash for seasonal banners, safe behind body text.
    let wash: Color
    /// The full-screen background in this color, behind every page.
    let background: Color
    /// Cards and list rows: a parchment tinted with the color, so nothing on
    /// the page is the system's plain white. Body text stays ink on it.
    let surface: Color

    static func resolve(_ color: LiturgicalColor) -> LiturgicalTheme {
        switch color {
        case .green:
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(35, 61, 49), dark: rgb(138, 178, 152)),
                onAccent: dynamic(light: rgb(250, 249, 244), dark: rgb(16, 22, 20)),
                emphasisSurface: dynamic(light: rgb(35, 61, 49), dark: rgb(30, 48, 40)),
                onEmphasisSurface: dynamic(light: rgb(250, 249, 244), dark: rgb(236, 238, 232)),
                wash: dynamic(light: rgb(234, 240, 232), dark: rgb(28, 40, 34)),
                background: dynamic(light: rgb(228, 237, 229), dark: rgb(17, 28, 23)),
                surface: dynamic(light: rgb(246, 248, 241), dark: rgb(24, 36, 30))
            )
        case .violet:
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(84, 57, 108), dark: rgb(178, 152, 200)),
                onAccent: dynamic(light: rgb(250, 249, 244), dark: rgb(22, 16, 28)),
                emphasisSurface: dynamic(light: rgb(60, 42, 78), dark: rgb(44, 32, 58)),
                onEmphasisSurface: dynamic(light: rgb(243, 238, 248), dark: rgb(234, 228, 240)),
                wash: dynamic(light: rgb(238, 232, 243), dark: rgb(38, 30, 48)),
                background: dynamic(light: rgb(234, 227, 241), dark: rgb(26, 19, 34)),
                surface: dynamic(light: rgb(247, 243, 250), dark: rgb(36, 28, 46))
            )
        case .white:
            // A darker shade of white, so white reads as white: pearl cards on
            // a linen page, ink text, and pewter for controls — pure white
            // gives nothing to tint a control with, and brass would read as gold.
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(96, 91, 83), dark: rgb(218, 214, 204)),
                onAccent: dynamic(light: rgb(253, 252, 249), dark: rgb(26, 25, 23)),
                emphasisSurface: dynamic(light: rgb(225, 221, 211), dark: rgb(230, 227, 219)),
                onEmphasisSurface: dynamic(light: rgb(30, 29, 26), dark: rgb(28, 27, 24)),
                wash: dynamic(light: rgb(236, 233, 226), dark: rgb(40, 39, 36)),
                background: dynamic(light: rgb(243, 241, 236), dark: rgb(25, 25, 24)),
                surface: dynamic(light: rgb(253, 251, 245), dark: rgb(34, 33, 31))
            )
        case .red:
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(140, 40, 38), dark: rgb(216, 126, 120)),
                onAccent: dynamic(light: rgb(253, 246, 245), dark: rgb(26, 12, 12)),
                emphasisSurface: dynamic(light: rgb(106, 30, 29), dark: rgb(74, 26, 25)),
                onEmphasisSurface: dynamic(light: rgb(252, 240, 238), dark: rgb(245, 228, 226)),
                wash: dynamic(light: rgb(247, 232, 230), dark: rgb(48, 24, 23)),
                background: dynamic(light: rgb(245, 228, 226), dark: rgb(34, 17, 17)),
                surface: dynamic(light: rgb(252, 244, 242), dark: rgb(44, 24, 23))
            )
        case .rose:
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(148, 70, 92), dark: rgb(226, 158, 176)),
                onAccent: dynamic(light: rgb(255, 250, 251), dark: rgb(30, 14, 18)),
                emphasisSurface: dynamic(light: rgb(126, 64, 82), dark: rgb(88, 46, 58)),
                onEmphasisSurface: dynamic(light: rgb(253, 243, 245), dark: rgb(248, 234, 238)),
                wash: dynamic(light: rgb(250, 237, 240), dark: rgb(52, 30, 37)),
                background: dynamic(light: rgb(248, 231, 236), dark: rgb(37, 21, 27)),
                surface: dynamic(light: rgb(253, 244, 246), dark: rgb(46, 28, 34))
            )
        case .gold:
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(120, 89, 22), dark: rgb(222, 184, 96)),
                onAccent: dynamic(light: rgb(255, 252, 243), dark: rgb(30, 23, 6)),
                emphasisSurface: dynamic(light: rgb(102, 76, 20), dark: rgb(68, 51, 16)),
                onEmphasisSurface: dynamic(light: rgb(254, 248, 232), dark: rgb(249, 240, 216)),
                wash: dynamic(light: rgb(251, 243, 222), dark: rgb(50, 39, 16)),
                background: dynamic(light: rgb(247, 237, 211), dark: rgb(35, 28, 13)),
                surface: dynamic(light: rgb(253, 248, 235), dark: rgb(44, 36, 18))
            )
        case .black:
            LiturgicalTheme(
                color: color,
                accent: dynamic(light: rgb(48, 48, 48), dark: rgb(190, 190, 190)),
                onAccent: dynamic(light: rgb(250, 250, 250), dark: rgb(16, 16, 16)),
                emphasisSurface: dynamic(light: rgb(34, 34, 34), dark: rgb(26, 26, 26)),
                onEmphasisSurface: dynamic(light: rgb(242, 242, 242), dark: rgb(232, 232, 232)),
                wash: dynamic(light: rgb(236, 236, 236), dark: rgb(34, 34, 34)),
                background: dynamic(light: rgb(229, 229, 229), dark: rgb(13, 13, 13)),
                surface: dynamic(light: rgb(246, 246, 246), dark: rgb(26, 26, 26))
            )
        }
    }

    /// The neutral theme, used before a day has resolved.
    static let fallback = resolve(.green)

    /// The tint of a calendar cell in this color: strong enough to tell the
    /// seasons apart at a glance, light enough for the day number. White is a
    /// darker shade of white.
    /// The vestment itself, as a parishioner would recognize it in church:
    /// true green, purple, crimson, rose, gold, black — and white as ivory.
    /// Used where the color is the information (the calendar, its legend,
    /// the color guide). `accent` stays deeper, for text and controls.
    var vestment: Color { Self.vestment(color) }

    /// Ivory needs an edge to be seen on a light page; the others don't.
    var vestmentNeedsOutline: Bool { color == .white || color == .gold }

    /// A soft wash of the vestment color behind a calendar day.
    var calendarFill: Color {
        color == .white ? Self.vestment(.white) : Self.vestment(color).opacity(0.26)
    }

    static func vestment(_ color: LiturgicalColor) -> Color {
        switch color {
        case .green: dynamic(light: rgb(46, 125, 72), dark: rgb(96, 178, 120))
        case .violet: dynamic(light: rgb(108, 62, 152), dark: rgb(170, 128, 214))
        case .white: dynamic(light: rgb(252, 249, 239), dark: rgb(236, 230, 214))
        case .red: dynamic(light: rgb(178, 34, 40), dark: rgb(226, 92, 92))
        case .rose: dynamic(light: rgb(216, 118, 150), dark: rgb(236, 156, 182))
        case .gold: dynamic(light: rgb(201, 158, 52), dark: rgb(230, 192, 96))
        case .black: dynamic(light: rgb(28, 28, 30), dark: rgb(120, 120, 124))
        }
    }

    /// The gold of the halo that honors a saint or feast, the same in every
    /// season so the sign is always recognizable.
    static let haloGold = dynamic(light: rgb(176, 138, 58), dark: rgb(222, 186, 104))

    // MARK: Construction

    private static func rgb(_ r: Double, _ g: Double, _ b: Double) -> UIColor {
        UIColor(red: r / 255, green: g / 255, blue: b / 255, alpha: 1)
    }

    private static func dynamic(light: UIColor, dark: UIColor) -> Color {
        Color(
            uiColor: UIColor { traits in
                traits.userInterfaceStyle == .dark ? dark : light
            }
        )
    }
}

// MARK: - Environment

private nonisolated struct LiturgicalThemeKey: EnvironmentKey {
    static let defaultValue = LiturgicalTheme.fallback
}

private nonisolated struct LiturgicalDayKey: EnvironmentKey {
    static let defaultValue: LiturgicalDay? = nil
}

extension EnvironmentValues {
    /// The palette for today's liturgical color.
    ///
    /// `nonisolated` so that `nonisolated` views can form a key path to it: the
    /// default actor isolation would otherwise put these on the main actor.
    nonisolated var liturgicalTheme: LiturgicalTheme {
        get { self[LiturgicalThemeKey.self] }
        set { self[LiturgicalThemeKey.self] = newValue }
    }

    /// Today's resolved liturgical day, where one could be computed.
    nonisolated var liturgicalDay: LiturgicalDay? {
        get { self[LiturgicalDayKey.self] }
        set { self[LiturgicalDayKey.self] = newValue }
    }
}

extension View {
    /// Publishes a day and its theme palette to the view tree.
    ///
    /// The app-wide theme follows `LiturgicalDay.themeColor`: the *season's*
    /// color on ordinary days, so a single memorial does not repaint the whole
    /// app — white through all of Christmas Time and Easter Time — and the
    /// day's own color on the days of the Triduum and on principal days: Palm
    /// Sunday, Pentecost, All Souls, the rose Sundays, and every solemnity.
    /// Views about one particular day — its card, banner, and calendar cell —
    /// resolve that day's own color themselves.
    ///
    /// - Parameter colorOverride: A color to theme with instead of today's.
    ///   Used only by the prototype's season preview, so testers can see every
    ///   season without waiting for the calendar to reach it.
    func liturgicalEnvironment(
        _ day: LiturgicalDay?,
        colorOverride: LiturgicalColor? = nil,
        occasionOverride: LiturgicalOccasion? = nil
    ) -> some View {
        environment(\.liturgicalDay, day)
            .environment(\.liturgicalOccasionOverride, occasionOverride)
            // The companions of the day's color: a previewed season's own, or
            // today's honored saint or feast, else the season's.
            .environment(
                \.liturgicalPalette,
                LiturgicalPalette.resolve(
                    occasion: occasionOverride ?? day?.occasion,
                    celebration: occasionOverride == nil ? day?.honoredCelebration : nil
                )
            )
            .environment(
                \.liturgicalTheme,
                (colorOverride ?? day?.themeColor).map(LiturgicalTheme.resolve) ?? .fallback
            )
    }
}

// MARK: - Seasonal colors

/// A color that takes its value from the liturgical theme in the environment.
///
/// `AndemosColors` exposes its seasonal tokens through this style, so every existing
/// use of `AndemosColors.accent` follows the season without each view having to read
/// the theme itself. Outside a `liturgicalEnvironment`, it resolves to the green
/// fallback — the brand forest.
nonisolated struct SeasonalColor: ShapeStyle, Hashable {
    enum Role: Hashable, Sendable {
        case accent
        case onAccent
        case emphasisSurface
        case onEmphasisSurface
        case wash
        case background
        case surface
        /// The accent of *today's celebration* — white for a memorial in
        /// Ordinary Time, red for a martyr — independent of the season's theme.
        case feastAccent
    }

    let role: Role

    func resolve(in environment: EnvironmentValues) -> Color.ResolvedHDR {
        let theme = environment.liturgicalTheme
        // A fixed accent chosen in Settings replaces only the accent and the
        // color drawn on it; pages and surfaces still wear the season.
        let fixed = environment.andemosAccent.palette
        let color = switch role {
        case .accent: fixed?.accent ?? theme.accent
        case .onAccent: fixed?.onAccent ?? theme.onAccent
        case .emphasisSurface: theme.emphasisSurface
        case .onEmphasisSurface: theme.onEmphasisSurface
        case .wash: theme.wash
        case .background: theme.background
        case .surface: theme.surface
        case .feastAccent: LiturgicalTheme.resolve(environment.liturgicalDay?.color ?? theme.color).accent
        }
        return color.resolveHDR(in: environment)
    }
}

extension LiturgicalDay {
    /// Whether today is kept as a celebration of its own — a memorial, feast, or
    /// solemnity — or wears a color other than its season's. Feast-colored
    /// components appear only then.
    nonisolated var hasFeastColor: Bool {
        color != themeColor || (rank >= .memorial && rank != .sunday)
    }
}

/// A small marker naming today's celebration in its own liturgical color, for
/// placing over the season's theme.
///
/// The dot carries the color; the text names it, so the meaning never rests on
/// color alone, and stays in `.secondary` for contrast against limestone.
nonisolated struct FeastMarker: View {
    let day: LiturgicalDay

    var body: some View {
        HStack(spacing: AndemosSpacing.small) {
            // The vestment color itself, so "Priests wear white" sits beside
            // a white dot, not the darker accent used for text.
            let vestment = LiturgicalTheme.resolve(day.color)
            Circle()
                .fill(vestment.vestment)
                .frame(width: 9, height: 9)
                .overlay {
                    Circle().strokeBorder(
                        vestment.vestmentNeedsOutline ? LiturgicalTheme.haloGold : AndemosColors.hairline,
                        lineWidth: vestment.vestmentNeedsOutline ? 1 : 0.5
                    )
                }
            Text("\(day.plainRankTitle) · \(day.color.vestmentPhrase)")
                .font(.andemos(.caption).weight(.semibold))
                .foregroundStyle(.secondary)
        }
        .padding(.horizontal, AndemosSpacing.medium)
        .padding(.vertical, AndemosSpacing.xSmall + 1)
        .background(
            LiturgicalTheme.resolve(day.color).wash,
            // A pill on one line; a soft card, not a blob, when large text
            // wraps it onto several.
            in: RoundedRectangle(cornerRadius: 13, style: .continuous)
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Today is a \(day.plainRankTitle). \(day.color.vestmentPhrase).")
    }
}

/// The Church's fasting and abstinence discipline for a day, where it has one.
///
/// Always shown with the fasting disclosure, so the law is never stated
/// without its exceptions.
nonisolated struct PenitentialObservanceNote: View {
    let day: LiturgicalDay

    var body: some View {
        if let observance = day.universalPenitentialObservance.title,
           let explanation = day.universalPenitentialObservance.explanation {
            let theme = LiturgicalTheme.resolve(day.color)
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Label(observance, systemImage: "circle.lefthalf.filled")
                    .font(.andemos(.subheadline).weight(.semibold))
                    .foregroundStyle(theme.accent)
                Text(explanation).andemosSupporting()
                Text(FastingGuidance.disclosure).andemosDisclosure()
            }
            .padding(AndemosSpacing.medium)
            .background(theme.wash, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
        }
    }
}
