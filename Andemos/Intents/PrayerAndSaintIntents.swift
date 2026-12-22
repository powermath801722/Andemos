//
//  PrayerAndSaintIntents.swift
//  Andemos
//
//  Spotlight and Siri for Andemos's prayers, devotions, and saints.
//
//  Every prayer, chaplet, novena, and saint is indexed in Spotlight as an
//  App Entity, so searching "Memorare", "St. Michael chaplet", or "Thérèse"
//  on the Home Screen finds it, and tapping the result opens it in Andemos.
//  Siri can open or read any of them, tell you today's saint, and say what
//  the Church prays today.
//
//  Entity identifiers are the library's own stable ids ("prayer.memorare",
//  "chaplet.st-michael", a saint index row id). They are a public contract:
//  never rename them.
//

import AppIntents
import CoreSpotlight
import Foundation

// MARK: - Prayers and devotions

/// A prayer from the library, or a chaplet, novena, or the Stations.
nonisolated struct PrayerEntity: IndexedEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Prayer", numericFormat: "\(placeholder: .int) prayers")
    static let defaultQuery = PrayerEntityQuery()

    let id: String

    let title: String
    /// Its collection — "Marian prayers", "Chaplets", "Novenas".
    let collection: String

    /// The opening words, so Spotlight can match a line of the prayer.
    let excerpt: String
    let symbolName: String

    init(prayer: Prayer) {
        id = prayer.id
        excerpt = String(prayer.text.prefix(400))
        symbolName = prayer.category.symbolName
        title = prayer.title
        collection = prayer.category.title
    }

    init(devotion: Devotion) {
        id = devotion.id
        excerpt = devotion.subtitle + ". " + devotion.introduction
        symbolName = devotion.symbolName
        title = devotion.title
        collection = devotion.kind.title
    }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(title)", subtitle: "\(collection)", image: .init(systemName: symbolName))
    }

    var attributeSet: CSSearchableItemAttributeSet {
        let attributes = defaultAttributeSet
        attributes.contentDescription = excerpt
        attributes.keywords = ["prayer", "Catholic", collection]
        return attributes
    }

    /// Every prayer and devotion in Andemos.
    static var all: [PrayerEntity] {
        PrayerLibrary.all.map(PrayerEntity.init(prayer:)) + DevotionLibrary.all.map(PrayerEntity.init(devotion:))
    }

    static func entity(id: String) -> PrayerEntity? {
        if let prayer = PrayerLibrary.prayer(id: id) { return PrayerEntity(prayer: prayer) }
        return DevotionLibrary.devotion(id: id).map(PrayerEntity.init(devotion:))
    }

    /// The words to read aloud: a prayer's text, or a devotion's steps.
    var fullText: String {
        if let prayer = PrayerLibrary.prayer(id: id) { return prayer.text }
        guard let devotion = DevotionLibrary.devotion(id: id) else { return "" }
        return devotion.steps.map { step in
            ([step.count > 1 ? "\(step.title) (\(step.count) times)" : step.title] + step.paragraphs).joined(separator: "\n")
        }
        .joined(separator: "\n\n")
    }
}

nonisolated struct PrayerEntityQuery: EntityStringQuery, IndexedEntityQuery {
    func entities(for identifiers: [PrayerEntity.ID]) async throws -> [PrayerEntity] {
        identifiers.compactMap(PrayerEntity.entity(id:))
    }

    func entities(matching string: String) async throws -> [PrayerEntity] {
        let needle = SaintIndex.fold(string)
        return PrayerEntity.all.filter { SaintIndex.fold($0.title + " " + $0.collection).contains(needle) }
    }

    /// Offered in Shortcuts and used for the "Pray the …" phrase.
    func suggestedEntities() async throws -> [PrayerEntity] {
        PrayerEntity.all
    }

    func reindexEntities(for identifiers: [PrayerEntity.ID], indexDescription: CSSearchableIndexDescription) async throws {
        try await CSSearchableIndex.default().indexAppEntities(entities(for: identifiers))
    }

    func reindexAllEntities(indexDescription: CSSearchableIndexDescription) async throws {
        try await CSSearchableIndex.default().indexAppEntities(PrayerEntity.all)
    }
}

struct OpenPrayerIntent: OpenIntent {
    static let title: LocalizedStringResource = "Open a Prayer"
    static let description = IntentDescription(
        "Opens a Catholic prayer, chaplet, novena, or the Stations of the Cross in Andemos, written out in full to pray.",
        searchKeywords: ["pray", "novena", "chaplet", "litany", "rosary", "devotion"]
    )
    static var supportedModes: IntentModes { .foreground }

    @Parameter(title: "Prayer", description: "The prayer, chaplet, or novena to open")
    var target: PrayerEntity

    @Dependency private var launcher: AndemosLauncher

