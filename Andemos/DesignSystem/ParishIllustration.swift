//
//  ParishIllustration.swift
//  Andemos
//
//  The signature illustration: five recognizable landmarks of a parish.
//
//  Its states reflect *real community activity only*. Nothing here grows, brightens,
//  or levels up because the user accumulated Virtue Points — that would imply a
//  causal relationship between private prayer and a town's progression
//  (Charter, Principle 1).
//

import SwiftUI

/// What is actually happening around the parish right now.
///
/// Every field corresponds to a verifiable community fact, not to personal activity.
nonisolated struct ParishActivity: Equatable, Sendable {
    /// A parish event is under way, so the hall windows are lit.
    var eventInProgress: Bool = false
    /// A volunteer event has been scheduled.
    var volunteerEventScheduled: Bool = false
    /// The food pantry has an open need.
    var pantryHasOpenNeed: Bool = false
    /// A funding request reached its goal recently.
    var requestRecentlyFulfilled: Bool = false

    static let quiet = ParishActivity()

    var isQuiet: Bool { self == .quiet }

    /// Describes the scene for VoiceOver. Built from state, so the spoken
    /// description never contradicts what a sighted reader sees.
    var accessibilityDescription: String {
        var phrases = [
            "An illustration of a parish: the church and bell tower, the parish hall, a formation building, a courtyard, and a garden."
        ]
        if eventInProgress {
            phrases.append("The parish hall is lit — an event is under way.")
        }
        if volunteerEventScheduled {
            phrases.append("A volunteer event is scheduled.")
        }
        if pantryHasOpenNeed {
            phrases.append("The food pantry has an open need.")
        }
        if requestRecentlyFulfilled {
            phrases.append("A funding request was recently fulfilled.")
        }
        if isQuiet {
            phrases.append("Nothing is scheduled at the moment.")
        }
        return phrases.joined(separator: " ")
    }
}

/// An off-axis architectural composition of the parish.
///
/// Drawn procedurally so the starter app ships with original artwork rather than a
/// placeholder. Replace with commissioned vector artwork in `Assets.xcassets` when
/// it is ready; the state interface stays the same.
struct ParishIllustration: View {
    var activity: ParishActivity = .quiet
    /// The day, so the parish dresses for the season: a banner in the day's
    /// color, the Advent wreath, the Christmas star, the Lenten veil, Easter lilies.
    var liturgicalDay: LiturgicalDay?
    /// When set, the scene shows the reader's own recorded period instead of
    /// community facts. A different way to see participation — never a reward,
    /// never a level, and never mistaken for what the parish is doing.
    var participation: ParishParticipation?
    /// When set, the community markers are real buttons that take the reader
    /// to what they mark. Without it they stay decorative.
    var onSelectMarker: ((ParishActivityMarker) -> Void)? = nil

    @Environment(\.andemosReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size

            ZStack(alignment: .topLeading) {
                sky
                ground(size)
                formationBuilding(size)
                parishHall(size)
                church(size)
                courtyard(size)
                garden(size)
                seasonal(size)
                if let participation {
                    participationLayer(participation, size: size)
                } else {
                    markers(size)
                }
            }
            .frame(width: size.width, height: size.height)
            .clipped()
        }
        .animation(
            reduceMotion ? nil : .easeInOut(duration: AndemosMotion.parishStateChange),
            value: activity
        )
        .animation(
            reduceMotion ? nil : .easeInOut(duration: AndemosMotion.parishStateChange),
            value: participation
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        var text = participation?.accessibilityDescription ?? activity.accessibilityDescription
        if let liturgicalDay {
            text += " Dressed for \(liturgicalDay.season.title), in \(liturgicalDay.color.title.lowercased())."
        }
        return text
    }

    // MARK: - Scene

