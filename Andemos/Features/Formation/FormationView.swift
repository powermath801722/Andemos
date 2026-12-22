//
//  FormationView.swift
//  Andemos
//
//  Formation as a map of related ideas, not a locked course grid. Each of the
//  six themes opens its own study screen; a reader may start anywhere.
//

import SwiftUI

struct FormationView: View {

    private var today: Date { Date() }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AndemosSpacing.xLarge) {
                masthead
                // Every book and source, one tap from here, so no one has
                // to drill through the themes to find a text.
                libraryCard
                // Today's prayer and invitation live on Home; Learn opens
                // straight onto the map of what there is to study.
                exploreGrid
                catechismSection
                witnessesSection
                FormationOrnament()
                readingSection
                // Members always see their plans; Quiet Mode removes the
                // offer to everyone else.
                if let appEnvironment,
                   appEnvironment.membershipStore.currentTier.includesPlus || !appEnvironment.isQuietModeEnabled {
                    readingPlansSection(appEnvironment)
                }
            }
            .padding(AndemosSpacing.large)
            .andemosPage()
        }
        .andemosScreenBackground()
        // Named for the tab that opens it.
        .navigationTitle("Learn")
        .navigationBarTitleDisplayMode(.inline)
        // "Open the Library" in Siri, Shortcuts, or Spotlight.
        .navigationDestination(isPresented: $isLibraryOpen) { LibraryView() }
        .onChange(of: appEnvironment?.isLibraryRequested, initial: true) { _, requested in
            guard requested == true else { return }
            appEnvironment?.isLibraryRequested = false
            isLibraryOpen = true
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About Learn", title: "About Learn") {
                    AndemosInfoSection("Start anywhere", symbol: "map",
                        "Six themes, in a suggested order that is never required. Nothing is locked.")
                    AndemosInfoSection("Study guides", symbol: "checkmark.seal",
                        .verbatim(StudyNotes.disclosure))
                    AndemosInfoSection("Recommended reading", symbol: "books.vertical",
                        "Only published, reviewed readings appear here, each with its source.")
                    AndemosInfoSection("Free, and with a plan", symbol: "graduationcap",
                        "Prayer, the study pages, the Catechism topics, the saints, and the Church’s texts are free. So are Sunday preparation, the courses on prayer and the sacraments, and some reading plans; more courses and plans come with Andemos Plus.")
                    AndemosInfoWhy(.teachingIsReviewed, "Learn points past itself to the Church’s own texts, and says plainly what has not yet been reviewed.")
                }
            }
        }
    }

    // MARK: - Masthead

    private var masthead: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text("Learn the faith, at your own pace.")
                .andemosDisplay()
            Text("Start anywhere. Nothing is locked.")
                .andemosSupporting()
        }
    }

    // MARK: - Library

    @State private var isLibraryOpen = false

    private var libraryCard: some View {
        NavigationLink {
            LibraryView()
        } label: {
            FormationLinkRow(
                title: "Library",
                detail: "Every book and source in one place: the Bible, the Catechism, the councils, the encyclicals, the Fathers and Doctors, prayers, plans, and saints",
                symbol: "books.vertical",
                tint: AndemosColors.accent,
                trailing: "\(AndemosLibrary.sections.map(\.count).reduce(0, +))"
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("learn.library")
    }

    // MARK: - Explore

    private var exploreGrid: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            // The masthead already says "Start anywhere".
            Text("Explore").font(.andemos(.title3).weight(.semibold))

            // One column at accessibility sizes, so a title like "Sacramental
            // life" never hyphenates across a narrow tile.
            LazyVGrid(
                columns: Array(
                    repeating: GridItem(.flexible(), spacing: AndemosSpacing.medium),
                    count: dynamicTypeSize.isAccessibilitySize ? 1 : 2
                ),
                spacing: AndemosSpacing.medium
            ) {
                ForEach(FormationTheme.allCases) { theme in
                    NavigationLink {
                        FormationThemeDestination(theme: theme)
                    } label: {
                        FormationThemeTile(theme: theme)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - The Catechism

    /// The Catechism's four parts and The generous life. Free for everyone.
    private var catechismSection: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            Text("The Catechism").font(.andemos(.title3).weight(.semibold))

            NavigationLink {
                CatechismView()
            } label: {
                FormationLinkRow(
                    title: "The faith, in four parts",
                    detail: "The Creed, the sacraments, life in Christ, and prayer — topic by topic, with the paragraphs to read",
                    symbol: "text.book.closed",
                    tint: AndemosColors.brass,
                    trailing: "\(CatechismStudy.topics.count)"
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("learn.catechism")

            NavigationLink {
                GenerousLifeView()
            } label: {
                FormationLinkRow(
                    title: "The generous life",
                    detail: "Holiness, and going beyond the minimum: the counsels, penance, mercy, and the little way",
                    symbol: "gift",
                    tint: FormationTheme.charity.tint,
                    trailing: "\(CatechismStudy.generousLife.count)"
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("learn.generousLife")
        }
    }

    // MARK: - Saints

    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    /// The saints' one way in. Today's witness is on Home.
    private var witnessesSection: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            HStack(alignment: .firstTextBaseline) {
                Text("Saints and the Church").font(.andemos(.title3).weight(.semibold))
                Spacer()
            }

            NavigationLink {
                CloudOfWitnessesView()
            } label: {
                FormationLinkRow(
                    title: "Explore every saint",
                    detail: "Stories, habits, virtues, works, prayers, and a practice for today",
                    symbol: "person.3.sequence",
                    tint: AndemosColors.brass,
                    trailing: "\(SaintLibrary.all.count)"
                )
            }
            .buttonStyle(.plain)

            NavigationLink {
                MassGuideView()
            } label: {
                FormationLinkRow(
                    title: "The Mass, part by part",
                    detail: "Every word in Latin and English, its Scripture, its meaning, and how the Church has read it",
                    symbol: "book.pages",
                    tint: AndemosColors.brass,
                    trailing: "\(MassGuide.all.count)"
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("learn.massGuide")

            NavigationLink {
                LiturgicalColorsView()
            } label: {
                FormationLinkRow(
                    title: "The colors of the liturgical year",
                    detail: "Why each season, feast, and saint’s day wears its color",
                    symbol: "paintpalette",
                    tint: AndemosColors.brass
                )
            }
            .buttonStyle(.plain)

            NavigationLink {
                SeasonsInDepthView()
            } label: {
                FormationLinkRow(
                    title: "The seasons in depth",
                    detail: "Every season and the days and weeks within it, with Septuagesima, the Ember and Rogation Days, and the octaves — in the Church’s words",
                    symbol: "circle.dashed",
                    tint: AndemosColors.brass
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("learn.seasonsInDepth")

            NavigationLink {
                PrimarySourcesView()
            } label: {
                FormationLinkRow(
                    title: "The Church’s own texts",
                    detail: "The 21 councils, the encyclicals, the Fathers, and the Catechism — each opens the Vatican’s text",
                    symbol: "building.columns",
                    tint: AndemosColors.brass
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("learn.primarySources")

            NavigationLink {
                FaithStagesView()
            } label: {
                FormationLinkRow(
                    title: "Growing in faith, age by age",
                    detail: "For parents and catechists: prayer, Scripture, the Mass, and the sacraments, stage by stage",
                    symbol: "figure.and.child.holdinghands",
                    tint: AndemosColors.brass
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("learn.ageByAge")
        }
    }

    // MARK: - Reading

    @ViewBuilder
    private var readingSection: some View {
        let items = SampleContent.presentableFormationItems

        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            // Only published, reviewed items reach this list; drafts still in
            // review are not shown to readers at all.
            if !items.isEmpty {
                Text("Recommended reading").font(.andemos(.title3).weight(.semibold))

                ForEach(items) { item in
                    AndemosCard(padding: AndemosSpacing.standard) {
                        // A reading opens the study section that teaches it.
                        if let theme = Self.theme(for: item) {
                            NavigationLink {
                                FormationThemeDestination(theme: theme)
                            } label: {
                                readingSummary(item, readMore: true)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        } else {
                            readingSummary(item, readMore: false)
                        }

                        // A source line accompanies every published item; one
                        // with a link opens the text itself.
                        ForEach(item.sources) { source in
                            if let url = source.url {
                                Link(destination: url) {
                                    HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.xSmall) {
                                        Label(source.citation, systemImage: "book.closed")
                                        Image(systemName: "arrow.up.right")
                                            .font(.andemos(.caption2).weight(.bold))
                                            .accessibilityHidden(true)
                                    }
                                    .font(.andemos(.footnote).weight(.medium))
                                    .foregroundStyle(AndemosColors.accent)
                                    .fixedSize(horizontal: false, vertical: true)
                                }
                                .accessibilityHint("Opens the source")
                            } else {
                                Text(source.citation).andemosDisclosure()
                            }
                        }
                    }
                }
            }
        }
    }

    /// A reading's title and summary, with Read more when it opens a study.
    private func readingSummary(_ item: FormationItem, readMore: Bool) -> some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text(item.title).font(.andemosSerif(.title3))
            Text(item.summary)
                .font(.andemos(.subheadline))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            if readMore {
                HStack(spacing: AndemosSpacing.xSmall) {
                    Text("Read more")
                    Image(systemName: "chevron.right")
                        .font(.andemos(.caption).weight(.bold))
                        .accessibilityHidden(true)
                }
                .font(.andemos(.subheadline).weight(.semibold))
                .foregroundStyle(AndemosColors.accent)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// The Learn section a reading belongs to, from its subject.
    static func theme(for item: FormationItem) -> FormationTheme? {
        let subject = (item.id + " " + item.title).lowercased()
        let keywords: [(String, FormationTheme)] = [
            ("prayer", .prayer), ("scripture", .scripture), ("bible", .scripture),
            ("virtue", .virtue), ("sacrament", .sacramentalLife), ("mass", .sacramentalLife),
            ("charity", .charity), ("mercy", .charity), ("mission", .mission)
        ]
        return keywords.first { subject.contains($0.0) }?.1
    }

    private func readingPlansSection(_ environment: AppEnvironment) -> some View {
        let tier = environment.membershipStore.currentTier
        return VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            Text(tier.includesPlus ? "Your study" : "Go deeper").font(.andemos(.title3).weight(.semibold))
            NavigationLink {
                CoursesView(environment: environment)
            } label: {
                FormationLinkRow(
                    title: "Courses and retreats",
                    detail: .verbatim(tier.includesPlus
                        ? String(localized: "The Creed, Life in Christ, the sacraments, prayer, Vatican II, retreats, and Sunday preparation")
                        : String(localized: "Sunday preparation and courses on the sacraments and prayer, free — the Creed and more with the plans")),
                    symbol: "graduationcap",
                    tint: AndemosColors.brass,
                    trailing: tier.includesPlus ? nil : "Plans"
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("learn.courses")
            NavigationLink {
                ReadingPlansView(environment: environment)
            } label: {
                FormationLinkRow(
                    title: "Reading plans",
                    detail: .verbatim(tier.includesPlus
                        ? String(localized: "The Old Testament, the Psalms, the Gospels, the Compendium, and the Catechism")
                        : String(localized: "The Old Testament, the Psalms, and the Compendium, free — the Gospels and the Catechism with the plans")),
                    symbol: "books.vertical",
                    tint: AndemosColors.brass
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("learn.readingPlans")
            NavigationLink {
                PrimarySourcesView(initialCollection: .doctors)
            } label: {
                FormationLinkRow(
                    title: "Doctors of the Church",
                    detail: "All 38, from Saint Augustine to Saint John Henry Newman, with their writings",
                    symbol: "graduationcap.fill",
                    tint: AndemosColors.brass
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("learn.doctors")
        }
    }
}

// MARK: - Theme tile

/// One of the six numbered tiles on the Formation map.
struct FormationThemeTile: View {
    let theme: FormationTheme

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topLeading) {
                LinearGradient(colors: theme.heroColors, startPoint: .topLeading, endPoint: .bottomTrailing)

                ArchedOpening()
                    .strokeBorder(.white.opacity(0.15), lineWidth: 1.5)
                    .frame(width: 46, height: 66)
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                    .offset(x: -14, y: 20)

                Image(systemName: theme.symbol)
                    .font(.andemos(.title))
                    .foregroundStyle(.white.opacity(0.95))
                    .padding(AndemosSpacing.medium)


            }
            .frame(height: 96)
            .clipped()
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                // Wraps rather than shrinking or truncating at large sizes.
                Text(theme.title)
                    .font(.andemos(.headline))
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(theme.subtitle)
                    .font(.andemos(.caption))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: AndemosSpacing.xSmall)
                // One highlight per line, so a count never wraps away from
                // its noun ("7 / social themes").
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(theme.highlights.prefix(2), id: \.self) { highlight in
                        Text(highlight)
                    }
                }
                .font(.andemos(.caption2).weight(.semibold))
                .foregroundStyle(theme.tint)
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(AndemosSpacing.medium)
            .frame(maxWidth: .infinity, minHeight: 104, alignment: .topLeading)
        }
        .background(AndemosColors.surface)
        .clipShape(RoundedRectangle(cornerRadius: AndemosRadius.large, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.large, style: .continuous)
                .strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(theme.title). \(theme.subtitle)")
        .accessibilityHint(theme.highlights.joined(separator: ", "))
    }
}

/// Routes each Formation theme to its own study screen.
struct FormationThemeDestination: View {
    let theme: FormationTheme

    var body: some View {
        destination
            // The page, and the pages opened from it, wear the theme's color
            // over the season's background.
            .environment(\.formationTopic, theme)
    }

    @ViewBuilder
    private var destination: some View {
        switch theme {
        case .prayer: PrayerFormationView()
        case .scripture: ScriptureFormationView()
        case .virtue: VirtueFormationView()
        case .sacramentalLife: SacramentalLifeView()
        case .charity: CharityFormationView()
        case .mission: MissionFormationView()
        }
    }
}
