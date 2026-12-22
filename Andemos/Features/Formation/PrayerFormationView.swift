//
//  PrayerFormationView.swift
//  Andemos
//
//  Formation 01 · Prayer — what the Church teaches about prayer, a daily rhythm
//  to borrow, the prayer library, the Rosary, and two guided prayers.
//

import SwiftUI

struct PrayerFormationView: View {
    private let theme = FormationTheme.prayer

    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    private var currentHour: Int { Calendar.current.component(.hour, from: AndemosClock.now) }
    private var todaysMysteries: RosaryMysterySet { .suggested(for: AndemosClock.now) }

    var body: some View {
        FormationPage(title: theme.title) {
            FormationHero(theme: theme, tagline: "The raising of the mind and heart to God")

            // To pray first, then to learn: the Rosary, the guided prayers,
            // and every prayer are the first thing here, one tap from Home.
            guidesBlock
            rhythmBlock

            // Time before the Blessed Sacrament, guided at your own pace.
            NavigationLink {
                AdorationGuideView()
            } label: {
                FormationLinkRow(
                    title: "Eucharistic Adoration",
                    detail: "Stay a few minutes, an hour, or as long as you like — with what to pray",
                    symbol: "sun.max",
                    tint: theme.tint
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("prayer.adoration")

            StudyStatusNote()

            StudyBlock(eyebrow: "What prayer is", title: "A surge of the heart", tint: theme.tint) {
                StudyParagraphs(paragraphs: PrayerStudy.introduction, citation: PrayerStudy.introductionCitation)
            }

            FormationOrnament()

            StudyBlock(eyebrow: "Five forms", title: "How the Church prays", tint: theme.tint) {
                VStack(spacing: AndemosSpacing.small) {
                    ForEach(Array(PrayerStudy.forms.enumerated()), id: \.element.id) { offset, form in
                        ExpandableStudySection(section: form, tint: theme.tint, index: offset + 1)
                    }
                }
            }

            StudyBlock(eyebrow: "Three expressions", title: "Vocal, meditative, contemplative", tint: theme.tint) {
                // Full width, one under another: these are paragraphs, too
                // long for a two-column grid without breaking words.
                VStack(spacing: AndemosSpacing.medium) {
                    ForEach(Array(PrayerStudy.expressions.enumerated()), id: \.element.id) { offset, expression in
                        expressionCard(expression, symbol: ["text.bubble", "brain.head.profile", "eye"][offset % 3])
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            }

            battleCard

            StudyBlock(eyebrow: "Make it yours", title: "Add to your rule of life", tint: theme.tint) {
                SuggestedPracticeList(practices: PrayerStudy.practices, tint: theme.tint)
            }

            StudyBlock(eyebrow: "Self-review", title: "Test your understanding", tint: theme.tint) {
                StudyCardDeck(cards: PrayerStudy.cards, tint: theme.tint)
            }

            StudyBlock(eyebrow: "Go to the source", title: "Sources", tint: theme.tint) {
                StudySourcesList(sources: PrayerStudy.sources, tint: theme.tint)
                LiturgicalTextsLine()
            }
        }
    }

    // MARK: - Rhythm

    private var rhythmBlock: some View {
        StudyBlock(eyebrow: "A day of prayer", title: "Pray through the day", tint: theme.tint) {
            VStack(spacing: AndemosSpacing.small) {
                ForEach(PrayerStudy.rhythm) { moment in
                    NavigationLink {
                        rhythmDestination(moment)
                    } label: {
                        rhythmRow(moment, isNow: moment.isCurrent(hour: currentHour))
                    }
                    .buttonStyle(.plain)
                }
            }
            Text(PrayerStudy.rhythmNote).andemosSupporting()
            CitationLabel(text: PrayerStudy.rhythmCitation)
        }
    }

    @ViewBuilder
    private func rhythmDestination(_ moment: PrayerRhythm) -> some View {
        if let guide = moment.guide {
            GuidedPrayerView(guide: guide, theme: theme)
        } else if let id = moment.prayerID, let prayer = PrayerLibrary.prayer(id: id) {
            PrayerDetailView(prayer: prayer)
        } else {
            PrayerLibraryView()
        }
    }

    private func rhythmRow(_ moment: PrayerRhythm, isNow: Bool) -> some View {
        HStack(spacing: AndemosSpacing.medium) {
            Image(systemName: moment.symbolName)
                .font(.andemos(.body).weight(.medium))
                .foregroundStyle(isNow ? Color.white : theme.tint)
                .frame(width: 40, height: 40)
                .background(isNow ? AnyShapeStyle(theme.tint) : AnyShapeStyle(theme.tint.opacity(0.1)), in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: AndemosSpacing.small) {
                    Text(moment.time).andemosEyebrow(tracking: 1)
                    if isNow {
                        Text("Now")
                            .font(.andemos(.caption2).weight(.bold))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 1)
                            .background(theme.tint, in: Capsule())
                    }
                }
                Text(moment.title).font(.andemos(.body).weight(.semibold))
                Text(moment.detail)
                    .font(.andemos(.footnote))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.andemos(.footnote).weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(AndemosSpacing.medium)
        .background(isNow ? theme.tint.opacity(0.08) : AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium)
                .strokeBorder(isNow ? theme.tint.opacity(0.4) : AndemosColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityValue(isNow ? "Suggested for now" : "")
    }

    // MARK: - Guides

    private var guidesBlock: some View {
        StudyBlock(eyebrow: "Pray now", title: "Guides and prayers", tint: theme.tint) {
            NavigationLink {
                RosaryView(theme: theme)
            } label: {
                FormationLinkRow(
                    title: "The Holy Rosary",
                    detail: "Today: \(todaysMysteries.title). With a guided bead counter.",
                    symbol: todaysMysteries.symbolName,
                    tint: theme.tint
                )
            }
            .buttonStyle(.plain)

            NavigationLink {
                DevotionsView()
            } label: {
                FormationLinkRow(
                    title: "Pray with the Church",
                    detail: .verbatim(todaysDevotionsDetail),
                    symbol: "calendar.badge.clock",
                    tint: theme.tint
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("prayer.devotions")

            NavigationLink {
                DevotionDetailView(devotion: DevotionLibrary.divineMercy)
            } label: {
                FormationLinkRow(
                    title: .verbatim(DevotionLibrary.divineMercy.title),
                    detail: .verbatim(DevotionLibrary.divineMercy.subtitle),
                    symbol: DevotionLibrary.divineMercy.symbolName,
                    tint: theme.tint
                )
            }
            .buttonStyle(.plain)

            ForEach(GuidedPrayer.allCases) { guide in
                NavigationLink {
                    GuidedPrayerView(guide: guide, theme: theme)
                } label: {
                    FormationLinkRow(title: .verbatim(guide.title), detail: .verbatim(guide.subtitle), symbol: guide.symbolName, tint: theme.tint)
                }
                .buttonStyle(.plain)
            }

            NavigationLink {
                PrayerLibraryView()
            } label: {
                FormationLinkRow(
                    title: "Prayer library",
                    detail: .verbatim(String(localized: "Traditional prayers of the Church, in \(PrayerCategory.allCases.count) collections.")),
                    symbol: "books.vertical",
                    tint: theme.tint,
                    trailing: "\(PrayerLibrary.all.count)"
                )
            }
            .buttonStyle(.plain)
        }
    }

    /// Novenas under way and the season's prayers, in a line.
    private var todaysDevotionsDetail: String {
        let novenas = DevotionCalendar.novenasUnderWay(on: AndemosClock.now, options: appEnvironment?.liturgicalCalendar.options ?? .universal)
        if let first = novenas.first {
            return String(localized: "Today: day \(first.day) of the \(first.devotion.title). Chaplets, novenas, and the Stations.")
        }
        return String(localized: "Novenas, chaplets, the Stations of the Cross, and the prayers of each season.")
    }

    // MARK: - Cards

    private func expressionCard(_ section: StudySection, symbol: String) -> some View {
        HStack(alignment: .top, spacing: AndemosSpacing.standard) {
            Image(systemName: symbol)
                .font(.andemos(.title3))
                .foregroundStyle(theme.tint)
                .frame(width: 44, height: 44)
                .background(theme.tint.opacity(0.1), in: RoundedRectangle(cornerRadius: AndemosRadius.small))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                Text(section.title).font(.andemos(.headline))
                StudyParagraphs(paragraphs: section.paragraphs, citation: section.citation)
            }
        }
        .padding(AndemosSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
    }

    private var battleCard: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            Label("When prayer is hard", systemImage: "cloud.sun")
                .font(.andemos(.caption).weight(.semibold))
                .textCase(nil)
                .opacity(0.85)
            Text(PrayerStudy.battle.title)
                .font(.andemosSerif(.title2))
            ForEach(Array(PrayerStudy.battle.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph).andemosBody()
            }
            if let citation = PrayerStudy.battle.citation {
                CitationLabel(text: citation)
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
}

// MARK: - Prayer library

struct PrayerLibraryView: View {
    @State private var query = ""
    @State private var category: PrayerCategory?

    private let tint = FormationTheme.prayer.tint

    private var results: [Prayer] {
        let matches = PrayerLibrary.search(query)
        guard let category else { return matches }
        return matches.filter { $0.category == category }
    }

    var body: some View {
        FormationPage(title: "Prayer library") {
            FormationDetailHeader(
                theme: .prayer,
                eyebrow: "Prayer",
                title: "Prayer library",
                subtitle: "Traditional English texts in long common use.",
                symbol: "books.vertical"
            )

            // Wrapped onto as many lines as it needs, never a sideways row.
            FlowLayout(spacing: AndemosSpacing.small) {
                Button { category = nil } label: {
                    FormationChip(text: "All", tint: tint, isSelected: category == nil)
                }
                ForEach(PrayerCategory.allCases) { item in
                    Button { category = (category == item) ? nil : item } label: {
                        FormationChip(text: .verbatim(item.title), symbol: item.symbolName, tint: tint, isSelected: category == item)
                    }
                }
            }
            .buttonStyle(.plain)

            if results.isEmpty {
                ContentUnavailableView.search(text: query)
            } else {
                ForEach(PrayerCategory.allCases) { section in
                    let prayers = results.filter { $0.category == section }
                    if !prayers.isEmpty {
                        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                            Label(section.title, systemImage: section.symbolName)
                                .font(.andemos(.headline))
                                .foregroundStyle(tint)
                            ForEach(prayers) { prayer in
                                NavigationLink {
                                    PrayerDetailView(prayer: prayer)
                                } label: {
                                    prayerRow(prayer)
                                }
                                .buttonStyle(.plain)
                                // Press and hold to read the whole prayer, copy it, or share it.
                                .contextMenu {
                                    Button("Copy prayer", systemImage: "doc.on.doc") {
                                        UIPasteboard.general.string = "\(prayer.title)\n\n\(prayer.text)"
                                    }
                                    ShareLink(item: "\(prayer.title)\n\n\(prayer.text)") {
                                        Label("Share this prayer", systemImage: "square.and.arrow.up")
                                    }
                                } preview: {
                                    PrayerPeek(prayer: prayer)
                                }
                            }
                        }
                    }
                }
            }

            LiturgicalTextsLine()
        }
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "Search prayers")
    }

    private func prayerRow(_ prayer: Prayer) -> some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
            HStack {
                Text(prayer.title).font(.andemos(.body).weight(.semibold)).foregroundStyle(.primary)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.andemos(.footnote).weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            Text(prayer.text)
                .font(.andemosSerif(.footnote))
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding(AndemosSpacing.medium)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.small).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
    }
}

struct PrayerDetailView: View {
    let prayer: Prayer

    private let theme = FormationTheme.prayer

    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    /// Saving a prayer is for signed-in readers; praying it never is.
    private var canSave: Bool {
        appEnvironment.map { ((try? $0.accountStore.profile()) ?? nil) != nil } ?? false
    }

    var body: some View {
        FormationPage(title: prayer.title) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: prayer.category.title,
                title: prayer.title,
                symbol: prayer.category.symbolName
            )

            // A guide for parents, never a limit (Learn › Age by age).
            if let stage = FaithStage.whereOftenLearned(prayerID: prayer.id) {
                Label("Often learned: \(stage.title), \(stage.ages).", systemImage: "figure.and.child.holdinghands")
                    .font(.andemos(.caption))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: AndemosSpacing.standard) {
                Image(systemName: "quote.opening")
                    .font(.andemos(.title))
                    .foregroundStyle(theme.tint.opacity(0.5))
                    .accessibilityHidden(true)
                Text(prayer.text)
                    .font(.andemosSerif(.title3))
                    .lineSpacing(6)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
            .padding(AndemosSpacing.large)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous)
                    .strokeBorder(AndemosColors.hairline, lineWidth: 1)
            }

            if let note = prayer.note {
                StudyBlock(eyebrow: "About this prayer", title: "Origin and use", tint: theme.tint) {
                    Text(note).andemosBody()
                }
            }

            if let source = prayer.source {
                Label(source, systemImage: "text.book.closed")
                    .font(.andemos(.caption))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityLabel(Text("Text from \(source)"))
            }

            ShareLink(item: "\(prayer.title)\n\n\(prayer.text)") {
                Label("Share this prayer", systemImage: "square.and.arrow.up")
                    .font(.andemos(.body).weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AndemosSpacing.medium)
            }
            .buttonStyle(.bordered)
            .tint(theme.tint)
        }
        .toolbar {
            if canSave, let members = appEnvironment?.memberStore {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        members.toggleSaved(prayer)
                    } label: {
                        Label(members.isSaved(prayer) ? "Remove from saved prayers" : "Save this prayer",
                              systemImage: members.isSaved(prayer) ? "bookmark.fill" : "bookmark")
                    }
                    .accessibilityIdentifier("prayer.save")
                }
            }
        }
    }
}

