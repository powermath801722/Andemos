//
//  SeasonalArtwork.swift
//  Andemos
//
//  A drawing of the season's own sign behind every screen: the Advent wreath,
//  lit one candle more each week; the star over the manger; vine and wheat;
//  the crown of thorns; palms; the chalice; the cross; the sealed tomb; the
//  empty tomb at sunrise; the dove and the tongues of fire.
//
//  Drawn in line, in the day's color, faint and in the upper corner, so body
//  text keeps its contrast. Decorative only — hidden from VoiceOver, which
//  hears the same signs described on the Colors page — and still under
//  Reduce Motion. Off in Settings › Liturgical calendar › Appearance.
//

import SwiftUI

extension EnvironmentValues {
    /// The occasion a season preview shows in place of today's.
    @Entry var liturgicalOccasionOverride: LiturgicalOccasion? = nil
}

extension LiturgicalOccasion {
    /// What the background drawing shows, for the Colors page and VoiceOver.
    var artworkDescription: String {
        switch self {
        case .advent: String(localized: "The Advent wreath: one more candle is lit each week, the third in rose.")
        case .gaudeteSunday: String(localized: "The Advent wreath with the rose candle lit: “Rejoice!”")
        case .christmasDay, .christmasSeason: String(localized: "The star over the stable, and the Holy Family at the manger.")
        case .ordinaryTime: String(localized: "Wheat and the vine: “I am the vine, you are the branches.”")
        case .ashWednesday: String(localized: "The crown of thorns, and the cross traced in ashes.")
        case .lent: String(localized: "The crown of thorns over the desert of the forty days.")
        case .laetareSunday: String(localized: "The crown of thorns with a rose in bloom: “Rejoice, Jerusalem!”", comment: "Accessibility description of the artwork for Laetare Sunday, the Fourth Sunday of Lent (rose vestments). Quotes the entrance antiphon, Isaiah 66:10.")
        case .palmSunday: String(localized: "Palm branches, for the Lord’s entry into Jerusalem.")
        case .holyThursday: String(localized: "The chalice and the host, for the Last Supper.")
        case .goodFriday: String(localized: "The cross on Calvary.")
        case .holySaturday: String(localized: "The tomb, sealed, under the quiet of Holy Saturday.")
        case .easterSunday, .easterSeason: String(localized: "The empty tomb at sunrise, the stone rolled away, and Easter lilies: Christ is risen.")
        case .pentecost: String(localized: "The Holy Spirit as a dove, and tongues of fire.")
        case .allSouls: String(localized: "Vigil candles beneath the cross, for the faithful departed.")
        case .solemnity: String(localized: "A crown of light, for a solemnity.")
        }
    }
}

/// The background drawing for the current occasion.
struct SeasonalArtwork: View {
    /// Settings › Liturgical calendar › Appearance. On unless turned off.
    static let settingKey = "appearance.showsSeasonalArtwork"

    private static let isUITesting = CommandLine.arguments.contains("-AndemosUITesting")

    let occasion: LiturgicalOccasion
    /// 1–4 in Advent: how many candles are lit.
    var adventWeek: Int = 1

    @Environment(\.liturgicalTheme) private var theme
    @Environment(\.andemosReduceMotion) private var reduceMotion
    @Environment(\.colorScheme) private var colorScheme

    private var hasFlames: Bool {
        switch occasion {
        case .advent, .gaudeteSunday, .christmasDay, .christmasSeason, .pentecost, .allSouls: true
        default: false
        }
    }

    var body: some View {
        Group {
            // Still under UI tests too: a drawing that redraws fifteen times a
            // second keeps the app from ever going idle, and XCTest waits for
            // idle before every tap — the run would crawl through Advent.
            if hasFlames && !reduceMotion && !Self.isUITesting {
                // Candles and fire move a little, as flames do; nothing else moves.
                TimelineView(.animation(minimumInterval: 1 / 15)) { context in
                    canvas(time: context.date.timeIntervalSinceReferenceDate)
                }
            } else {
                canvas(time: 0)
            }
        }
        .frame(width: 300, height: 300)
        .mask {
            LinearGradient(colors: [.black, .black, .clear], startPoint: .top, endPoint: .bottom)
        }
        .accessibilityHidden(true)
    }

