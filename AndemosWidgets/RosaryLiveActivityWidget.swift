//
//  RosaryLiveActivityWidget.swift
//  AndemosWidgets
//
//  The Rosary on the Lock Screen and in the Dynamic Island: the mysteries,
//  the decade, and ten beads.
//

import ActivityKit
import SwiftUI
import WidgetKit

struct RosaryLiveActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: RosaryActivityAttributes.self) { context in
            RosaryLockScreenView(attributes: context.attributes, state: context.state)
                .activityBackgroundTint(WidgetLiturgicalPalette.surface(context.attributes.colorName))
                .activitySystemActionForegroundColor(WidgetLiturgicalPalette.onSurface(context.attributes.colorName))
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label("Decade \(context.state.decade)", systemImage: "circle.grid.cross")
                        .font(.caption.weight(.semibold))
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("\(context.state.bead)/10")
                        .font(.caption.monospacedDigit().weight(.semibold))
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(context.state.mystery)
                            .font(.system(.headline, design: .serif))
                            .lineLimit(1)
                        BeadRow(bead: context.state.bead, tint: .white)
                    }
                }
            } compactLeading: {
                Text("\(context.state.decade)")
                    .font(.caption.weight(.bold))
            } compactTrailing: {
                Text("\(context.state.bead)/10")
                    .font(.caption2.monospacedDigit())
            } minimal: {
                Text("\(context.state.decade)")
                    .font(.caption2.weight(.bold))
            }
        }
    }
}

private struct RosaryLockScreenView: View {
    let attributes: RosaryActivityAttributes
    let state: RosaryActivityAttributes.ContentState

    var body: some View {
        let ink = WidgetLiturgicalPalette.onSurface(attributes.colorName)
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(attributes.mysteriesTitle.uppercased())
                    .font(.caption2.weight(.semibold))
                    .tracking(1)
                    .opacity(0.8)
                Spacer()
                Text(state.isFinished ? "Amen" : "Decade \(state.decade) of 5")
                    .font(.caption.weight(.semibold))
            }
            Text(state.mystery)
                .font(.system(.title3, design: .serif))
                .lineLimit(1)
            BeadRow(bead: state.isFinished ? 10 : state.bead, tint: ink)
        }
        .foregroundStyle(ink)
        .padding()
        .accessibilityElement(children: .combine)
    }
}

/// Ten beads, filled up to the current one.
private struct BeadRow: View {
    let bead: Int
    let tint: Color

    var body: some View {
        HStack(spacing: 6) {
            ForEach(1...RosaryActivityAttributes.ContentState.beadsPerDecade, id: \.self) { index in
                Circle()
                    .fill(index <= bead ? tint : tint.opacity(0.25))
                    .frame(width: 10, height: 10)
            }
        }
        .accessibilityLabel("Bead \(bead) of 10")
    }
}