/// A prayer's full text, as it shows when its row is pressed and held.
private struct PrayerPeek: View {
    let prayer: Prayer

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            Text(prayer.title)
                .font(.andemosSerif(.title2))
            Text(prayer.text)
                .font(.andemosSerif(.body))
                .lineSpacing(5)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(AndemosSpacing.large)
        .frame(width: 340, alignment: .leading)
        .background(AndemosColors.surface)
    }
}

// MARK: - Rosary

struct RosaryView: View {
    let theme: FormationTheme

    @State private var selection: RosaryMysterySet = .suggested(for: AndemosClock.now)

    private var suggested: RosaryMysterySet { .suggested(for: AndemosClock.now) }

    var body: some View {
        FormationPage(title: "The Rosary") {
            FormationDetailHeader(
                theme: theme,
                eyebrow: "Prayer",
                title: "The Holy Rosary",
                subtitle: "Today the Church suggests the \(suggested.title).",
                symbol: "circle.dotted"
            )

            StudyParagraphs(paragraphs: [RosaryGuide.introduction], citation: RosaryGuide.introductionCitation)

            AndemosChoiceChips(
                items: RosaryMysterySet.allCases,
                selection: $selection,
                value: { $0 },
                title: { $0.shortTitle },
                tint: theme.tint
            )

            // To pray first: the start of the Rosary right under the sets.
            NavigationLink {
                RosaryPrayerView(set: selection, theme: theme)
            } label: {
                // The argument is always a mystery-set title ("Joyful Mysteries"), so the
                // phrase needs no plural or gender handling beyond the translator note.
                Label(String(localized: "Pray the \(selection.title)", comment: "Rosary start button. %@ is always a mystery-set title, such as “Joyful Mysteries”."), systemImage: "play.fill")
                    .font(.andemos(.body).weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AndemosSpacing.xSmall)
            }
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.capsule)
            .controlSize(.large)
            .tint(theme.tint)
            .accessibilityIdentifier("rosary.start")

            VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                HStack {
                    Label(selection.title, systemImage: selection.symbolName)
                        .font(.andemos(.headline))
                        .foregroundStyle(theme.tint)
                    Spacer()
                    if selection == suggested {
                        FormationChip(text: "Today", tint: theme.tint, isSelected: true)
                    }
                }
                Text("Traditionally prayed on \(selection.traditionalDays).")
                    .andemosSupporting()

                ForEach(Array(selection.mysteries.enumerated()), id: \.element.id) { offset, mystery in
                    mysteryRow(mystery, decade: offset + 1)
                }
            }
            .padding(AndemosSpacing.standard)
            .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.large))
            .overlay {
                RoundedRectangle(cornerRadius: AndemosRadius.large).strokeBorder(AndemosColors.hairline, lineWidth: 1)
            }


            StudyBlock(eyebrow: "How to pray it", title: "The shape of the Rosary", tint: theme.tint) {
                StudyBulletList(items: [
                    "Opening: Sign of the Cross, Apostles’ Creed, Our Father, three Hail Marys, Glory Be.",
                    "Each decade: announce the mystery, then an Our Father, ten Hail Marys, a Glory Be, and the Fatima Prayer.",
                    "Closing: Hail, Holy Queen, and the Sign of the Cross."
                ], tint: theme.tint)
            }
        }
    }

    private func mysteryRow(_ mystery: RosaryMystery, decade: Int) -> some View {
        HStack(alignment: .top, spacing: AndemosSpacing.medium) {
            Text("\(decade)")
                .font(.andemosSerif(.title3).weight(.semibold))
                .foregroundStyle(theme.tint)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(mystery.title).font(.andemos(.body).weight(.semibold))
                Text(mystery.scripture)
                    .font(.andemos(.footnote).weight(.medium))
                    .foregroundStyle(.secondary)
                Text("Fruit: \(mystery.fruit)")
                    .font(.andemos(.footnote))
                    .foregroundStyle(theme.tint)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

/// Prays the Rosary one step at a time, along the beads: tap the prayer or
/// swipe it to go on, or tap any bead to go straight to it.
struct RosaryPrayerView: View {
    let set: RosaryMysterySet
    let theme: FormationTheme

    @State private var index = 0
    /// Which way the reader last moved, so the prayer slides in from there.
    @State private var isMovingForward = true
    @Environment(\.dismiss) private var dismiss
    @Environment(\.andemosReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    @State private var liveActivity = RosaryLiveActivity()

    private var steps: [RosaryStep] { RosaryGuide.steps(for: set) }

    private var isOnLastStep: Bool { index >= steps.count - 1 }

    /// Today's color, so the Lock Screen matches the app.
    private var colorName: String {
        appEnvironment?.liturgicalCalendar.day(for: AndemosClock.now)?.themeColor.rawValue ?? "green"
    }
    private var step: RosaryStep { steps[min(index, steps.count - 1)] }

    var body: some View {
        VStack(spacing: 0) {
            progressHeader
            ScrollView {
                VStack(alignment: .leading, spacing: AndemosSpacing.large) {
                    RosaryChaplet(
                        steps: steps,
                        index: index,
                        tint: theme.tint,
                        onSelect: { jump(to: $0) },
                        onAdjust: { move(by: $0) },
                        accessibilityValue: beadDescription
                    )
                    // Smaller at the largest text sizes, so the prayer
                    // itself stays near the top.
                    .frame(height: dynamicTypeSize.isAccessibilitySize ? 200 : 250)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AndemosSpacing.medium)
                    // Held apart from the season's drawing behind the page.
                    .background(AndemosColors.surface.opacity(0.72), in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous))
                    .accessibilityIdentifier("rosary.beads")

                    stepCard
                        .id(index)
                        .transition(stepTransition)
                        // Like moving a finger to the next bead: tap the
                        // prayer, or swipe it, to go on.
                        .contentShape(Rectangle())
                        .onTapGesture { if !isOnLastStep { move(by: 1) } }
                        .simultaneousGesture(
                            DragGesture(minimumDistance: 24)
                                .onEnded { value in
                                    let horizontal = value.translation.width
                                    guard abs(horizontal) > abs(value.translation.height) * 1.5, abs(horizontal) > 50 else { return }
                                    move(by: horizontal < 0 ? 1 : -1)
                                }
                        )
                        .accessibilityAction(named: "Next bead") { move(by: 1) }
                        .accessibilityAction(named: "Previous bead") { move(by: -1) }
                    if index == 0 {
                        Label("Tap the prayer or Next to move to each bead.", systemImage: "hand.tap")
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(AndemosSpacing.large)
                .andemosPage()
            }
            .scrollBounceBehavior(.basedOnSize)
            controls
        }
        .andemosScreenBackground()
        // A light tap with each bead, as the beads pass through the fingers,
        // and a firmer one at each decade's large bead.
        .andemosHaptic(.bead, trigger: index) { _, new in steps[min(new, steps.count - 1)].kind != .mystery }
        .andemosHaptic(.decade, trigger: index) { _, new in steps[min(new, steps.count - 1)].kind == .mystery }
        .navigationTitle(set.title)
        .navigationBarTitleDisplayMode(.inline)
        // The place in the Rosary follows the reader onto the Lock Screen.
        .onAppear { liveActivity.start(set: set, colorName: colorName, at: step) }
        .onChange(of: index) { liveActivity.update(set: set, step: step, isFinished: isOnLastStep) }
        .onDisappear { liveActivity.end(set: set, step: step, isFinished: isOnLastStep) }
    }

    private var stepTransition: AnyTransition {
        if reduceMotion { return .opacity }
        return .asymmetric(
            insertion: .push(from: isMovingForward ? .trailing : .leading),
            removal: .opacity
        )
    }

    private var stageLabel: String {
        if let decade = step.decade {
            return String(localized: "Decade \(decade) of 5", comment: "Rosary: which of the five decades is being prayed.")
        }
        return index < steps.count / 2
            ? String(localized: "Opening prayers", comment: "Rosary: the prayers on the pendant, before the first decade.")
            : String(localized: "Closing prayers", comment: "Rosary: the prayers after the fifth decade.")
    }

    /// What VoiceOver reads for the beads: the stage, and the bead.
    private var beadDescription: String {
        if let bead = step.beadNumber {
            let total = step.decade != nil ? 10 : 3
            return String(localized: "\(stageLabel), bead \(bead) of \(total)", comment: "VoiceOver value of the Rosary beads: the stage (e.g. “Decade 2 of 5”), then the bead within it.")
        }
        return stageLabel
    }

    private var progressHeader: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            HStack(alignment: .firstTextBaseline) {
                Text(stageLabel).andemosEyebrow()
                Spacer()
                Text("\(index + 1) of \(steps.count)")
                    .font(.andemos(.caption).weight(.medium))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .contentTransition(reduceMotion ? .identity : .numericText(value: Double(index)))
            }
            ProgressView(value: Double(index + 1), total: Double(steps.count))
                .tint(theme.tint)
        }
        .padding(.horizontal, AndemosSpacing.large)
        .padding(.vertical, AndemosSpacing.medium)
        .background(AndemosColors.surface)
    }

    @ViewBuilder
    private var stepCard: some View {
        if step.kind == .mystery, let decade = step.decade {
            let mystery = set.mysteries[decade - 1]
            let pane = LiturgicalTheme.resolve(set.liturgicalColor)
            VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                HStack(alignment: .center, spacing: AndemosSpacing.standard) {
                    MysteryRoseWindow(set: set, decade: decade, ink: pane.onEmphasisSurface)
                    Text(set.decadeTitle(decade))
                        .font(.andemos(.subheadline).weight(.semibold))
                        .foregroundStyle(pane.onEmphasisSurface.opacity(0.85))
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text(mystery.title)
                    .font(.andemosSerif(.largeTitle))
                    .foregroundStyle(pane.onEmphasisSurface)
                    .fixedSize(horizontal: false, vertical: true)
                GoldRule()
                Label(mystery.scripture, systemImage: "book.closed")
                    .font(.andemos(.subheadline).weight(.semibold))
                    .foregroundStyle(pane.onEmphasisSurface.opacity(0.9))
                Text("Fruit of the mystery: \(mystery.fruit)")
                    .font(.andemosSerif(.body).italic())
                    .foregroundStyle(pane.onEmphasisSurface)
                    .fixedSize(horizontal: false, vertical: true)
                Text("Pause and picture the scene before beginning the decade.")
                    .font(.andemos(.footnote))
                    .foregroundStyle(pane.onEmphasisSurface.opacity(0.85))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(AndemosSpacing.large)
            .frame(maxWidth: .infinity, alignment: .leading)
            .overlay(alignment: .topTrailing) {
                SacredMark(set.sacredSymbol, size: 30)
                    .foregroundStyle(LiturgicalTheme.haloGold)
                    .padding(AndemosSpacing.large)
            }
            .andemosSacredSurface(set.liturgicalColor, gold: true)
            .accessibilityElement(children: .combine)
        } else {
            VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                Text(step.title)
                    .font(.andemosSerif(.title))
                    .fixedSize(horizontal: false, vertical: true)
                if let id = step.prayerID, let prayer = PrayerLibrary.prayer(id: id) {
                    Text(prayer.text)
                        .andemosSacredText()
                }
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
    }

    private var controls: some View {
        GlassEffectContainer(spacing: AndemosSpacing.medium) {
            HStack(spacing: AndemosSpacing.medium) {
                Button {
                    move(by: -1)
                } label: {
                    Label("Back", systemImage: "chevron.left")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AndemosSpacing.xSmall)
                }
                .buttonStyle(.glass)
                .disabled(index == 0)

                if index < steps.count - 1 {
                    Button {
                        move(by: 1)
                    } label: {
                        Label("Next", systemImage: "chevron.right")
                            .labelStyle(TrailingIconLabelStyle())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AndemosSpacing.xSmall)
                    }
                    .buttonStyle(.glassProminent)
                } else {
                    Button {
                        // A Rosary prayed to the end is noted for Impact, once a day.
                        appEnvironment?.perform {
                            try appEnvironment?.practiceEngine.recordFormationSession(.rosary, title: set.title)
                        }
                        dismiss()
                    } label: {
                        Label("Amen", systemImage: "checkmark")
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, AndemosSpacing.xSmall)
                    }
                    .buttonStyle(.glassProminent)
                }
            }
            .controlSize(.large)
            .buttonBorderShape(.capsule)
            .tint(theme.tint)
        }
        .font(.andemos(.body).weight(.semibold))
        .padding(.horizontal, AndemosSpacing.large)
        .padding(.vertical, AndemosSpacing.medium)
        // Clear of the floating tab bar, so Back and Next are fully tappable.
        .padding(.bottom, AndemosTabBar.reservedHeight)
        .background(AndemosColors.surface)
    }

    private func move(by delta: Int) {
        jump(to: index + delta)
    }

    private func jump(to target: Int) {
        let target = min(max(target, 0), steps.count - 1)
        guard target != index else { return }
        isMovingForward = target > index
        andemosSpring(reduceMotion: reduceMotion) { index = target }
    }
}

