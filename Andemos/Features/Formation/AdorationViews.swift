//
//  AdorationViews.swift
//  Andemos
//
//  Learn › Prayer › Eucharistic Adoration: choose how long to stay — or stay
//  as long as you like — why you have come, and whom you carry; then a guide
//  through the time, step by step, with the prayers for each step and for the
//  season. Free for everyone: prayer is never gated.
//

import SwiftUI

struct AdorationGuideView: View {
    @Environment(\.liturgicalDay) private var today
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    @State private var length: AdorationGuide.Length = .halfHour
    @State private var reason: AdorationGuide.Reason = .adore
    @State private var intentions: [String] = []
    @State private var draft = ""
    @State private var savedNote: String?

    private let theme = FormationTheme.prayer
    private var season: LiturgicalSeason { today?.season ?? .ordinaryTime }

    var body: some View {
        FormationPage(title: String(localized: "Eucharistic Adoration")) {
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text("Time with the Lord in the Blessed Sacrament")
                    .font(.andemosSerif(.title2))
                    .fixedSize(horizontal: false, vertical: true)
                Text("Choose how long you’ll stay and why you’ve come. The guide goes at your pace; nothing rings or hurries you.")
                    .andemosSupporting()
            }

            StudyBlock(eyebrow: "How long", title: "Stay for…", tint: theme.tint) {
                AndemosChoiceChips(items: AdorationGuide.Length.allCases, selection: $length, value: { $0 }, title: \.title, tint: theme.tint)
                    .accessibilityIdentifier("adoration.length")
                Text(length.detail).andemosSupporting()
                if let verse = length.verse {
                    SourcedQuotationView(quotation: verse, tint: theme.tint)
                }
            }

            StudyBlock(eyebrow: "Why you came", title: "Bring your reason", tint: theme.tint) {
                AndemosChoiceChips(items: AdorationGuide.Reason.allCases, selection: $reason, value: { $0 }, title: \.title, tint: theme.tint)
                    .accessibilityIdentifier("adoration.reason")
                SourcedQuotationView(quotation: reason.verse, tint: theme.tint)
                prayerLinks(reason.prayers)
            }

            StudyBlock(eyebrow: "Whom you carry", title: "Intentions", tint: theme.tint) {
                intentionsEditor
            }

            NavigationLink {
                AdorationSessionView(length: length, reason: reason, intentions: intentions, season: season)
            } label: {
                Label("Begin", systemImage: "sun.max")
                    .font(.andemos(.headline))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AndemosSpacing.medium)
                    .foregroundStyle(AndemosColors.onAccent)
                    .background(AndemosColors.accent, in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("adoration.begin")

            StudyBlock(eyebrow: "In this season", title: "Prayers for \(season.title)", tint: theme.tint) {
                prayerLinks(AdorationGuide.seasonalPrayers(season))
            }

            StudyBlock(eyebrow: "In the Church’s words", title: "Why Adoration", tint: theme.tint) {
                ForEach(AdorationGuide.why, id: \.self) { quotation in
                    SourcedQuotationView(quotation: quotation, tint: theme.tint)
                }
            }
        }
    }

    // MARK: Intentions

    private var intentionsEditor: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            HStack {
                TextField("A person or a need", text: $draft)
                    .textFieldStyle(.roundedBorder)
                    .submitLabel(.done)
                    .onSubmit(addDraft)
                    .accessibilityIdentifier("adoration.intention.field")
                Button("Add", action: addDraft)
                    .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            ForEach(Array(intentions.enumerated()), id: \.offset) { index, intention in
                HStack(alignment: .firstTextBaseline) {
                    Image(systemName: "hands.and.sparkles").foregroundStyle(theme.tint).accessibilityHidden(true)
                    Text(intention).fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Button {
                        intentions.remove(at: index)
                    } label: {
                        Image(systemName: "xmark.circle.fill").foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Remove \(intention)")
                }
            }
            if !intentions.isEmpty, let appEnvironment {
                Button("Keep these in my intentions") {
                    for intention in intentions {
                        try? appEnvironment.practiceEngine.addIntention(intention)
                    }
                    savedNote = String(localized: "Added to Practice › Intentions.")
                }
                .font(.andemos(.subheadline).weight(.semibold))
                if let savedNote {
                    Text(savedNote).andemosSupporting()
                }
            }
            Text("Intentions stay on this iPhone unless you keep them.").andemosDisclosure()
        }
    }

    private func addDraft() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        intentions.append(trimmed)
        draft = ""
        savedNote = nil
    }

    private func prayerLinks(_ prayers: [Prayer]) -> some View {
        VStack(spacing: AndemosSpacing.small) {
            ForEach(prayers) { prayer in
                NavigationLink {
                    PrayerDetailView(prayer: prayer)
                } label: {
                    FormationLinkRow(title: .verbatim(prayer.title), symbol: "text.book.closed", tint: theme.tint)
                }
                .buttonStyle(.plain)
            }
        }
    }
}

