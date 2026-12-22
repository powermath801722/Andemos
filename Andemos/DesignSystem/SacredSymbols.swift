//
//  SacredSymbols.swift
//  Andemos
//
//  Andemos's sacred visual language, drawn once and used everywhere:
//
//  - `SacredSymbol`: the Church's oldest signs — the cross, the Chi-Rho, the
//    IHS, the Marian monogram, the descending dove, and the keys of Peter —
//    drawn as single-weight strokes so they sit beside SF Symbols.
//  - `StainedGlass`: a soft mesh of a liturgical color with a lancet's lead
//    lines, for the surfaces that are about the day itself.
//  - `CandleGlow`: a warm halo of candlelight that breathes slowly, and is
//    still with Reduce Motion or under UI tests.
//  - `andemosSacredSurface(_:)`: the stained-glass card, with a gold edge on
//    solemnities — the Church's greatest days.
//
//  Reverent, never kitschy: one symbol at a time, faint enough to be felt
//  more than read, and always hidden from VoiceOver, since the words beside
//  it say what it means.
//

import SwiftUI

// MARK: - Symbols

/// A sign from the Church's tradition.
nonisolated enum SacredSymbol: String, CaseIterable, Sendable {
    /// The Latin cross.
    case cross
    /// ☧ — the first two letters of "Christ" in Greek.
    case chiRho
    /// The first letters of the Holy Name of Jesus in Greek, under a cross.
    case ihs
    /// The M of Mary beneath the cross, as on the Miraculous Medal.
    case marian
    /// The Holy Spirit, descending as a dove (Luke 3:22).
    case dove
    /// The keys of the kingdom given to Peter (Matthew 16:19).
    case keys
}

/// A sacred symbol's strokes, in a unit square scaled to the frame.
nonisolated struct SacredSymbolShape: Shape {
    let symbol: SacredSymbol

    func path(in rect: CGRect) -> Path {
        let side = min(rect.width, rect.height)
        let origin = CGPoint(x: rect.midX - side / 2, y: rect.midY - side / 2)
        func p(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: origin.x + x * side, y: origin.y + y * side)
        }

        var path = Path()
        func line(_ points: CGPoint...) {
            guard let first = points.first else { return }
            path.move(to: first)
            for point in points.dropFirst() { path.addLine(to: point) }
        }

        switch symbol {
        case .cross:
            line(p(0.5, 0.06), p(0.5, 0.94))
            line(p(0.26, 0.32), p(0.74, 0.32))

        case .chiRho:
            // Rho: the stem, with its bowl at the top.
            line(p(0.5, 0.94), p(0.5, 0.08), p(0.58, 0.08))
            path.addArc(center: p(0.58, 0.22), radius: 0.14 * side,
                        startAngle: .degrees(-90), endAngle: .degrees(90), clockwise: false)
            line(p(0.58, 0.36), p(0.5, 0.36))
            // Chi: the X across the stem.
            line(p(0.24, 0.42), p(0.76, 0.86))
            line(p(0.76, 0.42), p(0.24, 0.86))

        case .ihs:
            // A small cross standing on the H.
            line(p(0.45, 0.08), p(0.45, 0.4))
            line(p(0.37, 0.18), p(0.53, 0.18))
            // I
            line(p(0.14, 0.44), p(0.14, 0.9))
            // H
            line(p(0.34, 0.44), p(0.34, 0.9))
            line(p(0.56, 0.44), p(0.56, 0.9))
            line(p(0.34, 0.66), p(0.56, 0.66))
            // S
            path.move(to: p(0.88, 0.5))
            path.addCurve(to: p(0.7, 0.56), control1: p(0.84, 0.42), control2: p(0.7, 0.44))
            path.addCurve(to: p(0.86, 0.76), control1: p(0.7, 0.66), control2: p(0.86, 0.64))
            path.addCurve(to: p(0.68, 0.84), control1: p(0.86, 0.9), control2: p(0.7, 0.92))

        case .marian:
            // The cross on its bar, above the M.
            line(p(0.5, 0.06), p(0.5, 0.4))
            line(p(0.41, 0.17), p(0.59, 0.17))
            line(p(0.26, 0.4), p(0.74, 0.4))
            line(p(0.2, 0.92), p(0.2, 0.52), p(0.5, 0.82), p(0.8, 0.52), p(0.8, 0.92))

        case .dove:
            // Head down, wings raised, tail fanned above.
            path.addEllipse(in: CGRect(origin: p(0.45, 0.8), size: CGSize(width: 0.1 * side, height: 0.1 * side)))
            path.move(to: p(0.5, 0.8))
            path.addCurve(to: p(0.5, 0.34), control1: p(0.6, 0.66), control2: p(0.58, 0.44))
            path.addCurve(to: p(0.5, 0.8), control1: p(0.42, 0.44), control2: p(0.4, 0.66))
            line(p(0.5, 0.34), p(0.4, 0.12))
            line(p(0.5, 0.34), p(0.5, 0.1))
            line(p(0.5, 0.34), p(0.6, 0.12))
            path.move(to: p(0.45, 0.56))
            path.addCurve(to: p(0.08, 0.3), control1: p(0.3, 0.42), control2: p(0.14, 0.4))
            path.addCurve(to: p(0.44, 0.66), control1: p(0.16, 0.56), control2: p(0.32, 0.64))
            path.move(to: p(0.55, 0.56))
            path.addCurve(to: p(0.92, 0.3), control1: p(0.7, 0.42), control2: p(0.86, 0.4))
            path.addCurve(to: p(0.56, 0.66), control1: p(0.84, 0.56), control2: p(0.68, 0.64))

        case .keys:
            // Two keys crossed in saltire, their bows below.
            for (bow, tip) in [(p(0.22, 0.8), p(0.84, 0.16)), (p(0.78, 0.8), p(0.16, 0.16))] {
                let dx = tip.x - bow.x, dy = tip.y - bow.y
                let length = (dx * dx + dy * dy).squareRoot()
                let ux = dx / length, uy = dy / length
                let radius = 0.1 * side
                path.addEllipse(in: CGRect(x: bow.x - radius, y: bow.y - radius, width: radius * 2, height: radius * 2))
                line(CGPoint(x: bow.x + ux * radius, y: bow.y + uy * radius), tip)
                // The bit: two wards turned toward the outside.
                let outward: CGFloat = bow.x < origin.x + side / 2 ? 1 : -1
                let nx = -uy * outward, ny = ux * outward
                for back: CGFloat in [0.06, 0.15] {
                    let base = CGPoint(x: tip.x - ux * back * length, y: tip.y - uy * back * length)
                    line(base, CGPoint(x: base.x + nx * 0.09 * side, y: base.y + ny * 0.09 * side))
                }
            }
        }
        return path
    }
}

