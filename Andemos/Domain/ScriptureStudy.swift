//
//  ScriptureStudy.swift
//  Andemos
//
//  Study notes for Formation 02 (Scripture). See `StudyNotes`.
//

import Foundation

/// A group of books in the Catholic canon.
nonisolated struct BibleBookGroup: Identifiable, Hashable, Sendable {
    enum Testament: String, Sendable {
        case old = "Old Testament"
        case new = "New Testament"
    }

    let testament: Testament
    let title: String
    let books: [String]

    var id: String { testament.rawValue + title }
}

/// One day of a reading plan.
nonisolated struct ReadingPlanDay: Identifiable, Hashable, Sendable {
    let day: Int
    let reference: String
    let theme: String
    let url: URL?

    var id: Int { day }
}

nonisolated enum ScriptureStudy {

    static let introduction = [
        "In Sacred Scripture, the Church constantly finds her nourishment and her strength, for she welcomes it not as a human word, “but as what it really is, the word of God.” Through all the words of Scripture, God speaks only one single Word, his one Utterance in whom he expresses himself completely: Jesus Christ.",
        "God is the author of Sacred Scripture, and he chose human authors who made full use of their own faculties and powers. The books of Scripture firmly, faithfully, and without error teach that truth which God, for the sake of our salvation, wished to see confided to them.",
        "Scripture is read within the living Tradition of the whole Church and with attention to the unity of the whole of Scripture. Sacred Tradition and Sacred Scripture together form a single sacred deposit of the Word of God, entrusted to the Church."
    ]

    static let introductionCitation = "CCC 101–141 · Dei Verbum 9–13, 21–25"

    static let canon: StudySection = StudySection(
        title: "The canon",
        paragraphs: [
            "The Catholic Bible contains seventy-three books: forty-six in the Old Testament and twenty-seven in the New. The Old Testament includes seven books — Tobit, Judith, 1 and 2 Maccabees, Wisdom, Sirach, and Baruch — together with parts of Esther and Daniel, which some Protestant Bibles place separately or omit.",
            "The four Gospels occupy a central place, because Christ Jesus is their center. The Old Testament is indispensable: its books are divinely inspired and retain a permanent value."
        ],
        bullets: [
            "Pentateuch — Genesis to Deuteronomy",
            "Historical books — Joshua to 2 Maccabees",
            "Wisdom books — Job, Psalms, Proverbs, Ecclesiastes, Song of Songs, Wisdom, Sirach",
            "Prophets — Isaiah to Malachi",
            "Gospels — Matthew, Mark, Luke, John",
            "Acts of the Apostles",
            "Letters — Romans to Jude",
            "Revelation"
        ],
        citation: "CCC 120–130"
    )

    /// Every book of the Catholic canon, in the order of a Catholic Bible.
    static let bookGroups: [BibleBookGroup] = [
        BibleBookGroup(testament: .old, title: "Pentateuch", books: [
            "Genesis", "Exodus", "Leviticus", "Numbers", "Deuteronomy"
        ]),
        BibleBookGroup(testament: .old, title: "Historical books", books: [
            "Joshua", "Judges", "Ruth", "1 Samuel", "2 Samuel", "1 Kings", "2 Kings",
            "1 Chronicles", "2 Chronicles", "Ezra", "Nehemiah", "Tobit", "Judith",
            "Esther", "1 Maccabees", "2 Maccabees"
        ]),
        BibleBookGroup(testament: .old, title: "Wisdom books", books: [
            "Job", "Psalms", "Proverbs", "Ecclesiastes", "Song of Songs", "Wisdom", "Sirach"
        ]),
        BibleBookGroup(testament: .old, title: "Prophets", books: [
            "Isaiah", "Jeremiah", "Lamentations", "Baruch", "Ezekiel", "Daniel",
            "Hosea", "Joel", "Amos", "Obadiah", "Jonah", "Micah", "Nahum",
            "Habakkuk", "Zephaniah", "Haggai", "Zechariah", "Malachi"
        ]),
        BibleBookGroup(testament: .new, title: "Gospels", books: [
            "Matthew", "Mark", "Luke", "John"
        ]),
        BibleBookGroup(testament: .new, title: "Acts", books: [
            "Acts of the Apostles"
        ]),
        BibleBookGroup(testament: .new, title: "Letters of Paul and Hebrews", books: [
            "Romans", "1 Corinthians", "2 Corinthians", "Galatians", "Ephesians",
            "Philippians", "Colossians", "1 Thessalonians", "2 Thessalonians",
            "1 Timothy", "2 Timothy", "Titus", "Philemon", "Hebrews"
        ]),
        BibleBookGroup(testament: .new, title: "Catholic letters", books: [
            "James", "1 Peter", "2 Peter", "1 John", "2 John", "3 John", "Jude"
        ]),
        BibleBookGroup(testament: .new, title: "Revelation", books: [
            "Revelation"
        ])
    ]

    static func bookCount(in testament: BibleBookGroup.Testament) -> Int {
        bookGroups.filter { $0.testament == testament }.reduce(0) { $0 + $1.books.count }
    }

    static let senses: [StudySection] = [
        StudySection(title: "The literal sense", paragraphs: ["The meaning conveyed by the words of Scripture and discovered by sound interpretation. All other senses are founded on it."], citation: "CCC 116"),
        StudySection(title: "The allegorical sense", paragraphs: ["We can acquire a more profound understanding of events by recognizing their significance in Christ: the crossing of the Red Sea is a sign of Christ’s victory and of Christian Baptism."], citation: "CCC 117"),
        StudySection(title: "The moral sense", paragraphs: ["The events reported in Scripture ought to lead us to act justly. They were written “for our instruction.”"], citation: "CCC 117"),
        StudySection(title: "The anagogical sense", paragraphs: ["We can view realities and events in terms of their eternal significance, leading us toward our true homeland: the Church on earth is a sign of the heavenly Jerusalem."], citation: "CCC 117")
    ]

    static let howToRead: [String] = [
        "Begin with a Gospel — Mark is the shortest; Luke is the most narrative.",
        "Pray to the Holy Spirit before reading.",
        "Read the Sunday readings ahead of Mass during the week.",
        "Use a Catholic edition with notes, such as the NABRE, RSV-2CE, or Jerusalem Bible.",
        "Read small passages slowly rather than long ones quickly.",
        "Ask what the text meant, then what it means for you today."
    ]

    /// A first map of the Bible: passages a new reader can start from.
    static let keyPassages: [ScripturePassage] = [
        ScripturePassage(reference: "Genesis 1:1–2:3", title: "Creation", note: "God makes all things good, and makes the human person in his image."),
        ScripturePassage(reference: "Exodus 3:1–15", title: "The burning bush", note: "God reveals his name to Moses and sends him to free his people."),
        ScripturePassage(reference: "Psalm 23", title: "The Lord is my shepherd", note: "The Church’s best-loved psalm of trust."),
        ScripturePassage(reference: "Isaiah 52:13–53:12", title: "The suffering servant", note: "Read by the Church on Good Friday, and fulfilled in Christ’s Passion."),
        ScripturePassage(reference: "Matthew 5–7", title: "The Sermon on the Mount", note: "The Beatitudes, the Our Father, and the new law of love."),
        ScripturePassage(reference: "Luke 15", title: "The parables of mercy", note: "The lost sheep, the lost coin, and the prodigal son."),
        ScripturePassage(reference: "John 1:1–18", title: "The Word made flesh", note: "The prologue of John’s Gospel, on the Incarnation."),
        ScripturePassage(reference: "John 6", title: "The bread of life", note: "Jesus’ discourse on the Eucharist."),
        ScripturePassage(reference: "Acts 2", title: "Pentecost", note: "The Spirit descends and the Church begins to preach."),
        ScripturePassage(reference: "Romans 8", title: "Life in the Spirit", note: "Nothing can separate us from the love of God in Christ."),
        ScripturePassage(reference: "1 Corinthians 13", title: "The hymn to love", note: "Love is patient, love is kind."),
        ScripturePassage(reference: "Revelation 21", title: "A new heaven and a new earth", note: "God will wipe every tear from their eyes.")
    ]

    /// The Gospel of Mark, one chapter a day.
    static let markReadingPlan: [ReadingPlanDay] = {
        let themes = [
            "John the Baptist, the baptism of Jesus, the first disciples",
            "A paralytic forgiven; Lord of the sabbath",
            "The Twelve are chosen",
            "Parables of the sower and the mustard seed; the storm calmed",
            "The Gerasene demoniac; Jairus’ daughter",
            "The Twelve sent out; five thousand fed; walking on water",
            "What truly defiles; the Syrophoenician woman",
            "Peter’s confession; the first prediction of the Passion",
            "The Transfiguration",
            "Marriage, the rich young man, “the Son of Man came to serve”",
            "Entry into Jerusalem; the cleansing of the Temple",
            "The greatest commandment; the widow’s offering",
            "Watchfulness and the end of the age",
            "The Last Supper, Gethsemane, the arrest",
            "Pilate, the crucifixion, the burial",
            "The empty tomb; the great commission"
        ]
        return themes.enumerated().map { offset, theme in
            let chapter = offset + 1
            return ReadingPlanDay(
                day: chapter,
                reference: "Mark \(chapter)",
                theme: theme,
                url: URL(string: "https://bible.usccb.org/bible/mark/\(chapter)")
            )
        }
    }()

    static let practices: [SuggestedPractice] = [
        SuggestedPractice(title: "Read the Sunday Gospel early", detail: "During the week before Mass", category: .scripture),
        SuggestedPractice(title: "Lectio Divina", detail: "Fifteen minutes with one short passage", category: .scripture),
        SuggestedPractice(title: "A chapter of Mark", detail: "Through the shortest Gospel in sixteen days", category: .scripture)
    ]

    static let cards: [StudyCard] = [
        StudyCard(question: "How many books are in the Catholic Bible?", answer: "Seventy-three: forty-six in the Old Testament and twenty-seven in the New.", citation: "CCC 120"),
        StudyCard(question: "Name the four senses of Scripture.", answer: "Literal, allegorical, moral, and anagogical.", citation: "CCC 115–118"),
        StudyCard(question: "Who is the author of Sacred Scripture?", answer: "God, who inspired human authors to write as true authors.", citation: "CCC 105–106"),
        StudyCard(question: "What forms the single sacred deposit of the Word of God?", answer: "Sacred Tradition and Sacred Scripture together.", citation: "CCC 97 · Dei Verbum 10"),
        StudyCard(question: "Which seven Old Testament books appear in Catholic Bibles but not in most Protestant ones?", answer: "Tobit, Judith, 1 and 2 Maccabees, Wisdom, Sirach, and Baruch.", citation: "CCC 120"),
        StudyCard(question: "Why do the Gospels hold a central place?", answer: "Because they are the principal source for the life and teaching of the Incarnate Word, our Savior.", citation: "CCC 125 · Dei Verbum 18"),
        StudyCard(question: "Who said “Ignorance of the Scriptures is ignorance of Christ”?", answer: "St. Jerome.", citation: "CCC 133 · Dei Verbum 25")
    ]

    static let sources: [StudySource] = [.bible, .dailyReadings, .catechism, .deiVerbum]
}
