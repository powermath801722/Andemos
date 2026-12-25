//
//  MemberFeatures.swift
//  Andemos
//
//  What signing in and each plan add — and only those things. Every prayer,
//  the guides to the sacraments, parish information, giving, and the reader's
//  own data are never here (`MembershipPolicy.neverGated`).
//
//  Everyone, free: the story of salvation in 30 days, the Psalms in 30 days,
//  the wisdom books, and the Compendium of the Catechism in a year. The
//  Catechism itself, topic by topic with links to its full text, is free in
//  Learn; the paid plans below are structured reading plans through it.
//  Signed in: a patron saint and saved prayers.
//  Andemos Plus, Family, and organizations: the Gospels in 90 days, the New
//  Testament in a year, and the Catechism in a year.
//
//  The plans assign readings; they don't comment on them. Each day links to
//  the text itself — the NABRE at the USCCB, the Catechism at the Vatican — so
//  no unreviewed teaching is presented (Charter 4).
//

import Foundation

// MARK: - Plan entitlements

extension MembershipTier {
    /// The study library: Plus, Family, and every organization.
    nonisolated var includesPlus: Bool { self != .free }

    nonisolated func includes(_ plan: ReadingPlan) -> Bool {
        switch plan.library {
        case .free: true
        case .plus: includesPlus
        }
    }
}

// MARK: - Reading plans

/// A reading for one day of a plan.
nonisolated struct ReadingAssignment: Equatable, Sendable {
    let day: Int
    let title: String
    let detail: String
    let url: URL?
    /// The Catechism on the day's reading, e.g. "CCC 2585–2589".
    var catechism: String? = nil
    /// One question to pray with.
    var question: String? = nil
}