    private func canvas(time: TimeInterval) -> some View {
        let ink = theme.accent.opacity(colorScheme == .dark ? 0.32 : 0.2)
        let flame = LiturgicalTheme.haloGold.opacity(colorScheme == .dark ? 0.55 : 0.45)
        let rose = LiturgicalTheme.resolve(.rose).accent.opacity(colorScheme == .dark ? 0.6 : 0.5)
        return Canvas { context, _ in
            var drawing = ArtworkPainter(context: context, ink: ink, flame: flame, rose: rose, time: time)
            switch occasion {
            case .advent: drawing.adventWreath(lit: min(max(adventWeek, 1), 4), christCandle: false)
            case .gaudeteSunday: drawing.adventWreath(lit: 3, christCandle: false)
            case .christmasDay, .christmasSeason: drawing.nativity()
            case .ordinaryTime: drawing.vineAndWheat()
            case .ashWednesday: drawing.crownOfThorns(rose: false, ashCross: true)
            case .lent: drawing.crownOfThorns(rose: false, ashCross: false)
            case .laetareSunday: drawing.crownOfThorns(rose: true, ashCross: false)
            case .palmSunday: drawing.palms()
            case .holyThursday: drawing.chaliceAndHost()
            case .goodFriday: drawing.calvary()
            case .holySaturday: drawing.sealedTomb()
            case .easterSunday, .easterSeason: drawing.emptyTomb()
            case .pentecost: drawing.doveAndFire()
            case .allSouls: drawing.vigilCandles()
            case .solemnity: drawing.crownOfLight()
            }
        }
    }
}

/// Line drawings on a 300 × 300 canvas.
private struct ArtworkPainter {
    let context: GraphicsContext
    let ink: Color
    let flame: Color
    let rose: Color
    let time: TimeInterval

