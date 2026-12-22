//
//  RosaryBeads.swift
//  Andemos
//
//  The whole Rosary, drawn as the beads are held: the crucifix, the pendant
//  of one large and three small beads, the centerpiece, and five decades on
//  the loop. The bead being prayed glows gold and the light moves along as
//  the reader goes on; the beads already prayed are filled in.
//
//  Tap any bead to go to it. VoiceOver reads the place in the Rosary and
//  swipes up or down move bead by bead.
//

import SwiftUI

/// A place on the Rosary.
nonisolated enum RosaryBead: Hashable, Sendable {
    case crucifix
    /// The large bead above the crucifix, for the first Our Father.
    case pendantOurFather
    /// One of the three small beads for faith, hope, and charity (1–3).
    case pendantHailMary(Int)
    /// The centerpiece, where the loop meets the pendant.
    case centerpiece
    /// The large bead before a decade (1–5), where its mystery is announced.
    case decadeOurFather(Int)
    /// A Hail Mary of a decade.
    case hailMary(decade: Int, bead: Int)

    /// The bead a step of the Rosary is prayed on. The Glory Be and the
    /// Fatima Prayer are said on the chain after the last bead, so the light
    /// stays there.
    static func bead(for step: RosaryStep, isClosing: Bool) -> RosaryBead {
        switch (step.kind, step.decade) {
        case (.signOfTheCross, _), (.creed, _): .crucifix
        case (.ourFather, nil): .pendantOurFather
        case (.hailMary, nil): .pendantHailMary(step.beadNumber ?? 1)
        case (.gloryBe, nil), (.fatima, nil): isClosing ? .centerpiece : .pendantHailMary(3)
        case (.mystery, let decade?), (.ourFather, let decade?): .decadeOurFather(decade)
        case (.hailMary, let decade?): .hailMary(decade: decade, bead: step.beadNumber ?? 1)
        case (.gloryBe, let decade?), (.fatima, let decade?): .hailMary(decade: decade, bead: 10)
        case (.hailHolyQueen, _): .centerpiece
        case (.mystery, nil): .pendantOurFather
        }
    }

    var isLarge: Bool {
        switch self {
        case .pendantOurFather, .decadeOurFather: true
        default: false
        }
    }
}

/// The Rosary's beads, with the reader's place in gold.
struct RosaryChaplet: View {
    let steps: [RosaryStep]
    let index: Int
    let tint: Color
    /// Called with the step a tapped bead begins.
    let onSelect: (Int) -> Void
    /// Called by VoiceOver's adjustable action: +1 or -1.
    let onAdjust: (Int) -> Void
    let accessibilityValue: String

    @Environment(\.andemosReduceMotion) private var reduceMotion

    /// Every bead, with the first step prayed on it.
    private var firstSteps: [RosaryBead: Int] {
        var map: [RosaryBead: Int] = [:]
        for step in steps {
            let bead = bead(for: step)
            if map[bead] == nil { map[bead] = step.index }
        }
        return map
    }

    private func bead(for step: RosaryStep) -> RosaryBead {
        RosaryBead.bead(for: step, isClosing: step.index > steps.count / 2)
    }

    private var current: RosaryBead {
        bead(for: steps[min(max(index, 0), steps.count - 1)])
    }