    static var parameterSummary: some ParameterSummary {
        Summary("Open \(\.$target)")
    }

    func perform() async throws -> some IntentResult {
        let id = target.id
        try await MainActor.run {
            guard let environment = launcher.environment else { throw AndemosIntentError.storeUnavailable }
            if let prayer = PrayerLibrary.prayer(id: id) {
                environment.requestedPrayer = prayer
            } else if let devotion = DevotionLibrary.devotion(id: id) {
                environment.requestedDevotion = devotion
            } else {
                throw AndemosIntentError.prayerNotFound
            }
        }
        return .result()
    }
}

struct ReadPrayerIntent: AppIntent {
    static let title: LocalizedStringResource = "Read a Prayer Aloud"
    static let description = IntentDescription(
        "Reads the full words of a Catholic prayer, chaplet, or novena from Andemos, without opening the app.",
        searchKeywords: ["say", "recite", "words of", "text of"]
    )
    static var supportedModes: IntentModes { .background }

    @Parameter(title: "Prayer", description: "The prayer, chaplet, or novena to read")
    var prayer: PrayerEntity

    static var parameterSummary: some ParameterSummary {
        Summary("Read \(\.$prayer) aloud")
    }

    func perform() async throws -> some IntentResult & ReturnsValue<String> & ProvidesDialog {
        let text = prayer.fullText
        guard !text.isEmpty else { throw AndemosIntentError.prayerNotFound }
        return .result(value: text, dialog: "\(text)")
    }
}

// MARK: - Saints

/// A saint from Andemos's index: one of Andemos's written lives, a saint kept in a
/// national calendar, or an entry of the A-to-Z index.
nonisolated struct SaintEntity: IndexedEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Saint", numericFormat: "\(placeholder: .int) saints")
    static let defaultQuery = SaintEntityQuery()

    let id: String

    let name: String
    /// What the index says of them: feast, era, or title.
    let detail: String

    init(row: SaintIndex.Row) {
        id = row.id
        name = row.name
        detail = row.detail
    }

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", subtitle: "\(detail)", image: .init(systemName: "person.crop.circle"))
    }

    var attributeSet: CSSearchableItemAttributeSet {
        let attributes = defaultAttributeSet
        attributes.contentDescription = detail
        attributes.keywords = ["saint", "Catholic"]
        return attributes
    }

    var row: SaintIndex.Row? { SaintIndex.row(id: id) }

    static var all: [SaintEntity] { SaintIndex.rows.map(SaintEntity.init(row:)) }
}

nonisolated struct SaintEntityQuery: EntityStringQuery, IndexedEntityQuery {
    func entities(for identifiers: [SaintEntity.ID]) async throws -> [SaintEntity] {
        identifiers.compactMap(SaintIndex.row(id:)).map(SaintEntity.init(row:))
    }

    func entities(matching string: String) async throws -> [SaintEntity] {
        SaintIndex.search(string).prefix(50).map(SaintEntity.init(row:))
    }

    func suggestedEntities() async throws -> [SaintEntity] {
        SaintIndex.todaysWitnessRow(on: Date()).map { [SaintEntity(row: $0)] } ?? []
    }

    func reindexEntities(for identifiers: [SaintEntity.ID], indexDescription: CSSearchableIndexDescription) async throws {
        try await CSSearchableIndex.default().indexAppEntities(entities(for: identifiers))
    }

    func reindexAllEntities(indexDescription: CSSearchableIndexDescription) async throws {
        try await CSSearchableIndex.default().indexAppEntities(SaintEntity.all)
    }
}

struct OpenSaintIntent: OpenIntent {
    static let title: LocalizedStringResource = "Open a Saint"
    static let description = IntentDescription(
        "Opens a saint’s page in Andemos: their life, feast day, and sources.",
        searchKeywords: ["saint", "feast", "patron", "life of"]
    )
    static var supportedModes: IntentModes { .foreground }

    @Parameter(title: "Saint", description: "The saint whose page to open")
    var target: SaintEntity

    @Dependency private var launcher: AndemosLauncher

    static var parameterSummary: some ParameterSummary {
        Summary("Open \(\.$target)")
    }

    func perform() async throws -> some IntentResult {
        guard let row = target.row else { throw AndemosIntentError.saintNotFound }
        try await MainActor.run {
            guard let environment = launcher.environment else { throw AndemosIntentError.storeUnavailable }
            environment.requestedSaint = row
        }
        return .result()
    }
}

struct SaintOfTheDayIntent: AppIntent {
    static let title: LocalizedStringResource = "Today’s Saint"
    static let description = IntentDescription(
        "Tells you the saint Andemos offers as today’s witness — the saint of today’s feast where there is one — and returns that saint.",
        searchKeywords: ["saint of the day", "feast day", "who is today"]
    )
    static var supportedModes: IntentModes { .background }

    @Dependency private var launcher: AndemosLauncher

