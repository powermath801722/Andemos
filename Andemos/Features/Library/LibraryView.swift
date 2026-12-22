//
//  LibraryView.swift
//  Andemos
//
//  The Library: every book and source in Andemos on one searchable page, shelf
//  by shelf, each a single tap from its text or its page. Reached from Home's
//  shortcuts, from the top of Learn, and from Siri and Spotlight.
//

import SwiftUI

struct LibraryView: View {
    /// Opens the page at a shelf — the Doctors, say.
    var initialSection: LibrarySection.Kind? = nil

    @State private var query = ""
    /// Shelves opened past their first few entries.
    @State private var expanded: Set<LibrarySection.Kind> = []

    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?
    @Environment(\.andemosReduceMotion) private var reduceMotion

    /// How many entries a shelf shows before "Show all".
    private static let previewCount = 4

    private var isSearching: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty }

    private var sections: [LibrarySection] {
        (isSearching ? AndemosLibrary.search(query) : AndemosLibrary.sections).compactMap(visible)
    }

    var body: some View {
        ScrollViewReader { proxy in
            AndemosList {
                if isSearching {
                    if sections.isEmpty {
                        ContentUnavailableView.search(text: query)
                            .listRowBackground(Color.clear)
                    }
                } else {
                    header(proxy)
                }

                ForEach(sections) { section in
                    shelf(section)
                }
            }
            .task {
                // Once laid out, so the shelf is there to scroll to.
                if let initialSection {
                    proxy.scrollTo(initialSection, anchor: .top)
                    expanded.insert(initialSection)
                }
            }
        }
        .andemosListBackground()
        // Always showing at the top: search is the quickest way to a book.
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Search books, documents, saints, and prayers")
        .navigationTitle("Library")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About the Library", title: "About the Library") {
                    AndemosInfoSection("One place", symbol: "books.vertical",
                        "Every book and source in Andemos, gathered from Learn, the saints, and the plans. Each opens the text itself, or its page in Andemos.")
                    AndemosInfoSection("Search", symbol: "magnifyingglass",
                        "Search finds a title, an author, a pope, a council, or a saint, across every shelf.")
                    AndemosInfoWhy(.teachingIsReviewed, "Andemos opens the Church’s own texts rather than retelling them, and says plainly when one isn’t published online.")
                }
            }
        }
    }

    // MARK: - Header

    private func header(_ proxy: ScrollViewProxy) -> some View {
        Section {
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text("Every book and source in Andemos")
                    .font(.andemosSerif(.title2))
                    .fixedSize(horizontal: false, vertical: true)
                Text("Each opens the text itself, or its page.")
                    .andemosSupporting()
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: 0, leading: AndemosSpacing.xSmall, bottom: AndemosSpacing.small, trailing: AndemosSpacing.xSmall))
            .listRowSeparator(.hidden)

            // The shelves at a glance: a tap goes straight to one.
            FlowLayout(spacing: AndemosSpacing.small) {
                ForEach(sections) { section in
                    Button {
                        andemosAnimated(reduceMotion: reduceMotion) {
                            proxy.scrollTo(section.kind, anchor: .top)
                        }
                    } label: {
                        HStack(spacing: AndemosSpacing.xSmall) {
                            Text(section.title)
                            Text("\(section.count)")
                                .monospacedDigit()
                                .foregroundStyle(AndemosColors.accent)
                        }
                        .font(.andemos(.footnote).weight(.semibold))
                        .foregroundStyle(.primary)
                        .padding(.horizontal, AndemosSpacing.medium)
                        .padding(.vertical, AndemosSpacing.xSmall + 2)
                        .background(AndemosColors.hairline.opacity(0.45), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("\(section.title), \(section.count)")
                    .accessibilityHint("Goes to this shelf")
                    .accessibilityIdentifier("library.jump.\(section.kind.rawValue)")
                }
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets(top: AndemosSpacing.small, leading: AndemosSpacing.xSmall, bottom: 0, trailing: AndemosSpacing.xSmall))
            .listRowSeparator(.hidden)
        }
    }

    // MARK: - Shelves

    private func shelf(_ section: LibrarySection) -> some View {
        let isOpen = isSearching || expanded.contains(section.kind) || section.items.count <= Self.previewCount + 1
        let shown = isOpen ? section.items : Array(section.items.prefix(Self.previewCount))

        return Section {
            ForEach(shown) { item in
                row(item)
            }
            if !isOpen {
                Button {
                    andemosAnimated(reduceMotion: reduceMotion) { _ = expanded.insert(section.kind) }
                } label: {
                    Label("Show all \(section.items.count)", systemImage: "chevron.down")
                        .font(.andemos(.subheadline).weight(.semibold))
                }
                .accessibilityIdentifier("library.showAll.\(section.kind.rawValue)")
            }
        } header: {
            HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.small) {
                Label(section.title, systemImage: section.symbolName)
                Spacer(minLength: AndemosSpacing.small)
                Text("\(section.count)")
                    .monospacedDigit()
            }
            .accessibilityElement(children: .combine)
        } footer: {
            if !isSearching {
                Text(section.summary)
            }
        }
        .id(section.kind)
        .accessibilityIdentifier("library.section.\(section.kind.rawValue)")
    }

    @ViewBuilder
    private func row(_ item: LibraryItem) -> some View {
        Group {
            switch item.destination {
            case .link(let url):
                Link(destination: url) { label(item, isLinked: true) }
            case .unpublished:
                label(item, isLinked: false)
            default:
                NavigationLink {
                    page(for: item.destination)
                } label: {
                    label(item, isLinked: false)
                }
            }
        }
        .accessibilityIdentifier("library.item.\(item.id)")
    }

    private func label(_ item: LibraryItem, isLinked: Bool) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(item.detail)
                    .font(.andemos(.caption))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if let note = item.note {
                    Text(note)
                        .font(.andemos(.caption2))
                        .foregroundStyle(.tertiary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Spacer(minLength: AndemosSpacing.small)
            if isLinked {
                Image(systemName: "arrow.up.right.square")
                    .foregroundStyle(AndemosColors.accent)
                    .accessibilityHidden(true)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityHint(isLinked ? Text("Opens the source") : Text(""))
    }

    /// Today's day of a novena under way, so it opens where the reader is.
    private func novenaDay(_ devotion: Devotion) -> Int? {
        DevotionCalendar.novenaDay(of: devotion, on: AndemosClock.now, options: appEnvironment?.liturgicalCalendar.options ?? .universal)
    }

    /// The page in Andemos that holds an entry.
    @ViewBuilder
    private func page(for destination: LibraryItem.Destination) -> some View {
        switch destination {
        case .prayer(let prayer):
            PrayerDetailView(prayer: prayer)
        case .rosary:
            RosaryView(theme: .prayer)
        case .devotion(let devotion):
            DevotionDetailView(devotion: devotion, day: novenaDay(devotion))
        case .devotions:
            DevotionsView()
        case .readingPlan(let plan):
            if let appEnvironment {
                if appEnvironment.membershipStore.currentTier.includes(plan) {
                    ReadingPlanDetailView(environment: appEnvironment, plan: plan)
                } else {
                    ReadingPlansView(environment: appEnvironment)
                }
            }
        case .course(let course):
            CourseDetailView(course: course, isIncluded: appEnvironment?.membershipStore.currentTier.includes(course) ?? false)
        case .catechismTopic(let topic):
            CatechismTopicView(topic: topic)
        case .organization(let organization):
            OrganizationDetailView(organization: organization, theme: organization.area == .charity ? .charity : .mission)
        case .saint(let row):
            switch row.destination {
            case .entry(let entry): SaintIndexEntryView(entry: entry)
            case .profile(let profile): SaintDetailView(saint: profile)
            case .witness(let witness): NationalWitnessView(witness: witness)
            }
        case .saintIndex:
            SaintIndexView()
        case .saints:
            CloudOfWitnessesView()
        case .liturgicalColors:
            LiturgicalColorsView()
        case .massGuide:
            MassGuideView()
        case .calendar:
            if let appEnvironment {
                LiturgicalCalendarView(environment: appEnvironment)
            }
        case .link, .unpublished:
            EmptyView()
        }
    }

    /// Quiet Mode removes the offer of a plan (Charter, Quiet Mode): plans
    /// and courses the reader's plan doesn't include are left off while it
    /// is on. Everything the Church publishes stays.
    private func visible(_ section: LibrarySection) -> LibrarySection? {
        guard let appEnvironment, appEnvironment.isQuietModeEnabled else { return section }
        let tier = appEnvironment.membershipStore.currentTier
        let items = section.items.filter { item in
            switch item.destination {
            case .readingPlan(let plan): tier.includes(plan)
            case .course(let course): tier.includes(course)
            default: true
            }
        }
        return items.isEmpty ? nil : LibrarySection(kind: section.kind, items: items, total: section.total)
    }
}

#Preview {
    NavigationStack { LibraryView() }
}
