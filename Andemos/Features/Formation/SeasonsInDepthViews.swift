//
//  SeasonsInDepthViews.swift
//  Andemos
//
//  Learn › The seasons in depth: each season of the year, and the older times
//  kept within it, in the Church's words today and in the history of the
//  Catholic Encyclopedia. Opens the season's own prayers and customs.
//

import SwiftUI

struct SeasonsInDepthView: View {
    private let tint = AndemosColors.brass

    var body: some View {
        FormationPage(title: String(localized: "The seasons in depth")) {
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text("The Church’s year, season by season")
                    .font(.andemosSerif(.title2))
                    .fixedSize(horizontal: false, vertical: true)
                Text("How each season is kept today, in the Church’s own norms, and where it came from, in the Catholic Encyclopedia — both quoted word for word.")
                    .andemosSupporting()
            }

            StudyBlock(eyebrow: "Today’s calendar", title: "The seasons", tint: tint) {
                SeasonInDepthRows(entries: SeasonsInDepth.seasons, tint: tint)
            }

            StudyBlock(eyebrow: "Within the seasons", title: "Days and weeks of the year", tint: tint) {
                ForEach(SeasonsInDepth.seasons.compactMap(\.season), id: \.self) { season in
                    let times = SeasonsInDepth.timesWithin(season)
                    if !times.isEmpty {
                        Text(season.title)
                            .font(.andemos(.caption).weight(.semibold))
                            .textCase(.uppercase)
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityAddTraits(.isHeader)
                        SeasonInDepthRows(entries: times, tint: tint)
                    }
                }
            }

            StudyBlock(eyebrow: "In the tradition", title: "Older times of the year", tint: tint) {
                SeasonInDepthRows(entries: SeasonsInDepth.traditions, tint: tint)
                Text("Andemos’s calendar follows the current USCCB calendar; these are here to learn from, and to keep if your parish does.")
                    .andemosDisclosure()
            }
        }
    }
}

/// Links to entries of the seasons in depth.
private struct SeasonInDepthRows: View {
    @Environment(\.liturgicalDay) private var today

    let entries: [SeasonInDepth]
    let tint: Color

    var body: some View {
        VStack(spacing: AndemosSpacing.small) {
            ForEach(entries) { entry in
                NavigationLink {
                    SeasonInDepthView(entry: entry)
                } label: {
                    FormationLinkRow(
                        title: .verbatim(entry.title),
                        detail: entry.season.map { .verbatim($0.character) },
                        symbol: entry.symbol,
                        tint: tint,
                        trailing: entry.season != nil && entry.season == today?.season ? "Now" : nil
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("seasons.\(entry.id)")
            }
        }
    }
}

struct SeasonInDepthView: View {
    let entry: SeasonInDepth

    private let tint = AndemosColors.brass

    var body: some View {
        FormationPage(title: entry.title) {
            Text(entry.title)
                .font(.andemosSerif(.largeTitle))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)

            if let note = entry.calendarNote {
                Label {
                    Text(note).fixedSize(horizontal: false, vertical: true)
                } icon: {
                    Image(systemName: "calendar")
                }
                .font(.andemos(.subheadline))
                .padding(AndemosSpacing.medium)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AndemosColors.seasonalWash, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
            }

            if !entry.today.isEmpty {
                StudyBlock(eyebrow: "In the Church’s norms", title: "How it is kept today", tint: tint) {
                    ForEach(entry.today, id: \.self) { SourcedQuotationView(quotation: $0, tint: tint) }
                }
            }

            StudyBlock(eyebrow: "Catholic Encyclopedia, 1907–1912", title: "Its history", tint: tint) {
                ForEach(entry.history, id: \.self) { SourcedQuotationView(quotation: $0, tint: tint) }
                Text("Written before the reform of the calendar in 1969, so some customs it describes have since changed.")
                    .andemosDisclosure()
            }

            if let season = entry.season, !SeasonsInDepth.timesWithin(season).isEmpty {
                StudyBlock(eyebrow: "Within this season", title: "Its days and weeks", tint: tint) {
                    SeasonInDepthRows(entries: SeasonsInDepth.timesWithin(season), tint: tint)
                }
            }

            if let parent = entry.within, let season = SeasonsInDepth.seasons.first(where: { $0.season == parent }) {
                NavigationLink {
                    SeasonInDepthView(entry: season)
                } label: {
                    FormationLinkRow(
                        title: .verbatim(season.title),
                        detail: "The season it belongs to",
                        symbol: season.symbol,
                        tint: tint
                    )
                }
                .buttonStyle(.plain)
            }

            if let season = entry.season {
                NavigationLink {
                    SeasonGuideView(guide: SeasonGuide.of(season))
                } label: {
                    FormationLinkRow(
                        title: "Pray this season",
                        detail: "Its intention, customs, prayers, and devotions",
                        symbol: "hands.and.sparkles",
                        tint: tint
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }
}

#Preview {
    NavigationStack { SeasonsInDepthView() }
}

#Preview("A time within a season") {
    NavigationStack {
        if let tenebrae = SeasonsInDepth.all.first(where: { $0.id == "tenebrae" }) {
            SeasonInDepthView(entry: tenebrae)
        }
    }
}