    func perform() async throws -> some IntentResult & ReturnsValue<SaintEntity?> & ProvidesDialog {
        let saint = await MainActor.run { () -> (row: SaintIndex.Row?, name: String, epithet: String)? in
            let calendar = launcher.environment?.liturgicalCalendar ?? LiturgicalCalendar(options: .universal)
            guard let profile = SaintLibrary.witness(for: calendar.day(for: Date()), date: Date()) else { return nil }
            return (SaintIndex.row(forProfileID: profile.id), profile.name, profile.epithet)
        }
        guard let saint else {
            return .result(value: nil, dialog: "Andemos doesn’t have a saint for today.")
        }
        return .result(value: saint.row.map(SaintEntity.init(row:)), dialog: "Today’s witness is \(saint.name): \(saint.epithet).")
    }
}

// MARK: - Today

struct PrayWithTheChurchTodayIntent: AppIntent {
    static let title: LocalizedStringResource = "What the Church Prays Today"
    static let description = IntentDescription(
        "Tells you what the Church prays today in Andemos: the novena under way and its day, tonight’s O Antiphon in Advent, the Stations on a Friday of Lent, the season’s Marian antiphon, and the month’s devotion.",
        searchKeywords: ["novena", "what should I pray", "devotion of the month", "O antiphon"]
    )
    static var supportedModes: IntentModes { .background }

    @Dependency private var launcher: AndemosLauncher

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let lines = await MainActor.run { () -> [String] in
            let now = Date()
            let calendar = launcher.environment?.liturgicalCalendar ?? LiturgicalCalendar(options: .universal)
            return DevotionCalendar.today(now, liturgicalDay: calendar.day(for: now), options: calendar.options)
                .prefix(3)
                .map { "\($0.eyebrow): \($0.title)" }
        }
        return .result(dialog: "\(lines.joined(separator: ". ")).")
    }
}

// MARK: - Lookups

nonisolated extension SaintIndex {
    private static let rowsByID: [String: Row] = Dictionary(rows.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })

    static func row(id: String) -> Row? { rowsByID[id] }

    /// The index row that opens one of Andemos's written lives.
    static func row(forProfileID id: String) -> Row? {
        rows.first { row in
            if case .profile(let profile) = row.destination { profile.id == id } else { false }
        }
    }

    static func todaysWitnessRow(on date: Date) -> Row? {
        SaintLibrary.witness(for: LiturgicalCalendar(options: .universal).day(for: date), date: date)
            .flatMap { row(forProfileID: $0.id) }
    }
}

// MARK: - Spotlight

nonisolated enum AndemosSpotlight {
    /// Bump when the indexed fields change, so every device reindexes.
    private static let schemaVersion = 1
    private static let stampKey = "spotlight.indexStamp"

    /// Indexes every prayer, devotion, and saint once per content change —
    /// off the main thread, since the saints number in the thousands.
    @concurrent
    static func indexIfNeeded() async {
        let stamp = "\(schemaVersion)-\(PrayerLibrary.all.count)-\(DevotionLibrary.all.count)-\(SaintIndex.rows.count)"
        guard UserDefaults.standard.string(forKey: stampKey) != stamp else { return }
        do {
            let index = CSSearchableIndex.default()
            try await index.indexAppEntities(PrayerEntity.all)
            try await index.indexAppEntities(SaintEntity.all)
            UserDefaults.standard.set(stamp, forKey: stampKey)
        } catch {
            // Spotlight is a convenience; the next launch tries again.
        }
    }
}

// MARK: - Siri

// Siri's model may call these as tools when a request names Andemos (iOS 27.3).
// Each one either acts on something Andemos already has — a prayer, a saint, a
// practice — or answers a question from it; none needs a particular screen.

@available(iOS 27.3, *)
extension OpenPrayerIntent: ToolIntent {}
@available(iOS 27.3, *)
extension ReadPrayerIntent: ToolIntent {}
@available(iOS 27.3, *)
extension OpenSaintIntent: ToolIntent {}
@available(iOS 27.3, *)
extension SaintOfTheDayIntent: ToolIntent {}
@available(iOS 27.3, *)
extension PrayWithTheChurchTodayIntent: ToolIntent {}
@available(iOS 27.3, *)
extension RecordPracticeIntent: ToolIntent {}
@available(iOS 27.3, *)
extension TodayInTheChurchIntent: ToolIntent {}
@available(iOS 27.3, *)
extension ConfessionTimesIntent: ToolIntent {}
@available(iOS 27.3, *)
extension PrayAngelusIntent: ToolIntent {}
@available(iOS 27.3, *)
extension TodaysMassReadingsIntent: ToolIntent {}
@available(iOS 27.3, *)
extension StartMassModeIntent: ToolIntent {}
@available(iOS 27.3, *)
extension OpenLibraryIntent: ToolIntent {}
