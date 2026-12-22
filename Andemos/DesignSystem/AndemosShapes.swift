//
//  AndemosShapes.swift
//  Andemos
//

import SwiftUI

/// A pitched roof or gable.
nonisolated struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

/// A plain Latin cross, sized to its frame.
nonisolated struct LatinCross: Shape {
    /// Thickness of the beams as a fraction of the frame width.
    var thickness: CGFloat = 0.26
    /// Height at which the transom crosses, as a fraction from the top.
    var transomPosition: CGFloat = 0.3

    func path(in rect: CGRect) -> Path {
        let barWidth = rect.width * thickness
        let upright = CGRect(
            x: rect.midX - barWidth / 2,
            y: rect.minY,
            width: barWidth,
            height: rect.height
        )
        let transom = CGRect(
            x: rect.minX,
            y: rect.minY + rect.height * transomPosition - barWidth / 2,
            width: rect.width,
            height: barWidth
        )

        return Path { path in
            path.addRect(upright)
            path.addRect(transom)
        }
    }
}

/// An arched window or door — a rectangle capped with a semicircle.
///
/// `InsettableShape` so it can be stroked inside its frame with `strokeBorder`,
/// which keeps the arch of the Andemos mark from bleeding past its bounds.
nonisolated struct ArchedOpening: InsettableShape {
    var insetAmount: CGFloat = 0

    func inset(by amount: CGFloat) -> ArchedOpening {
        var copy = self
        copy.insetAmount += amount
        return copy
    }

    func path(in rect: CGRect) -> Path {
        let rect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        guard rect.width > 0, rect.height > 0 else { return Path() }

        let radius = rect.width / 2
        let springLine = min(rect.minY + radius, rect.maxY)

        return Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: springLine))
            path.addArc(
                center: CGPoint(x: rect.midX, y: springLine),
                radius: radius,
                startAngle: .degrees(180),
                endAngle: .degrees(0),
                clockwise: false
            )
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}

/// The rolling ground plane the parish sits on. Drawn off-axis so the composition
/// does not read as a centered dashboard.
nonisolated struct GroundPlane: Shape {
    /// Where the horizon sits, as a fraction of the height.
    var horizon: CGFloat = 0.68

    func path(in rect: CGRect) -> Path {
        let crest = rect.height * horizon

        return Path { path in
            path.move(to: CGPoint(x: rect.minX, y: crest + rect.height * 0.06))
            path.addCurve(
                to: CGPoint(x: rect.maxX, y: crest - rect.height * 0.03),
                control1: CGPoint(x: rect.width * 0.3, y: crest - rect.height * 0.05),
                control2: CGPoint(x: rect.width * 0.68, y: crest + rect.height * 0.04)
            )
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
    }
}
