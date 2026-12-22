//
//  CatechismView.swift
//  Andemos
//
//  Learn › The Catechism: the Catechism of the Catholic Church in its four
//  parts, topic by topic, and The generous life. Every topic is a study note
//  (shown with its review status) that sends the reader to the paragraphs
//  themselves. Nothing here is behind a plan.
//

import SwiftUI

extension CatechismPart {
    /// The Learn theme whose color the part wears.
    var theme: FormationTheme {
        switch self {
        case .profession: .scripture
        case .celebration: .sacramentalLife
        case .life: .virtue
        case .prayer: .prayer
        }
    }
}

extension CatechismTopic {
    var theme: FormationTheme { part?.theme ?? .charity }
}

// MARK: - The Catechism

struct CatechismView: View {

    var body: some View {
        FormationPage(title: String(localized: "The Catechism")) {
            VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                Text("Catechism of the Catholic Church").andemosEyebrow()
                Text("The faith, in four parts").andemosDisplay()
                Text("What we believe, how we celebrate, how we live, and how we pray. Each topic opens the paragraphs themselves.")
                    .andemosSupporting()
            }

            StudyStatusNote()

            StudyBlock(eyebrow: "Four pillars", title: "The parts of the Catechism", tint: AndemosColors.brass) {
                VStack(spacing: AndemosSpacing.small) {
                    ForEach(CatechismPart.allCases) { part in
                        NavigationLink {
                            CatechismPartView(part: part)
                        } label: {
                            FormationLinkRow(
                                title: .verbatim("\(part.numeral). \(part.title)"),
                                detail: .verbatim(part.subtitle),
                                symbol: part.symbolName,
                                tint: part.theme.tint,
                                trailing: "\(CatechismStudy.topics(in: part).count)"
                            )
                        }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("catechism.part.\(part.rawValue)")
                    }
                }
            }

            StudyBlock(eyebrow: "Beyond the minimum", title: "The generous life", tint: FormationTheme.charity.tint) {
                NavigationLink {
                    GenerousLifeView()
                } label: {
                    FormationLinkRow(
                        title: "Holiness, and going further",
                        detail: "The call to holiness, the counsels, penance, mercy, and the little way — freely, for love",
                        symbol: "gift",
                        tint: FormationTheme.charity.tint,
                        trailing: "\(CatechismStudy.generousLife.count)"
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("catechism.generousLife")
            }

            StudyBlock(eyebrow: "Go to the source", title: "Sources", tint: AndemosColors.brass) {
                StudySourcesList(sources: CatechismStudy.sources, tint: AndemosColors.brass)
            }
        }
    }
}

// MARK: - A part

struct CatechismPartView: View {
    let part: CatechismPart

    var body: some View {
        FormationPage(title: part.title) {
            FormationDetailHeader(
                theme: part.theme,
                eyebrow: String(localized: "Part \(part.numeral)"),
                title: part.title,
                subtitle: part.subtitle,
                symbol: part.symbolName
            )
            StudyStatusNote()
            CitationLabel(text: part.paragraphs)

            CatechismTopicList(topics: CatechismStudy.topics(in: part), tint: part.theme.tint)
        }
        .environment(\.formationTopic, part.theme)
    }
}

// MARK: - The generous life

struct GenerousLifeView: View {
    private let theme = FormationTheme.charity

    var body: some View {
        FormationPage(title: String(localized: "The generous life")) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: String(localized: "Beyond the minimum"),
                title: String(localized: "The generous life"),
                subtitle: String(localized: "Going beyond what is required — freely, for love"),
                symbol: "gift"
            )
            StudyStatusNote()

            Text("The commandments and the precepts of the Church are the floor. Love is never satisfied with the floor: the Catechism says charity “is never satisfied with not giving more” (CCC 1974). Here are the ways the Church has always offered to go further.")
                .andemosBody()

            GiftNotObligationNote()

            CatechismTopicList(topics: CatechismStudy.generousLife, tint: theme.tint)

            StudyBlock(eyebrow: "Go to the source", title: "Sources", tint: theme.tint) {
                StudySourcesList(sources: CatechismStudy.generousLifeSources, tint: theme.tint)
            }
        }
        .environment(\.formationTopic, theme)
    }
}