// MARK: - The time itself

struct AdorationSessionView: View {
    let length: AdorationGuide.Length
    let reason: AdorationGuide.Reason
    let intentions: [String]
    let season: LiturgicalSeason

    @State private var index = 0
    @State private var startedAt = Date()
    @Environment(\.dismiss) private var dismiss

    private let theme = FormationTheme.prayer
    private var steps: [AdorationStep] { length.steps }
    private var step: AdorationStep { steps[index] }

    var body: some View {
        FormationPage(title: length.title) {
            clock

            VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                Text("Step \(index + 1) of \(steps.count)").andemosEyebrow()
                Text(step.title)
                    .font(.andemosSerif(.title))
                    .accessibilityAddTraits(.isHeader)
                if let minutes = step.minutes {
                    Text("About \(minutes) min").font(.andemos(.subheadline)).foregroundStyle(.secondary)
                }
                Text(step.guidance)
                    .font(.andemos(.body))
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(step.verses, id: \.self) { verse in
                    SourcedQuotationView(quotation: verse, tint: theme.tint)
                }
                if case .yourReason = step {
                    Text(reason.title).font(.andemos(.headline))
                    SourcedQuotationView(quotation: reason.verse, tint: theme.tint)
                    if !intentions.isEmpty {
                        StudyBulletList(items: intentions, tint: theme.tint)
                    }
                }
                prayers(for: step)
            }
            .padding(AndemosSpacing.large)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous)
                    .strokeBorder(AndemosColors.hairline, lineWidth: 1)
            }

            controls

            StudyBlock(eyebrow: "The whole time", title: "Your path", tint: theme.tint) {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { offset, item in
                        Button {
                            index = offset
                        } label: {
                            HStack {
                                Image(systemName: offset < index ? "checkmark.circle.fill" : (offset == index ? "circle.inset.filled" : "circle"))
                                    .foregroundStyle(theme.tint)
                                    .accessibilityHidden(true)
                                Text(item.title)
                                Spacer()
                                if let minutes = item.minutes {
                                    Text("\(minutes) min").foregroundStyle(.secondary)
                                }
                            }
                            .font(.andemos(.subheadline))
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(offset == index ? .isSelected : [])
                    }
                }
            }
        }
    }

    /// Time spent so far — counting up, never down, so it never presses.
    private var clock: some View {
        TimelineView(.periodic(from: startedAt, by: 1)) { context in
            let elapsed = Int(context.date.timeIntervalSince(startedAt))
            HStack {
                Label {
                    Text(Duration.seconds(elapsed).formatted(.time(pattern: elapsed >= 3600 ? .hourMinuteSecond : .minuteSecond)))
                        .monospacedDigit()
                } icon: {
                    Image(systemName: "clock")
                }
                .font(.andemos(.subheadline).weight(.semibold))
                Spacer()
                if let total = length.suggestedMinutes {
                    Text("of about \(total) min").font(.andemos(.subheadline)).foregroundStyle(.secondary)
                } else {
                    Text("Stay as long as you like").font(.andemos(.subheadline)).foregroundStyle(.secondary)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }

    private var controls: some View {
        HStack(spacing: AndemosSpacing.medium) {
            Button {
                index -= 1
            } label: {
                Label("Back", systemImage: "chevron.backward").frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .disabled(index == 0)

            if index < steps.count - 1 {
                Button {
                    index += 1
                } label: {
                    Label("Next", systemImage: "chevron.forward").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("adoration.next")
            } else if length == .openEnded {
                // Open-ended: begin again with praise, as long as you stay.
                Button {
                    index = 1
                } label: {
                    Label("Stay longer", systemImage: "arrow.clockwise").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            } else {
                Button {
                    dismiss()
                } label: {
                    Label("Done", systemImage: "checkmark").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .font(.andemos(.headline))
        .tint(theme.tint)
    }

    @ViewBuilder
    private func prayers(for step: AdorationStep) -> some View {
        let prayers: [Prayer] = {
            switch step {
            case .yourReason: reason.prayers
            case .praise, .depart: step.prayers + AdorationGuide.seasonalPrayers(season).prefix(1)
            default: step.prayers
            }
        }()
        if !prayers.isEmpty {
            VStack(spacing: AndemosSpacing.small) {
                ForEach(prayers) { prayer in
                    NavigationLink {
                        PrayerDetailView(prayer: prayer)
                    } label: {
                        FormationLinkRow(title: .verbatim(prayer.title), symbol: "text.book.closed", tint: theme.tint)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

// MARK: - Quotations

/// Words quoted exactly, with their source beneath, linked where reliable.
struct SourcedQuotationView: View {
    let quotation: SourcedQuotation
    var tint: Color = AndemosColors.accent

    var body: some View {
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
    NavigationStack { AdorationGuideView() }
}
