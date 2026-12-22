//
//  AndemosIcon.swift
//  Andemos
//
//  The Andemos mark: a doorway.
//
//  The product thesis calls the app "a digital doorway into Catholic life", so the
//  mark is literally that — a limestone arch with a path running through it and a
//  brass cross at the apex. An arch has an unmistakable silhouette, which is what
//  survives being shrunk to a 40-point home-screen tile or an App Store thumbnail.
//
//  Drawn as vectors so it renders at any size. The home-screen PNGs in the asset
//  catalog were exported from this view.
//

import SwiftUI

/// How the mark is being rendered.
nonisolated enum AndemosIconVariant: String, CaseIterable, Sendable {
    /// Full color on the deep forest field. Light appearance and marketing.
    case standard
    /// Deeper field for the dark home screen.
    case dark
    /// Single-channel art for the system's tinted icon treatment.
    case monochrome
    /// Mark only, no field — for in-app lockups over an existing background.
    case bare
    /// In-app only: the field takes the day's liturgical color. The home-screen
    /// icon stays `standard`, because changing it would raise a system alert.
    case seasonal
}

/// The Andemos mark.
///
/// Geometry is expressed as fractions of `side`, so every element scales together
/// and the proportions hold from 24 points to 1024.
nonisolated struct AndemosIcon: View {
    var variant: AndemosIconVariant = .standard
    /// Inset the artwork, as a fraction of the side. App icons need no inset
    /// because the system applies its own mask; in-app lockups usually want one.
    var inset: CGFloat = 0

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height)
            let margin = side * inset

            ZStack {
                field(side: side)

                mark(side: side - margin * 2)
                    .frame(width: side - margin * 2, height: side - margin * 2)
            }
            .frame(width: side, height: side)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Andemos")
    }

    // MARK: - Field

    @ViewBuilder
    private func field(side: CGFloat) -> some View {
        switch variant {
        case .standard:
            LinearGradient(
                colors: [
                    Color(red: 0.16, green: 0.27, blue: 0.22),
                    Color(red: 0.09, green: 0.15, blue: 0.13)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .dark:
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.13, blue: 0.11),
                    Color(red: 0.03, green: 0.06, blue: 0.05)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .monochrome:
            Color.black
        case .bare:
            Color.clear
        case .seasonal:
            LinearGradient(
                colors: [
                    AndemosColors.emphasisSurface,
                    AndemosColors.emphasisSurface.mix(with: .black, by: 0.4)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    // MARK: - Mark

    private func mark(side: CGFloat) -> some View {
        // The arch occupies the middle of the tile, leaving generous negative
        // space — the design system's "strong use of negative space" applies to
        // the mark too, and keeps it legible when small.
        let archWidth = side * 0.46
        let archHeight = side * 0.60
        let archCenterX = side * 0.5
        let archCenterY = side * 0.545

        return ZStack {
            // The lit opening, seen through the doorway.
            ArchedOpening()
                .fill(openingFill)
                .frame(width: archWidth, height: archHeight)
                .position(x: archCenterX, y: archCenterY)

            // The path running out through the arch — the via itself.
            AndemosPath()
                .fill(pathFill)
                .frame(width: archWidth * 0.52, height: archHeight * 0.42)
                .position(x: archCenterX, y: archCenterY + archHeight * 0.30)

            // The jambs and voussoir: a stroked arch, open at the foot.
            ArchedOpening()
                .strokeBorder(stoneStroke, lineWidth: side * 0.052)
                .frame(width: archWidth, height: archHeight)
                .position(x: archCenterX, y: archCenterY)

            // The cross at the apex.
            LatinCross(thickness: 0.3, transomPosition: 0.33)
                .fill(crossFill)
                .frame(width: side * 0.125, height: side * 0.20)
                .position(x: archCenterX, y: side * 0.158)

            // A threshold line, grounding the arch so it does not float.
            Capsule()
                .fill(stoneStroke)
                .frame(width: archWidth * 1.32, height: side * 0.032)
                .position(x: archCenterX, y: archCenterY + archHeight * 0.5)
        }
    }

    // MARK: - Palette

    private var openingFill: LinearGradient {
        switch variant {
        case .monochrome:
            LinearGradient(
                colors: [.white.opacity(0.55), .white.opacity(0.28)],
                startPoint: .top,
                endPoint: .bottom
            )
        default:
            LinearGradient(
                colors: [
                    Color(red: 0.98, green: 0.93, blue: 0.80),
                    Color(red: 0.88, green: 0.74, blue: 0.47)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var pathFill: Color {
        switch variant {
        case .monochrome: .white.opacity(0.95)
        default: Color(red: 0.20, green: 0.31, blue: 0.25)
        }
    }

    private var stoneStroke: Color {
        switch variant {
        case .monochrome: .white
        default: Color(red: 0.96, green: 0.95, blue: 0.91)
        }
    }

    private var crossFill: Color {
        switch variant {
        case .monochrome: .white
        default: Color(red: 0.78, green: 0.62, blue: 0.33)
        }
    }
}

/// The path through the doorway: a trapezoid narrowing toward the horizon.
///
/// Read as a road in perspective, which is what turns the arch from a window into
/// a way through.
nonisolated struct AndemosPath: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            let narrow = rect.width * 0.26
            path.move(to: CGPoint(x: rect.midX - narrow / 2, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX + narrow / 2, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

/// The wordmark: the mark beside the name, for headers and the About screen.
nonisolated struct AndemosLockup: View {
    var size: CGFloat = 44

    var body: some View {
        HStack(spacing: size * 0.34) {
            AndemosIcon(variant: .seasonal)
                .frame(width: size, height: size)
                .clipShape(RoundedRectangle(cornerRadius: size * 0.225, style: .continuous))

            VStack(alignment: .leading, spacing: 0) {
                // `.primary` rather than the fixed brand ink, which disappears
                // against a dark background.
                Text("VIA")
                    .font(.custom(AndemosTypeface.serifFamily, fixedSize: size * 0.52))
                    .tracking(size * 0.09)
                    .foregroundStyle(.primary)

                Text("Catholic life and parish")
                    .font(.system(size: size * 0.20, weight: .semibold))
                    .tracking(size * 0.02)
                    .textCase(nil)
                    .foregroundStyle(AndemosColors.mutedText)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Andemos — Catholic life and parish")
    }
}

#Preview("Icon variants") {
    VStack(spacing: 28) {
        HStack(spacing: 24) {
            ForEach([AndemosIconVariant.standard, .dark, .monochrome], id: \.rawValue) { variant in
                AndemosIcon(variant: variant)
                    .frame(width: 112, height: 112)
                    .clipShape(RoundedRectangle(cornerRadius: 25, style: .continuous))
            }
        }

        // Small sizes, where the silhouette has to carry the mark.
        HStack(spacing: 18) {
            ForEach([60.0, 40.0, 29.0], id: \.self) { side in
                AndemosIcon(variant: .standard)
                    .frame(width: side, height: side)
                    .clipShape(RoundedRectangle(cornerRadius: side * 0.225, style: .continuous))
            }
        }

        AndemosLockup(size: 52)

        // The in-app mark through the year.
        HStack(spacing: 12) {
            ForEach(LiturgicalColor.allCases, id: \.self) { color in
                AndemosIcon(variant: .seasonal)
                    .frame(width: 36, height: 36)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .liturgicalEnvironment(nil, colorOverride: color)
            }
        }
    }
    .padding(32)
    .background(AndemosColors.background)
}