nonisolated enum ReadingPlan: String, CaseIterable, Identifiable, Codable, Sendable {
    case salvationHistory
    case psalmsIn30Days
    case wisdomBooks
    case compendiumInAYear
    case gospelsIn90Days
    case newTestamentInAYear
    case catechismInAYear

    enum Library { case free, plus }

    var id: String { rawValue }

    var library: Library {
        switch self {
        case .salvationHistory, .psalmsIn30Days, .wisdomBooks, .compendiumInAYear: .free
        case .gospelsIn90Days, .newTestamentInAYear, .catechismInAYear: .plus
        }
    }

    /// The plan that first includes this reading plan.
    var requiredTier: MembershipTier {
        switch library {
        case .free: .free
        case .plus: .plus
        }
    }

    var title: String {
        switch self {
        case .salvationHistory: String(localized: "The story of salvation in 30 days")
        case .psalmsIn30Days: String(localized: "The Psalms in 30 days")
        case .wisdomBooks: String(localized: "The wisdom books")
        case .compendiumInAYear: String(localized: "The Compendium in a year")
        case .gospelsIn90Days: String(localized: "The Gospels in 90 days")
        case .newTestamentInAYear: String(localized: "The New Testament in a year")
        case .catechismInAYear: String(localized: "The Catechism in a year")
        }
    }

    var summary: String {
        switch self {
        case .salvationHistory: String(localized: "The Old Testament’s great moments, from Creation to the last of the prophets.")
        case .psalmsIn30Days: String(localized: "All 150 psalms, five a day — the prayer book Jesus prayed.")
        case .wisdomBooks: String(localized: "Job, Proverbs, Ecclesiastes, the Song of Songs, Wisdom, and Sirach, a chapter a day.")
        case .compendiumInAYear: String(localized: "The 598 questions and answers of the Compendium of the Catechism, one or two a day.")
        case .gospelsIn90Days: String(localized: "Matthew, Mark, Luke, and John, one chapter a day, with a day to look back.")
        case .newTestamentInAYear: String(localized: "All 260 chapters, one each weekday — Gospels to Revelation in about a year.")
        case .catechismInAYear: String(localized: "All 2,865 paragraphs of the Catechism of the Catholic Church, about eight a day.")
        }
    }

    var symbolName: String {
        switch self {
        case .salvationHistory: "scroll"
        case .psalmsIn30Days: "music.note"
        case .wisdomBooks: "lightbulb"
        case .compendiumInAYear: "questionmark.bubble"
        case .gospelsIn90Days: "book"
        case .newTestamentInAYear: "book.closed"
        case .catechismInAYear: "text.book.closed"
        }
    }

    var dayCount: Int {
        switch self {
        case .salvationHistory: OldTestament.salvationHistory.count
        case .psalmsIn30Days: 30
        case .wisdomBooks: OldTestament.chapterCount(of: OldTestament.wisdomBooks)
        case .compendiumInAYear: 365
        case .gospelsIn90Days: 90
        case .newTestamentInAYear: NewTestament.chapterCount
        case .catechismInAYear: 365
        }
    }

    /// The reading for a day, 1-based. Nil outside the plan.
    func assignment(forDay day: Int) -> ReadingAssignment? {
        guard (1...dayCount).contains(day) else { return nil }
        switch self {
        case .salvationHistory:
            let passage = OldTestament.salvationHistory[day - 1]
            return ReadingAssignment(
                day: day,
                title: passage.title,
                detail: String(localized: "\(passage.book.name), chapter \(passage.chapter)"),
                url: OldTestament.url(passage.book, passage.chapter),
                catechism: passage.catechism,
                question: passage.question
            )
        case .psalmsIn30Days:
            // The old monastic way: psalm n, n + 30, n + 60, n + 90, n + 120.
            let psalms = (0..<5).map { day + $0 * 30 }
            return ReadingAssignment(
                day: day,
                title: String(localized: "Psalms \(psalms.map(String.init).joined(separator: ", "))"),
                detail: String(localized: "Pray them aloud, slowly, as your own prayer."),
                url: OldTestament.url(OldTestament.psalms, psalms[0]),
                catechism: "CCC 2585–2589",
                question: OldTestament.psalmQuestions[(day - 1) % OldTestament.psalmQuestions.count]
            )
        case .wisdomBooks:
            var remaining = day
            for book in OldTestament.wisdomBooks {
                if remaining <= book.book.chapters {
                    return ReadingAssignment(
                        day: day,
                        title: "\(book.book.name) \(remaining)",
                        detail: String(localized: "\(book.book.name), chapter \(remaining)"),
                        url: OldTestament.url(book.book, remaining),
                        catechism: book.catechism,
                        question: book.question
                    )
                }
                remaining -= book.book.chapters
            }
            return nil
        case .compendiumInAYear:
            let total = 598
            let first = (day - 1) * total / dayCount + 1
            let last = day * total / dayCount
            return ReadingAssignment(
                day: day,
                title: first == last ? String(localized: "Question \(first)") : String(localized: "Questions \(first)–\(last)"),
                detail: String(localized: "Compendium of the Catechism of the Catholic Church"),
                url: OldTestament.compendiumURL,
                question: String(localized: "Could I explain this answer to a friend in my own words?")
            )
        case .gospelsIn90Days:
            let gospels = Array(NewTestament.books.prefix(4))
            let chapters = NewTestament.chapters(of: gospels)
            guard day <= chapters.count else {
                return ReadingAssignment(
                    day: day,
                    title: String(localized: "Look back"),
                    detail: String(localized: "Reread the passage that stayed with you most, and sit with it."),
                    url: nil
                )
            }
            return chapters[day - 1].assignment(day: day)
        case .newTestamentInAYear:
            return NewTestament.chapters(of: NewTestament.books)[day - 1].assignment(day: day)
        case .catechismInAYear:
            let total = 2_865
            // Paragraph numbers are citations, written without grouping:
            // "CCC 1001", never "CCC 1,001".
            let first = String((day - 1) * total / dayCount + 1)
            let last = String(day * total / dayCount)
            return ReadingAssignment(
                day: day,
                title: String(localized: "CCC \(first)–\(last)"),
                detail: String(localized: "Catechism of the Catholic Church, paragraphs \(first) to \(last)"),
                url: StudySource.catechism.url
            )
        }
    }
}