    private var sky: some View {
        LinearGradient(
            colors: [AndemosColors.Illustration.skyTop, AndemosColors.Illustration.skyBottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .overlay {
            // The season is felt, not shouted: a faint wash of the day's color.
            if let liturgicalDay {
                LiturgicalTheme.resolve(liturgicalDay.color).accent.opacity(seasonalWashOpacity)
            }
        }
    }

    private var seasonalWashOpacity: Double {
        switch liturgicalDay?.season {
        case .advent, .lent: 0.10
        case .paschalTriduum: 0.14
        case .christmas, .easter: 0.06
        default: 0.03
        }
    }

    private func ground(_ size: CGSize) -> some View {
        GroundPlane(horizon: 0.64)
            .fill(AndemosColors.Illustration.ground)
            .frame(width: size.width, height: size.height)
    }

    /// Landmark 1 — the church, the visual anchor. Placed left of center and
    /// slightly high, so the composition reads as a drawing rather than a dashboard.
    private func church(_ size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            // Nave.
            Rectangle()
                .fill(AndemosColors.Illustration.stone)
                .frame(width: size.width * 0.26, height: size.height * 0.30)
                .overlay(alignment: .center) {
                    ArchedOpening()
                        .fill(AndemosColors.Illustration.timber.opacity(0.75))
                        .frame(width: size.width * 0.05, height: size.height * 0.15)
                        .offset(y: size.height * 0.07)
                }
                .position(x: size.width * 0.33, y: size.height * 0.55)

            // Nave roof.
            Triangle()
                .fill(AndemosColors.Illustration.roof)
                .frame(width: size.width * 0.29, height: size.height * 0.12)
                .position(x: size.width * 0.33, y: size.height * 0.34)

            // Bell tower.
            Rectangle()
                .fill(AndemosColors.Illustration.stone)
                .frame(width: size.width * 0.10, height: size.height * 0.44)
                .overlay(alignment: .top) {
                    ArchedOpening()
                        .fill(AndemosColors.Illustration.timber.opacity(0.6))
                        .frame(width: size.width * 0.04, height: size.height * 0.07)
                        .offset(y: size.height * 0.05)
                }
                .position(x: size.width * 0.17, y: size.height * 0.48)

            // Spire.
            Triangle()
                .fill(AndemosColors.Illustration.roof)
                .frame(width: size.width * 0.13, height: size.height * 0.14)
                .position(x: size.width * 0.17, y: size.height * 0.19)

            LatinCross()
                .fill(AndemosColors.brass)
                .frame(width: size.width * 0.035, height: size.height * 0.08)
                .position(x: size.width * 0.17, y: size.height * 0.08)
        }
    }

    /// Landmark 2 — the parish hall. Its windows light when an event is under way.
    private func parishHall(_ size: CGSize) -> some View {
        let windowColor = activity.eventInProgress
            ? AndemosColors.Illustration.litWindow
            : AndemosColors.Illustration.timber.opacity(0.45)

        return ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(AndemosColors.Illustration.hall)
                .frame(width: size.width * 0.22, height: size.height * 0.22)
                .overlay(alignment: .center) {
                    HStack(spacing: size.width * 0.018) {
                        ForEach(0..<3, id: \.self) { _ in
                            Rectangle()
                                .fill(windowColor)
                                .frame(
                                    width: size.width * 0.035,
                                    height: size.height * 0.07
                                )
                        }
                    }
                    .offset(y: -size.height * 0.01)
                }
                .position(x: size.width * 0.56, y: size.height * 0.61)

            Rectangle()
                .fill(AndemosColors.Illustration.timber)
                .frame(width: size.width * 0.24, height: size.height * 0.022)
                .position(x: size.width * 0.56, y: size.height * 0.49)
        }
    }

