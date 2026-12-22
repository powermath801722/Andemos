//
//  SeasonalBackdrop.swift
//  Andemos
//
//  The season, felt across the whole page rather than only in a drawing at
//  its top: a soft glow of the season's color and gold across the head of the
//  page, and beneath it a faint repeating pattern, like the damask of a
//  vestment or the stencilling of a church wall —
//  - eight-pointed stars in Advent, waiting for the light;
//  - stars and their glints through Christmas Time;
//  - small crosses through Lent and the Passion;
//  - palm fronds on Palm Sunday, hosts on Holy Thursday;
//  - lilies through Easter Time;
//  - tongues of fire at Pentecost;
//  - quatrefoils, the window tracery of Gothic churches, in Ordinary Time;
//  - crowns of light on solemnities.
//
//  Words come first. The pattern is under a tenth of ink at most, fades out
//  before the lower part of the page where most reading happens, and is left
//  out altogether under Increase Contrast or Reduce Transparency.
//

import SwiftUI

struct SeasonalBackdrop: View {
    let occasion: LiturgicalOccasion?
    /// A celebration the page is about; its companions replace today's.
    var honoring: Celebration? = nil

    @Environment(\.liturgicalTheme) private var theme
    @Environment(\.liturgicalPalette) private var todaysPalette
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.colorSchemeContrast) private var contrast
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    /// The glow and pattern step aside for readers who asked for plainer screens.
    private var isPlain: Bool { contrast == .increased || reduceTransparency }

    var body: some View {
        if !isPlain {
            ZStack(alignment: .top) {
                glow
                if let occasion {
                    SeasonalPattern(motif: SeasonalMotif(occasion), inks: patternInks(for: occasion))
                        .mask {
                            // Strongest at the head of the page, gone by its
                            // middle, so the body of the text sits on plain color.
                            LinearGradient(
                                stops: [.init(color: .black, location: 0), .init(color: .black.opacity(0.55), location: 0.3), .init(color: .clear, location: 0.62)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        }
                }
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }

    /// The companions of the page's color: the honored celebration's, or today's.
    private var palette: LiturgicalPalette {
        honoring.flatMap(LiturgicalPalette.forCelebration) ?? todaysPalette
    }

    /// A soft wash of the season's color and its companions across the head
    /// of the page — in Advent, violet with midnight and candle gold; for a
    /// martyr, crimson with the palm's green — uneven like light through a
    /// window, and fading to nothing well before the text below.
    private var glow: some View {
        let strength = colorScheme == .dark ? 1.25 : 1.0
        let accent = theme.accent
        let first = palette.primary
        let second = palette.secondary
        let third = palette.tertiary
        return MeshGradient(
            width: 3,
            height: 4,
            points: [
                [0, 0], [0.5, 0], [1, 0],
                [0, 0.2], [0.58, 0.16], [1, 0.24],
                [0, 0.46], [0.42, 0.42], [1, 0.5],
                [0, 1], [0.5, 1], [1, 1]
            ],
            colors: [
                first.opacity(0.20 * strength), second.opacity(0.14 * strength), accent.opacity(0.20 * strength),
                second.opacity(0.10 * strength), third.opacity(0.12 * strength), first.opacity(0.12 * strength),
                third.opacity(0.04 * strength), first.opacity(0.04 * strength), second.opacity(0.05 * strength),
                .clear, .clear, .clear
            ]
        )
        .frame(height: 600)
        .frame(maxHeight: .infinity, alignment: .top)
    }

    /// Gold for the feasts of light, the season's color the rest of the year,
    /// with every other row in its first companion, as damask is woven in two.
    private func patternInks(for occasion: LiturgicalOccasion) -> [Color] {
        // Faint enough that the page's darkest words keep their contrast,
        // visible enough to be felt.
        let opacity = colorScheme == .dark ? 0.09 : 0.08
        let companion = palette.secondary.opacity(opacity)
        switch occasion {
        case .christmasDay, .christmasSeason, .easterSunday, .easterSeason, .solemnity:
            return [LiturgicalTheme.haloGold.opacity(opacity * 1.2), companion]
        default:
            return [theme.accent.opacity(opacity), companion]
        }
    }
}

// MARK: - Motifs

enum SeasonalMotif: Equatable {
    case adventStar, christmasStar, cross, palm, host, lily, flame, quatrefoil, crown

    init(_ occasion: LiturgicalOccasion) {
        switch occasion {
        case .advent, .gaudeteSunday: self = .adventStar
        case .christmasDay, .christmasSeason: self = .christmasStar
        case .ashWednesday, .lent, .laetareSunday, .goodFriday, .holySaturday, .allSouls: self = .cross
        case .palmSunday: self = .palm
        case .holyThursday: self = .host
        case .easterSunday, .easterSeason: self = .lily
        case .pentecost: self = .flame
        case .ordinaryTime: self = .quatrefoil
        case .solemnity: self = .crown
        }
    }
}

/// The motif repeated across the page on a half-drop grid, as damask is woven.
struct SeasonalPattern: View {
    let motif: SeasonalMotif
    /// The inks, taken in turn row by row.
    let inks: [Color]

    init(motif: SeasonalMotif, inks: [Color]) {
        self.motif = motif
        self.inks = inks.isEmpty ? [.clear] : inks
    }

    init(motif: SeasonalMotif, ink: Color) {
        self.init(motif: motif, inks: [ink])
    }

    /// The distance between motifs.
    private let spacing: CGFloat = 46

    var body: some View {
        Canvas { context, size in
            var row = 0
            var y: CGFloat = spacing * 0.5
            while y < size.height + spacing {
                // Every other row shifts half a step, so the motifs interlock.
                var x: CGFloat = row.isMultiple(of: 2) ? spacing * 0.5 : spacing
                while x < size.width + spacing {
                    draw(motif, at: CGPoint(x: x, y: y), ink: inks[row % inks.count], in: context)
                    x += spacing
                }
                y += spacing * 0.866
                row += 1
            }
        }
        .accessibilityHidden(true)
    }

    private func draw(_ motif: SeasonalMotif, at c: CGPoint, ink: Color, in context: GraphicsContext) {
        let fill = GraphicsContext.Shading.color(ink)
        let line = StrokeStyle(lineWidth: 1.2, lineCap: .round, lineJoin: .round)
        switch motif {
        case .adventStar:
            context.fill(star(at: c, points: 8, outer: 6.5, inner: 2.6), with: fill)
        case .christmasStar:
            context.fill(star(at: c, points: 4, outer: 8, inner: 1.8), with: fill)
            context.fill(Path(ellipseIn: CGRect(x: c.x + 9, y: c.y - 10, width: 2.4, height: 2.4)), with: fill)
        case .cross:
            var path = Path()
            path.addRoundedRect(in: CGRect(x: c.x - 1.1, y: c.y - 7, width: 2.2, height: 14), cornerSize: CGSize(width: 1, height: 1))
            path.addRoundedRect(in: CGRect(x: c.x - 4.5, y: c.y - 3.6, width: 9, height: 2.2), cornerSize: CGSize(width: 1, height: 1))
            context.fill(path, with: fill)
        case .palm:
            var path = Path()
            path.move(to: CGPoint(x: c.x - 6, y: c.y + 7))
            path.addQuadCurve(to: CGPoint(x: c.x + 6, y: c.y - 7), control: CGPoint(x: c.x - 3, y: c.y - 3))
            for step in 1...4 {
                let t = CGFloat(step) / 5
                let base = CGPoint(x: c.x - 6 + 12 * t, y: c.y + 7 - 14 * t)
                path.move(to: base)
                path.addLine(to: CGPoint(x: base.x - 4, y: base.y - 1.5))
                path.move(to: base)
                path.addLine(to: CGPoint(x: base.x + 1.5, y: base.y + 4))
            }
            context.stroke(path, with: fill, style: line)
        case .host:
            context.stroke(Path(ellipseIn: CGRect(x: c.x - 6, y: c.y - 6, width: 12, height: 12)), with: fill, style: line)
            var cross = Path()
            cross.move(to: CGPoint(x: c.x, y: c.y - 3.5)); cross.addLine(to: CGPoint(x: c.x, y: c.y + 3.5))
            cross.move(to: CGPoint(x: c.x - 3.5, y: c.y)); cross.addLine(to: CGPoint(x: c.x + 3.5, y: c.y))
            context.stroke(cross, with: fill, style: line)
        case .lily:
            // Three petals and a stem: the Easter lily, after the fleur-de-lis.
            var path = Path()
            path.move(to: CGPoint(x: c.x, y: c.y + 2))
            path.addQuadCurve(to: CGPoint(x: c.x, y: c.y - 8), control: CGPoint(x: c.x + 4, y: c.y - 3))
            path.addQuadCurve(to: CGPoint(x: c.x, y: c.y + 2), control: CGPoint(x: c.x - 4, y: c.y - 3))
            path.move(to: CGPoint(x: c.x, y: c.y + 1))
            path.addQuadCurve(to: CGPoint(x: c.x - 7, y: c.y - 4), control: CGPoint(x: c.x - 6, y: c.y + 2))
            path.addQuadCurve(to: CGPoint(x: c.x, y: c.y + 1), control: CGPoint(x: c.x - 3, y: c.y - 3))
            path.move(to: CGPoint(x: c.x, y: c.y + 1))
            path.addQuadCurve(to: CGPoint(x: c.x + 7, y: c.y - 4), control: CGPoint(x: c.x + 6, y: c.y + 2))
            path.addQuadCurve(to: CGPoint(x: c.x, y: c.y + 1), control: CGPoint(x: c.x + 3, y: c.y - 3))
            context.fill(path, with: fill)
            var stem = Path()
            stem.move(to: CGPoint(x: c.x, y: c.y + 2)); stem.addLine(to: CGPoint(x: c.x, y: c.y + 8))
            context.stroke(stem, with: fill, style: line)
        case .flame:
            var path = Path()
            path.move(to: CGPoint(x: c.x, y: c.y - 8))
            path.addQuadCurve(to: CGPoint(x: c.x, y: c.y + 6), control: CGPoint(x: c.x + 7, y: c.y + 1))
            path.addQuadCurve(to: CGPoint(x: c.x, y: c.y - 8), control: CGPoint(x: c.x - 7, y: c.y + 1))
            context.fill(path, with: fill)
        case .quatrefoil:
            var path = Path()
            for (dx, dy) in [(0.0, -3.4), (3.4, 0.0), (0.0, 3.4), (-3.4, 0.0)] {
                path.addEllipse(in: CGRect(x: c.x + dx - 3.6, y: c.y + dy - 3.6, width: 7.2, height: 7.2))
            }
            context.stroke(path, with: fill, style: StrokeStyle(lineWidth: 1))
        case .crown:
            context.fill(star(at: c, points: 6, outer: 6, inner: 3), with: fill)
            context.stroke(Path(ellipseIn: CGRect(x: c.x - 9, y: c.y - 9, width: 18, height: 18)), with: fill, style: StrokeStyle(lineWidth: 0.8))
        }
    }

    private func star(at center: CGPoint, points: Int, outer: CGFloat, inner: CGFloat) -> Path {
        var path = Path()
        for index in 0..<(points * 2) {
            let radius = index.isMultiple(of: 2) ? outer : inner
            let angle = Double(index) * .pi / Double(points) - .pi / 2
            let point = CGPoint(x: center.x + CGFloat(cos(angle)) * radius, y: center.y + CGFloat(sin(angle)) * radius)
            if index == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        path.closeSubpath()
        return path
    }
}

#Preview("Every motif") {
    ScrollView {
        VStack(spacing: 0) {
            ForEach(LiturgicalOccasion.allCases) { occasion in
                ZStack {
                    Color(white: 0.97)
                    SeasonalPattern(motif: SeasonalMotif(occasion), ink: .black.opacity(0.35))
                    Text(occasion.title).font(.andemosSerif(.title3)).padding(6).background(.white)
                }
                .frame(height: 120)
            }
        }
    }
}