/// The twenty-seven books, with their chapter counts and their addresses in
/// the New American Bible, Revised Edition, at bible.usccb.org.
nonisolated enum NewTestament {
    struct Book: Sendable {
        let name: String
        let slug: String
        let chapters: Int
    }

    struct Chapter: Sendable {
        let book: Book
        let number: Int

        func assignment(day: Int) -> ReadingAssignment {
            ReadingAssignment(
                day: day,
                title: "\(book.name) \(number)",
                detail: String(localized: "\(book.name), chapter \(number)"),
                url: URL(string: "https://bible.usccb.org/bible/\(book.slug)/\(number)")
            )
        }
    }

    static let books: [Book] = [
        Book(name: "Matthew", slug: "matthew", chapters: 28),
        Book(name: "Mark", slug: "mark", chapters: 16),
        Book(name: "Luke", slug: "luke", chapters: 24),
        Book(name: "John", slug: "john", chapters: 21),
        Book(name: "Acts", slug: "acts", chapters: 28),
        Book(name: "Romans", slug: "romans", chapters: 16),
        Book(name: "1 Corinthians", slug: "1corinthians", chapters: 16),
        Book(name: "2 Corinthians", slug: "2corinthians", chapters: 13),
        Book(name: "Galatians", slug: "galatians", chapters: 6),
        Book(name: "Ephesians", slug: "ephesians", chapters: 6),
        Book(name: "Philippians", slug: "philippians", chapters: 4),
        Book(name: "Colossians", slug: "colossians", chapters: 4),
        Book(name: "1 Thessalonians", slug: "1thessalonians", chapters: 5),
        Book(name: "2 Thessalonians", slug: "2thessalonians", chapters: 3),
        Book(name: "1 Timothy", slug: "1timothy", chapters: 6),
        Book(name: "2 Timothy", slug: "2timothy", chapters: 4),
        Book(name: "Titus", slug: "titus", chapters: 3),
        Book(name: "Philemon", slug: "philemon", chapters: 1),
        Book(name: "Hebrews", slug: "hebrews", chapters: 13),
        Book(name: "James", slug: "james", chapters: 5),
        Book(name: "1 Peter", slug: "1peter", chapters: 5),
        Book(name: "2 Peter", slug: "2peter", chapters: 3),
        Book(name: "1 John", slug: "1john", chapters: 5),
        Book(name: "2 John", slug: "2john", chapters: 1),
        Book(name: "3 John", slug: "3john", chapters: 1),
        Book(name: "Jude", slug: "jude", chapters: 1),
        Book(name: "Revelation", slug: "revelation", chapters: 22)
    ]

    static var chapterCount: Int { books.map(\.chapters).reduce(0, +) }

    static func chapters(of books: [Book]) -> [Chapter] {
        books.flatMap { book in (1...book.chapters).map { Chapter(book: book, number: $0) } }
    }
}