    /// Landmark 3 — the learning and formation space.
    private func formationBuilding(_ size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(AndemosColors.Illustration.stone)
                .frame(width: size.width * 0.15, height: size.height * 0.17)
                .overlay(alignment: .center) {
                    Rectangle()
                        .fill(
                            activity.volunteerEventScheduled
                                ? AndemosColors.Illustration.litWindow
                                : AndemosColors.Illustration.timber.opacity(0.4)
                        )
                        .frame(width: size.width * 0.05, height: size.height * 0.055)
                }
                .position(x: size.width * 0.80, y: size.height * 0.60)

            Triangle()
                .fill(AndemosColors.Illustration.roof.opacity(0.9))
                .frame(width: size.width * 0.17, height: size.height * 0.08)
                .position(x: size.width * 0.80, y: size.height * 0.48)
        }
    }

    /// Landmark 4 — the garden and food pantry, in the foreground at the right.
    ///
    /// Drawn after the buildings so the planting stands in front of them, which is
    /// what gives the composition its depth.
    private func garden(_ size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            // Planting rows, receding toward the right edge.
            ForEach(0..<4, id: \.self) { index in
                let offset = CGFloat(index)
                Capsule()
                    .fill(AndemosColors.Illustration.groundShadow)
                    .frame(width: size.width * 0.17, height: size.height * 0.015)
                    .position(
                        x: size.width * (0.80 + offset * 0.02),
                        y: size.height * (0.80 + offset * 0.055)
                    )
            }

            // Orchard.
            ForEach(0..<3, id: \.self) { index in
                let offset = CGFloat(index)
                Circle()
                    .fill(AndemosColors.Illustration.foliage.opacity(0.92))
                    .frame(width: size.width * 0.08)
                    .overlay(alignment: .bottom) {
                        Rectangle()
                            .fill(AndemosColors.Illustration.timber)
                            .frame(width: size.width * 0.013, height: size.height * 0.055)
                            .offset(y: size.height * 0.045)
                    }
                    .position(
                        x: size.width * (0.64 + offset * 0.10),
                        y: size.height * (index % 2 == 0 ? 0.80 : 0.76)
                    )
            }
        }
    }

    /// Landmark 5 — the courtyard where people gather after Mass.
    ///
    /// Sits between the church and the hall, where a forecourt actually would.
    private func courtyard(_ size: CGSize) -> some View {
        Ellipse()
            .fill(AndemosColors.Illustration.stone.opacity(0.7))
            .frame(width: size.width * 0.30, height: size.height * 0.11)
            .overlay {
                Ellipse()
                    .strokeBorder(
                        AndemosColors.Illustration.timber.opacity(0.28),
                        lineWidth: 1
                    )
            }
            .position(x: size.width * 0.37, y: size.height * 0.83)
    }


    // MARK: - Season

    /// The parish dressed for the liturgical season.
    @ViewBuilder
    private func seasonal(_ size: CGSize) -> some View {
        if let day = liturgicalDay {
            let color = LiturgicalTheme.resolve(day.color).accent

            ZStack(alignment: .topLeading) {
                // A banner hung from the bell tower in the day's color.
                Rectangle()
                    .fill(color)
                    .frame(width: size.width * 0.035, height: size.height * 0.13)
                    .overlay(alignment: .bottom) {
                        Triangle()
                            .fill(AndemosColors.Illustration.stone)
                            .rotationEffect(.degrees(180))
                            .frame(width: size.width * 0.035, height: size.height * 0.03)
                    }
                    .position(x: size.width * 0.235, y: size.height * 0.40)

                switch day.season {
                case .advent:
                    adventWreath(size, litCandles: min(4, max(1, day.weekOfSeason ?? 1)))
                        .position(x: size.width * 0.33, y: size.height * 0.77)
                case .christmas:
                    Image(systemName: "sparkle")
                        .font(.system(size: size.height * 0.10))
                        .foregroundStyle(AndemosColors.Illustration.litWindow)
                        .shadow(color: AndemosColors.Illustration.litWindow, radius: 6)
                        .position(x: size.width * 0.47, y: size.height * 0.12)
                case .lent, .paschalTriduum:
                    // The veil over the cross.
                    Triangle()
                        .fill(LiturgicalTheme.resolve(.violet).accent.opacity(0.85))
                        .frame(width: size.width * 0.05, height: size.height * 0.05)
                        .position(x: size.width * 0.17, y: size.height * 0.10)
                case .easter:
                    ForEach(0..<3, id: \.self) { index in
                        Image(systemName: "camera.macro")
                            .font(.system(size: size.height * 0.06))
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.15), radius: 1)
                            .position(
                                x: size.width * (0.25 + CGFloat(index) * 0.04),
                                y: size.height * 0.73
                            )
                    }
                case .ordinaryTime:
                    EmptyView()
                }
            }
            .accessibilityHidden(true)
        }
    }

    private func adventWreath(_ size: CGSize, litCandles: Int) -> some View {
        let candleColors: [Color] = [
            LiturgicalTheme.resolve(.violet).accent,
            LiturgicalTheme.resolve(.violet).accent,
            LiturgicalTheme.resolve(.rose).accent,
            LiturgicalTheme.resolve(.violet).accent
        ]
        return ZStack {
            Ellipse()
                .strokeBorder(AndemosColors.Illustration.foliage, lineWidth: size.height * 0.018)
                .frame(width: size.width * 0.12, height: size.height * 0.05)
            HStack(spacing: size.width * 0.012) {
                ForEach(0..<4, id: \.self) { index in
                    VStack(spacing: 1) {
                        Circle()
                            .fill(index < litCandles ? AndemosColors.Illustration.litWindow : .clear)
                            .frame(width: size.width * 0.012, height: size.width * 0.012)
                            .shadow(color: AndemosColors.Illustration.litWindow, radius: index < litCandles ? 3 : 0)
                        Rectangle()
                            .fill(candleColors[index])
                            .frame(width: size.width * 0.011, height: size.height * 0.045)
                    }
                }
            }
            .offset(y: -size.height * 0.03)
        }
    }

    // MARK: - Your participation

    /// The reader's own period, drawn on the same parish. Capped everywhere.
    private func participationLayer(_ participation: ParishParticipation, size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            // Church windows glow for practices recorded.
            ForEach(0..<participation.litChurchWindows, id: \.self) { index in
                ArchedOpening()
                    .fill(AndemosColors.Illustration.litWindow)
                    .frame(width: size.width * 0.028, height: size.height * 0.06)
                    .shadow(color: AndemosColors.Illustration.litWindow, radius: 4)
                    .position(x: size.width * (0.25 + CGFloat(index) * 0.07), y: size.height * 0.52)
            }

            // Hall windows for time given in service.
            HStack(spacing: size.width * 0.018) {
                ForEach(0..<3, id: \.self) { index in
                    Rectangle()
                        .fill(index < participation.litHallWindows ? AndemosColors.Illustration.litWindow : .clear)
                        .frame(width: size.width * 0.035, height: size.height * 0.07)
                        .shadow(color: AndemosColors.Illustration.litWindow, radius: index < participation.litHallWindows ? 4 : 0)
                }
            }
            .position(x: size.width * 0.56, y: size.height * 0.60)

            // The formation house for prayer and study completed.
            if participation.formationLit {
                Rectangle()
                    .fill(AndemosColors.Illustration.litWindow)
                    .frame(width: size.width * 0.05, height: size.height * 0.055)
                    .shadow(color: AndemosColors.Illustration.litWindow, radius: 5)
                    .position(x: size.width * 0.80, y: size.height * 0.60)
                lensMarker("book.fill", tint: FormationTheme.scripture.tint, size: size)
                    .position(x: size.width * 0.88, y: size.height * 0.48)
            }

            // Baskets by the pantry for gifts recorded.
            ForEach(0..<participation.pantryBaskets, id: \.self) { index in
                Image(systemName: "basket.fill")
                    .font(.system(size: size.height * 0.06))
                    .foregroundStyle(AndemosColors.Illustration.timber)
                    .position(x: size.width * (0.70 + CGFloat(index) * 0.05), y: size.height * 0.70)
            }

            // Figures in the courtyard for works of mercy.
            ForEach(0..<participation.courtyardFigures, id: \.self) { index in
                Image(systemName: "figure.stand")
                    .font(.system(size: size.height * 0.07))
                    .foregroundStyle(AndemosColors.Illustration.roof)
                    .position(x: size.width * (0.27 + CGFloat(index) * 0.045), y: size.height * (index % 2 == 0 ? 0.81 : 0.84))
            }

            // Votive candles before the church for intentions carried.
            HStack(spacing: size.width * 0.008) {
                ForEach(0..<participation.votiveCandles, id: \.self) { _ in
                    VStack(spacing: 1) {
                        Circle()
                            .fill(AndemosColors.Illustration.litWindow)
                            .frame(width: size.width * 0.01, height: size.width * 0.01)
                            .shadow(color: AndemosColors.Illustration.litWindow, radius: 3)
                        RoundedRectangle(cornerRadius: 1)
                            .fill(FormationTheme.charity.tint)
                            .frame(width: size.width * 0.012, height: size.height * 0.025)
                    }
                }
            }
            .position(x: size.width * 0.33, y: size.height * 0.69)
        }
    }

    private func lensMarker(_ systemImage: String, tint: Color, size: CGSize) -> some View {
        marker(systemImage: systemImage, tint: tint, size: size)
    }

    /// State markers for community facts. Each carries a symbol as well as a color,
    /// so the meaning does not depend on color alone.
    private func markers(_ size: CGSize) -> some View {
        ZStack(alignment: .topLeading) {
            if activity.pantryHasOpenNeed {
                tappableMarker(.pantryNeed, size: size)
                    .position(x: size.width * 0.74, y: size.height * 0.67)
            }

            if activity.requestRecentlyFulfilled {
                tappableMarker(.requestFulfilled, size: size)
                    .position(x: size.width * 0.33, y: size.height * 0.40)
            }

            if activity.volunteerEventScheduled {
                tappableMarker(.volunteerEvent, size: size)
                    .position(x: size.width * 0.88, y: size.height * 0.50)
            }
        }
    }

    @ViewBuilder
    private func tappableMarker(_ kind: ParishActivityMarker, size: CGSize) -> some View {
        let badge = marker(systemImage: kind.symbolName, tint: kind.tint, size: size)
        if let onSelectMarker {
            Button { onSelectMarker(kind) } label: {
                badge
                    // A comfortable target around the small badge.
                    .padding(8)
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(kind.title)
            .accessibilityHint("Shows it on this page")
        } else {
            badge.accessibilityHidden(true)
        }
    }

    private func marker(
        systemImage: String,
        tint: Color,
        size: CGSize
    ) -> some View {
        Image(systemName: systemImage)
            .font(.system(size: max(10, size.height * 0.07)))
            .foregroundStyle(.white)
            .padding(size.height * 0.03)
            .background(tint, in: Circle())
            .overlay {
                Circle().strokeBorder(.white.opacity(0.85), lineWidth: 1.5)
            }
    }
}