    private func stroke(_ path: Path, _ width: CGFloat = 2) {
        context.stroke(path, with: .color(ink), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    private func fill(_ path: Path, _ color: Color? = nil) {
        context.fill(path, with: .color(color ?? ink))
    }

    /// A candle flame that flickers gently with time.
    private func flameShape(at point: CGPoint, height: CGFloat = 18, phase: Double = 0) {
        let flicker = 1 + 0.08 * sin(time * 6 + phase) + 0.04 * sin(time * 11 + phase * 2)
        let h = height * flicker
        var path = Path()
        path.move(to: CGPoint(x: point.x, y: point.y - h))
        path.addQuadCurve(to: CGPoint(x: point.x, y: point.y), control: CGPoint(x: point.x + h * 0.45, y: point.y - h * 0.35))
        path.addQuadCurve(to: CGPoint(x: point.x, y: point.y - h), control: CGPoint(x: point.x - h * 0.45, y: point.y - h * 0.35))
        fill(path, flame)
        // A soft glow.
        let glow = Path(ellipseIn: CGRect(x: point.x - h * 0.9, y: point.y - h * 1.3, width: h * 1.8, height: h * 1.8))
        context.fill(glow, with: .radialGradient(Gradient(colors: [flame.opacity(0.35), .clear]),
                                                 center: CGPoint(x: point.x, y: point.y - h * 0.4),
                                                 startRadius: 0, endRadius: h))
    }

    // MARK: Advent

    mutating func adventWreath(lit: Int, christCandle: Bool) {
        // Evergreen ring: leaves along an ellipse.
        let center = CGPoint(x: 160, y: 228)
        for index in 0..<36 {
            let angle = Double(index) / 36 * 2 * .pi
            let point = CGPoint(x: center.x + cos(angle) * 112, y: center.y + sin(angle) * 26)
            var leaf = Path(ellipseIn: CGRect(x: -9, y: -3.5, width: 18, height: 7))
            leaf = leaf.applying(CGAffineTransform(rotationAngle: angle + .pi / 2.6)).applying(CGAffineTransform(translationX: point.x, y: point.y))
            stroke(leaf, 1.4)
        }
        // Four candles: violet, violet, rose, violet.
        let candles: [(x: CGFloat, height: CGFloat)] = [(70, 92), (130, 100), (190, 96), (250, 88)]
        for (index, candle) in candles.enumerated() {
            let top = center.y - candle.height
            let body = Path(roundedRect: CGRect(x: candle.x - 9, y: top, width: 18, height: candle.height - 6), cornerRadius: 3)
            if index == 2 {
                // The rose candle, in rose — and banded, so it reads without color.
                context.stroke(body, with: .color(rose), style: StrokeStyle(lineWidth: 2.4, lineJoin: .round))
                for band in [18.0, 24.0] {
                    context.stroke(Path { $0.move(to: CGPoint(x: candle.x - 9, y: top + band)); $0.addLine(to: CGPoint(x: candle.x + 9, y: top + band)) },
                                   with: .color(rose), lineWidth: 1.4)
                }
            } else {
                stroke(body, 2)
            }
            stroke(Path { $0.move(to: CGPoint(x: candle.x, y: top)); $0.addLine(to: CGPoint(x: candle.x, y: top - 5)) }, 1.2)
            // One more each week, left to right: the third, rose, on Gaudete Sunday.
            if index < lit {
                flameShape(at: CGPoint(x: candle.x, y: top - 5), phase: Double(index))
            }
        }
        if christCandle {
            let body = Path(roundedRect: CGRect(x: 150, y: 110, width: 20, height: 112), cornerRadius: 3)
            stroke(body, 2.2)
            flameShape(at: CGPoint(x: 160, y: 105), height: 22, phase: 9)
        }
    }

    // MARK: Christmas

    mutating func nativity() {
        // The star, with rays falling on the stable.
        let star = CGPoint(x: 236, y: 46)
        var starPath = Path()
        for index in 0..<16 {
            let radius: CGFloat = index.isMultiple(of: 2) ? (index % 4 == 0 ? 22 : 12) : 4
            let angle = Double(index) / 16 * 2 * .pi - .pi / 2
            let point = CGPoint(x: star.x + cos(angle) * radius, y: star.y + sin(angle) * radius)
            index == 0 ? starPath.move(to: point) : starPath.addLine(to: point)
        }
        starPath.closeSubpath()
        fill(starPath, flame)
        for offset in stride(from: -26.0, through: 26.0, by: 13.0) {
            stroke(Path { $0.move(to: CGPoint(x: star.x, y: star.y + 26)); $0.addLine(to: CGPoint(x: 160 + offset * 2.2, y: 150)) }, 0.8)
        }
        // The stable.
        var stable = Path()
        stable.move(to: CGPoint(x: 70, y: 150))
        stable.addLine(to: CGPoint(x: 160, y: 104))
        stable.addLine(to: CGPoint(x: 250, y: 150))
        stable.move(to: CGPoint(x: 86, y: 142)); stable.addLine(to: CGPoint(x: 86, y: 252))
        stable.move(to: CGPoint(x: 234, y: 142)); stable.addLine(to: CGPoint(x: 234, y: 252))
        stable.move(to: CGPoint(x: 60, y: 252)); stable.addLine(to: CGPoint(x: 260, y: 252))
        stroke(stable, 2.2)
        // The manger and the Child, with a halo.
        var manger = Path()
        manger.move(to: CGPoint(x: 134, y: 228)); manger.addLine(to: CGPoint(x: 186, y: 228))
        manger.addLine(to: CGPoint(x: 178, y: 244)); manger.addLine(to: CGPoint(x: 142, y: 244)); manger.closeSubpath()
        manger.move(to: CGPoint(x: 142, y: 244)); manger.addLine(to: CGPoint(x: 136, y: 252))
        manger.move(to: CGPoint(x: 178, y: 244)); manger.addLine(to: CGPoint(x: 184, y: 252))
        stroke(manger, 2)
        stroke(Path(ellipseIn: CGRect(x: 146, y: 214, width: 28, height: 14)), 1.6)
        context.fill(Path(ellipseIn: CGRect(x: 140, y: 196, width: 40, height: 40)),
                     with: .radialGradient(Gradient(colors: [flame.opacity(0.5), .clear]), center: CGPoint(x: 160, y: 218), startRadius: 0, endRadius: 22))
        // Mary, kneeling, and Joseph, standing.
        stroke(Path(ellipseIn: CGRect(x: 108, y: 196, width: 14, height: 14)), 1.8)
        stroke(Path { p in p.move(to: CGPoint(x: 104, y: 252)); p.addQuadCurve(to: CGPoint(x: 115, y: 212), control: CGPoint(x: 100, y: 222)); p.addQuadCurve(to: CGPoint(x: 128, y: 252), control: CGPoint(x: 132, y: 224)) }, 1.8)
        stroke(Path(ellipseIn: CGRect(x: 199, y: 176, width: 14, height: 14)), 1.8)
        stroke(Path { p in p.move(to: CGPoint(x: 194, y: 252)); p.addLine(to: CGPoint(x: 199, y: 194)); p.addLine(to: CGPoint(x: 213, y: 194)); p.addLine(to: CGPoint(x: 218, y: 252)) }, 1.8)
        stroke(Path { p in p.move(to: CGPoint(x: 222, y: 252)); p.addLine(to: CGPoint(x: 224, y: 184)) }, 1.4)
    }

    // MARK: Ordinary Time

    mutating func vineAndWheat() {
        // Three stalks of wheat.
        for (index, base) in [CGPoint(x: 190, y: 270), CGPoint(x: 214, y: 272), CGPoint(x: 238, y: 270)].enumerated() {
            let lean = CGFloat(index - 1) * 18
            let top = CGPoint(x: base.x + lean, y: 96 + CGFloat(index % 2) * 14)
            stroke(Path { p in p.move(to: base); p.addQuadCurve(to: top, control: CGPoint(x: base.x + lean * 0.2, y: 180)) }, 1.6)
            for grain in 0..<7 {
                let t = CGFloat(grain) / 7
                let point = CGPoint(x: top.x - lean * 0.08 * t, y: top.y + 8 + t * 54)
                for side in [-1.0, 1.0] {
                    var kernel = Path(ellipseIn: CGRect(x: -3.5, y: -7, width: 7, height: 14))
                    kernel = kernel.applying(CGAffineTransform(rotationAngle: side * 0.5)).applying(CGAffineTransform(translationX: point.x + side * 5, y: point.y))
                    stroke(kernel, 1.2)
                }
            }
        }
        // The vine, with leaves and a cluster of grapes.
        var vine = Path()
        vine.move(to: CGPoint(x: 300, y: 40))
        vine.addCurve(to: CGPoint(x: 80, y: 120), control1: CGPoint(x: 220, y: 10), control2: CGPoint(x: 150, y: 150))
        vine.addQuadCurve(to: CGPoint(x: 40, y: 70), control: CGPoint(x: 30, y: 110))
        stroke(vine, 2)
        for (point, angle) in [(CGPoint(x: 236, y: 30), 0.4), (CGPoint(x: 160, y: 86), -0.6), (CGPoint(x: 104, y: 120), 0.9)] {
            var leaf = Path()
            leaf.move(to: .zero)
            leaf.addQuadCurve(to: CGPoint(x: 0, y: 30), control: CGPoint(x: 20, y: 10))
            leaf.addQuadCurve(to: .zero, control: CGPoint(x: -20, y: 10))
            stroke(leaf.applying(CGAffineTransform(rotationAngle: angle)).applying(CGAffineTransform(translationX: point.x, y: point.y)), 1.4)
        }
        for row in 0..<4 {
            for column in 0..<(4 - row) {
                let x = 116 + CGFloat(column) * 11 + CGFloat(row) * 5.5
                let y = 136 + CGFloat(row) * 10
                stroke(Path(ellipseIn: CGRect(x: x, y: y, width: 10, height: 10)), 1.3)
            }
        }
    }

    // MARK: Lent and Holy Week

    mutating func crownOfThorns(rose: Bool, ashCross: Bool) {
        let center = CGPoint(x: 168, y: 124)
        // Two interlaced branches.
        for tilt in [-0.12, 0.14] {
            var ring = Path(ellipseIn: CGRect(x: -96, y: -34, width: 192, height: 68))
            ring = ring.applying(CGAffineTransform(rotationAngle: tilt)).applying(CGAffineTransform(translationX: center.x, y: center.y))
            stroke(ring, 2.2)
        }
        // Thorns, outward.
        for index in 0..<30 {
            let angle = Double(index) / 30 * 2 * .pi
            let base = CGPoint(x: center.x + cos(angle) * 96, y: center.y + sin(angle) * 34)
            let tip = CGPoint(x: center.x + cos(angle + 0.06) * 112, y: center.y + sin(angle + 0.06) * 46)
            stroke(Path { $0.move(to: base); $0.addLine(to: tip) }, 1.4)
        }
        // The desert of the forty days.
        var dunes = Path()
        dunes.move(to: CGPoint(x: 0, y: 252))
        dunes.addQuadCurve(to: CGPoint(x: 140, y: 238), control: CGPoint(x: 70, y: 220))
        dunes.addQuadCurve(to: CGPoint(x: 300, y: 246), control: CGPoint(x: 230, y: 262))
        stroke(dunes, 1.6)
        if rose {
            // A rose in bloom on the crown — Laetare.
            let bloom = CGPoint(x: 80, y: 150)
            for petal in 0..<5 {
                let angle = Double(petal) / 5 * 2 * .pi
                stroke(Path(ellipseIn: CGRect(x: bloom.x + cos(angle) * 8 - 8, y: bloom.y + sin(angle) * 8 - 8, width: 16, height: 16)), 1.4)
            }
            fill(Path(ellipseIn: CGRect(x: bloom.x - 4, y: bloom.y - 4, width: 8, height: 8)), flame)
        }
        if ashCross {
            var cross = Path()
            cross.move(to: CGPoint(x: 168, y: 104)); cross.addLine(to: CGPoint(x: 168, y: 146))
            cross.move(to: CGPoint(x: 154, y: 118)); cross.addLine(to: CGPoint(x: 182, y: 118))
            stroke(cross, 5)
        }
    }

    mutating func palms() {
        for (base, angle) in [(CGPoint(x: 120, y: 280), -0.55), (CGPoint(x: 210, y: 284), 0.35)] {
            var frond = Path()
            frond.move(to: .zero)
            frond.addQuadCurve(to: CGPoint(x: 0, y: -230), control: CGPoint(x: 40, y: -120))
            for leaflet in 1..<16 {
                let t = CGFloat(leaflet) / 16
                let y = -230 * t
                let x = 40 * 2 * t * (1 - t) * 0.9
                let length = 34 * (1 - t * 0.6)
                frond.move(to: CGPoint(x: x, y: y)); frond.addLine(to: CGPoint(x: x - length, y: y + length * 0.55))
                frond.move(to: CGPoint(x: x, y: y)); frond.addLine(to: CGPoint(x: x + length, y: y + length * 0.35))
            }
            stroke(frond.applying(CGAffineTransform(rotationAngle: angle)).applying(CGAffineTransform(translationX: base.x, y: base.y)), 1.5)
        }
    }

    mutating func chaliceAndHost() {
        // The host, with rays.
        let host = CGPoint(x: 168, y: 70)
        stroke(Path(ellipseIn: CGRect(x: host.x - 26, y: host.y - 26, width: 52, height: 52)), 2)
        stroke(Path { p in p.move(to: CGPoint(x: host.x, y: host.y - 14)); p.addLine(to: CGPoint(x: host.x, y: host.y + 14)); p.move(to: CGPoint(x: host.x - 10, y: host.y - 4)); p.addLine(to: CGPoint(x: host.x + 10, y: host.y - 4)) }, 1.6)
        for index in 0..<16 {
            let angle = Double(index) / 16 * 2 * .pi
            stroke(Path { $0.move(to: CGPoint(x: host.x + cos(angle) * 34, y: host.y + sin(angle) * 34)); $0.addLine(to: CGPoint(x: host.x + cos(angle) * 52, y: host.y + sin(angle) * 52)) }, 1)
        }
        // The chalice.
        var cup = Path()
        cup.move(to: CGPoint(x: 124, y: 120))
        cup.addLine(to: CGPoint(x: 212, y: 120))
        cup.addQuadCurve(to: CGPoint(x: 176, y: 182), control: CGPoint(x: 210, y: 172))
        cup.addLine(to: CGPoint(x: 172, y: 226))
        cup.addQuadCurve(to: CGPoint(x: 206, y: 252), control: CGPoint(x: 200, y: 236))
        cup.addLine(to: CGPoint(x: 130, y: 252))
        cup.addQuadCurve(to: CGPoint(x: 164, y: 226), control: CGPoint(x: 136, y: 236))
        cup.addLine(to: CGPoint(x: 160, y: 182))
        cup.addQuadCurve(to: CGPoint(x: 124, y: 120), control: CGPoint(x: 126, y: 172))
        stroke(cup, 2.2)
        stroke(Path(ellipseIn: CGRect(x: 158, y: 196, width: 20, height: 10)), 1.4)
    }

    mutating func calvary() {
        var hill = Path()
        hill.move(to: CGPoint(x: 0, y: 270))
        hill.addQuadCurve(to: CGPoint(x: 300, y: 262), control: CGPoint(x: 160, y: 196))
        stroke(hill, 2)
        // The cross, and the two others, smaller.
        let crosses: [(x: CGFloat, base: CGFloat, height: CGFloat, width: CGFloat)] = [
            (168, 230, 200, 3.4), (100, 244, 120, 2), (236, 244, 120, 2)
        ]
        for cross in crosses {
            let arm = cross.height * 0.26
            let beam = cross.base - cross.height * 0.74
            var path = Path()
            path.move(to: CGPoint(x: cross.x, y: cross.base))
            path.addLine(to: CGPoint(x: cross.x, y: cross.base - cross.height))
            path.move(to: CGPoint(x: cross.x - arm, y: beam))
            path.addLine(to: CGPoint(x: cross.x + arm, y: beam))
            stroke(path, cross.width)
        }
        // The title above the cross: INRI.
        stroke(Path(roundedRect: CGRect(x: 154, y: 36, width: 28, height: 12), cornerRadius: 2), 1.2)
    }

    mutating func sealedTomb() {
        var rock = Path()
        rock.move(to: CGPoint(x: 40, y: 262))
        rock.addQuadCurve(to: CGPoint(x: 290, y: 262), control: CGPoint(x: 170, y: 60))
        stroke(rock, 2.2)
        stroke(Path(ellipseIn: CGRect(x: 124, y: 170, width: 92, height: 92)), 2.4)
        stroke(Path(ellipseIn: CGRect(x: 140, y: 186, width: 60, height: 60)), 1)
        // A thin moon: the long night of waiting.
        var moon = Path()
        moon.addArc(center: CGPoint(x: 70, y: 60), radius: 18, startAngle: .degrees(60), endAngle: .degrees(300), clockwise: false)
        moon.addArc(center: CGPoint(x: 78, y: 60), radius: 14, startAngle: .degrees(290), endAngle: .degrees(70), clockwise: true)
        stroke(moon, 1.4)
    }

    mutating func emptyTomb() {
        // The rising sun, behind the tomb.
        let sun = CGPoint(x: 176, y: 150)
        context.fill(Path(ellipseIn: CGRect(x: sun.x - 120, y: sun.y - 120, width: 240, height: 240)),
                     with: .radialGradient(Gradient(colors: [flame.opacity(0.55), .clear]), center: sun, startRadius: 0, endRadius: 120))
        for index in 0..<18 {
            let angle = Double(index) / 18 * .pi + .pi
            stroke(Path { $0.move(to: CGPoint(x: sun.x + cos(angle) * 58, y: sun.y + sin(angle) * 58)); $0.addLine(to: CGPoint(x: sun.x + cos(angle) * 110, y: sun.y + sin(angle) * 110)) }, 1.2)
        }
        // The tomb, open.
        var rock = Path()
        rock.move(to: CGPoint(x: 70, y: 262))
        rock.addQuadCurve(to: CGPoint(x: 290, y: 262), control: CGPoint(x: 180, y: 96))
        stroke(rock, 2.2)
        var doorway = Path()
        doorway.move(to: CGPoint(x: 150, y: 262))
        doorway.addLine(to: CGPoint(x: 150, y: 214))
        doorway.addQuadCurve(to: CGPoint(x: 206, y: 214), control: CGPoint(x: 178, y: 184))
        doorway.addLine(to: CGPoint(x: 206, y: 262))
        stroke(doorway, 2)
        // The stone, rolled away.
        stroke(Path(ellipseIn: CGRect(x: 214, y: 214, width: 50, height: 50)), 2.2)
        // Easter lilies.
        for (base, lean) in [(CGPoint(x: 70, y: 280), -0.2), (CGPoint(x: 96, y: 284), 0.15)] {
            let top = CGPoint(x: base.x + CGFloat(lean) * 60, y: base.y - 96)
            stroke(Path { $0.move(to: base); $0.addQuadCurve(to: top, control: CGPoint(x: base.x, y: base.y - 50)) }, 1.4)
            var trumpet = Path()
            trumpet.move(to: top)
            trumpet.addLine(to: CGPoint(x: top.x - 14, y: top.y - 26))
            trumpet.addQuadCurve(to: CGPoint(x: top.x + 14, y: top.y - 26), control: CGPoint(x: top.x, y: top.y - 18))
            trumpet.closeSubpath()
            stroke(trumpet, 1.5)
        }
    }

    // MARK: Pentecost and other days

    mutating func doveAndFire() {
        // The dove, descending.
        var dove = Path()
        dove.move(to: CGPoint(x: 168, y: 104))
        dove.addQuadCurve(to: CGPoint(x: 92, y: 40), control: CGPoint(x: 120, y: 100))
        dove.addQuadCurve(to: CGPoint(x: 156, y: 82), control: CGPoint(x: 130, y: 62))
        dove.addQuadCurve(to: CGPoint(x: 244, y: 40), control: CGPoint(x: 200, y: 62))
        dove.addQuadCurve(to: CGPoint(x: 178, y: 104), control: CGPoint(x: 220, y: 100))
        dove.addQuadCurve(to: CGPoint(x: 168, y: 134), control: CGPoint(x: 186, y: 124))
        dove.addQuadCurve(to: CGPoint(x: 168, y: 104), control: CGPoint(x: 156, y: 120))
        stroke(dove, 2)
        stroke(Path(ellipseIn: CGRect(x: 163, y: 128, width: 10, height: 10)), 1.4)
        // Tongues of fire, as upon the Apostles.
        for (index, x) in [80.0, 124, 168, 212, 256].enumerated() {
            flameShape(at: CGPoint(x: x, y: 220 - Double(index % 2) * 14), height: 26, phase: Double(index) * 1.7)
        }
        for index in 0..<12 {
            let angle = Double(index) / 12 * .pi * 0.7 + .pi * 0.15
            stroke(Path { $0.move(to: CGPoint(x: 168 + cos(angle) * 40, y: 120 + sin(angle) * 40)); $0.addLine(to: CGPoint(x: 168 + cos(angle) * 70, y: 120 + sin(angle) * 70)) }, 0.8)
        }
    }

    mutating func vigilCandles() {
        var cross = Path()
        cross.move(to: CGPoint(x: 176, y: 40)); cross.addLine(to: CGPoint(x: 176, y: 160))
        cross.move(to: CGPoint(x: 146, y: 74)); cross.addLine(to: CGPoint(x: 206, y: 74))
        stroke(cross, 2.4)
        for (index, x) in [110.0, 176, 242].enumerated() {
            let glass = Path(roundedRect: CGRect(x: x - 18, y: 206, width: 36, height: 50), cornerRadius: 6)
            stroke(glass, 2)
            flameShape(at: CGPoint(x: x, y: 228), height: 16, phase: Double(index) * 2.3)
        }
    }

    mutating func crownOfLight() {
        let center = CGPoint(x: 176, y: 118)
        stroke(Path(ellipseIn: CGRect(x: center.x - 54, y: center.y - 54, width: 108, height: 108)), 2)
        stroke(Path(ellipseIn: CGRect(x: center.x - 70, y: center.y - 70, width: 140, height: 140)), 1)
        for index in 0..<24 {
            let angle = Double(index) / 24 * 2 * .pi
            let inner: Double = 78, outer: Double = index.isMultiple(of: 2) ? 118 : 100
            stroke(Path { $0.move(to: CGPoint(x: center.x + cos(angle) * inner, y: center.y + sin(angle) * inner)); $0.addLine(to: CGPoint(x: center.x + cos(angle) * outer, y: center.y + sin(angle) * outer)) }, 1.2)
        }
    }
}

#Preview("Every season") {
    ScrollView {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 160))]) {
            ForEach(LiturgicalOccasion.allCases) { occasion in
                VStack {
                    SeasonalArtwork(occasion: occasion, adventWeek: 2)
                        .scaleEffect(0.5)
                        .frame(width: 150, height: 150)
                    Text(occasion.title).font(.andemos(.caption))
                }
                .background(LiturgicalTheme.resolve(occasion.color).background)
                .environment(\.liturgicalTheme, LiturgicalTheme.resolve(occasion.color))
            }
        }
    }
}