/// The Old Testament books the free plans read, with their addresses in
/// the New American Bible, Revised Edition, at bible.usccb.org.
nonisolated enum OldTestament {
    typealias Book = NewTestament.Book

    /// One day of the story of salvation.
    struct Passage: Sendable {
        let book: Book
        let chapter: Int
        let title: String
        let catechism: String
        let question: String
    }

    /// A wisdom book, with the Catechism and a question for its chapters.
    struct WisdomBook: Sendable {
        let book: Book
        let catechism: String
        let question: String
    }

    static let compendiumURL = URL(string: "https://www.vatican.va/archive/compendium_ccc/documents/archive_2005_compendium-ccc_en.html")

    static func url(_ book: Book, _ chapter: Int) -> URL? {
        URL(string: "https://bible.usccb.org/bible/\(book.slug)/\(chapter)")
    }

    static func chapterCount(of books: [WisdomBook]) -> Int {
        books.map(\.book.chapters).reduce(0, +)
    }

    static let genesis = Book(name: "Genesis", slug: "genesis", chapters: 50)
    static let exodus = Book(name: "Exodus", slug: "exodus", chapters: 40)
    static let deuteronomy = Book(name: "Deuteronomy", slug: "deuteronomy", chapters: 34)
    static let firstSamuel = Book(name: "1 Samuel", slug: "1samuel", chapters: 31)
    static let secondSamuel = Book(name: "2 Samuel", slug: "2samuel", chapters: 24)
    static let firstKings = Book(name: "1 Kings", slug: "1kings", chapters: 22)
    static let psalms = Book(name: "Psalms", slug: "psalms", chapters: 150)
    static let isaiah = Book(name: "Isaiah", slug: "isaiah", chapters: 66)
    static let jeremiah = Book(name: "Jeremiah", slug: "jeremiah", chapters: 52)
    static let ezekiel = Book(name: "Ezekiel", slug: "ezekiel", chapters: 48)
    static let daniel = Book(name: "Daniel", slug: "daniel", chapters: 14)
    static let hosea = Book(name: "Hosea", slug: "hosea", chapters: 14)
    static let jonah = Book(name: "Jonah", slug: "jonah", chapters: 4)
    static let malachi = Book(name: "Malachi", slug: "malachi", chapters: 3)

    /// Creation to the last of the prophets, one chapter a day. Each day's
    /// Catechism paragraphs are the ones that teach on that passage.
    static let salvationHistory: [Passage] = [
        Passage(book: genesis, chapter: 1, title: "Creation", catechism: "CCC 337–344", question: "What in creation moves me to praise God?"),
        Passage(book: genesis, chapter: 2, title: "Man and woman", catechism: "CCC 369–373", question: "What does it mean that I was made for communion with others?"),
        Passage(book: genesis, chapter: 3, title: "The fall, and the first promise", catechism: "CCC 397–411", question: "Where do I hide from God?"),
        Passage(book: genesis, chapter: 9, title: "The covenant with Noah", catechism: "CCC 56–58", question: "Which of God’s promises do I most need to remember?"),
        Passage(book: genesis, chapter: 12, title: "The call of Abram", catechism: "CCC 59–61", question: "What might God be asking me to leave behind?"),
        Passage(book: genesis, chapter: 22, title: "Abraham and Isaac", catechism: "CCC 2572", question: "What would it mean to trust God with what I love most?"),
        Passage(book: genesis, chapter: 32, title: "Jacob wrestles with God", catechism: "CCC 2573", question: "Where am I wrestling with God?"),
        Passage(book: genesis, chapter: 45, title: "Joseph forgives his brothers", catechism: "CCC 312", question: "Where has God brought good out of something hard?"),
        Passage(book: exodus, chapter: 3, title: "The burning bush", catechism: "CCC 203–209", question: "What does God’s name, I AM, tell me about him?"),
        Passage(book: exodus, chapter: 12, title: "The Passover", catechism: "CCC 1363–1364", question: "How does the Passover help me understand the Mass?"),
        Passage(book: exodus, chapter: 14, title: "Through the sea", catechism: "CCC 1221", question: "From what has God set me free?"),
        Passage(book: exodus, chapter: 16, title: "Bread from heaven", catechism: "CCC 1334", question: "Do I trust God for my daily bread?"),
        Passage(book: exodus, chapter: 20, title: "The Ten Commandments", catechism: "CCC 2056–2063", question: "Which commandment do I find hardest to keep?"),
        Passage(book: deuteronomy, chapter: 6, title: "Hear, O Israel", catechism: "CCC 201, 2083", question: "What would loving God with all my heart look like today?"),
        Passage(book: firstSamuel, chapter: 3, title: "The call of Samuel", catechism: "CCC 2578", question: "How do I listen for God’s call?"),
        Passage(book: firstSamuel, chapter: 16, title: "David is anointed", catechism: "CCC 2579", question: "What does God see when he looks at my heart?"),
        Passage(book: secondSamuel, chapter: 7, title: "The promise to David", catechism: "CCC 709–711", question: "How is Jesus the King God promised?"),
        Passage(book: firstKings, chapter: 8, title: "Solomon dedicates the Temple", catechism: "CCC 2580", question: "Where do I go to meet God?"),
        Passage(book: firstKings, chapter: 18, title: "Elijah on Mount Carmel", catechism: "CCC 2582", question: "What divides my heart between God and something else?"),
        Passage(book: firstKings, chapter: 19, title: "The still, small voice", catechism: "CCC 2583", question: "Where could I make room for silence today?"),
        Passage(book: isaiah, chapter: 6, title: "Here I am, send me", catechism: "CCC 2584", question: "Where might God be sending me?"),
        Passage(book: isaiah, chapter: 7, title: "Emmanuel", catechism: "CCC 497", question: "What does “God with us” mean in my life?"),
        Passage(book: isaiah, chapter: 11, title: "The shoot of Jesse", catechism: "CCC 712–716", question: "Which gift of the Spirit do I most need?"),
        Passage(book: isaiah, chapter: 53, title: "The suffering servant", catechism: "CCC 601", question: "What did Jesus carry for me?"),
        Passage(book: jeremiah, chapter: 31, title: "A new covenant", catechism: "CCC 64", question: "What would it mean for God’s law to be written on my heart?"),
        Passage(book: ezekiel, chapter: 37, title: "The dry bones", catechism: "CCC 715", question: "What in me needs God’s breath to live again?"),
        Passage(book: daniel, chapter: 7, title: "One like a son of man", catechism: "CCC 440", question: "How is Christ king of my life?"),
        Passage(book: hosea, chapter: 11, title: "God’s tender love", catechism: "CCC 219", question: "How has God loved me as a parent loves a child?"),
        Passage(book: jonah, chapter: 3, title: "Nineveh repents", catechism: "CCC 1430–1433", question: "What turning back is God asking of me?"),
        Passage(book: malachi, chapter: 3, title: "The messenger who prepares the way", catechism: "CCC 522–524", question: "How can I prepare the way for Christ?")
    ]

    static let wisdomBooks: [WisdomBook] = [
        WisdomBook(book: Book(name: "Job", slug: "job", chapters: 42), catechism: "CCC 309–314",
                   question: "What questions do I need to bring to God honestly?"),
        WisdomBook(book: Book(name: "Proverbs", slug: "proverbs", chapters: 31), catechism: "CCC 1806",
                   question: "What would a wise choice look like today?"),
        WisdomBook(book: Book(name: "Ecclesiastes", slug: "ecclesiastes", chapters: 12), catechism: "CCC 1718–1724",
                   question: "What am I chasing that will not last?"),
        WisdomBook(book: Book(name: "Song of Songs", slug: "songofsongs", chapters: 8), catechism: "CCC 1611",
                   question: "How is God’s love for me like the love in this song?"),
        WisdomBook(book: Book(name: "Wisdom", slug: "wisdom", chapters: 19), catechism: "CCC 32",
                   question: "Where have I seen God’s wisdom in the world he made?"),
        WisdomBook(book: Book(name: "Sirach", slug: "sirach", chapters: 51), catechism: "CCC 1730",
                   question: "How am I using the freedom God gave me?")
    ]

    static let psalmQuestions: [String] = [
        String(localized: "Which line could I make my own prayer today?"),
        String(localized: "What is the psalmist feeling? Have I felt it too?"),
        String(localized: "Where do I hear Jesus praying these words?"),
        String(localized: "Whom could I pray this psalm for?"),
        String(localized: "What does this psalm tell me about who God is?")
    ]
}

// MARK: - Patron saint

extension SaintProfile {
    /// The next date this saint's feast falls on, today included.
    nonisolated func nextFeast(after date: Date, calendar: Calendar = .current) -> Date? {
        guard let feast else { return nil }
        let start = calendar.startOfDay(for: date)
        return calendar.nextDate(
            after: start.addingTimeInterval(-1),
            matching: DateComponents(month: feast.month, day: feast.day),
            matchingPolicy: .nextTimePreservingSmallerComponents
        )
    }
}