    var body: some View {
        GeometryReader { proxy in
            let layout = ChapletLayout(size: proxy.size)
            let firsts = firstSteps
            let gold = LiturgicalTheme.haloGold
            ZStack {
                // The chain.
                Circle()
                    .stroke(tint.opacity(0.22), lineWidth: 1)
                    .frame(width: layout.radius * 2, height: layout.radius * 2)
                    .position(layout.center)
                Path { path in
                    path.move(to: layout.point(for: .centerpiece))
                    path.addLine(to: layout.point(for: .crucifix))
                }
                .stroke(tint.opacity(0.22), lineWidth: 1)

                // The light on the bead being prayed, moving with a spring.
                Circle()
                    .fill(RadialGradient(colors: [gold.opacity(0.55), gold.opacity(0)], center: .center, startRadius: 0, endRadius: layout.unit * 1.6))
                    .frame(width: layout.unit * 3.2, height: layout.unit * 3.2)
                    .position(layout.point(for: current))
                    .animation(reduceMotion ? nil : AndemosMotion.spring, value: current)

                ForEach(layout.beads, id: \.self) { bead in
                    let first = firsts[bead] ?? 0
                    let isCurrent = bead == current
                    let isPrayed = !isCurrent && first < index
                    beadView(bead, layout: layout, isCurrent: isCurrent, isPrayed: isPrayed)
                        .position(layout.point(for: bead))
                }
            }
            .contentShape(Rectangle())
            .gesture(
                SpatialTapGesture().onEnded { value in
                    if let bead = layout.nearestBead(to: value.location), let step = firsts[bead] {
                        onSelect(step)
                    }
                }
            )
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Rosary beads"))
        .accessibilityValue(Text(accessibilityValue))
        .accessibilityHint(Text("Swipe up or down to move from bead to bead."))
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: onAdjust(1)
            case .decrement: onAdjust(-1)
            @unknown default: break
            }
        }
    }

    @ViewBuilder
    private func beadView(_ bead: RosaryBead, layout: ChapletLayout, isCurrent: Bool, isPrayed: Bool) -> some View {
        let gold = LiturgicalTheme.haloGold
        switch bead {
        case .crucifix:
            SacredSymbolShape(symbol: .cross)
                .stroke(isCurrent ? gold : tint, style: StrokeStyle(lineWidth: layout.unit * 0.42, lineCap: .round))
                .frame(width: layout.unit * 3, height: layout.unit * 3)
        case .centerpiece:
            // A small oval medal.
            Ellipse()
                .fill(isCurrent ? gold : (isPrayed ? tint : tint.opacity(0.18)))
                .overlay { Ellipse().strokeBorder(gold.opacity(0.9), lineWidth: 1) }
                .frame(width: layout.unit * 1.5, height: layout.unit * 1.9)
        default:
            let diameter = layout.unit * (bead.isLarge ? 1.15 : 0.78) * (isCurrent ? 1.35 : 1)
            Circle()
                .fill(isCurrent ? AnyShapeStyle(gold) : (isPrayed ? AnyShapeStyle(tint) : AnyShapeStyle(tint.opacity(0.16))))
                .overlay {
                    Circle().strokeBorder(isPrayed || isCurrent ? Color.clear : tint.opacity(0.45), lineWidth: 0.75)
                }
                .frame(width: diameter, height: diameter)
                .animation(reduceMotion ? nil : AndemosMotion.spring, value: isCurrent)
        }
    }
}

/// Where each bead sits, for a given frame: the loop above, the pendant
/// hanging from the centerpiece below it.
private struct ChapletLayout {
    let size: CGSize

    /// The beads in order around the loop, starting after the centerpiece.
    static let loop: [RosaryBead] = {
        var beads: [RosaryBead] = []
        for decade in 1...5 {
            if decade > 1 { beads.append(.decadeOurFather(decade)) }
            for bead in 1...10 { beads.append(.hailMary(decade: decade, bead: bead)) }
        }
        return beads
    }()

    static let pendant: [RosaryBead] = [.decadeOurFather(1), .pendantHailMary(3), .pendantHailMary(2), .pendantHailMary(1), .pendantOurFather, .crucifix]

    var beads: [RosaryBead] { [.centerpiece] + Self.loop + Self.pendant }

    /// The scale every bead is drawn to.
    var unit: CGFloat { min(size.height / 32, size.width / 22) }

    var radius: CGFloat { unit * 8.6 }

    var center: CGPoint { CGPoint(x: size.width / 2, y: unit * 1.4 + radius) }

