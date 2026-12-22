//
//  Library.swift
//  Andemos
//
//  One place for every book and source Andemos already has: Scripture, the
//  Catechism, Canon Law, the councils, the encyclicals, the Fathers and
//  Doctors, the liturgy, prayers, reading plans, courses, the saints, and
//  organizations. Before, a reader went Learn › Saints and the Church › the
//  Church's own texts › Encyclicals to find one encyclical; here every one is
//  a single tap from a single searchable page.
//
//  Nothing here is new content. Every entry is read from the index that
//  already holds it — `PrimarySources`, `DoctorsOfTheChurch`, `ScriptureStudy`,
//  `CourseLibrary`, and the rest — so a link is only ever one Andemos already
//  checked, and a source with no published text says so (Charter 4).
//

import Foundation

/// One book, document, or page in the Library.
nonisolated struct LibraryItem: Identifiable, Hashable, Sendable {
    /// Where a tap goes: the source itself, or the page in Andemos that has it.
    enum Destination: Hashable, Sendable {
        case link(URL)
        /// Not published online; the entry says where to find it.
        case unpublished
        case prayer(Prayer)
        case rosary
        case devotion(Devotion)
        case devotions
        case readingPlan(ReadingPlan)
        case course(FormationCourse)
        case catechismTopic(CatechismTopic)
        case organization(CatholicOrganization)
        case saint(SaintIndex.Row)
        case saintIndex
        case saints
        case liturgicalColors
        case calendar
        case massGuide
    }

    let id: String
    let title: String
    let detail: String
    var note: String? = nil
    let destination: Destination

    /// Name, detail, and note, folded for search.
    var searchText: String {
        SaintIndex.fold([title, detail, note ?? ""].joined(separator: " "))
    }

    var url: URL? {
        if case .link(let url) = destination { url } else { nil }
    }
}

/// A shelf of the Library: Scripture, the councils, the saints, and so on.
nonisolated struct LibrarySection: Identifiable, Sendable {
    enum Kind: String, CaseIterable, Sendable {
        case scripture, catechism, catechismTopics, generousLife, canonLaw, councils, encyclicals, fathers, doctors
        case liturgy, prayers, readingPlans, courses, saints, organizations, moreSources
    }

    let kind: Kind
    let items: [LibraryItem]

    var id: String { kind.rawValue }

    var title: String {
        switch kind {
        case .scripture: String(localized: "Scripture")
        case .catechism: String(localized: "Catechism")
        case .catechismTopics: String(localized: "The Catechism, topic by topic")
        case .generousLife: String(localized: "The generous life")
        case .canonLaw: String(localized: "Canon Law")
        case .councils: String(localized: "Councils")
        case .encyclicals: String(localized: "Encyclicals")
        case .fathers: String(localized: "Fathers of the Church")
        case .doctors: String(localized: "Doctors of the Church")
        case .liturgy: String(localized: "The Mass and the liturgy")
        case .prayers: String(localized: "Prayers")
        case .readingPlans: String(localized: "Reading plans")
        case .courses: String(localized: "Courses and retreats")
        case .saints: String(localized: "Saints")
        case .organizations: String(localized: "Organizations")
        case .moreSources: String(localized: "More sources")
        }
    }

    /// What the shelf holds, in a line.
    var summary: String {
        switch kind {
        case .scripture: String(localized: "The Bible and its 73 books, in the NABRE")
        case .catechism: String(localized: "The Catechism and its Compendiums")
        case .catechismTopics: String(localized: "Study notes on its four parts, each with the paragraphs to read")
        case .generousLife: String(localized: "Holiness, and going beyond the minimum — freely, for love")
        case .canonLaw: String(localized: "The two Codes, and the parts Andemos’s course reads")
        case .councils: String(localized: "All 21 councils, and the documents of the two at the Vatican")
        case .encyclicals: String(localized: "Every encyclical, pope by pope, and those often returned to")
        case .fathers: String(localized: "Each opens Pope Benedict XVI’s audience on that Father")
        case .doctors: String(localized: "All 38, with the work each is known for")
        case .liturgy: String(localized: "The readings, the Missal’s instruction, and the year’s colors")
        case .prayers: String(localized: "The prayers in Andemos, and the Rosary")
        case .readingPlans: String(localized: "Read the whole of a book, a day at a time")
        case .courses: String(localized: "Sessions with Scripture, the Catechism, and prayer")
        case .saints: String(localized: "Every saint, A to Z")
        case .organizations: String(localized: "Catholic charities and missions")
        case .moreSources: String(localized: "Other texts Learn is drawn from")
        }
    }

    var symbolName: String {
        switch kind {
        case .scripture: "book"
        case .catechism: "text.book.closed"
        case .catechismTopics: "list.bullet.indent"
        case .generousLife: "gift"
        case .canonLaw: "scroll"
        case .councils: "building.columns"
        case .encyclicals: "envelope.open"
        case .fathers: "person.2"
        case .doctors: "graduationcap"
        case .liturgy: "book.pages"
        case .prayers: "hands.and.sparkles"
        case .readingPlans: "books.vertical"
        case .courses: "studentdesk"
        case .saints: "person.3.sequence"
        case .organizations: "globe.americas"
        case .moreSources: "books.vertical.circle"
        }
    }

    /// How many the shelf holds, when that is more than its entries: the
    /// saints count every saint in the index, not only the two ways into it.
    var total: Int? = nil

    var count: Int { total ?? items.count }
}

