//
//  Conscience.swift
//  Andemos
//
//  An examination of conscience for each state of life, arranged by the Ten
//  Commandments, the precepts of the Church, and the Beatitudes and works of
//  mercy. It begins with God's mercy, not with sin (CCC 1422–1498): "The
//  reception of this sacrament ought to be prepared for by an examination of
//  conscience made in the light of the Word of God" (CCC 1454).
//
//  The questions are written for Andemos after published examinations — the
//  USCCB's for children, young adults, single people, and married persons,
//  and the Congregation for the Clergy's for priests — and cite the
//  Catechism for each commandment. They await review, like every study note.
//
//  The reader may privately mark a question. Marks stay in one file on this
//  device, protected and excluded from backups; they are never synced, sent,
//  counted, or shown anywhere else, and "Clear after confession" deletes the
//  file (Charter, Principle 5).
//

import Foundation

// MARK: - States of life

nonisolated enum StateOfLife: String, CaseIterable, Identifiable, Codable, Sendable {
    case single
    case married
    case parent
    case teen
    case child
    case priestOrReligious

    var id: String { rawValue }

    var title: String {
        switch self {
        case .single: String(localized: "Single")
        case .married: String(localized: "Married")
        case .parent: String(localized: "Parent")
        case .teen: String(localized: "Teen")
        case .child: String(localized: "Child")
        case .priestOrReligious: String(localized: "Priest or religious")
        }
    }

    var subtitle: String {
        switch self {
        case .single: String(localized: "For single adults")
        case .married: String(localized: "For husbands and wives")
        case .parent: String(localized: "For mothers and fathers")
        case .teen: String(localized: "For teenagers")
        case .child: String(localized: "In simple words, for children")
        case .priestOrReligious: String(localized: "For priests and consecrated men and women")
        }
    }

    var symbolName: String {
        switch self {
        case .single: "person"
        case .married: "heart.circle"
        case .parent: "figure.and.child.holdinghands"
        case .teen: "figure.walk"
        case .child: "figure.child"
        case .priestOrReligious: "cross"
        }
    }
}

// MARK: - Examination

nonisolated enum ExaminationPart: String, CaseIterable, Identifiable, Sendable {
    case commandments
    case precepts
    case mercy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .commandments: String(localized: "The Ten Commandments")
        case .precepts: String(localized: "The precepts of the Church")
        case .mercy: String(localized: "The Beatitudes and works of mercy")
        }
    }
}

nonisolated struct ExaminationQuestion: Identifiable, Hashable, Sendable {
    /// Stable, e.g. "teen.c5.2"; marks are kept by this.
    let id: String
    let text: String
}

nonisolated struct ExaminationSection: Identifiable, Hashable, Sendable {
    /// e.g. "teen.c5".
    let id: String
    /// The commandment or heading key, e.g. "c5", "precepts", "beatitudes".
    let key: String
    let part: ExaminationPart
    let title: String
    let citation: String
    let questions: [ExaminationQuestion]
}

nonisolated struct ConscienceExamination: Identifiable, Sendable {
    let state: StateOfLife
    let sections: [ExaminationSection]
    /// The published examination these questions follow.
    let sourceTitle: String
    let sourceURL: URL

    var id: StateOfLife { state }

    func sections(in part: ExaminationPart) -> [ExaminationSection] {
        sections.filter { $0.part == part }
    }

    var questions: [ExaminationQuestion] { sections.flatMap(\.questions) }
}