    func point(for bead: RosaryBead) -> CGPoint {
        if bead == .centerpiece {
            return CGPoint(x: center.x, y: center.y + radius)
        }
        if let offset = Self.pendant.firstIndex(of: bead) {
            let top = center.y + radius
            let step = unit * 1.75
            let extra: CGFloat = bead == .crucifix ? unit * 0.9 : 0
            return CGPoint(x: center.x, y: top + step * CGFloat(offset + 1) + extra)
        }
        guard let position = Self.loop.firstIndex(of: bead) else { return center }
        // Weighted spacing: large beads and the centerpiece take more room.
        let weights = Self.loop.map { $0.isLarge ? 1.7 : 1.0 }
        let gap = 1.6
        let total = weights.reduce(0, +) + gap * 2
        let before = weights[..<position].reduce(0, +) + weights[position] / 2 + gap
        // Clockwise from the bottom, up the left side first.
        let angle = Double.pi / 2 + (before / total) * 2 * Double.pi
        return CGPoint(x: center.x + radius * CGFloat(cos(angle)), y: center.y + radius * CGFloat(sin(angle)))
    }

    func nearestBead(to location: CGPoint) -> RosaryBead? {
        let candidates = beads.map { bead -> (RosaryBead, CGFloat) in
            let point = point(for: bead)
            return (bead, hypot(point.x - location.x, point.y - location.y))
        }
        guard let nearest = candidates.min(by: { $0.1 < $1.1 }), nearest.1 < max(22, unit * 2) else { return nil }
        return nearest.0
    }
}

/// A decade's window: its number in a rose window, in the set's colors.
struct MysteryRoseWindow: View {
    let set: RosaryMysterySet
    let decade: Int
    /// The pane's text color, for the number.
    let ink: Color
    @ScaledMetric(relativeTo: .largeTitle) private var side: CGFloat = 76

    var body: some View {
        let gold = LiturgicalTheme.haloGold
        ZStack {
            Circle().fill(StainedGlass.glow(for: set.liturgicalColor).opacity(0.25))
            // Tracery: the petals of a rose window.
            ForEach(0..<8, id: \.self) { petal in
                Capsule()
                    .stroke(gold.opacity(0.45), lineWidth: 1)
                    .frame(width: side * 0.22, height: side * 0.46)
                    .offset(y: -side * 0.22)
                    .rotationEffect(.degrees(Double(petal) * 45))
            }
            Circle().strokeBorder(gold.opacity(0.85), lineWidth: 1.5)
            Circle()
                .fill(ink.opacity(0.12))
                .frame(width: side * 0.46, height: side * 0.46)
            Text(decade, format: .number)
                .font(.system(.title, design: .serif).weight(.semibold))
                .foregroundStyle(ink)
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }
}

extension RosaryMysterySet {
    /// The pane a set's mysteries are shown on: the white of the Incarnation,
    /// the gold of the light of Christ, the violet of the Passion, and the
    /// white of the Resurrection.
    var liturgicalColor: LiturgicalColor {
        switch self {
        case .joyful: .white
        case .luminous: .gold
        case .sorrowful: .violet
        case .glorious: .white
        }
    }

    /// The sign of the set: Mary's monogram for the Incarnation, the Holy
    /// Name for Christ's public life, the cross for the Passion, the dove
    /// for the Resurrection and Pentecost.
    var sacredSymbol: SacredSymbol {
        switch self {
        case .joyful: .marian
        case .luminous: .ihs
        case .sorrowful: .cross
        case .glorious: .dove
        }
    }
}

#Preview("Rosary beads") {
    @Previewable @State var index = 20
    let steps = RosaryGuide.steps(for: .joyful)
    RosaryChaplet(steps: steps, index: index, tint: .purple, onSelect: { index = $0 }, onAdjust: { index += $0 }, accessibilityValue: "")
        .frame(height: 300)
        .padding()
}