/// Puts the icon after the title, for forward buttons.
struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: AndemosSpacing.small) {
            configuration.title
            configuration.icon
        }
    }
}

// MARK: - Guided prayers

/// A Scripture passage to pray with, written out in full.
struct ScriptureReading: Hashable, Sendable {
    let reference: String
    let text: String

    /// Today's passage from the daily invitations.
    static func today(_ date: Date = AndemosClock.now) -> ScriptureReading? {
        guard let invitation = DailyInvitationLibrary.invitation(for: date),
              let text = invitation.passageText else { return nil }
        return ScriptureReading(reference: invitation.scriptureReference, text: text)
    }
}

/// The passage, set apart like a page of the lectionary.
struct ScriptureReadingCard: View {
    let reading: ScriptureReading
    var tint: Color = AndemosColors.accent
    var onDark = false

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Label(reading.reference, systemImage: "book.closed")
                .font(.andemos(.subheadline).weight(.semibold))
                .foregroundStyle(onDark ? Color.white.opacity(0.85) : tint)
            Text(reading.text)
                .font(.andemosSerif(.title3))
                .lineSpacing(5)
                .foregroundStyle(onDark ? Color.white : Color.primary)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
            Text("Douay-Rheims Bible")
                .font(.andemos(.caption))
                .foregroundStyle(onDark ? Color.white.opacity(0.7) : .secondary)
        }
        .padding(AndemosSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            onDark ? AnyShapeStyle(Color.white.opacity(0.12)) : AnyShapeStyle(AndemosColors.surface),
            in: RoundedRectangle(cornerRadius: AndemosRadius.medium)
        )
        .accessibilityElement(children: .combine)
    }
}