nonisolated enum ConscienceGuide {

    /// Where every examination begins: with mercy.
    static let mercy = [
        "God is rich in mercy (Ephesians 2:4). Before you look at your sins, look at him: the father who sees his son from far off, runs to him, and embraces him (Luke 15:20).",
        "An examination of conscience is not a test. It is a quiet look at your life in the light of God’s love, so you can bring it to him and be healed."
    ]

    static let mercyCitation = "Luke 15:11–32 · CCC 1422, 1439, 1454"

    /// Against scrupulosity: what makes a sin serious, and what to do when unsure.
    static let peace = [
        "A sin is mortal only when it is grave matter, done with full knowledge and deliberate consent (CCC 1857). Most daily faults are venial; confessing them is good, but not required.",
        "Skip what doesn’t fit your life. If you aren’t sure whether something was a sin, you may simply ask the priest. If you are anxious, choose one confessor and trust his counsel."
    ]

    static let peaceCitation = "CCC 1854–1864, 1458"

    /// The USCCB's page of examinations, for every state.
    static let usccbExaminations = URL(string: "https://www.usccb.org/prayer-and-worship/sacraments-and-sacramentals/penance/examinations-of-conscience")!

    static func examination(for state: StateOfLife) -> ConscienceExamination {
        switch state {
        case .single: single
        case .married: married
        case .parent: parent
        case .teen: teen
        case .child: child
        case .priestOrReligious: priestOrReligious
        }
    }

    static var all: [ConscienceExamination] { StateOfLife.allCases.map(examination(for:)) }

    /// The commandment keys every examination covers, in order.
    static let commandmentKeys = ["c1", "c2", "c3", "c4", "c5", "c6", "c7", "c8"]

    // MARK: Building

    private static let headings: [String: (title: String, citation: String)] = [
        "c1": ("I. I am the Lord your God: you shall not have strange gods before me.", "Exodus 20:2–6 · CCC 2084–2141"),
        "c2": ("II. You shall not take the name of the Lord your God in vain.", "Exodus 20:7 · CCC 2142–2167"),
        "c3": ("III. Remember to keep holy the Lord’s Day.", "Exodus 20:8–11 · CCC 2168–2195"),
        "c4": ("IV. Honor your father and your mother.", "Exodus 20:12 · CCC 2197–2257"),
        "c5": ("V. You shall not kill.", "Exodus 20:13 · CCC 2258–2330"),
        "c6": ("VI and IX. You shall not commit adultery; you shall not covet your neighbor’s wife.", "Exodus 20:14, 17 · CCC 2331–2400, 2514–2533"),
        "c7": ("VII and X. You shall not steal; you shall not covet your neighbor’s goods.", "Exodus 20:15, 17 · CCC 2401–2463, 2534–2557"),
        "c8": ("VIII. You shall not bear false witness against your neighbor.", "Exodus 20:16 · CCC 2464–2513")
    ]

    private static func build(
        _ state: StateOfLife,
        source: String,
        url: String,
        commandments: [String: [String]],
        precepts: [String],
        mercy: [(key: String, title: String, citation: String, questions: [String])]
    ) -> ConscienceExamination {
        func section(_ key: String, _ part: ExaminationPart, _ title: String, _ citation: String, _ texts: [String]) -> ExaminationSection {
            ExaminationSection(
                id: "\(state.rawValue).\(key)",
                key: key,
                part: part,
                title: title,
                citation: citation,
                questions: texts.enumerated().map { index, text in
                    ExaminationQuestion(id: "\(state.rawValue).\(key).\(index + 1)", text: text)
                }
            )
        }
        var sections = commandmentKeys.compactMap { key -> ExaminationSection? in
            guard let heading = headings[key], let texts = commandments[key] else { return nil }
            return section(key, .commandments, heading.title, heading.citation, texts)
        }
        sections.append(section("precepts", .precepts, "The precepts of the Church", "CCC 2041–2043 · CIC c. 1247, 989, 920, 1251, 222", precepts))
        sections += mercy.map { section($0.key, .mercy, $0.title, $0.citation, $0.questions) }
        return ConscienceExamination(state: state, sections: sections, sourceTitle: source, sourceURL: URL(string: url)!)
    }

    // MARK: Shared

    private static let adultPrecepts = [
        "Have I gone to Mass on Sundays and holy days of obligation, and rested from work that keeps me from God and my family?",
        "Have I gone to confession at least once a year?",
        "Have I received Holy Communion at least once in the Easter season?",
        "Have I kept the days of fasting and abstinence, as I am able?",
        "Have I helped provide for the needs of the Church, as I am able?"
    ]

    private static let beatitudes = (
        key: "beatitudes",
        title: "The Beatitudes",
        citation: "Matthew 5:3–12 · CCC 1716–1717",
        questions: [
            "Have I depended on God, or only on myself and my things?",
            "Have I been meek and gentle, or harsh and proud?",
            "Have I hungered and thirsted for what is right?",
            "Have I been merciful, as I hope God will be merciful to me?",
            "Have I been a peacemaker at home, at work, and online?"
        ]
    )

    private static let worksOfMercy = (
        key: "works",
        title: "The works of mercy",
        citation: "Matthew 25:31–46 · CCC 2447",
        questions: [
            "Have I fed the hungry, welcomed the stranger, or visited the sick or imprisoned, as I could?",
            "Have I comforted the sorrowful and borne wrongs patiently?",
            "Have I forgiven those who hurt me?",
            "Have I prayed for the living and the dead?",
            "Have I cared for the poor and vulnerable, near me and around the world?",
            "Have I cared for God’s creation, living simply and without waste?"
        ]
    )

    private static let occult = "Have I turned to the occult, fortune-telling, or superstition?"
    private static let health = "Have I cared for my health, or harmed it through drink, drugs, or recklessness?"
    private static let gossip = "Have I gossiped, harmed someone’s good name, or judged others rashly?"

    // MARK: Single

    private static let single = build(
        .single,
        source: "USCCB · Examination of conscience for single people",
        url: "https://www.usccb.org/prayer-and-worship/sacraments-and-sacramentals/penance/examination-of-conscience-for-single-people",
        commandments: [
            "c1": [
                "Have I made time for God each day, or let other things crowd him out?",
                "Have I put work, success, pleasure, or another person in God’s place?",
                "Have I given in to self-pity or despair instead of trusting God with my life?",
                occult
            ],
            "c2": [
                "Have I used God’s name carelessly or in anger?",
                "Have I mocked God, the Church, or sacred things?"
            ],
            "c3": [
                "Have I missed Mass on a Sunday or holy day of obligation without a serious reason?",
                "Have I kept Sunday for rest, worship, and the people I love, where I could?"
            ],
            "c4": [
                "Have I honored my parents, and helped them as they grow older?",
                "Have I been a good friend, sibling, coworker, and neighbor?",
                "Have I respected those in legitimate authority?"
            ],
            "c5": [
                "Have I harmed anyone in body or spirit, or held on to anger and resentment?",
                health,
                "Have I led anyone into sin by my words or example?"
            ],
            "c6": [
                "Have I lived chastely in thought, word, and deed, as befits my state of life?",
                "Have I looked at pornography, or deliberately entertained impure thoughts?",
                "Have I used another person, or let myself be used, for pleasure?"
            ],
            "c7": [
                "Have I been honest in my work, my taxes, and my dealings?",
                "Have I been generous with what I have, or envied what others have?",
                "Have I wasted time, money, or the gifts God gave me?"
            ],
            "c8": [
                "Have I lied, exaggerated, or deceived?",
                gossip
            ]
        ],
        precepts: adultPrecepts,
        mercy: [beatitudes, worksOfMercy]
    )

    // MARK: Married

    private static let married = build(
        .married,
        source: "USCCB · Examination of conscience for married persons",
        url: "https://www.usccb.org/prayer-and-worship/sacraments-and-sacramentals/penance/sacrament-reconciliation-married-persons-examination-of-conscience",
        commandments: [
            "c1": [
                "Have I made time for God, alone and with my spouse?",
                "Have I put money, work, or comfort ahead of God and our marriage?",
                occult
            ],
            "c2": [
                "Have I used God’s name carelessly or in anger?",
                "Have I been faithful to the promises I made before God on our wedding day?"
            ],
            "c3": [
                "Have I missed Mass on a Sunday or holy day of obligation without a serious reason?",
                "Have I kept Sunday as a day of rest and of time together?"
            ],
            "c4": [
                "Have I honored my parents and my spouse’s parents, and cared for them as they grow older?",
                "Have I respected those in legitimate authority?"
            ],
            "c5": [
                "Have I been harsh, cold, or unkind to my spouse in word or deed?",
                "Have I held on to resentment, or refused to forgive?",
                health
            ],
            "c6": [
                "Have I been faithful to my spouse in thought, word, and deed?",
                "Have I looked at pornography, or let my heart turn toward someone else?",
                "Have I given myself to my spouse with tenderness and respect?",
                "Have I been open to life, as the Church teaches about marriage?"
            ],
            "c7": [
                "Have I been honest with my spouse about money?",
                "Have I spent selfishly, or been stingy with my family or the poor?",
                "Have I envied other couples or families?"
            ],
            "c8": [
                "Have I lied to my spouse, or kept secrets that harm our trust?",
                "Have I spoken badly of my spouse to others?",
                gossip
            ]
        ],
        precepts: adultPrecepts,
        mercy: [beatitudes, worksOfMercy]
    )

    // MARK: Parents

    private static let parent = build(
        .parent,
        source: "USCCB · Examination of conscience for married persons (responsibilities to our children)",
        url: "https://www.usccb.org/prayer-and-worship/sacraments-and-sacramentals/penance/sacrament-reconciliation-married-persons-examination-of-conscience",
        commandments: [
            "c1": [
                "Have I prayed for my children, and with them?",
                "Have I taught my children the faith by word and example?",
                "Have I put my children’s success, or my own, ahead of God?"
            ],
            "c2": [
                "Have I used God’s name in anger in front of my children?",
                "Have I spoken of God, the Church, and holy things with reverence at home?"
            ],
            "c3": [
                "Have I brought my children to Mass on Sundays and holy days?",
                "Have I let sports, work, or errands push Sunday aside?"
            ],
            "c4": [
                "Have I loved my children patiently, without provoking them to anger (Ephesians 6:4)?",
                "Have I given my children time, attention, and fair discipline?",
                "Have I respected my children’s freedom to follow God’s call in their lives?",
                "Have I honored my own parents?"
            ],
            "c5": [
                "Have I been harsh or hurtful to my children in word or deed?",
                "Have I watched over what my children see, and the company they keep?",
                health
            ],
            "c6": [
                "Have I been faithful in thought, word, and deed, as befits my state of life?",
                "Have I taught my children, at the right time, the meaning and beauty of chastity?",
                "Have I let pornography or impure entertainment into our home?"
            ],
            "c7": [
                "Have I provided for my family honestly?",
                "Have I taught my children to be generous to the poor?",
                "Have I given my children things in place of my time?"
            ],
            "c8": [
                "Have I been truthful with my children, and kept my promises to them?",
                "Have I criticized my children unfairly, or compared them with others?",
                gossip
            ]
        ],
        precepts: adultPrecepts,
        mercy: [beatitudes, worksOfMercy]
    )

    // MARK: Teens

    private static let teen = build(
        .teen,
        source: "USCCB · Examination of conscience for young adults",
        url: "https://www.usccb.org/prayer-and-worship/sacraments-and-sacramentals/penance/sacrament-reconciliation-young-adults-examination-of-conscience",
        commandments: [
            "c1": [
                "Have I prayed — even a little — each day?",
                "Have I let my phone, games, sports, or friends take God’s place?",
                "Have I been ashamed of my faith, or turned to horoscopes or the occult?"
            ],
            "c2": [
                "Have I used God’s name as a curse or a joke?",
                "Have I made fun of faith, or of people who pray?"
            ],
            "c3": [
                "Have I missed Mass on Sunday by my own choice?",
                "Have I paid attention at Mass, or only been there?"
            ],
            "c4": [
                "Have I respected and obeyed my parents in what is right?",
                "Have I been rude, sulky, or dishonest at home?",
                "Have I respected my teachers, coaches, and others in charge?"
            ],
            "c5": [
                "Have I bullied, mocked, or left someone out — in person or online?",
                "Have I put myself in danger with alcohol, drugs, or vaping?",
                "Have I held a grudge, or refused to forgive?"
            ],
            "c6": [
                "Have I treated my body, and other people’s, with respect?",
                "Have I looked at pornography, or shared or asked for sexual images?",
                "Have I pressured anyone, or given in to pressure, to do what I knew was wrong?"
            ],
            "c7": [
                "Have I stolen, cheated on schoolwork, or used what wasn’t mine?",
                "Have I been jealous of what others have?",
                "Have I wasted the time and gifts God gave me?"
            ],
            "c8": [
                "Have I lied to my parents, teachers, or friends?",
                "Have I gossiped, spread rumors, or posted things that hurt someone?"
            ]
        ],
        precepts: adultPrecepts,
        mercy: [beatitudes, worksOfMercy]
    )

    // MARK: Children

    private static let child = build(
        .child,
        source: "USCCB · Examination of conscience for children",
        url: "https://www.usccb.org/prayer-and-worship/sacraments-and-sacramentals/penance/sacrament-reconciliation-children-examination-conscience",
        commandments: [
            "c1": [
                "Did I say my prayers in the morning and at night?",
                "Did I love God more than my toys, games, or screens?"
            ],
            "c2": [
                "Did I say God’s name or Jesus’ name in a bad way?"
            ],
            "c3": [
                "When I was at Mass, did I listen and pray?"
            ],
            "c4": [
                "Did I obey my parents and teachers?",
                "Did I talk back, or refuse to help at home?",
                "Did I do my homework and chores?"
            ],
            "c5": [
                "Did I hit, push, or hurt anyone?",
                "Did I call people names, or leave someone out?",
                "Did I stay angry and not forgive?"
            ],
            "c6": [
                "Did I treat my body and other people’s bodies with respect?",
                "Did I watch things I know I shouldn’t?"
            ],
            "c7": [
                "Did I take something that wasn’t mine?",
                "Did I share my things?",
                "Was I jealous of what others have?"
            ],
            "c8": [
                "Did I tell lies?",
                "Did I say mean things about others behind their backs?"
            ]
        ],
        precepts: [
            "Did I go to confession when I needed to?",
            "If I have made my First Communion, did I keep the hour of fasting before Communion?",
            "Did I help my parish, even in a small way?"
        ],
        mercy: [(
            key: "kindness",
            title: "Being kind like Jesus",
            citation: "Matthew 25:40 · Matthew 5:9",
            questions: [
                "Did I help someone who needed it?",
                "Did I forgive people who were mean to me?",
                "Did I pray for others, and for people who have died?",
                "Did I help make peace when others were fighting?"
            ]
        )]
    )

    // MARK: Priests and religious

    private static let priestOrReligious = build(
        .priestOrReligious,
        source: "Congregation for the Clergy · The Priest, Minister of Divine Mercy (2011), Appendix I",
        url: "https://www.clerus.org/clerus/dati/2011-08/08-13/sussidio_per_confessori_en.pdf",
        commandments: [
            "c1": [
                "Do I really take holiness seriously in my priesthood or consecration?",
                "Is the Holy Sacrifice of the Mass the center of my spiritual life? Do I prepare well, and give thanks afterward?",
                "Do I pray the Liturgy of the Hours each day, attentively and devoutly, in the name of the whole Church?",
                "Do I spend time with Christ in the Blessed Sacrament, and make a daily meditation on the Scriptures?"
            ],
            "c2": [
                "Am I faithful to the promises or vows I made before God?",
                "Are my words and conversations worthy of my state?"
            ],
            "c3": [
                "Do I celebrate the liturgy with a right intention, according to the approved liturgical books?",
                "Do I care with reverence for the tabernacle, the sacred vessels, and the vestments?"
            ],
            "c4": [
                "Do I receive direction and correction from my bishop or superior with docility?",
                "Do I pray often for the Holy Father, and remain in communion with his teaching?"
            ],
            "c5": [
                "Am I given to pride, irritation, unwillingness to forgive, or despondency? Do I ask God for humility?",
                "Have I been indifferent to brothers or sisters who are ill, struggling, or alone?"
            ],
            "c6": [
                "Do I joyfully keep my commitment to celibate chastity?",
                "Have I put myself in the near occasion of sin against chastity, or failed in custody of the eyes?",
                "Have I been prudent in all my dealings with others?"
            ],
            "c7": [
                "Do I love poverty of spirit, or do I keep superfluous things and spend without need?",
                "Do I use my free time to stay close to God?"
            ],
            "c8": [
                "Have I criticized my brother priests or the members of my community?",
                "Do I faithfully hand on the Church’s teaching, and never teach against it?"
            ]
        ],
        precepts: [
            "Do I go to confession regularly, as my state of life asks?",
            "Am I generously available to celebrate the sacrament of Penance and to give spiritual direction?",
            "Do I prepare carefully to preach and to teach?"
        ],
        mercy: [(
            key: "service",
            title: "Service and mercy",
            citation: "Matthew 20:28 · John 19:26–28",
            questions: [
                "Do I serve others every day, as the Gospel asks?",
                "Do I pray and make sacrifices for the souls entrusted to me?",
                "Am I attentive to the sick and the dying, and do I pray for the faithful departed?",
                "Do I entrust myself to Mary, and turn to her in my struggles?",
                "Do I encourage vocations, and the call of everyone to holiness?"
            ]
        )]
    )
}

