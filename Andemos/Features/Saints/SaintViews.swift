//
//  SaintViews.swift
//  Andemos
//
//  The Cloud of Witnesses: a narrative library, not a collection. Each saint
//  page moves from story to virtue to a practice for today to a reflection.
//

import SwiftUI

extension SaintGroup {
    /// Reuses the Formation palettes so the library feels of a piece with Learn.
    var theme: FormationTheme {
        switch self {
        case .holyFamily: .sacramentalLife
        case .oldTestament: .scripture
        case .apostles: .mission
        case .martyrs: .charity
        case .doctors: .scripture
        case .founders: .virtue
        case .americas: .mission
        case .holyLives: .charity
        case .angels: .prayer
        }
    }
}

// MARK: - Library

struct CloudOfWitnessesView: View {
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?
    @State private var query = ""

    private var today: LiturgicalDay? {
        (appEnvironment?.liturgicalCalendar ?? LiturgicalCalendar()).day(for: AndemosClock.now)
    }

    var body: some View {
        FormationPage(title: "Cloud of Witnesses") {
            if query.trimmingCharacters(in: .whitespaces).isEmpty {
                libraryContent
            } else {
                searchResults
            }
        }
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "Search saints, virtues, or patronage")
    }

    @ViewBuilder
    private var libraryContent: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text("Hebrews 12:1").andemosEyebrow()
            Text("A great cloud of witnesses")
                .font(.andemosSerif(.title2))
                .fixedSize(horizontal: false, vertical: true)
            Text(SaintLibrary.introduction).andemosSupporting()
        }

        if let witness = SaintLibrary.witness(for: today, date: AndemosClock.now) {
            let isFeast = today.map { day in
                (day.celebrations + day.optionalMemorials).contains { witness.celebrationIDs.contains($0.id) }
            } ?? false
            NavigationLink {
                SaintDetailView(saint: witness)
            } label: {
                SaintHeroCard(saint: witness, eyebrow: isFeast ? "Today’s feast" : "A witness for today")
            }
            .buttonStyle(.plain)
        }

        upcomingStrip

        ForEach(SaintGroup.allCases) { group in
            let saints = SaintLibrary.profiles(in: group)
            if !saints.isEmpty {
                StudyBlock(eyebrow: .verbatim(group.subtitle), title: .verbatim(group.title), tint: group.theme.tint) {
                    VStack(spacing: AndemosSpacing.small) {
                        ForEach(saints) { saint in
                            NavigationLink {
                                SaintDetailView(saint: saint)
                            } label: {
                                SaintRow(saint: saint)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }

        NavigationLink {
            NationalWitnessListView()
        } label: {
            FormationLinkRow(
                title: "Saints of the nations",
                detail: "Saints and feasts kept in a country’s own calendar",
                symbol: "globe",
                tint: FormationTheme.mission.tint
            )
        }
        .buttonStyle(.plain)

        NavigationLink {
            SaintIndexView()
        } label: {
            FormationLinkRow(
                title: "All saints, A to Z",
                detail: "Every saint Andemos lists, with sources",
                symbol: "list.bullet",
                tint: FormationTheme.mission.tint
            )
        }
        .buttonStyle(.plain)

        AndemosInfoLine("Stories are study notes awaiting review.", label: "About the saints’ stories", title: "About the saints’ stories") {
            AndemosInfoSection("Awaiting review", symbol: "checkmark.seal",
                "Each saint’s story is a study note drafted from the sources cited, not yet reviewed.")
            AndemosInfoSection("History and legend", symbol: "scroll",
                "Where a detail rests on legend rather than history, the story says so.")
            AndemosInfoSection("Feast days", symbol: "calendar",
                "Feasts follow your bishops’ conference. Saints listed only in the A to Z index aren’t part of the Mass calendar.")
            AndemosInfoWhy(.teachingIsReviewed, "A life of a saint is told carefully, with its sources, so legend is never mistaken for fact.")
        }
        CitationLabel(text: SaintLibrary.citation)
    }

    @ViewBuilder
    private var upcomingStrip: some View {
        let upcoming = SaintLibrary.upcoming(
            from: AndemosClock.now, days: 45,
            liturgicalCalendar: appEnvironment?.liturgicalCalendar ?? LiturgicalCalendar()
        )
        if !upcoming.isEmpty {
            VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                Text("Coming feasts").font(.andemos(.title3).weight(.semibold))
                // The next few, in a grid rather than a sideways strip.
                HorizontalShelf {
                    ForEach(upcoming.prefix(6), id: \.saint.id) { entry in
                        NavigationLink {
                            SaintDetailView(saint: entry.saint)
                        } label: {
                            upcomingCard(entry.saint, date: entry.date)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func upcomingCard(_ saint: SaintProfile, date: Date) -> some View {
        let theme = saint.group.theme
        return VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
            Text(date.formatted(.dateTime.month(.abbreviated).day()))
                .font(.andemos(.caption).weight(.bold))
                .foregroundStyle(theme.tint)
            Text(saint.name)
                .font(.andemosSerif(.subheadline).weight(.semibold))
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .foregroundStyle(.primary)
            Text(saint.epithet)
                .font(.andemos(.caption))
                .foregroundStyle(.secondary)
                .lineLimit(2)
            Spacer(minLength: 0)
        }
        .padding(AndemosSpacing.medium)
        .frame(maxWidth: .infinity, minHeight: 120, alignment: .topLeading)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .overlay(alignment: .top) {
            Capsule().fill(theme.tint).frame(height: 3).padding(.horizontal, AndemosSpacing.medium)
        }
    }

    @ViewBuilder
    private var searchResults: some View {
        let results = SaintLibrary.search(query)
        let nations = NationalWitness.search(query)
        if results.isEmpty && nations.isEmpty {
            ContentUnavailableView.search(text: query)
        } else {
            if !results.isEmpty {
                VStack(spacing: AndemosSpacing.small) {
                    ForEach(results) { saint in
                        NavigationLink {
                            SaintDetailView(saint: saint)
                        } label: {
                            SaintRow(saint: saint)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            if !nations.isEmpty {
                StudyBlock(eyebrow: "Kept in a country’s own calendar", title: "Saints of the nations", tint: FormationTheme.mission.tint) {
                    LazyVStack(spacing: AndemosSpacing.small) {
                        ForEach(nations) { witness in
                            NavigationLink {
                                NationalWitnessView(witness: witness)
                            } label: {
                                HStack(spacing: AndemosSpacing.medium) {
                                    NationalWitnessRow(witness: witness)
                                    Spacer(minLength: 0)
                                    Image(systemName: "chevron.right")
                                        .font(.andemos(.footnote).weight(.semibold))
                                        .foregroundStyle(.tertiary)
                                        .accessibilityHidden(true)
                                }
                                .padding(AndemosSpacing.medium)
                                .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                                .overlay {
                                    RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }
}

/// The large editorial card for one saint.
struct SaintHeroCard: View {
    let saint: SaintProfile
    var eyebrow: String = "A witness"

    var body: some View {
        let theme = saint.group.theme

        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            HStack(alignment: .top) {
                Text(eyebrow)
                    .font(.andemos(.caption).weight(.semibold))
                    .textCase(nil)
                    .opacity(0.85)
                Spacer()
                Image(systemName: saint.symbolName)
                    .font(.andemos(.title2))
                    .opacity(0.8)
            }
            Spacer(minLength: AndemosSpacing.large)
            Text(saint.name)
                .font(.andemosSerif(.title))
                .fixedSize(horizontal: false, vertical: true)
            Text("“\(saint.epithet)”")
                .font(.andemosSerif(.title3).italic())
                .opacity(0.9)
            // One line of description, not three button-like labels.
            Text("A \(saint.readingMinutes)-minute read, with a practice and a prayer")
                .font(.andemos(.caption).weight(.semibold))
                .opacity(0.9)
        }
        .foregroundStyle(.white)
        .padding(AndemosSpacing.large)
        .frame(maxWidth: .infinity, minHeight: 230, alignment: .leading)
        .background(
            LinearGradient(colors: theme.heroColors, startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous)
        )
        .overlay(alignment: .topTrailing) {
            ArchedOpening()
                .strokeBorder(.white.opacity(0.12), lineWidth: 1.5)
                .frame(width: 90, height: 140)
                .padding(AndemosSpacing.large)
                .accessibilityHidden(true)
        }
        .clipShape(RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// A compact row for one saint.
struct SaintRow: View {
    let saint: SaintProfile

    var body: some View {
        let theme = saint.group.theme

        HStack(spacing: AndemosSpacing.medium) {
            ZStack {
                ArchedOpening()
                    .fill(LinearGradient(colors: theme.heroColors, startPoint: .top, endPoint: .bottom))
                Image(systemName: saint.symbolName)
                    .font(.andemos(.subheadline).weight(.medium))
                    .foregroundStyle(.white)
                    .offset(y: 4)
            }
            .frame(width: 40, height: 54)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(saint.name)
                    .font(.andemos(.body).weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text(saint.epithet)
                    .font(.andemosSerif(.footnote).italic())
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                HStack(spacing: AndemosSpacing.small) {
                    if let feast = saint.feastLabel {
                        Label(feast, systemImage: "calendar")
                    }
                    Text("\(saint.readingMinutes) min")
                }
                .font(.andemos(.caption).weight(.semibold))
                .foregroundStyle(theme.tint)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.andemos(.footnote).weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(AndemosSpacing.medium)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Saint page

/// Witness → habits → virtue → works → prayer → practice → reflection.
struct SaintDetailView: View {
    let saint: SaintProfile

    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?
    @State private var reflection = ""
    @State private var savedReflection = false
    @FocusState private var isReflecting: Bool

    private var theme: FormationTheme { saint.group.theme }

    var body: some View {
        ScrollViewReader { proxy in
        FormationPage(title: saint.name, honoring: saint.feast?.celebration) {
            SaintHeroCard(saint: saint, eyebrow: [saint.lifespan, saint.feastLabel].compactMap { $0 }.joined(separator: " · "))

            stepsBar(proxy)

            Color.clear.frame(height: 0).id("witness")
            StudyBlock(eyebrow: "Witness", title: "The story", tint: theme.tint) {
                Label(saint.place, systemImage: "mappin.and.ellipse")
                    .font(.andemos(.subheadline).weight(.medium))
                    .foregroundStyle(.secondary)
                StudyParagraphs(paragraphs: saint.story, collapses: false)
            }

            WitnessSourcesBlock(passages: WitnessSources.passages(for: saint.celebrationIDs), tint: theme.tint)

            if let monthDay = saint.feast.map({ MonthDay(month: $0.month, day: $0.day) }) ?? saint.martyrologyFeast {
                FeastDayActions(
                    invitation: FeastDayInvitation(
                        title: saint.name,
                        monthDay: monthDay,
                        passage: WitnessSources.passages(for: saint.celebrationIDs).first
                    ),
                    tint: theme.tint
                )
            }

            if let quote = saint.quote {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Image(systemName: "quote.opening")
                        .font(.andemos(.title2))
                        .foregroundStyle(theme.tint.opacity(0.6))
                        .accessibilityHidden(true)
                    Text(quote.text)
                        .font(.andemosSerif(.title3).italic())
                        .fixedSize(horizontal: false, vertical: true)
                    Text("— \(quote.source)")
                        .font(.andemos(.footnote).weight(.medium))
                        // The reader's ink, in light and dark, like every
                        // other citation.
                        .foregroundStyle(AndemosColors.mutedText)
                }
                .padding(AndemosSpacing.large)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.tint.opacity(0.07), in: RoundedRectangle(cornerRadius: AndemosRadius.large))
                .accessibilityElement(children: .combine)
            }

            StudyBlock(eyebrow: "A rule of life", title: "Habits", tint: theme.tint) {
                StudyBulletList(items: saint.habits, tint: theme.tint, symbol: "sparkle", symbolScale: .caption)
            }

            Color.clear.frame(height: 0).id("virtue")
            if !saint.virtues.isEmpty {
                StudyBlock(eyebrow: "The virtue", title: "What this life teaches", tint: theme.tint) {
                    VStack(spacing: AndemosSpacing.small) {
                        ForEach(saint.virtues) { virtue in
                            VirtueLink(virtue: virtue)
                        }
                    }
                }
            }

            StudyBlock(eyebrow: "What remains", title: "Key works", tint: theme.tint) {
                VStack(spacing: AndemosSpacing.small) {
                    ForEach(saint.keyWorks, id: \.title) { work in
                        HStack(alignment: .top, spacing: AndemosSpacing.medium) {
                            Image(systemName: "seal")
                                .foregroundStyle(AndemosColors.brass)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(work.title).font(.andemos(.subheadline).weight(.semibold))
                                Text(work.note)
                                    .font(.andemos(.footnote))
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(AndemosSpacing.medium)
                        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
                        .overlay {
                            RoundedRectangle(cornerRadius: AndemosRadius.small).strokeBorder(AndemosColors.hairline, lineWidth: 1)
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            }

            prayerCard

            Color.clear.frame(height: 0).id("practice")
            StudyBlock(eyebrow: "Today’s practice", title: .verbatim(saint.practice.title), tint: theme.tint) {
                SuggestedPracticeList(practices: [saint.practice], tint: theme.tint)
            }

            Color.clear.frame(height: 0).id("reflect")
            reflectBlock

            if !saint.patronage.isEmpty {
                StudyBlock(eyebrow: "Invoked for", title: "Patronage", tint: theme.tint) {
                    FlowLayout(spacing: AndemosSpacing.small) {
                        ForEach(saint.patronage, id: \.self) { item in
                            FormationChip(text: .verbatim(item), tint: theme.tint)
                        }
                    }
                }
            }

            if let feast = saint.feast.map({ MonthDay(month: $0.month, day: $0.day) }) ?? saint.martyrologyFeast {
                RememberFeastButton(
                    feastTitle: saint.name,
                    celebrationID: saint.feast?.celebration.id,
                    dates: [feast],
                    tint: theme.tint
                )
            }

            if let url = saint.catholicOnlineURL {
                Link(destination: url) {
                    FormationLinkRow(title: "Read more at Catholic Online", symbol: "safari", tint: theme.tint)
                }
                .buttonStyle(.plain)
            }

            StudyStatusNote()
        }
        }
    }

    /// The four movements of a saint's page, each a button that jumps to
    /// its part of the page.
    private func stepsBar(_ proxy: ScrollViewProxy) -> some View {
        let steps: [(title: LocalizedStringResource, target: String)] = [
            ("Witness", "witness"), ("Virtue", "virtue"), ("Practice", "practice"), ("Reflect", "reflect")
        ]
        return HStack(spacing: 0) {
            ForEach(Array(steps.enumerated()), id: \.offset) { offset, step in
                Button {
                    withAnimation { proxy.scrollTo(step.target, anchor: .top) }
                } label: {
                    VStack(spacing: AndemosSpacing.xSmall) {
                        Text("\(offset + 1)")
                            .font(.andemos(.caption).weight(.bold))
                            .foregroundStyle(.white)
                            .frame(width: 28, height: 28)
                            .background(theme.tint, in: Circle())
                        Text(step.title).font(.andemos(.caption).weight(.semibold)).foregroundStyle(theme.tint)
                    }
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(step.title))
                .accessibilityHint("Jumps to this part of the page")
                if offset < steps.count - 1 {
                    Rectangle().fill(theme.tint.opacity(0.3)).frame(height: 2).frame(maxWidth: 30).offset(y: -8)
                        .accessibilityHidden(true)
                }
            }
        }
    }

    private var prayerCard: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            Text("Pray")
                .font(.andemos(.caption).weight(.semibold))
                .textCase(nil)
                .opacity(0.85)
            Text(saint.prayer.title)
                .font(.andemosSerif(.title2))
            Text(saint.prayer.text)
                .font(.andemosSerif(.body))
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
            Label(saint.prayer.provenance.label, systemImage: "info.circle")
                .font(.andemos(.footnote).weight(.medium))
                .opacity(0.85)
            if let id = saint.prayer.libraryPrayerID, let prayer = PrayerLibrary.prayer(id: id) {
                NavigationLink {
                    PrayerDetailView(prayer: prayer)
                } label: {
                    Label("Open the full prayer", systemImage: "arrow.right")
                        .font(.andemos(.subheadline).weight(.semibold))
                        .padding(.horizontal, AndemosSpacing.medium)
                        .padding(.vertical, AndemosSpacing.small)
                        .background(.white.opacity(0.18), in: Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .foregroundStyle(.white)
        .padding(AndemosSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: theme.heroColors, startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous)
        )
    }

    private var reflectBlock: some View {
        StudyBlock(eyebrow: "Reflect", title: "Bring it to prayer", tint: theme.tint) {
            Text(saint.reflection)
                .font(.andemosSerif(.title3))
                .foregroundStyle(theme.tint)
                .fixedSize(horizontal: false, vertical: true)

            if appEnvironment != nil {
                if savedReflection {
                    Label("Saved to your private journal in Practice", systemImage: "checkmark.circle.fill")
                        .font(.andemos(.subheadline).weight(.semibold))
                        .foregroundStyle(AndemosColors.success)
                } else {
                    TextField("Write a few words, if you like", text: $reflection, axis: .vertical)
                        .lineLimit(3...8)
                        .focused($isReflecting)
                        .padding(AndemosSpacing.medium)
                        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
                        .overlay {
                            RoundedRectangle(cornerRadius: AndemosRadius.small).strokeBorder(AndemosColors.hairline, lineWidth: 1)
                        }

                    Button {
                        saveReflection()
                    } label: {
                        Label("Save to my journal", systemImage: "square.and.pencil")
                            .font(.andemos(.body).weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AndemosSpacing.medium)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(theme.tint)
                    .disabled(reflection.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }

            Text("Visible only to you. Never shared with a parish or sent to an AI service.")
                .andemosDisclosure()
        }
    }

    private func saveReflection() {
        guard let appEnvironment else { return }
        let body = "\(saint.name) — \(saint.reflection)\n\n\(reflection)"
        appEnvironment.perform {
            try appEnvironment.practiceEngine.saveReflection(body, on: Date())
            try appEnvironment.practiceEngine.recordFormationSession(.saintReflection, title: saint.name)
            savedReflection = true
            isReflecting = false
        }
    }
}
