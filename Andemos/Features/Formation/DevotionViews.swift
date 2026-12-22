//
//  DevotionViews.swift
//  Andemos
//
//  Chaplets, novenas, and the Way of the Cross, and the page that gathers what
//  the Church prays today: the novena under way, tonight's O Antiphon, the
//  Advent wreath, the Marian antiphon of the season, and the month's devotion.
//
//  Every devotion can be read through on one page or prayed step by step on a
//  calm full screen with a bead counter. Nothing prayed here is recorded except
//  an optional entry in the reader's own formation history, as with the other
//  guided prayers; a missed novena day costs nothing.
//

import SwiftUI

// MARK: - The Church's year of prayer

/// Every chaplet, novena, and seasonal prayer, with today's first.
struct DevotionsView: View {
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    private let theme = FormationTheme.prayer
    private var now: Date { AndemosClock.now }

    private var options: LiturgicalCalendarOptions {
        appEnvironment?.liturgicalCalendar.options ?? .universal
    }

    private var today: [TodayDevotion] {
        DevotionCalendar.today(now, liturgicalDay: appEnvironment?.liturgicalCalendar.day(for: now), options: options)
    }

    var body: some View {
        FormationPage(title: "Pray with the Church") {
            FormationDetailHeader(
                theme: theme,
                eyebrow: theme.title,
                title: "Pray with the Church",
                subtitle: "Novenas that begin on their own, chaplets prayed bead by bead, and the prayers of each season.",
                symbol: "calendar.badge.clock"
            )

            StudyBlock(eyebrow: "Today", title: "What the Church prays today", tint: theme.tint) {
                TodayDevotionList(items: today, tint: theme.tint)
                if let customs = DevotionCalendar.christmasCustoms(on: now) {
                    Label(customs, systemImage: "globe.americas")
                        .font(.andemos(.footnote))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            StudyBlock(eyebrow: "Novenas", title: "Nine days of prayer", tint: theme.tint) {
                Text("Each novena begins on its own, counted from its feast in your calendar. Join on any day; a missed day costs nothing.")
                    .andemosSupporting()
                let upcoming = DevotionCalendar.upcomingNovenas(after: now, options: options)
                ForEach(DevotionLibrary.novenas) { novena in
                    let day = DevotionCalendar.novenaDay(of: novena, on: now, options: options)
                    let start = upcoming.first { $0.devotion.id == novena.id }?.start
                    NavigationLink {
                        DevotionDetailView(devotion: novena, day: day)
                    } label: {
                        FormationLinkRow(
                            title: .verbatim(novena.title),
                            detail: .verbatim(day.map { String(localized: "Today is day \($0) of \(novena.length).") }
                                ?? start.map { String(localized: "Begins \($0.formatted(.dateTime.weekday(.wide).month(.wide).day())).") }
                                ?? novena.subtitle),
                            symbol: novena.symbolName,
                            tint: theme.tint,
                            trailing: day.map { .verbatim("\($0)/\(novena.length)") }
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            StudyBlock(eyebrow: "Chaplets", title: "Prayed on beads", tint: theme.tint) {
                ForEach(DevotionLibrary.chaplets) { chaplet in
                    NavigationLink {
                        DevotionDetailView(devotion: chaplet)
                    } label: {
                        FormationLinkRow(title: .verbatim(chaplet.title), detail: .verbatim(chaplet.subtitle), symbol: chaplet.symbolName, tint: theme.tint)
                    }
                    .buttonStyle(.plain)
                }
            }

            StudyBlock(eyebrow: "Via Crucis", title: "The Way of the Cross", tint: theme.tint) {
                NavigationLink {
                    DevotionDetailView(devotion: DevotionLibrary.stationsOfTheCross)
                } label: {
                    FormationLinkRow(
                        title: .verbatim(DevotionLibrary.stationsOfTheCross.title),
                        detail: .verbatim(DevotionLibrary.stationsOfTheCross.subtitle),
                        symbol: "cross",
                        tint: theme.tint
                    )
                }
                .buttonStyle(.plain)
            }

            StudyBlock(eyebrow: "Through the year", title: "Seasons, days, and months", tint: theme.tint) {
                let current = DevotionCalendar.season(on: now, options: options)
                ForEach(SeasonGuide.all) { guide in
                    NavigationLink {
                        SeasonGuideView(guide: guide)
                    } label: {
                        FormationLinkRow(
                            title: .verbatim(guide.season.title),
                            detail: .verbatim(guide.season.character),
                            symbol: guide.season == current ? "leaf.fill" : "leaf",
                            tint: theme.tint,
                            trailing: guide.season == current ? "Now" : nil
                        )
                    }
                    .buttonStyle(.plain)
                }
                NavigationLink {
                    WeekdayDedicationsView()
                } label: {
                    FormationLinkRow(title: "The days of the week", detail: "Each day's traditional dedication, prayer, and intention", symbol: "calendar.day.timeline.left", tint: theme.tint)
                }
                .buttonStyle(.plain)
                if let saints = PrayerLibrary.prayer(id: "prayer.common-of-saints") {
                    NavigationLink {
                        PrayerDetailView(prayer: saints)
                    } label: {
                        FormationLinkRow(title: "On a saint's feast", detail: "The collects of the saints, for any saint's day", symbol: "person.crop.circle.badge.checkmark", tint: theme.tint)
                    }
                    .buttonStyle(.plain)
                }
                NavigationLink {
                    OAntiphonsView()
                } label: {
                    FormationLinkRow(title: "The O Antiphons", detail: "December 17–23: seven names of the Messiah", symbol: "music.note", tint: theme.tint)
                }
                .buttonStyle(.plain)
                NavigationLink {
                    MonthDedicationsView()
                } label: {
                    FormationLinkRow(title: "The months of the year", detail: "Each month’s traditional devotion", symbol: "calendar", tint: theme.tint)
                }
                .buttonStyle(.plain)
                NavigationLink {
                    PrayerLibraryView()
                } label: {
                    FormationLinkRow(
                        title: "Prayer library",
                        detail: "Every prayer in Andemos, from the Sign of the Cross to the Te Deum.",
                        symbol: "books.vertical",
                        tint: theme.tint,
                        trailing: "\(PrayerLibrary.all.count)"
                    )
                }
                .buttonStyle(.plain)
            }

            Text("Texts are copied word for word from public-domain editions, each named with its prayer. Teaching notes await theological review.")
                .andemosDisclosure()
        }
    }
}

/// Today's devotions as rows that open each one.
struct TodayDevotionList: View {
    let items: [TodayDevotion]
    var tint: Color = FormationTheme.prayer.tint
    var limit: Int? = nil

    var body: some View {
        VStack(spacing: AndemosSpacing.small) {
            ForEach(limit.map { Array(items.prefix($0)) } ?? items) { item in
                NavigationLink {
                    TodayDevotionDestination(destination: item.destination)
                } label: {
                    row(item)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func row(_ item: TodayDevotion) -> some View {
        HStack(alignment: .top, spacing: AndemosSpacing.medium) {
            Image(systemName: item.symbolName)
                .font(.andemos(.body).weight(.medium))
                .foregroundStyle(tint)
                .frame(width: 40, height: 40)
                .background(tint.opacity(0.1), in: Circle())
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.eyebrow).andemosEyebrow(tracking: 1)
                Text(item.title).font(.andemos(.body).weight(.semibold))
                Text(item.detail)
                    .font(.andemos(.footnote))
                    .foregroundStyle(.secondary)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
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

/// The page a today row opens.
struct TodayDevotionDestination: View {
    let destination: TodayDevotion.Destination

    var body: some View {
        switch destination {
        case .devotion(let devotion, let day): DevotionDetailView(devotion: devotion, day: day)
        case .prayer(let prayer): PrayerDetailView(prayer: prayer)
        case .oAntiphon(let antiphon): OAntiphonsView(highlighted: antiphon)
        case .month(let month): MonthDedicationsView(highlighted: month)
        case .weekday(let dedication): WeekdayDedicationsView(highlighted: dedication)
        }
    }
}

// MARK: - A devotion

struct DevotionDetailView: View {
    let devotion: Devotion
    /// For a novena: the day being prayed today, if it is under way.
    var day: Int? = nil

    @State private var chosenDay: Int?
    @State private var isPraying = false

    private let theme = FormationTheme.prayer

    private var selectedDay: Int? {
        guard devotion.kind == .novena else { return nil }
        return chosenDay ?? day ?? 1
    }

    private var steps: [DevotionStep] { devotion.steps(forDay: selectedDay) }

    var body: some View {
        FormationPage(title: devotion.title) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: devotion.kind.title,
                title: devotion.title,
                subtitle: devotion.subtitle,
                symbol: devotion.symbolName
            )

            StudyParagraphs(paragraphs: [devotion.introduction], citation: devotion.citation, collapses: false)

            if devotion.kind == .novena {
                novenaDays
            }

            Button {
                isPraying = true
            } label: {
                Label(selectedDay.map { String(localized: "Pray day \($0) step by step") } ?? String(localized: "Pray step by step"),
                      systemImage: "play.fill")
                    .font(.andemos(.body).weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AndemosSpacing.standard)
                    .background(theme.tint, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
                    .foregroundStyle(.white)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("devotion.pray")

            StudyBlock(eyebrow: .verbatim(String(localized: "\(steps.count) steps")), title: "The prayers, written out", tint: theme.tint) {
                VStack(alignment: .leading, spacing: AndemosSpacing.large) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { offset, step in
                        DevotionStepText(number: offset + 1, step: step, tint: theme.tint)
                    }
                }
            }

            if let url = devotion.linkURL, let title = devotion.linkTitle {
                Link(destination: url) {
                    Label(title, systemImage: "safari")
                        .font(.andemos(.body).weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AndemosSpacing.medium)
                }
                .buttonStyle(.bordered)
                .tint(theme.tint)
            }

            Label(devotion.source, systemImage: "text.book.closed")
                .font(.andemos(.caption))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Text("Nothing you pray here is recorded.")
                .andemosDisclosure()
        }
        .fullScreenCover(isPresented: $isPraying) {
            DevotionSession(title: devotion.title, steps: steps, theme: theme)
                .andemosDisplayPreferences()
        }
    }

    /// The nine days, today's marked, any of them chosen to pray.
    private var novenaDays: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text(day.map { String(localized: "Today is day \($0) of \(devotion.length).") }
                 ?? String(localized: "Not under way today — any day may be prayed at any time."))
                .font(.andemos(.subheadline).weight(.semibold))
                .foregroundStyle(theme.tint)
            FlowLayout(spacing: AndemosSpacing.small) {
                ForEach(1...devotion.length, id: \.self) { number in
                    Button {
                        chosenDay = number
                    } label: {
                        FormationChip(
                            text: .verbatim(number == day ? String(localized: "\(number) · today") : "\(number)"),
                            tint: theme.tint,
                            isSelected: selectedDay == number
                        )
                    }
                    .accessibilityLabel(Text("Day \(number)"))
                }
            }
            .buttonStyle(.plain)
        }
    }
}

/// One step, read on the page.
private struct DevotionStepText: View {
    let number: Int
    let step: DevotionStep
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.small) {
                Text("\(number)")
                    .font(.andemos(.caption).weight(.bold))
                    .monospacedDigit()
                    .foregroundStyle(.white)
                    .frame(minWidth: 22, minHeight: 22)
                    .background(tint, in: Circle())
                Text(step.title).font(.andemos(.headline))
                if step.count > 1 {
                    Text("× \(step.count)")
                        .font(.andemos(.subheadline).weight(.semibold))
                        .foregroundStyle(tint)
                        .accessibilityLabel(Text("\(step.count) times"))
                }
            }
            ForEach(Array(step.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                Text(paragraph)
                    .font(.andemosSerif(.body))
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .textSelection(.enabled)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Praying step by step

/// A calm, full-screen pager through a devotion, with a bead counter for any
/// prayer said several times.
struct DevotionSession: View {
    let title: String
    let steps: [DevotionStep]
    let theme: FormationTheme

    @State private var page = 0
    /// Beads prayed on each step, kept only while the session is open.
    @State private var beads: [Int: Int] = [:]
    @Environment(\.dismiss) private var dismiss
    @Environment(\.andemosReduceMotion) private var reduceMotion
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    var body: some View {
        ZStack {
            LinearGradient(colors: theme.heroColors, startPoint: .top, endPoint: .bottom)
                .ignoresSafeArea()

            VStack(spacing: AndemosSpacing.large) {
                HStack(spacing: AndemosSpacing.medium) {
                    Text(title)
                        .font(.andemos(.subheadline).weight(.semibold))
                        .opacity(0.85)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    Button("Close", systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly)
                        .buttonStyle(.glass)
                        .buttonBorderShape(.circle)
                }
                .font(.andemos(.title3))
                .foregroundStyle(.white)

                ProgressView(value: Double(page + 1), total: Double(max(steps.count, 1)))
                    .tint(.white)
                    .accessibilityLabel(Text("Step \(page + 1) of \(steps.count)"))

                TabView(selection: $page) {
                    ForEach(Array(steps.enumerated()), id: \.offset) { offset, step in
                        ScrollView {
                            VStack(alignment: .leading, spacing: AndemosSpacing.large) {
                                Text("\(offset + 1) of \(steps.count)")
                                    .font(.andemos(.subheadline).weight(.semibold))
                                    .monospacedDigit()
                                    .opacity(0.75)
                                Text(step.title)
                                    .font(.andemosSerif(.title))
                                    .fixedSize(horizontal: false, vertical: true)
                                ForEach(Array(step.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                                    Text(paragraph)
                                        .font(.andemosSerif(.title3))
                                        .lineSpacing(5)
                                        .opacity(0.94)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                if step.count > 1 {
                                    BeadCounter(total: step.count, prayed: Binding(
                                        get: { beads[offset, default: 0] },
                                        set: { beads[offset] = $0 }
                                    ))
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
                .tabViewStyle(.page(indexDisplayMode: .never))

                Button {
                    if page < steps.count - 1 {
                        andemosSpring(reduceMotion: reduceMotion) { page += 1 }
                    } else {
                        appEnvironment?.perform {
                            try appEnvironment?.practiceEngine.recordFormationSession(.guidedPrayer, title: title)
                        }
                        dismiss()
                    }
                } label: {
                    Text(page < steps.count - 1 ? "Continue" : "Amen")
                        .font(.andemos(.body).weight(.semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AndemosSpacing.standard)
                        .background(.white, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
                        .foregroundStyle(theme.heroColors[0])
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("devotion.continue")
            }
            .padding(AndemosSpacing.large)
            .frame(maxWidth: AndemosLayout.readingWidth)
        }
    }
}

/// Tap once for each prayer said; the beads fill as you go.
private struct BeadCounter: View {
    let total: Int
    @Binding var prayed: Int

    @Environment(\.andemosReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            FlowLayout(spacing: 10) {
                ForEach(0..<total, id: \.self) { index in
                    Circle()
                        .fill(index < prayed ? Color.white : Color.white.opacity(0.22))
                        .frame(width: 22, height: 22)
                        .overlay { Circle().strokeBorder(.white.opacity(0.6), lineWidth: 1) }
                }
            }
            .accessibilityHidden(true)

            HStack(spacing: AndemosSpacing.medium) {
                Button {
                    andemosSpring(reduceMotion: reduceMotion) { prayed = min(prayed + 1, total) }
                } label: {
                    Label(prayed < total ? "Prayed one" : "All prayed", systemImage: prayed < total ? "hand.tap" : "checkmark")
                        .font(.andemos(.body).weight(.semibold))
                        .padding(.horizontal, AndemosSpacing.standard)
                        .padding(.vertical, AndemosSpacing.small)
                }
                .buttonStyle(.glass)
                .disabled(prayed >= total)
                .sensoryFeedback(.increase, trigger: prayed)
                .accessibilityValue(Text("\(prayed) of \(total)"))

                if prayed > 0 {
                    Button("Start again") { prayed = 0 }
                        .font(.andemos(.footnote))
                        .buttonStyle(.plain)
                        .opacity(0.8)
                }
            }
            Text("\(prayed) of \(total)")
                .font(.andemos(.footnote).weight(.semibold))
                .monospacedDigit()
                .opacity(0.8)
        }
    }
}

// MARK: - The O Antiphons

struct OAntiphonsView: View {
    var highlighted: OAntiphon? = nil

    private let theme = FormationTheme.prayer

    var body: some View {
        FormationPage(title: "The O Antiphons") {
            FormationDetailHeader(
                theme: theme,
                eyebrow: "Advent",
                title: "The O Antiphons",
                subtitle: "December 17–23, at Evening Prayer",
                symbol: "music.note"
            )
            StudyParagraphs(paragraphs: [
                "On the seven evenings before the Christmas Vigil, the Church sings a great antiphon before and after the Magnificat, calling on Christ by a name the prophets gave him. They are in manuscripts of the eleventh century, and the hymn “O come, O come, Emmanuel” is woven from them.",
                OAntiphon.note
            ], citation: "Isaiah 7:14; 11:1; 22:22 · CCC 524", collapses: false)

            ForEach(OAntiphon.allCases) { antiphon in
                let isToday = antiphon == (highlighted ?? OAntiphon.of(AndemosClock.now))
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    HStack {
                        Text(antiphon.dateTitle).andemosEyebrow()
                        if isToday {
                            Text("Tonight")
                                .font(.andemos(.caption2).weight(.bold))
                                .foregroundStyle(.white)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 1)
                                .background(theme.tint, in: Capsule())
                        }
                    }
                    Text(antiphon.title).font(.andemosSerif(.title3))
                    Text(antiphon.english)
                        .font(.andemosSerif(.body))
                        .fixedSize(horizontal: false, vertical: true)
                        .textSelection(.enabled)
                    Text(antiphon.latin)
                        .font(.andemosSerif(.footnote))
                        .italic()
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    CitationLabel(text: antiphon.scripture)
                }
                .padding(AndemosSpacing.standard)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(isToday ? theme.tint.opacity(0.08) : AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                .overlay {
                    RoundedRectangle(cornerRadius: AndemosRadius.medium)
                        .strokeBorder(isToday ? theme.tint.opacity(0.4) : AndemosColors.hairline, lineWidth: 1)
                }
            }

            Label(PrayerLibrary.Edition.gueranger, systemImage: "text.book.closed")
                .font(.andemos(.caption))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

// MARK: - The months

struct MonthDedicationsView: View {
    var highlighted: MonthDedication? = nil

    private let theme = FormationTheme.prayer

    var body: some View {
        FormationPage(title: "The months of the year") {
            FormationDetailHeader(
                theme: theme,
                eyebrow: "Through the year",
                title: "The months of the year",
                subtitle: "Each month’s traditional devotion, and a short prayer to carry through it",
                symbol: "calendar"
            )

            ForEach(MonthDedication.all) { month in
                let isCurrent = month == (highlighted ?? MonthDedication.of(AndemosClock.now))
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Text(month.monthName).andemosEyebrow()
                    Text(month.title).font(.andemosSerif(.title3))
                    Text(month.aspiration)
                        .font(.andemosSerif(.body))
                        .italic()
                        .fixedSize(horizontal: false, vertical: true)
                    if let id = month.prayerID, let prayer = PrayerLibrary.prayer(id: id) {
                        NavigationLink {
                            PrayerDetailView(prayer: prayer)
                        } label: {
                            Label(prayer.title, systemImage: "arrow.right.circle")
                                .font(.andemos(.subheadline).weight(.semibold))
                                .foregroundStyle(theme.tint)
                        }
                    }
                }
                .padding(AndemosSpacing.standard)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(isCurrent ? theme.tint.opacity(0.08) : AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                .overlay {
                    RoundedRectangle(cornerRadius: AndemosRadius.medium)
                        .strokeBorder(isCurrent ? theme.tint.opacity(0.4) : AndemosColors.hairline, lineWidth: 1)
                }
            }

            Label(MonthDedication.source, systemImage: "text.book.closed")
                .font(.andemos(.caption))
                .foregroundStyle(.secondary)
        }
    }
}

// MARK: - The seasons

/// One season of the Church's year: its intention, customs, prayers, and the
/// chaplets and novenas that belong to it.
struct SeasonGuideView: View {
    let guide: SeasonGuide

    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?
    private let theme = FormationTheme.prayer

    private var options: LiturgicalCalendarOptions {
        appEnvironment?.liturgicalCalendar.options ?? .universal
    }

    var body: some View {
        FormationPage(title: guide.season.title) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: "Through the year",
                title: guide.season.title,
                subtitle: guide.season.character,
                symbol: "leaf"
            )

            StudyBlock(eyebrow: "Pray for", title: "This season's intention", tint: theme.tint) {
                Text(guide.intention)
                    .font(.andemosSerif(.body))
                    .fixedSize(horizontal: false, vertical: true)
            }

            StudyBlock(eyebrow: "Prayers", title: "The season's prayers", tint: theme.tint) {
                ForEach(guide.prayers) { prayer in
                    NavigationLink {
                        PrayerDetailView(prayer: prayer)
                    } label: {
                        FormationLinkRow(title: .verbatim(prayer.title), symbol: prayer.category.symbolName, tint: theme.tint)
                    }
                    .buttonStyle(.plain)
                }
            }

            StudyBlock(eyebrow: "Chaplets and novenas", title: "Prayed step by step", tint: theme.tint) {
                ForEach(guide.devotions) { devotion in
                    let day = DevotionCalendar.novenaDay(of: devotion, on: AndemosClock.now, options: options)
                    NavigationLink {
                        DevotionDetailView(devotion: devotion, day: day)
                    } label: {
                        FormationLinkRow(
                            title: .verbatim(devotion.title),
                            detail: .verbatim(devotion.subtitle),
                            symbol: devotion.symbolName,
                            tint: theme.tint,
                            trailing: day.map { .verbatim("\($0)/\(devotion.length)") }
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            let masses = MassGuide.celebrations(in: guide.season)
            if !masses.isEmpty {
                StudyBlock(eyebrow: "At Mass", title: "The season's great liturgies", tint: theme.tint) {
                    ForEach(masses) { celebration in
                        MassCelebrationRow(celebration: celebration, tint: theme.tint)
                    }
                }
            }

            StudyBlock(eyebrow: "Customs", title: "How the Church keeps it", tint: theme.tint) {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    ForEach(guide.customs, id: \.self) { custom in
                        Label {
                            Text(custom).fixedSize(horizontal: false, vertical: true)
                        } icon: {
                            Image(systemName: "circle.fill")
                                .font(.system(size: 6))
                                .foregroundStyle(theme.tint)
                        }
                        .font(.andemos(.subheadline))
                    }
                }
            }

            Text("Customs and intentions are Andemos's summary and await theological review. Fasting and abstinence follow the law of your country; Andemos's fasting guide has the details.")
                .andemosDisclosure()
        }
    }
}

// MARK: - The days of the week

struct WeekdayDedicationsView: View {
    var highlighted: WeekdayDedication? = nil

    private let theme = FormationTheme.prayer

    var body: some View {
        FormationPage(title: "The days of the week") {
            FormationDetailHeader(
                theme: theme,
                eyebrow: "Through the year",
                title: "The days of the week",
                subtitle: "Each day's traditional dedication, a prayer, and an intention to carry",
                symbol: "calendar.day.timeline.left"
            )

            ForEach(WeekdayDedication.all) { dedication in
                let isCurrent = dedication == (highlighted ?? WeekdayDedication.of(AndemosClock.now))
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Text(dedication.dayName).andemosEyebrow()
                    Text(dedication.title).font(.andemosSerif(.title3))
                    Text(dedication.aspiration)
                        .font(.andemosSerif(.body))
                        .italic()
                        .fixedSize(horizontal: false, vertical: true)
                    Label(dedication.intention, systemImage: "hands.and.sparkles")
                        .font(.andemos(.footnote))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    if let prayer = dedication.prayer {
                        NavigationLink {
                            PrayerDetailView(prayer: prayer)
                        } label: {
                            Label(prayer.title, systemImage: "arrow.right.circle")
                                .font(.andemos(.subheadline).weight(.semibold))
                                .foregroundStyle(theme.tint)
                        }
                    }
                }
                .padding(AndemosSpacing.standard)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(isCurrent ? theme.tint.opacity(0.08) : AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                .overlay {
                    RoundedRectangle(cornerRadius: AndemosRadius.medium)
                        .strokeBorder(isCurrent ? theme.tint.opacity(0.4) : AndemosColors.hairline, lineWidth: 1)
                }
            }

            Text("First Fridays honour the Sacred Heart, and First Saturdays the Immaculate Heart of Mary.")
                .andemosSupporting()
            Label(WeekdayDedication.source, systemImage: "text.book.closed")
                .font(.andemos(.caption))
                .foregroundStyle(.secondary)
        }
    }
}
