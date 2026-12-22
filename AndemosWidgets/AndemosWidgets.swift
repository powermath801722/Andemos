//
//  AndemosWidgets.swift
//  AndemosWidgets
//
//  Created by Jacob Ignatius Lain on 11/12/26.
//
//  The Home Screen, Lock Screen, and StandBy widgets. They read the snapshot
//  the app writes into the App Group (`AndemosWidgetSnapshot`) and redraw at each
//  midnight, so the day changes on time even when Andemos hasn't been opened.
//

import SwiftUI
import WidgetKit

// MARK: - Timeline

struct AndemosEntry: TimelineEntry {
    let date: Date
    let snapshot: AndemosWidgetSnapshot

    var day: AndemosWidgetSnapshot.Day? { snapshot.day(for: date) }
}

struct AndemosProvider: TimelineProvider {
    func placeholder(in context: Context) -> AndemosEntry {
        AndemosEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (AndemosEntry) -> Void) {
        let snapshot = context.isPreview ? .placeholder : (AndemosWidgetSnapshot.load() ?? .placeholder)
        completion(AndemosEntry(date: Date(), snapshot: snapshot))
    }

    /// One entry now, then one at each midnight the snapshot covers.
    func getTimeline(in context: Context, completion: @escaping (Timeline<AndemosEntry>) -> Void) {
        let snapshot = AndemosWidgetSnapshot.load() ?? .placeholder
        let now = Date()
        let calendar = Calendar.current
        let midnights = snapshot.days.map(\.date).filter { $0 > now }
        let entries = [AndemosEntry(date: now, snapshot: snapshot)]
            + midnights.map { AndemosEntry(date: $0, snapshot: snapshot) }
        // When the snapshot runs out, ask again the next day.
        let refresh = midnights.last ?? calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
        completion(Timeline(entries: entries, policy: .after(refresh)))
    }
}

// MARK: - Today

struct TodayWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AndemosToday", provider: AndemosProvider()) { entry in
            TodayWidgetView(entry: entry)
        }
        .configurationDisplayName("Today in the Church")
        .description("The liturgical day, its color, and the saint the Church remembers.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular, .accessoryInline])
    }
}

struct TodayWidgetView: View {
    let entry: AndemosEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        let colorName = entry.day?.colorName ?? "green"
        Group {
            switch family {
            case .accessoryInline:
                // Today's saint where there is one, then the color worn.
                Label(entry.day.map { day in
                    [day.saintName ?? day.season, day.colorTitle].joined(separator: " · ")
                } ?? "Andemos", systemImage: "cross")
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 1) {
                    Text(entry.day?.saintName ?? entry.day?.season ?? "Andemos")
                        .font(.headline)
                        .lineLimit(1)
                        .widgetAccentable()
                    Text(entry.day?.title ?? "Open Andemos to begin").font(.caption).lineLimit(2)
                    if let color = entry.day?.colorTitle {
                        Label("Priests wear \(color.lowercased())", systemImage: "circle.fill")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .lineLimit(1)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            default:
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: "cross")
                            .font(.caption.weight(.bold))
                            .accessibilityHidden(true)
                        Text(entry.day?.season.uppercased() ?? "VIA")
                            .font(.caption2.weight(.semibold))
                            .tracking(1)
                    }
                    .opacity(0.8)
                    Spacer(minLength: 0)
                    Text(entry.day?.title ?? "Open Andemos to begin")
                        .font(.system(family == .systemSmall ? .headline : .title3, design: .serif))
                        .lineLimit(family == .systemSmall ? 4 : 3)
                        .minimumScaleFactor(0.8)
                    if let saint = entry.day?.saintName {
                        Text(family == .systemMedium ? [saint, entry.day?.saintEpithet].compactMap(\.self).joined(separator: " · ") : saint)
                            .font(.caption)
                            .opacity(0.85)
                            .lineLimit(1)
                    }
                    Text(entry.day?.colorTitle ?? "")
                        .font(.caption2.weight(.semibold))
                        .opacity(0.7)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
                .foregroundStyle(WidgetLiturgicalPalette.onSurface(colorName))
            }
        }
        .containerBackground(for: .widget) {
            WidgetLiturgicalPalette.surface(colorName)
        }
    }
}

// MARK: - Practices

struct PracticesWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AndemosPractices", provider: AndemosProvider()) { entry in
            PracticesWidgetView(entry: entry)
        }
        .configurationDisplayName("Rule of life")
        .description("How many of today’s practices you’ve recorded. A missed day costs nothing.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryCircular, .accessoryRectangular])
    }
}

struct PracticesWidgetView: View {
    let entry: AndemosEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        let practices = entry.snapshot.practices(on: entry.date)
        let colorName = entry.day?.colorName ?? "green"
        Group {
            switch family {
            case .accessoryCircular:
                Gauge(value: Double(practices.done), in: 0...Double(max(practices.total, 1))) {
                    Image(systemName: "checkmark")
                } currentValueLabel: {
                    Text("\(practices.done)")
                }
                .gaugeStyle(.accessoryCircularCapacity)
                .accessibilityLabel("\(practices.done) of \(practices.total) practices recorded")
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 2) {
                    Text("Rule of life").font(.headline).widgetAccentable()
                    Text("\(practices.done) of \(practices.total) recorded").font(.caption)
                    ProgressView(value: Double(practices.done), total: Double(max(practices.total, 1)))
                }
            default:
                VStack(alignment: .leading, spacing: 6) {
                    Text("RULE OF LIFE")
                        .font(.caption2.weight(.semibold))
                        .tracking(1)
                        .opacity(0.8)
                    Text("\(practices.done) of \(practices.total)")
                        .font(.system(.title, design: .serif).weight(.semibold))
                        .contentTransition(.numericText())
                    ProgressView(value: Double(practices.done), total: Double(max(practices.total, 1)))
                        .tint(WidgetLiturgicalPalette.onSurface(colorName))
                    if family == .systemMedium, !practices.remaining.isEmpty {
                        ForEach(practices.remaining, id: \.self) { title in
                            Label(title, systemImage: "circle")
                                .font(.caption)
                                .lineLimit(1)
                        }
                    } else {
                        Spacer(minLength: 0)
                        Text(practices.done == practices.total && practices.total > 0 ? "All recorded" : "Recorded today")
                            .font(.caption)
                            .opacity(0.8)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .foregroundStyle(WidgetLiturgicalPalette.onSurface(colorName))
            }
        }
        .containerBackground(for: .widget) {
            WidgetLiturgicalPalette.surface(colorName)
        }
    }
}

// MARK: - Previews

#Preview("Today", as: .systemSmall) {
    TodayWidget()
} timeline: {
    AndemosEntry(date: .now, snapshot: .placeholder)
}

#Preview("Practices", as: .systemMedium) {
    PracticesWidget()
} timeline: {
    AndemosEntry(date: .now, snapshot: .placeholder)
}
