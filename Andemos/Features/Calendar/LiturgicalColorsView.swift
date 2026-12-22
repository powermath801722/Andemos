//
//  LiturgicalColorsView.swift
//  Andemos
//
//  The colors of the liturgical year: why today wears its color, what each of
//  the Missal's six colors signifies and when it is worn, how a saint's day
//  takes its color, and the signs drawn behind each season.
//
//  Reached from Learn and from the calendar's "What the colors mean".
//

import SwiftUI

struct LiturgicalColorsView: View {
    @Environment(\.liturgicalDay) private var today
    @Environment(\.liturgicalOccasionOverride) private var previewedOccasion

    var body: some View {
        FormationPage(title: "Liturgical colors") {
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text("Why the colors change")
                    .font(.andemosSerif(.title2))
                    .fixedSize(horizontal: false, vertical: true)
                Text("The color of the priest’s vestments tells the faithful, before a word is spoken, what the Church is celebrating and how — in waiting, in sorrow, or in joy.")
                    .andemosSupporting()
            }

            StudyStatusNote()

            if let today {
                todayBlock(today)
            }

            ForEach(LiturgicalColorGuide.colors) { note in
                colorCard(note)
            }

            StudyBlock(eyebrow: "Festive vestments", title: "Gold and silver", tint: AndemosColors.brass) {
                Text(LiturgicalColorGuide.festiveVestments).andemosSupporting()
            }

            StudyBlock(eyebrow: "Saints’ days", title: "How a saint’s day takes its color", tint: AndemosColors.brass) {
                StudyBulletList(items: LiturgicalColorGuide.saintsRules, tint: AndemosColors.brass)
            }

            StudyBlock(eyebrow: "A common question", title: "Is blue a liturgical color?", tint: AndemosColors.brass) {
                Text(LiturgicalColorGuide.aboutBlue).andemosSupporting()
            }

            StudyBlock(eyebrow: "Read the sources", title: "Where this comes from", tint: AndemosColors.brass) {
                StudySourcesList(sources: LiturgicalColorGuide.sources, tint: AndemosColors.brass)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About the drawings", title: "What the background shows") {
                    AndemosInfoSection("Signs of the seasons", symbol: "paintbrush") {
                        AndemosInfoList(items: LiturgicalOccasion.allCases.map { .verbatim("\($0.title): \($0.artworkDescription)") })
                    }
                    AndemosInfoSection("Turning them off", symbol: "eye.slash",
                        "Settings › Liturgical calendar › Appearance › Seasonal drawings.")
                }
            }
        }
    }

    private func todayBlock(_ day: LiturgicalDay) -> some View {
        let theme = LiturgicalTheme.resolve(day.color)
        return VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text(previewedOccasion == nil ? "Today" : "Today, outside the preview").andemosEyebrow()
            Text(LiturgicalColorGuide.name(of: day.color))
                .font(.andemosSerif(.title2))
            Text(LiturgicalColorGuide.reason(for: day))
                .font(.andemos(.body))
                .fixedSize(horizontal: false, vertical: true)
            Text(day.occasion.artworkDescription)
                .font(.andemos(.footnote))
                .opacity(0.85)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(theme.onEmphasisSurface)
        .padding(AndemosSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(theme.emphasisSurface, in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func colorCard(_ note: LiturgicalColorNote) -> some View {
        let theme = LiturgicalTheme.resolve(note.color)
        return VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            HStack(spacing: AndemosSpacing.medium) {
                // The vestment as it looks in church — ivory, not grey, for white.
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(theme.vestment)
                    .frame(width: 44, height: 44)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(LiturgicalTheme.haloGold, lineWidth: theme.vestmentNeedsOutline ? 1 : 0)
                    }
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(note.name).font(.andemosSerif(.title3))
                    // The color's tone, in a few words.
                    Text(note.tone)
                        .font(.andemos(.subheadline).weight(.semibold))
                        .foregroundStyle(theme.accent)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(note.signifies).font(.andemos(.subheadline)).foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            traditionQuote(note.tradition, tint: theme.accent)
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text("Worn").font(.andemos(.caption).weight(.semibold)).foregroundStyle(.secondary)
                StudyBulletList(items: note.worn, tint: theme.accent)
            }
            Text(note.why)
                .andemosSupporting()
        }
        .padding(AndemosSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous)
                .strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }

    /// What the tradition says the color means, quoted exactly, with its
    /// source — so the meaning is the Church's, not the app's.
    private func traditionQuote(_ quotation: LiturgicalColorQuotation, tint: Color) -> some View {
        HStack(alignment: .top, spacing: AndemosSpacing.small) {
            Rectangle()
                .fill(tint.opacity(0.6))
                .frame(width: 3)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text(verbatim: "“\(quotation.text)”")
                    .font(.andemosSerif(.body))
                    .italic()
                    .fixedSize(horizontal: false, vertical: true)
                if let url = quotation.url {
                    Link(destination: url) {
                        Text(verbatim: "— \(quotation.citation)")
                            .font(.andemos(.footnote))
                            .underline()
                            .multilineTextAlignment(.leading)
                    }
                } else {
                    Text(verbatim: "— \(quotation.citation)")
                        .font(.andemos(.footnote))
                        .foregroundStyle(.secondary)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    NavigationStack { LiturgicalColorsView() }
}