/// A sacred symbol drawn at the weight of an SF Symbol beside text of the
/// same style, scaling with Dynamic Type.
struct SacredMark: View {
    let symbol: SacredSymbol
    /// The side at the default text size; it grows and shrinks with the text.
    @ScaledMetric private var side: CGFloat

    init(_ symbol: SacredSymbol, size: CGFloat = 22, relativeTo style: Font.TextStyle = .title3) {
        self.symbol = symbol
        _side = ScaledMetric(wrappedValue: size, relativeTo: style)
    }

    var body: some View {
        SacredSymbolShape(symbol: symbol)
            .stroke(style: StrokeStyle(lineWidth: max(1.2, side * 0.075), lineCap: .round, lineJoin: .round))
            .frame(width: side, height: side)
            .accessibilityHidden(true)
    }
}

// MARK: - Stained glass

/// A pane of stained glass in one liturgical color: a soft mesh of its deep
/// and luminous tones, with the lead lines of a lancet window.
///
/// Light falls from the upper corner, as through a church's east window.
/// Behind text it stays dark enough for the text's own color to read.
struct StainedGlass: View {
    let color: LiturgicalColor
    /// Draws the lead lines of the window. Off for small panes.
    var showsLeading = true

    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        let theme = LiturgicalTheme.resolve(color)
        let deep = theme.emphasisSurface
        let glow = Self.glow(for: color)
        let lightness = colorScheme == .dark ? 0.24 : 0.34
        ZStack {
            MeshGradient(
                width: 3, height: 3,
                points: [
                    [0, 0], [0.55, 0], [1, 0],
                    [0, 0.45], [0.62, 0.38], [1, 0.52],
                    [0, 1], [0.45, 1], [1, 1]
                ],
                colors: [
                    deep, deep.mix(with: glow, by: lightness * 0.6), deep.mix(with: glow, by: lightness),
                    deep, deep.mix(with: glow, by: lightness * 0.45), deep.mix(with: glow, by: lightness * 0.7),
                    deep, deep, deep.mix(with: glow, by: lightness * 0.3)
                ]
            )
            if showsLeading {
                // Faint, and fading downward, so the words never read as
                // crossed out by the leading.
                LancetLeading()
                    .stroke(theme.onEmphasisSurface.opacity(0.05), lineWidth: 0.75)
                    .mask {
                        LinearGradient(colors: [.black.opacity(0.7), .black.opacity(0.3), .clear], startPoint: .top, endPoint: .bottom)
                    }
            }
        }
        .accessibilityHidden(true)
    }

    /// The color light takes passing through the glass: warm gold through
    /// green, violet, red, and rose; pale gold through white and gold.
    static func glow(for color: LiturgicalColor) -> Color {
        switch color {
        case .green: Color(red: 0.62, green: 0.78, blue: 0.48)
        case .violet: Color(red: 0.62, green: 0.46, blue: 0.82)
        case .red: Color(red: 0.92, green: 0.42, blue: 0.3)
        case .rose: Color(red: 0.96, green: 0.66, blue: 0.74)
        case .white, .gold: Color(red: 0.98, green: 0.9, blue: 0.68)
        case .black: Color(red: 0.6, green: 0.6, blue: 0.62)
        }
    }
}