// MARK: - Private marks

/// When marks clear themselves, if the reader wants that.
nonisolated enum ConscienceAutoClear: String, CaseIterable, Identifiable, Codable, Sendable {
    case never
    case afterOneDay
    case afterOneWeek

    var id: String { rawValue }

    var title: String {
        switch self {
        case .never: String(localized: "Only when I clear them")
        case .afterOneDay: String(localized: "After a day")
        case .afterOneWeek: String(localized: "After a week")
        }
    }

    var interval: TimeInterval? {
        switch self {
        case .never: nil
        case .afterOneDay: 24 * 60 * 60
        case .afterOneWeek: 7 * 24 * 60 * 60
        }
    }
}

/// What the reader has marked, kept only on this device.
nonisolated struct ConscienceRecord: Codable, Equatable, Sendable {
    /// Question IDs and when each was marked.
    var marks: [String: Date] = [:]
    var autoClear: ConscienceAutoClear = .afterOneWeek

    func isMarked(_ question: ExaminationQuestion) -> Bool { marks[question.id] != nil }

    var hasMarks: Bool { !marks.isEmpty }
}

/// Keeps the marks in one protected file that is excluded from backups and
/// never synced. Clearing deletes the file itself.
nonisolated struct ConscienceStore: Sendable {
    let fileURL: URL

    init(fileURL: URL) {
        self.fileURL = fileURL
    }

    /// The file in Application Support, apart from everything Andemos syncs.
    static var onDevice: ConscienceStore {
        let base = (try? FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true))
            ?? FileManager.default.temporaryDirectory
        return ConscienceStore(fileURL: base.appending(path: "Conscience", directoryHint: .isDirectory).appending(path: "examination.json"))
    }

    /// The marks, cleared first if the reader's auto-clear time has passed
    /// since the first mark.
    func load(now: Date = AndemosClock.now) -> ConscienceRecord {
        guard let data = try? Data(contentsOf: fileURL),
              var record = try? JSONDecoder().decode(ConscienceRecord.self, from: data)
        else { return ConscienceRecord() }
        if let interval = record.autoClear.interval,
           let first = record.marks.values.min(),
           now.timeIntervalSince(first) >= interval {
            record.marks = [:]
            save(record)
        }
        return record
    }

    func save(_ record: ConscienceRecord) {
        let manager = FileManager.default
        let directory = fileURL.deletingLastPathComponent()
        try? manager.createDirectory(at: directory, withIntermediateDirectories: true)
        guard let data = try? JSONEncoder().encode(record) else { return }
        #if os(iOS)
        try? data.write(to: fileURL, options: [.atomic, .completeFileProtection])
        #else
        try? data.write(to: fileURL, options: .atomic)
        #endif
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        var url = fileURL
        try? url.setResourceValues(values)
    }

    /// Marks or unmarks one question.
    @discardableResult
    func toggle(_ question: ExaminationQuestion, now: Date = AndemosClock.now) -> ConscienceRecord {
        var record = load(now: now)
        if record.marks[question.id] == nil {
            record.marks[question.id] = now
        } else {
            record.marks[question.id] = nil
        }
        save(record)
        return record
    }

    func setAutoClear(_ autoClear: ConscienceAutoClear) {
        var record = load()
        record.autoClear = autoClear
        save(record)
    }

    /// "Clear after confession": every mark is gone, the file with them.
    /// Only the reader's auto-clear choice is kept.
    func clearAfterConfession() {
        let autoClear = load().autoClear
        try? FileManager.default.removeItem(at: fileURL)
        if autoClear != ConscienceRecord().autoClear {
            save(ConscienceRecord(marks: [:], autoClear: autoClear))
        }
    }

    /// "Delete all my data": the file goes, auto-clear choice and all.
    func deleteAll() {
        try? FileManager.default.removeItem(at: fileURL)
    }

    /// The marks for the data export, each with its question's words, for a
    /// reader who chooses to include them. Nil when nothing is marked.
    func exportDictionary(now: Date = AndemosClock.now) -> [String: Any]? {
        let record = load(now: now)
        guard record.hasMarks else { return nil }
        let questions = Dictionary(
            ConscienceGuide.all.flatMap(\.questions).map { ($0.id, $0.text) },
            uniquingKeysWith: { first, _ in first }
        )
        let iso = ISO8601DateFormatter()
        let marks = record.marks.sorted { $0.value < $1.value }.map { id, date in
            ["question": questions[id] ?? id, "marked": iso.string(from: date)]
        }
        return ["marks": marks, "autoClear": record.autoClear.rawValue]
    }
}