struct GuidedPrayerView: View {
    let guide: GuidedPrayer
    let theme: FormationTheme
    /// The passage for Lectio Divina; today's when none is given.
    var reading: ScriptureReading? = nil

    @State private var isPraying = false

    private var passage: ScriptureReading? {
        guard guide == .lectio else { return nil }
        return reading ?? .today()
    }

    var body: some View {
        FormationPage(title: guide.title) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: theme.title,
                title: guide.title,
                subtitle: guide.subtitle,
                symbol: guide.symbolName
            )

            StudyParagraphs(paragraphs: [guide.introduction], citation: guide.citation)

            if let passage {
                ScriptureReadingCard(reading: passage, tint: theme.tint)
            }

            Button {
                isPraying = true
            } label: {
                Label("Pray step by step", systemImage: "play.fill")
                    .font(.andemos(.body).weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AndemosSpacing.standard)
                    .background(theme.tint, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)

            StudyBlock(eyebrow: "\(guide.steps.count) movements", title: "The steps", tint: theme.tint) {
                NumberedSteps(steps: guide.steps, tint: theme.tint)
            }

            Text("Nothing you think or pray here is recorded.")
                .andemosDisclosure()
        }
        .fullScreenCover(isPresented: $isPraying) {
            GuidedPrayerSession(guide: guide, theme: theme, reading: passage)
                .andemosDisplayPreferences()
        }
    }
}