/// The lead lines of a lancet window: two pointed arches and their quarries,
/// set in the pane's upper trailing corner.
nonisolated struct LancetLeading: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = min(rect.width * 0.3, 130)
        let height = min(rect.height * 0.6, width * 1.7)
        let frame = CGRect(x: rect.maxX - width - 20, y: rect.minY + 56, width: width, height: height)
        for lancet in 0..<2 {
            let w = frame.width / 2 - 4
            let x = frame.minX + CGFloat(lancet) * (w + 8)
            let spring = frame.minY + w * 0.9
            path.move(to: CGPoint(x: x, y: frame.maxY))
            path.addLine(to: CGPoint(x: x, y: spring))
            path.addQuadCurve(to: CGPoint(x: x + w / 2, y: frame.minY), control: CGPoint(x: x, y: frame.minY + w * 0.25))
            path.addQuadCurve(to: CGPoint(x: x + w, y: spring), control: CGPoint(x: x + w, y: frame.minY + w * 0.25))
            path.addLine(to: CGPoint(x: x + w, y: frame.maxY))
            // Quarries: the diagonal leading inside each light.
            var y = spring + 14
            while y < frame.maxY - 6 {
                path.move(to: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x + w, y: y + 10))
                y += 26
            }
        }
        return path
    }
}

// MARK: - Candlelight

/// The warm glow of a candle: a halo that breathes slowly around a small
/// flame. Still with Reduce Motion and under UI tests.
struct CandleGlow: View {
    var size: CGFloat = 44

    private static let isUITesting = CommandLine.arguments.contains("-AndemosUITesting")

    @Environment(\.andemosReduceMotion) private var reduceMotion

    var body: some View {
        let gold = LiturgicalTheme.haloGold
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [gold.opacity(0.55), gold.opacity(0.12), .clear],
                                     center: .center, startRadius: 0, endRadius: size * 0.75))
                .frame(width: size * 1.6, height: size * 1.6)
                .phaseAnimator(
                    reduceMotion || Self.isUITesting ? [1.0] : [0.92, 1.06],
                    content: { view, scale in view.scaleEffect(scale).opacity(scale) },
                    animation: { _ in .easeInOut(duration: 2.6) }
                )
            Image(systemName: "flame.fill")
                .font(.system(size: size * 0.42))
                .foregroundStyle(LinearGradient(colors: [Color(red: 1, green: 0.93, blue: 0.7), gold],
                                                 startPoint: .top, endPoint: .bottom))
                .symbolEffect(.breathe.plain, options: .speed(0.4), isActive: !reduceMotion && !Self.isUITesting)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

// MARK: - Sacred surface

extension LiturgicalDay {
    /// The Church's greatest days, marked in gold: solemnities, and the
    /// Feasts of the Lord that take a Sunday's place.
    nonisolated var isMarkedInGold: Bool {
        rank == .solemnity || rank == .feastOfTheLord
    }
}

extension View {
    /// The stained-glass card of something about the day: its color's
    /// glass, and — on the greatest days — a gold edge.
    func andemosSacredSurface(_ color: LiturgicalColor, gold: Bool = false, cornerRadius: CGFloat = AndemosRadius.xLarge) -> some View {
        let shape = RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
        return self
            .background { StainedGlass(color: color).clipShape(shape) }
            .overlay {
                shape.strokeBorder(
                    gold
                        ? AnyShapeStyle(LinearGradient(colors: [LiturgicalTheme.haloGold, LiturgicalTheme.haloGold.opacity(0.35), LiturgicalTheme.haloGold],
                                                       startPoint: .topLeading, endPoint: .bottomTrailing))
                        : AnyShapeStyle(Color.white.opacity(0.08)),
                    lineWidth: gold ? 1.5 : 1
                )
            }
    }
}

// MARK: - Motion

extension AndemosMotion {
    /// The house spring: settles quickly, with no bounce to speak of.
    static let spring = Animation.spring(response: 0.42, dampingFraction: 0.86)
}

/// Runs a change with the house spring, or at once with Reduce Motion.
@MainActor
func andemosSpring(reduceMotion: Bool, _ change: () -> Void) {
    if reduceMotion {
        change()
    } else {
        withAnimation(AndemosMotion.spring, change)
    }
}

#Preview("Sacred symbols") {
    VStack(spacing: 24) {
        HStack(spacing: 20) {
            ForEach(SacredSymbol.allCases, id: \.self) { symbol in
                SacredMark(symbol, size: 36)
            }
        }
        .foregroundStyle(LiturgicalTheme.haloGold)
        ForEach([LiturgicalColor.green, .violet, .white, .red], id: \.self) { color in
            Text(verbatim: "2nd Sunday of Advent")
                .font(.system(.title, design: .serif))
                .foregroundStyle(LiturgicalTheme.resolve(color).onEmphasisSurface)
                .padding(24)
                .frame(maxWidth: .infinity, minHeight: 110, alignment: .leading)
                .andemosSacredSurface(color, gold: color == .white)
        }
        CandleGlow()
    }
    .padding()
}