/// The note on every page of The generous life: a gift, never a debt.
struct GiftNotObligationNote: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Label("A gift, never an obligation", systemImage: "gift")
                .font(.andemos(.subheadline).weight(.semibold))
                .foregroundStyle(FormationTheme.charity.tint)
            Text(CatechismStudy.generousLifeNote).andemosSupporting()
            CitationLabel(text: "CCC 2001–2011")
        }
        .padding(AndemosSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FormationTheme.charity.tint.opacity(0.07), in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .accessibilityElement(children: .contain)
    }
}

// MARK: - Topic list

/// Numbered rows, each opening one topic.
struct CatechismTopicList: View {
    let topics: [CatechismTopic]
    var tint: Color = AndemosColors.accent

    var body: some View {
        VStack(spacing: AndemosSpacing.small) {
            ForEach(Array(topics.enumerated()), id: \.element.id) { offset, topic in
                NavigationLink {
                    CatechismTopicView(topic: topic)
                } label: {
                    HStack(alignment: .top, spacing: AndemosSpacing.medium) {
                        Text(String(format: "%02d", offset + 1))
                            .font(.andemos(.caption).weight(.bold))
                            .monospacedDigit()
                            .foregroundStyle(tint)
                            .frame(width: 24, alignment: .leading)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(topic.title)
                                .font(.andemos(.body).weight(.semibold))
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(topic.catechism)
                                .font(.andemos(.caption))
                                .foregroundStyle(.secondary)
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
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("catechism.topic.\(topic.id)")
            }
        }
    }
}

// MARK: - A topic

struct CatechismTopicView: View {
    let topic: CatechismTopic

    private var theme: FormationTheme { topic.theme }

    var body: some View {
        FormationPage(title: topic.title) {
            FormationDetailHeader(
                theme: theme,
                eyebrow: topic.part.map { String(localized: "Part \($0.numeral)") } ?? String(localized: "The generous life"),
                title: topic.title,
                subtitle: topic.part?.title ?? String(localized: "Beyond the minimum"),
                symbol: topic.part?.symbolName ?? "gift"
            )

            StudyStatusNote()

            if topic.isGenerousLife {
                GiftNotObligationNote()
            }

            StudyBlock(eyebrow: "In brief", title: "What the Church teaches", tint: theme.tint) {
                StudyParagraphs(paragraphs: topic.summary, collapses: false)
            }

            StudyBlock(eyebrow: "Read", title: "In the Catechism and in Scripture", tint: theme.tint) {
                Text("Read the paragraphs and the passage themselves; they have the last word.").andemosSupporting()
                FlowLayout(spacing: AndemosSpacing.small) {
                    ForEach(topic.citations, id: \.self) { citation in
                        CitationLabel(text: citation)
                    }
                }
            }

            if !topic.waysFurther.isEmpty {
                StudyBlock(eyebrow: "Freely chosen", title: "Ways to go further", tint: theme.tint) {
                    StudyBulletList(items: topic.waysFurther, tint: theme.tint, symbol: "arrow.up.forward", symbolScale: .caption.weight(.bold))
                    Text("Choose one, not all. Begin small, and keep what the Church asks first.").andemosSupporting()
                }
            }

            StudyBlock(eyebrow: "Reflect", title: "A question to pray with", tint: theme.tint) {
                HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.medium) {
                    Image(systemName: "questionmark.circle")
                        .foregroundStyle(theme.tint)
                        .accessibilityHidden(true)
                    Text(topic.question)
                        .font(.andemosSerif(.body))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            StudyBlock(eyebrow: "Live", title: "A practice to try", tint: theme.tint) {
                SuggestedPracticeList(practices: [topic.practice], tint: theme.tint)
            }

            if !topic.related.isEmpty {
                StudyBlock(eyebrow: "In Andemos", title: "Go further in Andemos", tint: theme.tint) {
                    VStack(spacing: AndemosSpacing.small) {
                        ForEach(topic.related, id: \.self) { page in
                            AndemosStudyPageLink(page: page, tint: theme.tint)
                        }
                    }
                }
            }

            if !topic.sources.isEmpty {
                StudyBlock(eyebrow: "Go to the source", title: "Sources", tint: theme.tint) {
                    StudySourcesList(sources: topic.sources, tint: theme.tint)
                }
            }
        }
        .environment(\.formationTopic, theme)
    }
}

// MARK: - Links to Andemos's own pages

/// A row that opens a page elsewhere in Andemos.
struct AndemosStudyPageLink: View {
    let page: AndemosStudyPage
    var tint: Color = AndemosColors.accent

    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    var body: some View {
        if let title = Self.title(for: page) {
            NavigationLink {
                destination
            } label: {
                FormationLinkRow(
                    title: .verbatim(title),
                    detail: detail.map { .verbatim($0) },
                    symbol: Self.symbol(for: page),
                    tint: tint,
                    trailing: isLocked ? "Plans" : nil
                )
            }
            .buttonStyle(.plain)
        }
    }

    private var tier: MembershipTier { appEnvironment?.membershipStore.currentTier ?? .free }

    private var isLocked: Bool {
        if case .course(let id) = page, let course = CourseLibrary.course(id: id) {
            return !tier.includes(course)
        }
        return false
    }

    private var detail: String? {
        switch page {
        case .course(let id):
            guard let course = CourseLibrary.course(id: id) else { return nil }
            return course.requiredTier == .free
                ? String(localized: "Free for everyone")
                : String(localized: "Included with \(course.requiredTier.title)")
        case .prayer: return String(localized: "In the prayer library")
        case .sacrament: return String(localized: "In Sacramental life")
        default: return nil
        }
    }

    /// The page's name, or nil if it no longer exists.
    static func title(for page: AndemosStudyPage) -> String? {
        switch page {
        case .prayerTheme: FormationTheme.prayer.title
        case .scriptureTheme: FormationTheme.scripture.title
        case .virtueTheme: FormationTheme.virtue.title
        case .sacramentsTheme: FormationTheme.sacramentalLife.title
        case .charityTheme: FormationTheme.charity.title
        case .missionTheme: FormationTheme.mission.title
        case .saints: String(localized: "Explore every saint")
        case .generousLife: String(localized: "The generous life")
        case .sacrament(let sacrament): sacrament.title
        case .prayer(let id): PrayerLibrary.prayer(id: id)?.title
        case .course(let id): CourseLibrary.course(id: id)?.title
        }
    }

    static func symbol(for page: AndemosStudyPage) -> String {
        switch page {
        case .prayerTheme: FormationTheme.prayer.symbol
        case .scriptureTheme: FormationTheme.scripture.symbol
        case .virtueTheme: FormationTheme.virtue.symbol
        case .sacramentsTheme, .sacrament: FormationTheme.sacramentalLife.symbol
        case .charityTheme: FormationTheme.charity.symbol
        case .missionTheme: FormationTheme.mission.symbol
        case .saints: "person.3.sequence"
        case .generousLife: "gift"
        case .prayer: "hands.and.sparkles"
        case .course(let id): CourseLibrary.course(id: id)?.symbolName ?? "graduationcap"
        }
    }

    @ViewBuilder
    private var destination: some View {
        switch page {
        case .prayerTheme: FormationThemeDestination(theme: .prayer)
        case .scriptureTheme: FormationThemeDestination(theme: .scripture)
        case .virtueTheme: FormationThemeDestination(theme: .virtue)
        case .sacramentsTheme: FormationThemeDestination(theme: .sacramentalLife)
        case .charityTheme: FormationThemeDestination(theme: .charity)
        case .missionTheme: FormationThemeDestination(theme: .mission)
        case .saints: CloudOfWitnessesView()
        case .generousLife: GenerousLifeView()
        case .sacrament(let sacrament):
            SacramentDetailView(sacrament: sacrament)
                .environment(\.formationTopic, .sacramentalLife)
        case .prayer(let id):
            if let prayer = PrayerLibrary.prayer(id: id) {
                PrayerDetailView(prayer: prayer)
                    .environment(\.formationTopic, .prayer)
            }
        case .course(let id):
            if let course = CourseLibrary.course(id: id) {
                CourseDetailView(course: course, isIncluded: tier.includes(course))
            }
        }
    }
}

#Preview {
    NavigationStack { CatechismView() }
}