#Preview("Quiet parish") {
    ParishIllustration()
        .frame(height: 220)
        .clipShape(RoundedRectangle(cornerRadius: AndemosRadius.large))
        .padding()
}

#Preview("Active parish") {
    ParishIllustration(
        activity: ParishActivity(
            eventInProgress: true,
            volunteerEventScheduled: true,
            pantryHasOpenNeed: true,
            requestRecentlyFulfilled: true
        )
    )
    .frame(height: 220)
    .clipShape(RoundedRectangle(cornerRadius: AndemosRadius.large))
    .padding()
}

/// A community fact the parish drawing can point to.
enum ParishActivityMarker: Hashable {
    case pantryNeed
    case requestFulfilled
    case volunteerEvent

    var symbolName: String {
        switch self {
        case .pantryNeed: "basket"
        case .requestFulfilled: "checkmark.seal.fill"
        case .volunteerEvent: "person.2.fill"
        }
    }

    var tint: Color {
        switch self {
        case .pantryNeed: AndemosColors.warning
        case .requestFulfilled: AndemosColors.success
        case .volunteerEvent: AndemosColors.forest
        }
    }

    var title: String {
        switch self {
        case .pantryNeed: String(localized: "The pantry has a need")
        case .requestFulfilled: String(localized: "A request was just fulfilled")
        case .volunteerEvent: String(localized: "A volunteer event is scheduled")
        }
    }
}