nonisolated enum AndemosLibrary {

    /// Every shelf, in the order a reader is likely to look.
    static let sections: [LibrarySection] = [
        LibrarySection(kind: .scripture, items: scripture),
        LibrarySection(kind: .catechism, items: catechism),
        LibrarySection(kind: .catechismTopics, items: CatechismStudy.topics.map(item)),
        LibrarySection(kind: .generousLife, items: CatechismStudy.generousLife.map(item)),
        LibrarySection(kind: .canonLaw, items: canonLaw),
        LibrarySection(kind: .councils, items: councils),
        LibrarySection(kind: .encyclicals, items: encyclicals),
        LibrarySection(kind: .fathers, items: PrimarySources.fathers.map(item)),
        LibrarySection(kind: .doctors, items: DoctorsOfTheChurch.all.map { item($0.source) }),
        LibrarySection(kind: .liturgy, items: liturgy),
        LibrarySection(kind: .prayers, items: prayers),
        LibrarySection(kind: .readingPlans, items: readingPlans),
        LibrarySection(kind: .courses, items: courses),
        LibrarySection(kind: .saints, items: saints, total: SaintIndex.rows.count),
        LibrarySection(kind: .organizations, items: organizations),
        LibrarySection(kind: .moreSources, items: moreSources)
    ]

    static func section(_ kind: LibrarySection.Kind) -> LibrarySection? {
        sections.first { $0.kind == kind }
    }

    /// Every shelf with only the entries that contain each word of the
    /// query, ignoring case and accents; the saints are searched by name in
    /// the whole index. Shelves with nothing left are dropped.
    static func search(_ query: String) -> [LibrarySection] {
        let words = SaintIndex.fold(query).split(whereSeparator: \.isWhitespace).map(String.init)
        guard !words.isEmpty else { return sections }
        return sections.compactMap { section in
            var items = section.items.filter { item in words.allSatisfy { item.searchText.contains($0) } }
            if section.kind == .saints {
                items += SaintIndex.search(query).prefix(maximumSaintResults).map { row in
                    LibraryItem(id: "saint.\(row.id)", title: row.name, detail: row.detail, destination: .saint(row))
                }
            }
            return items.isEmpty ? nil : LibrarySection(kind: section.kind, items: items)
        }
    }

    /// Enough saints to find the one meant; All saints holds the rest.
    static let maximumSaintResults = 40

    // MARK: Shelves

    private static func item(_ source: PrimarySource) -> LibraryItem {
        LibraryItem(id: source.id, title: source.title, detail: source.detail, note: source.note,
                    destination: source.url.map { .link($0) } ?? .unpublished)
    }

    /// A study topic, under its part of the Catechism and its paragraphs.
    private static func item(_ topic: CatechismTopic) -> LibraryItem {
        let place = topic.part.map { "\($0.numeral). \($0.title)" } ?? String(localized: "The generous life")
        return LibraryItem(id: topic.id, title: topic.title,
                           detail: "\(place) · \(topic.catechism)",
                           destination: .catechismTopic(topic))
    }

    private static func item(_ source: StudySource) -> LibraryItem {
        LibraryItem(id: source.id, title: source.title, detail: source.detail,
                    destination: source.url.map { .link($0) } ?? .unpublished)
    }

    /// The NABRE, then every book of the canon. A book whose address Andemos
    /// already has opens its first chapter; any other opens the Bible's
    /// table of contents, where it is one tap further.
    private static let scripture: [LibraryItem] = {
        let known: [String: NewTestament.Book] = Dictionary(
            (NewTestament.books + OldTestament.salvationHistory.map(\.book)
             + OldTestament.wisdomBooks.map(\.book) + [OldTestament.psalms]).map { ($0.name, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        let bible = item(StudySource.bible)
        let books = ScriptureStudy.bookGroups.flatMap { group in
            group.books.map { name -> LibraryItem in
                let detail = "\(group.testament.rawValue) · \(group.title)"
                // "Acts of the Apostles" is "Acts" in the plans' list.
                let book = known[name] ?? known.first { name.hasPrefix($0.key + " ") }?.value
                if let book, let url = OldTestament.url(book, 1) {
                    return LibraryItem(id: "bible.\(name)", title: name,
                                       detail: String(localized: "\(detail) · \(book.chapters) chapters"),
                                       destination: .link(url))
                }
                return LibraryItem(id: "bible.\(name)", title: name, detail: detail,
                                   note: String(localized: "Opens the Bible’s contents, at the USCCB."),
                                   destination: bible.destination)
            }
        }
        return [bible] + books
    }()

    private static let catechism: [LibraryItem] = ["found.ccc", "found.compendium", "found.social"]
        .compactMap(PrimarySources.source(id:)).map(item)

    /// The two Codes, then each part of the Code of Canon Law that a course
    /// session reads, once each.
    private static let canonLaw: [LibraryItem] = {
        let codes = ["found.cic", "found.cceo"].compactMap(PrimarySources.source(id:))
        var seen = Set<String>()
        let parts = CourseLibrary.all.flatMap(\.sessions).compactMap(\.source)
            .filter { $0.id.hasPrefix("cic.") && seen.insert($0.id).inserted }
        return (codes + parts).map(item)
    }()

    private static let councils: [LibraryItem] = {
        let all = PrimarySources.councils.map { council in
            LibraryItem(
                id: "council.\(council.number)",
                title: "\(council.number). \(council.name)",
                detail: "\(council.years) · \(council.place) · \(council.popes)",
                note: council.note,
                destination: council.url.map { .link($0) } ?? .unpublished
            )
        }
        let documents = (PrimarySources.vaticanII.map(item)).map { document in
            LibraryItem(id: document.id, title: document.title,
                        detail: String(localized: "Second Vatican Council · \(document.detail)"),
                        note: document.note, destination: document.destination)
        } + PrimarySources.vaticanI.map(item).map { document in
            LibraryItem(id: document.id, title: document.title,
                        detail: String(localized: "First Vatican Council · \(document.detail)"),
                        note: document.note, destination: document.destination)
        }
        return all + documents
    }()

    private static let encyclicals: [LibraryItem] = PrimarySources.encyclicalIndexes.map { pope in
        LibraryItem(id: pope.id, title: String(localized: "\(pope.title): every encyclical"),
                    detail: pope.detail, destination: pope.url.map { .link($0) } ?? .unpublished)
    } + PrimarySources.landmarkEncyclicals.map(item)

    private static let liturgy: [LibraryItem] = {
        var items = [item(StudySource.dailyReadings)]
        items += PrimarySources.source(id: "found.girm").map { [item($0)] } ?? []
        // On the councils' shelf too; here under its own id.
        if let liturgy = PrimarySources.source(id: "vat2.sacrosanctum-concilium") {
            items.append(LibraryItem(id: "liturgy.sacrosanctum-concilium", title: liturgy.title,
                                     detail: String(localized: "Second Vatican Council · \(liturgy.detail)"),
                                     destination: liturgy.url.map { .link($0) } ?? .unpublished))
        }
        items += FaithStage.sources.filter { $0.id == "source.dmc" }.map(item)
        items.append(LibraryItem(id: "page.mass-guide", title: String(localized: "The Mass, part by part"),
                                 detail: String(localized: "Every word in Latin and English, its Scripture, meaning, and interpretations"),
                                 destination: .massGuide))
        items.append(LibraryItem(id: "page.calendar", title: String(localized: "The liturgical calendar"),
                                 detail: String(localized: "Every day of the Church’s year, with its feasts"),
                                 destination: .calendar))
        items.append(LibraryItem(id: "page.colors", title: String(localized: "The colors of the liturgical year"),
                                 detail: String(localized: "Why each season, feast, and saint’s day wears its color"),
                                 destination: .liturgicalColors))
        return items
    }()

    private static let prayers: [LibraryItem] = [
        LibraryItem(id: "page.rosary", title: String(localized: "The Rosary"),
                    detail: String(localized: "The mysteries, and the set for today"),
                    destination: .rosary),
        LibraryItem(id: "page.devotions", title: String(localized: "Pray with the Church"),
                    detail: String(localized: "Novenas, chaplets, and the prayers of each season"),
                    destination: .devotions)
    ] + DevotionLibrary.all.map { devotion in
        LibraryItem(id: devotion.id, title: devotion.title, detail: devotion.subtitle, note: devotion.kind.title,
                    destination: .devotion(devotion))
    } + PrayerLibrary.all.map { prayer in
        LibraryItem(id: prayer.id, title: prayer.title, detail: prayer.category.title, destination: .prayer(prayer))
    }

    private static let readingPlans: [LibraryItem] = ReadingPlan.allCases.map { plan in
        LibraryItem(id: "plan.\(plan.rawValue)", title: plan.title, detail: plan.summary, destination: .readingPlan(plan))
    }

    private static let courses: [LibraryItem] = CourseLibrary.all.map { course in
        LibraryItem(id: "course.\(course.id)", title: course.title,
                    detail: String(localized: "\(course.sessions.count) sessions · \(course.summary)"),
                    note: course.requiredTier == .free ? String(localized: "Free for everyone") : String(localized: "With \(course.requiredTier.title)"),
                    destination: .course(course))
    }

    private static let saints: [LibraryItem] = [
        LibraryItem(id: "page.saintIndex", title: String(localized: "All saints, A to Z"),
                    detail: String(localized: "\(SaintIndex.rows.count) saints, each with what the sources say"),
                    destination: .saintIndex),
        LibraryItem(id: "page.saints", title: String(localized: "Explore every saint"),
                    detail: String(localized: "Stories, habits, virtues, works, and prayers"),
                    destination: .saints)
    ]

    private static let organizations: [LibraryItem] = OrganizationDirectory.all.map { organization in
        LibraryItem(id: "org.\(organization.id)", title: organization.name,
                    detail: "\(organization.area == .charity ? String(localized: "Charity") : String(localized: "Mission")) · \(organization.basedIn)",
                    destination: .organization(organization))
    }

    /// The other sources Learn's study pages cite, each once, leaving out
    /// any already on another shelf.
    private static let moreSources: [LibraryItem] = {
        let cited: [StudySource] = ScriptureStudy.sources + PrayerStudy.sources + VirtueCatalog.sources
            + Sacrament.sources + CharityStudy.sources + MissionStudy.sources + FaithStage.sources
            + LiturgicalColorGuide.sources + SaintLibrary.sources + CatechismStudy.sources
        let shelved = [scripture, catechism, canonLaw, councils, encyclicals, liturgy].flatMap { $0 }
        var seenLinks = Set(shelved.compactMap(\.url))
        var seenIDs = Set(shelved.map(\.id))
        return cited.filter { source in
            guard seenIDs.insert(source.id).inserted else { return false }
            if let url = source.url { return seenLinks.insert(url).inserted }
            return true
        }.map(item)
    }()
}