/// A calm, full-screen pager through a guided prayer.
private struct GuidedPrayerSession: View {
    let guide: GuidedPrayer
    let theme: FormationTheme
    let reading: ScriptureReading?

    @State private var page = 0
    /// A slow, steady breath to pray at, chosen by the reader. Never saved.
    @State private var breathes = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.andemosReduceMotion) private var reduceMotion
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    var body: some View {
        ZStack {
            LinearGradient(colors: theme.heroColors, startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: AndemosSpacing.large) {
                HStack(spacing: AndemosSpacing.medium) {
                    Text(guide.title)
                        .font(.andemos(.subheadline).weight(.semibold))
                        .opacity(0.85)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    Toggle(isOn: $breathes.animation(reduceMotion ? nil : AndemosMotion.spring)) {
                        Label("Breathing pace", systemImage: "wind")
                    }
                    .toggleStyle(.button)
                    .labelStyle(.iconOnly)
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .accessibilityIdentifier("guided.breathing")
                    Button("Close", systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.glass)
                        .buttonBorderShape(.circle)
                }
                .font(.andemos(.title3))
                .foregroundStyle(.white)

                if breathes {
                    BreathingPace()
                        .transition(reduceMotion ? .opacity : .scale(scale: 0.9).combined(with: .opacity))
                }

                TabView(selection: $page) {
                    ForEach(Array(guide.steps.enumerated()), id: \.element.id) { offset, step in
                        // Each page scrolls, so a long prayer is never cut off.
                        ScrollView {
                            VStack(alignment: .leading, spacing: AndemosSpacing.large) {
                                Text("\(offset + 1) of \(guide.steps.count)")
                                    .font(.andemos(.subheadline).weight(.semibold))
                                    .monospacedDigit()
                                    .opacity(0.75)
                                Text(step.title)
                                    .font(.andemosSerif(.largeTitle))
                                    .fixedSize(horizontal: false, vertical: true)
                                ForEach(Array(step.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                                    Text(paragraph)
                                        .font(.andemosSerif(.title3))
                                        .lineSpacing(5)
                                        .opacity(0.92)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                if guide.passageStepIndices.contains(offset), let reading {
                                    ScriptureReadingCard(reading: reading, onDark: true)
                                }
                            }
                            .padding(.vertical, AndemosSpacing.large)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .scrollIndicators(.visible, axes: .vertical)
                        .foregroundStyle(.white)
                        .tag(offset)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))

                Button {
                    if page < guide.steps.count - 1 {
                        andemosSpring(reduceMotion: reduceMotion) { page += 1 }
                    } else {
                        appEnvironment?.perform {
                            try appEnvironment?.practiceEngine.recordFormationSession(.guidedPrayer, title: guide.title)
                        }
                        dismiss()
                    }
                } label: {
                    Text(page < guide.steps.count - 1 ? "Continue" : "Amen")
                        .font(.andemos(.body).weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AndemosSpacing.standard)
                        .background(.white, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
                        .foregroundStyle(theme.heroColors[0])
                }
                .buttonStyle(.plain)
            }
            .padding(AndemosSpacing.large)
            .frame(maxWidth: AndemosLayout.readingWidth)
        }
    }
}

/// A slow breath to pray at: in for four seconds, out for six, with a soft
/// tap at each turn. The circle grows and settles; with Reduce Motion only
/// the words change.
struct BreathingPace: View {
    static let inhale: Double = 4
    static let exhale: Double = 6

    @State private var isBreathingIn = true
    @Environment(\.andemosReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .title) private var side: CGFloat = 54

    var body: some View {
        HStack(spacing: AndemosSpacing.standard) {
            ZStack {
                Circle()
                    .fill(.white.opacity(0.18))
                Circle()
                    .strokeBorder(.white.opacity(0.7), lineWidth: 1.5)
                    .scaleEffect(reduceMotion ? 1 : (isBreathingIn ? 1 : 0.5))
            }
            .frame(width: side, height: side)
            .accessibilityHidden(true)

            Text(isBreathingIn ? LocalizedStringKey("Breathe in") : LocalizedStringKey("Breathe out"))
                .font(.andemosSerif(.title3))
                .contentTransition(.opacity)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .foregroundStyle(.white)
        .padding(AndemosSpacing.medium)
        .glassEffect(.clear, in: RoundedRectangle(cornerRadius: AndemosRadius.large, style: .continuous))
        .andemosHaptic(.breath, trigger: isBreathingIn)
        // One steady description rather than a word read out every few seconds.
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Breathing pace: in for four seconds, out for six"))
        .task {
            while !Task.isCancelled {
                withAnimation(.easeInOut(duration: Self.inhale)) { isBreathingIn = true }
                try? await Task.sleep(for: .seconds(Self.inhale))
                guard !Task.isCancelled else { return }
                withAnimation(.easeInOut(duration: Self.exhale)) { isBreathingIn = false }
                try? await Task.sleep(for: .seconds(Self.exhale))
            }
        }
    }
}
