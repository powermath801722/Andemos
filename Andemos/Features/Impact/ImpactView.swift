//
//  ImpactView.swift
//  Andemos
//
//  "Your Impact" — what you chose to practice and support, over a period.
//  Never a leaderboard, never a measure of holiness.
//

import SwiftUI

struct ImpactView: View {
    let environment: AppEnvironment

    @State private var period: ImpactPeriod = .month
    @State private var recordingKind: ContributionKind?

    private var preferences: ReflectionPreferences {
        (try? environment.parishStore.reflectionPreferences()) ?? .default
    }

    private var summary: ImpactSummary? {
        try? environment.practiceEngine.impact(
            for: period,
            at: Date(),
            includesVirtuePoints: preferences.recordsVirtuePoints,
            liturgical: environment.liturgicalCalendar
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AndemosSpacing.xLarge) {
                header

                Picker("Period", selection: $period) {
                    ForEach(ImpactPeriod.allCases) { Text($0.shortTitle).tag($0) }
                }
                .pickerStyle(.segmented)

                if let summary {
                    lensCard(summary)
                    statsShelf(summary)
                    if !summary.byCategory.isEmpty { categoryBlock(summary) }
                    recordBlock(summary)
                    if !summary.formationSessions.isEmpty { formationBlock(summary) }
                    secretCard
                }

                Text(ImpactSummary.disclosure).andemosDisclosure()
            }
            .padding(AndemosSpacing.large)
            .andemosPage()
        }
        .andemosScreenBackground()
        .navigationTitle("Your Impact")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About Your Impact", title: "About Your Impact", summary: .verbatim(ImpactSummary.disclosure)) {
                    AndemosInfoSection("Reading the picture", symbol: "building.columns") {
                        Text("The parish drawing fills in with what you recorded:")
                        AndemosInfoList(
                            "Windows: practices",
                            "Hall: service",
                            "House: prayer and study",
                            "Baskets: gifts",
                            "Courtyard: works of mercy",
                            "Candles: intentions"
                        )
                    }
                    AndemosInfoSection("Your private ledger", symbol: "lock",
                        "Note gifts made outside Andemos, time at the pantry, or a visit to someone ill, if you would like to see them here.",
                        "Only you can see what you record.")
                    VirtuePointsInfo()
                }
            }
        }
        .sheet(item: $recordingKind) { kind in
            RecordContributionSheet(environment: environment, kind: kind)
                .andemosDisplayPreferences()
        }
    }

    // MARK: - Header

    private var header: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text("Your Impact · \(period.title)").andemosEyebrow()
            Text("What you chose to practice and support.")
                .font(.andemosSerif(.title2))
                .fixedSize(horizontal: false, vertical: true)
            if let summary {
                Text(rangeText(summary.interval))
                    .andemosSupporting()
            }
        }
    }

    private func rangeText(_ interval: DateInterval) -> String {
        let end = Calendar.current.date(byAdding: .day, value: -1, to: interval.end) ?? interval.end
        let style = Date.FormatStyle.dateTime.month(.abbreviated).day()
        let season = period == .season ? (environment.liturgicalCalendar.day(for: AndemosClock.now)?.season.title).map { "\($0) · " } ?? "" : ""
        return "\(season)\(interval.start.formatted(style)) – \(end.formatted(style))"
    }

    // MARK: - The parish, seen as yours

    private func lensCard(_ summary: ImpactSummary) -> some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            ParishIllustration(
                liturgicalDay: environment.liturgicalCalendar.day(for: AndemosClock.now),
                participation: summary.participation
            )
            .frame(height: 210)
            .clipShape(RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous))
            // What each part of the drawing stands for is in the info sheet.
        }
    }

    // MARK: - Totals

    private func statsShelf(_ summary: ImpactSummary) -> some View {
        // Counted labels are whole plural-aware phrases ("1 work of mercy"),
        // split by CountedFigure so the number can stand large above the noun.
        func counted(_ count: Int, _ phrase: String) -> (String, String) {
            let figure = CountedFigure(count: count, phrase: phrase)
            return (figure.number, figure.label)
        }
        let practices = counted(summary.practicesRecorded, String(localized: "\(summary.practicesRecorded) practices recorded", comment: "Impact tile. The number is shown large above the rest of the phrase."))
        let days = counted(summary.activeDays, String(localized: "\(summary.activeDays) days with a practice", comment: "Impact tile. The number is shown large above the rest of the phrase."))
        let sessions = counted(summary.formationSessions.count, String(localized: "\(summary.formationSessions.count) prayer and study sessions", comment: "Impact tile. The number is shown large above the rest of the phrase."))
        let mercies = counted(summary.worksOfMercy, String(localized: "\(summary.worksOfMercy) works of mercy", comment: "Impact tile. The number is shown large above the rest of the phrase."))
        let reflections = counted(summary.reflectionsWritten, String(localized: "\(summary.reflectionsWritten) reflections written", comment: "Impact tile. The number is shown large above the rest of the phrase."))
        let thanks = counted(summary.intentionsAnswered, String(localized: "\(summary.intentionsAnswered) intentions with thanks given", comment: "Impact tile: prayer intentions the person marked answered with thanks. The number is shown large above the rest of the phrase."))
        var tiles: [(String, String, String, Color)] = [
            (practices.0, practices.1, "checkmark.circle", AndemosColors.accent),
            (days.0, days.1, "calendar", AndemosColors.accent),
            (sessions.0, sessions.1, "book", FormationTheme.scripture.tint),
            (mercies.0, mercies.1, "heart", FormationTheme.charity.tint),
            (hoursText(summary.serviceMinutes), String(localized: "given in service", comment: "Impact tile below a number of hours."), "clock", FormationTheme.virtue.tint),
            (summary.giftTotal.map { MoneyFormatter.string(cents: $0.cents, currencyCode: $0.currencyCode) } ?? "—", String(localized: "directed to needs", comment: "Impact tile below an amount of money given."), "gift", FormationTheme.mission.tint),
            (reflections.0, reflections.1, "square.and.pencil", FormationTheme.prayer.tint),
            (thanks.0, thanks.1, "hands.and.sparkles", FormationTheme.charity.tint)
        ]
        if let points = summary.virtuePoints {
            let recorded = counted(points, String(localized: "\(points) Virtue Points recorded", comment: "Impact tile. The number is shown large above the rest of the phrase."))
            tiles.insert((recorded.0, recorded.1, "leaf", AndemosColors.brass), at: 0)
        }

        return VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            Text(period.title).andemosEyebrow()
            HorizontalShelf {
                ForEach(tiles, id: \.1) { tile in
                    ImpactTile(value: .verbatim(tile.0), label: .verbatim(tile.1), symbol: tile.2, tint: tile.3)
                }
            }
            if summary.virtuePoints != nil {
                Text(VirtuePointPolicy.disclosure).andemosDisclosure()
            } else {
                Text("Virtue Points are off. You can turn them on in More.")
                    .andemosSupporting()
            }
        }
    }

    private func hoursText(_ minutes: Int) -> String {
        guard minutes > 0 else { return "0 h" }
        let hours = Double(minutes) / 60
        return hours.formatted(.number.precision(.fractionLength(0...1))) + " h"
    }

    private func categoryBlock(_ summary: ImpactSummary) -> some View {
        let maxCount = summary.byCategory.values.max() ?? 1

        return StudyBlock(eyebrow: "Where your practice went", title: "By kind of practice", tint: AndemosColors.accent) {
            VStack(spacing: AndemosSpacing.small) {
                ForEach(PracticeCategory.allCases.filter { summary.byCategory[$0] != nil }) { category in
                    let count = summary.byCategory[category] ?? 0
                    HStack(spacing: AndemosSpacing.medium) {
                        Label(category.title, systemImage: category.symbolName)
                            .font(.andemos(.subheadline))
                            .frame(width: 130, alignment: .leading)
                        GeometryReader { proxy in
                            Capsule()
                                .fill(AndemosColors.accent.opacity(0.75))
                                .frame(width: max(6, proxy.size.width * CGFloat(count) / CGFloat(maxCount)))
                        }
                        .frame(height: 10)
                        Text("\(count)")
                            .font(.andemos(.subheadline).weight(.semibold))
                            .monospacedDigit()
                            .frame(width: 30, alignment: .trailing)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    // MARK: - Record

    private func recordBlock(_ summary: ImpactSummary) -> some View {
        StudyBlock(eyebrow: "Your private ledger", title: "Record what you gave", tint: FormationTheme.charity.tint) {
            HStack(spacing: AndemosSpacing.small) {
                ForEach(ContributionKind.allCases) { kind in
                    Button {
                        recordingKind = kind
                    } label: {
                        VStack(spacing: AndemosSpacing.xSmall) {
                            Image(systemName: kind.symbolName).font(.andemos(.title3))
                            Text(kind.title)
                                .font(.andemos(.caption).weight(.semibold))
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity, minHeight: 70)
                        .foregroundStyle(FormationTheme.charity.tint)
                        .background(FormationTheme.charity.tint.opacity(0.08), in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                    }
                    .buttonStyle(.plain)
                }
            }

            if summary.contributions.isEmpty {
                Text(period.nothingRecorded)
                    .andemosSupporting()
            } else {
                VStack(spacing: AndemosSpacing.small) {
                    ForEach(summary.contributions) { contribution in
                        contributionRow(contribution)
                    }
                }
            }

            NavigationLink {
                CharityFormationView()
            } label: {
                FormationLinkRow(title: "The works of mercy", detail: "Fourteen ways to serve, corporal and spiritual", symbol: "heart", tint: FormationTheme.charity.tint)
            }
            .buttonStyle(.plain)
        }
    }

    private func contributionRow(_ contribution: Contribution) -> some View {
        HStack(alignment: .top, spacing: AndemosSpacing.medium) {
            Image(systemName: contribution.kind.symbolName)
                .foregroundStyle(FormationTheme.charity.tint)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(contribution.note.isEmpty ? contribution.kind.title : contribution.note)
                    .font(.andemos(.subheadline).weight(.semibold))
                Text(detail(for: contribution))
                    .font(.andemos(.caption))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Menu {
                Button("Delete", systemImage: "trash", role: .destructive) {
                    environment.perform { try environment.practiceEngine.deleteContribution(contribution.id) }
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .foregroundStyle(.secondary)
            }
            .accessibilityLabel("Options for this entry")
        }
        .padding(AndemosSpacing.medium)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.small).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
    }

    private func detail(for contribution: Contribution) -> String {
        let date = contribution.date.formatted(date: .abbreviated, time: .omitted)
        switch contribution.kind {
        case .service: return "\(hoursText(contribution.quantity)) · \(date)"
        case .gift: return "\(MoneyFormatter.string(cents: Int64(contribution.quantity), currencyCode: contribution.currencyCode ?? "USD")) · \(date)"
        case .workOfMercy: return date
        }
    }

    // MARK: - Formation

    private func formationBlock(_ summary: ImpactSummary) -> some View {
        StudyBlock(eyebrow: "Prayer and study", title: "Sessions completed", tint: FormationTheme.scripture.tint) {
            HorizontalShelf {
                ForEach(summary.formationSessions.prefix(12)) { session in
                    VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                        Image(systemName: session.kind.symbolName)
                            .font(.andemos(.title3))
                            .foregroundStyle(FormationTheme.scripture.tint)
                        Text(session.title)
                            .font(.andemos(.subheadline).weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(session.kind.title)
                            .font(.andemos(.caption))
                            .foregroundStyle(.secondary)
                        Spacer(minLength: 0)
                        Text(session.completedAt.formatted(.dateTime.month(.abbreviated).day()))
                            .font(.andemos(.caption2).weight(.semibold))
                            .foregroundStyle(AndemosColors.mutedText)
                    }
                    .padding(AndemosSpacing.medium)
                    .frame(maxWidth: .infinity, minHeight: 130, alignment: .topLeading)
                    .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                    .overlay {
                        RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
                    }
                }
            }

        }
    }

    private var secretCard: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text(ImpactSummary.scripture.reference)
                .font(.andemos(.caption).weight(.semibold))
                .textCase(nil)
                .opacity(0.85)
            Text(ImpactSummary.scripture.note)
                .font(.andemosSerif(.title3).italic())
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(AndemosColors.onEmphasisSurface)
        .padding(AndemosSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AndemosColors.emphasisSurface, in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous))
    }
}

/// One figure on the Impact shelf.
struct ImpactTile: View {
    let value: LocalizedStringResource
    let label: LocalizedStringResource
    let symbol: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
            Image(systemName: symbol)
                .font(.andemos(.headline))
                .foregroundStyle(tint)
            Spacer(minLength: 0)
            Text(value)
                .font(.andemosSerif(.title).weight(.semibold))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(.andemos(.caption))
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AndemosSpacing.medium)
        .frame(maxWidth: .infinity, minHeight: 128, alignment: .topLeading)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

/// A compact month-at-a-glance card that opens Impact.
struct ImpactSnapshotCard: View {
    let environment: AppEnvironment

    var body: some View {
        let preferences = (try? environment.parishStore.reflectionPreferences()) ?? .default
        let summary = try? environment.practiceEngine.impact(
            for: .month,
            at: Date(),
            includesVirtuePoints: preferences.recordsVirtuePoints,
            liturgical: environment.liturgicalCalendar
        )

        NavigationLink {
            ImpactView(environment: environment)
        } label: {
            VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                HStack {
                    Text("Your Impact · this month").andemosEyebrow()
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.andemos(.footnote).weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                HStack(spacing: AndemosSpacing.large) {
                    let practices = summary?.practicesRecorded ?? 0
                    let sessions = summary?.formationSessions.count ?? 0
                    let mercies = summary?.worksOfMercy ?? 0
                    snapshotFigure(CountedFigure(count: practices, phrase: String(localized: "\(practices) practices", comment: "Impact snapshot figure: practices recorded this month. The number is shown large above the noun.")))
                    snapshotFigure(CountedFigure(count: sessions, phrase: String(localized: "\(sessions) sessions", comment: "Impact snapshot figure: prayer and study sessions this month. The number is shown large above the noun.")))
                    snapshotFigure(CountedFigure(count: mercies, phrase: String(localized: "\(mercies) mercies", comment: "Impact snapshot figure: works of mercy this month. The number is shown large above the noun.")))
                    if let points = summary?.virtuePoints {
                        snapshotFigure(CountedFigure(count: points, phrase: String(localized: "\(points) points", comment: "Impact snapshot figure: Virtue Points this month. The number is shown large above the noun.")))
                    }
                }
                Text("What you chose to live this month.")
                    .font(.andemos(.caption))
                    .foregroundStyle(.secondary)
            }
            .padding(AndemosSpacing.standard)
            .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.large))
            .overlay {
                RoundedRectangle(cornerRadius: AndemosRadius.large).strokeBorder(AndemosColors.hairline, lineWidth: 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func snapshotFigure(_ figure: CountedFigure) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(figure.number)
                .font(.andemosSerif(.title2).weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(.primary)
            Text(figure.label).font(.andemos(.caption)).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Recording

private struct RecordContributionSheet: View {
    let environment: AppEnvironment
    let kind: ContributionKind

    @Environment(\.dismiss) private var dismiss
    @State private var minutes = 60
    @State private var amount: Decimal = 20
    @State private var mercy = CharityStudy.worksOfMercy.first?.title ?? ""
    @State private var note = ""
    @State private var date = Date()

    var body: some View {
        NavigationStack {
            AndemosForm {
                switch kind {
                case .service:
                    Section("How long") {
                        Stepper(value: $minutes, in: 15...1_440, step: 15) {
                            LabeledContent(String(localized: "service.duration", defaultValue: "Time", comment: "Label for how long a period of service lasted (a duration, not a time of day)."), value: Duration.seconds(minutes * 60).formatted(.units(allowed: [.hours, .minutes], width: .abbreviated)))
                        }
                    }
                case .gift:
                    Section("How much") {
                        TextField("Amount", value: $amount, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad)
                    }
                case .workOfMercy:
                    Section("Which work") {
                        Picker("Work of mercy", selection: $mercy) {
                            ForEach(CharityStudy.worksOfMercy) { work in
                                Text(work.title).tag(work.title)
                            }
                        }
                        .pickerStyle(.navigationLink)
                    }
                }

                Section {
                    TextField(kind == .workOfMercy ? "A word to remember it by (optional)" : "Where or for whom (optional)", text: $note)
                    DatePicker("When", selection: $date, in: ...Date(), displayedComponents: .date)
                } footer: {
                    Text("Only you can see this.")
                }
            }
            .andemosListBackground()
            .navigationTitle(kind.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func save() {
        let quantity: Int
        var label = note
        switch kind {
        case .service:
            quantity = minutes
        case .gift:
            quantity = NSDecimalNumber(decimal: amount * 100).intValue
        case .workOfMercy:
            quantity = 1
            label = note.isEmpty ? mercy : "\(mercy) — \(note)"
        }
        environment.perform {
            try environment.practiceEngine.addContribution(kind, quantity: quantity, currencyCode: "USD", note: label, on: date)
        }
        dismiss()
    }
}

/// What Virtue Points count and what they never claim — for Your Impact and
/// Settings › Practice and reflection.
struct VirtuePointsInfo: View {
    var body: some View {
        AndemosInfoSection("Virtue Points", symbol: "leaf",
            .verbatim(VirtuePointPolicy.disclosure),
            "One point for each practice, prayer, or study you finish. Never for the sacraments, Mass, or giving.",
            "They’re optional and off unless you turn them on. Miss a day? Simply begin again.")
        AndemosInfoWhy(.graceIsNotAScore, "Grace is a gift, not a reward. Every practice counts the same, because Andemos makes no claim about which is worth more.")
    }
}
