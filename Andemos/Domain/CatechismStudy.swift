//
//  CatechismStudy.swift
//  Andemos
//
//  The Catechism of the Catholic Church, topic by topic, in its own four
//  parts — the Creed, the sacraments, life in Christ, and prayer — and "The
//  generous life": the call to holiness and the ways love goes beyond what
//  is required.
//
//  These are study notes (see `StudyNotes`): drafted from the paragraphs
//  each topic cites, shown with their review status, and never presented as
//  the Church's own teaching. Every paragraph range was checked against the
//  Vatican's text of the Catechism (vatican.va/archive/ENG0015), and every
//  quotation is the Catechism's, Scripture's, or a cited document's own
//  words. Nothing here is behind a plan: the Catechism topic by topic, with
//  links to its full text, is free for everyone, like every prayer and the
//  guides to the sacraments (`MembershipPolicy.freeForEveryone`). Structured
//  plans through it, such as The Catechism in a year, are paid study.
//

import Foundation

/// The four parts of the Catechism, which it calls its four pillars (CCC 13).
nonisolated enum CatechismPart: String, CaseIterable, Identifiable, Sendable {
    case profession
    case celebration
    case life
    case prayer

    var id: String { rawValue }

    var numeral: String {
        switch self {
        case .profession: "I"
        case .celebration: "II"
        case .life: "III"
        case .prayer: "IV"
        }
    }

    var title: String {
        switch self {
        case .profession: String(localized: "The Profession of Faith")
        case .celebration: String(localized: "The Celebration of the Christian Mystery")
        case .life: String(localized: "Life in Christ")
        case .prayer: String(localized: "Christian Prayer")
        }
    }

    var subtitle: String {
        switch self {
        case .profession: String(localized: "What we believe: the Creed, article by article")
        case .celebration: String(localized: "How we celebrate: the liturgy and the seven sacraments")
        case .life: String(localized: "How we live: freedom, conscience, virtue, grace, and the commandments")
        case .prayer: String(localized: "How we pray: the forms of prayer, and the Our Father")
        }
    }

    /// The part's paragraphs in the Catechism.
    var paragraphs: String {
        switch self {
        case .profession: "CCC 26–1065"
        case .celebration: "CCC 1066–1690"
        case .life: "CCC 1691–2557"
        case .prayer: "CCC 2558–2865"
        }
    }

    var symbolName: String {
        switch self {
        case .profession: "text.book.closed"
        case .celebration: "drop"
        case .life: "leaf"
        case .prayer: "hands.and.sparkles"
        }
    }
}

/// A page elsewhere in Andemos that a topic opens. Kept free of SwiftUI so the
/// study notes stay plain data; Learn turns each into its view.
nonisolated enum AndemosStudyPage: Hashable, Sendable {
    case prayerTheme
    case scriptureTheme
    case virtueTheme
    case sacramentsTheme
    case charityTheme
    case missionTheme
    case saints
    case generousLife
    case sacrament(Sacrament)
    /// A prayer in the prayer library, by its id.
    case prayer(String)
    /// A course, retreat, or guide, by its id.
    case course(String)
}

/// One topic: a short summary in Andemos's words, where to read it in the
/// Catechism and in Scripture, a question, and one practice.
nonisolated struct CatechismTopic: Identifiable, Hashable, Sendable {
    /// Stable identifier. Never reuse or rename.
    let id: String
    /// The part of the Catechism it belongs to; nil for The generous life.
    let part: CatechismPart?
    let title: String
    let summary: [String]
    /// The Catechism's paragraphs, e.g. "CCC 2041–2043".
    let catechism: String
    /// A Scripture passage, opened in full in the Douay-Rheims.
    let scripture: String
    let question: String
    let practice: SuggestedPractice
    /// Concrete ways to go further, for The generous life.
    var waysFurther: [String] = []
    /// Other citations the summary rests on, e.g. "ST I-II q.108 a.4".
    var alsoCited: [String] = []
    /// Documents to read, beyond the Catechism and the Bible.
    var sources: [StudySource] = []
    /// Pages in Andemos that take the topic further.
    var related: [AndemosStudyPage] = []

    var isGenerousLife: Bool { part == nil }

    /// Every citation, for a source line: "CCC 2041–2043 · Luke 17:7–10".
    var citations: [String] { [catechism, scripture] + alsoCited }
}

nonisolated enum CatechismStudy {

    // MARK: Index

    static let topics: [CatechismTopic] = profession + celebration + life + prayer

    static let all: [CatechismTopic] = topics + generousLife

    static func topics(in part: CatechismPart) -> [CatechismTopic] {
        topics.filter { $0.part == part }
    }

    static func topic(id: String) -> CatechismTopic? {
        all.first { $0.id == id }
    }

    /// Every source the topics cite, once each.
    static let sources: [StudySource] = {
        var seen = Set<String>()
        return ([.catechism, .bible, .canonLaw, summaCounsels, summaPerfection]
                + all.flatMap(\.sources))
            .filter { seen.insert($0.id).inserted }
    }()

    /// The sources of The generous life, once each.
    static let generousLifeSources: [StudySource] = {
        var seen = Set<String>()
        return ([.catechism, summaCounsels, summaPerfection] + generousLife.flatMap(\.sources))
            .filter { seen.insert($0.id).inserted }
    }()

    // MARK: Sources

    static let lumenGentium = StudySource(
        id: "source.lg",
        title: "Lumen Gentium — Second Vatican Council",
        detail: "Dogmatic constitution on the Church, 1964. Chapter 5 is the universal call to holiness.",
        url: URL(string: "https://www.vatican.va/archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19641121_lumen-gentium_en.html")
    )

    static let gaudeteEtExsultate = StudySource(
        id: "source.ge",
        title: "Gaudete et Exsultate — Francis",
        detail: "Apostolic exhortation on the call to holiness in today’s world, 2018.",
        url: URL(string: "https://www.vatican.va/content/francesco/en/apost_exhortations/documents/papa-francesco_esortazione-ap_20180319_gaudete-et-exsultate.html")
    )

    static let summaCounsels = StudySource(
        id: "source.st.108",
        title: "Summa Theologiae I-II q.108 — St. Thomas Aquinas",
        detail: "What the New Law contains. Article 4 is on the counsels.",
        url: URL(string: "https://www.newadvent.org/summa/2108.htm")
    )

    static let summaPerfection = StudySource(
        id: "source.st.184",
        title: "Summa Theologiae II-II q.184 — St. Thomas Aquinas",
        detail: "The state of perfection. Article 3: whether perfection lies in the commandments or the counsels.",
        url: URL(string: "https://www.newadvent.org/summa/3184.htm")
    )

    static let divinusPerfectionisMagister = StudySource(
        id: "source.dpm",
        title: "Divinus Perfectionis Magister — John Paul II",
        detail: "Apostolic constitution on the causes of saints, 1983.",
        url: URL(string: "https://www.vatican.va/content/john-paul-ii/en/apost_constitutions/documents/hf_jp-ii_apc_25011983_divinus-perfectionis-magister.html")
    )

    static let maioremHacDilectionem = StudySource(
        id: "source.mhd",
        title: "Maiorem hac dilectionem — Francis",
        detail: "Apostolic letter on the offering of life, 2017.",
        url: URL(string: "https://www.vatican.va/content/francesco/en/motu_proprio/documents/papa-francesco-motu-proprio_20170711_maiorem-hac-dilectionem.html")
    )

    static let paenitemini = StudySource(
        id: "source.paenitemini",
        title: "Paenitemini — Paul VI",
        detail: "Apostolic constitution on penance, 1966.",
        url: URL(string: "https://www.vatican.va/content/paul-vi/en/apost_constitutions/documents/hf_p-vi_apc_19660217_paenitemini.html")
    )

    static let redemptorisMater = StudySource(
        id: "source.redemptoris-mater",
        title: "Redemptoris Mater — John Paul II",
        detail: "Encyclical on the Blessed Virgin Mary, 1987. Section 48 names St. Louis de Montfort.",
        url: URL(string: "https://www.vatican.va/content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_25031987_redemptoris-mater.html")
    )

    static let trueDevotion = StudySource(
        id: "source.true-devotion",
        title: "True Devotion to Mary — St. Louis de Montfort",
        detail: "Written in the early 1700s. Published in many editions; Andemos links none.",
        url: nil
    )

    static let divinisAmorisScientia = StudySource(
        id: "source.divini-amoris",
        title: "Divini Amoris Scientia — John Paul II",
        detail: "Apostolic letter naming St. Thérèse a Doctor of the Church, 1997.",
        url: URL(string: "https://www.vatican.va/content/john-paul-ii/en/apost_letters/1997/documents/hf_jp-ii_apl_19101997_divini-amoris.html")
    )

    static let cestLaConfiance = StudySource(
        id: "source.cest-la-confiance",
        title: "C’est la confiance — Francis",
        detail: "Apostolic exhortation on St. Thérèse’s confidence in God’s love, 2023.",
        url: URL(string: "https://www.vatican.va/content/francesco/en/apost_exhortations/documents/20231015-santateresa-delbambinogesu.html")
    )

    static let ecclesiaDeEucharistia = StudySource(
        id: "source.ede",
        title: "Ecclesia de Eucharistia — John Paul II",
        detail: "Encyclical on the Eucharist, 2003. Section 25 is on adoration.",
        url: URL(string: "https://www.vatican.va/content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_20030417_eccl-de-euch.html")
    )

    // MARK: Building a topic

    private static func topic(
        _ id: String, _ part: CatechismPart?, _ title: String,
        _ catechism: String, _ scripture: String, _ summary: [String],
        ask question: String,
        practice: String, _ detail: String, _ category: PracticeCategory,
        further waysFurther: [String] = [], also alsoCited: [String] = [],
        sources: [StudySource] = [], related: [AndemosStudyPage] = []
    ) -> CatechismTopic {
        CatechismTopic(
            id: "ccc.\(id)", part: part, title: title, summary: summary,
            catechism: catechism, scripture: scripture, question: question,
            practice: SuggestedPractice(title: practice, detail: detail, category: category),
            waysFurther: waysFurther, alsoCited: alsoCited, sources: sources, related: related
        )
    }

    // MARK: I. The Profession of Faith

    static let profession: [CatechismTopic] = [
        topic("made-for-god", .profession, "Made for God", "CCC 27–49", "Acts 17:24–28", [
            "The desire for God is written in the human heart, because we are made by God and for God. People of every age have searched for him in prayer, ritual, and wonder.",
            "The Church teaches that God can be known with certainty from the world he made, by the light of reason. To know him as he truly is, we need him to reveal himself."
        ], ask: "Where have I noticed a longing that nothing in this world fills?",
              practice: "Name your longing", "Tell God, in your own words, what you are looking for", .prayer,
              related: [.prayerTheme]),

        topic("revelation", .profession, "God reveals himself", "CCC 50–141", "Hebrews 1:1–2", [
            "God does not leave us guessing. Step by step — through Noah, Abraham, Moses, and the prophets — he made himself known, and in Jesus Christ he said everything.",
            "Revelation reaches us through Sacred Tradition and Sacred Scripture, which flow “from the same divine well-spring” (CCC 80), and are faithfully interpreted by the bishops in communion with the Pope."
        ], ask: "How does God speak to me now — in Scripture, in the Church, in prayer?",
              practice: "Read one Gospel passage slowly", "Ten minutes, at the same time each day", .scripture,
              related: [.scriptureTheme]),

        topic("faith", .profession, "Faith: our answer", "CCC 142–184", "Hebrews 11:1–8", [
            "Faith is our answer to God who reveals himself: a personal trust in him, and a free yes to everything he has revealed.",
            "It is a gift of grace and a truly human act. It seeks to understand, it grows by being lived, and no one believes alone: “I believe” is always part of the Church’s “We believe.”"
        ], ask: "What helps my faith grow, and what wears it down?",
              practice: "Pray the Act of Faith", "Morning and evening this week", .prayer,
              related: [.prayer("prayer.act-of-faith")]),

        topic("one-god", .profession, "I believe in God", "CCC 199–231", "Exodus 3:13–15", [
            "The Creed begins with God: one God, who revealed his name to Moses as “I AM” — the living God, who is truth and love.",
            "Believing in one God has “enormous consequences for our whole life” (CCC 222): knowing his greatness, living in thanksgiving, seeing the dignity of every person, and trusting him in every circumstance."
        ], ask: "What would change today if I really trusted God in every circumstance?",
              practice: "Thank God for three things", "Before sleep, from today", .prayer),

        topic("trinity", .profession, "The Holy Trinity", "CCC 232–267", "Matthew 28:16–20", [
            "Christians are baptized in the name — not the names — of the Father, and of the Son, and of the Holy Spirit. The Trinity is the central mystery of the Christian faith.",
            "There are not three gods but one God in three Persons, really distinct and equal. We could never have guessed this; God revealed it, and he invites us to share his own life of love."
        ], ask: "When I pray, do I know whom I am speaking to — the Father, the Son, or the Spirit?",
              practice: "Make the Sign of the Cross slowly", "Each time you pray, notice the three names", .prayer,
              related: [.prayer("prayer.sign-of-the-cross")]),

        topic("creator", .profession, "The Almighty, Creator of heaven and earth", "CCC 268–354", "Genesis 1:1–31", [
            "God is almighty, and his power is a Father’s power: he uses it to love, to save, and to forgive.",
            "He made everything out of nothing, freely and wisely, and creation is good. He made the visible world and the invisible one, with the angels, and he keeps all things in being by his providence."
        ], ask: "Where do I find it hard to believe God is caring for me?",
              practice: "Notice creation", "Ten minutes outside, without your phone", .prayer),

        topic("human-person", .profession, "Man and woman, in God’s image", "CCC 355–384", "Genesis 1:26–31", [
            "Of all visible creatures, only the human person can know and love the Creator. Each of us is made in God’s image, body and soul together, and called to share his life.",
            "God made man and woman equal in dignity and made for each other. In the beginning they lived in friendship with God and in harmony with each other and with creation."
        ], ask: "Whom do I find it hard to see as made in God’s image?",
              practice: "Pray for someone difficult", "By name, once a day this week", .charity),

        topic("fall", .profession, "The fall", "CCC 385–421", "Genesis 3:1–15", [
            "Evil is real, and Scripture tells us where it began: our first parents, tempted, chose against God and lost the holiness they had received, for themselves and for us.",
            "We inherit a wounded nature, inclined to sin. But God did not abandon us: right after the fall he promised a Redeemer, the “first gospel” (CCC 410)."
        ], ask: "Where do I hide from God, as Adam and Eve did?",
              practice: "Examine your day", "Five minutes each night", .prayer,
              related: [.prayerTheme]),

        topic("jesus-lord", .profession, "Jesus Christ, his only Son, our Lord", "CCC 422–455", "Philippians 2:5–11", [
            "Each of his names says who he is. Jesus means “God saves” (CCC 430). Christ means the Anointed One. He is the only Son of God, and Lord, a name that belongs to God himself.",
            "To call him Lord is to give him the first place in our lives: our time, our choices, our love."
        ], ask: "Is Jesus the Lord of my day, or a guest in part of it?",
              practice: "Pray the Jesus Prayer", "Through the day, whenever you remember", .prayer,
              related: [.prayer("prayer.jesus-prayer")]),

        topic("incarnation", .profession, "He became man, born of the Virgin Mary", "CCC 456–511", "Luke 1:26–38", [
            "The Son of God became man to save us, to show us God’s love, to be our model of holiness, and to make us “partakers of the divine nature” (CCC 460).",
            "He is true God and true man, one Person. He was conceived by the power of the Holy Spirit and born of the Virgin Mary, whom God prepared from her conception to be his mother."
        ], ask: "What does it mean to me that God took a human face?",
              practice: "Pray the Angelus", "Morning, noon, or evening", .prayer,
              related: [.prayer("prayer.angelus")]),

        topic("mysteries", .profession, "The mysteries of Christ’s life", "CCC 512–570", "Luke 2:41–52", [
            "Everything Jesus did and said — the hidden years at Nazareth, his baptism and temptations, his preaching and miracles, the Transfiguration — reveals the Father.",
            "“Christ enables us to live in him all that he himself lived, and he lives it in us” (CCC 521). Praying the Rosary is one way to stay with these mysteries."
        ], ask: "Which moment in Jesus’ life do I most want to understand?",
              practice: "Pray one decade", "With one mystery of his life", .prayer,
              related: [.prayerTheme]),

        topic("passion", .profession, "He suffered, died, and was buried", "CCC 571–630", "Mark 15:22–39", [
            "Jesus’ death was no accident. He freely offered his life to the Father for our sins, the one perfect sacrifice that reconciles us to God.",
            "The Church has never forgotten that “sinners were the authors and the ministers” of his sufferings (CCC 598), and teaches that the Jewish people cannot be held collectively responsible for his death (CCC 597)."
        ], ask: "What do I bring to the foot of the Cross?",
              practice: "Pray the Stations of the Cross", "On a Friday, at church or at home", .prayer),

        topic("resurrection", .profession, "On the third day he rose again", "CCC 631–658", "Luke 24:1–12", [
            "After his death Christ went down to the realm of the dead to open heaven to the just who had gone before him. On the third day he rose, truly and bodily.",
            "“The Resurrection of Jesus is the crowning truth of our faith in Christ” (CCC 638). The empty tomb and his appearances are real events, and his rising is the source of our own."
        ], ask: "Where do I need to hear “He is not here; he has risen”?",
              practice: "Keep Sunday as a little Easter", "One joyful thing each Sunday", .other),

        topic("ascension", .profession, "He ascended, and he will come again", "CCC 659–682", "Acts 1:6–11", [
            "Forty days after Easter, Jesus ascended into heaven, where he lives forever to intercede for us. Where he has gone, we hope to follow.",
            "He will come again in glory to judge the living and the dead. Then “the conduct of each one and the secrets of hearts” will be brought to light (CCC 678) — a reason for hope for all who trust in his mercy."
        ], ask: "If Christ came today, what would I want him to find me doing?",
              practice: "Pray “Come, Lord Jesus”", "Each morning, before anything else", .prayer),

        topic("holy-spirit", .profession, "I believe in the Holy Spirit", "CCC 683–747", "Acts 2:1–11", [
            "The Holy Spirit is the third Person of the Trinity, the Lord and giver of life. Scripture shows him as water, anointing, fire, a cloud, a seal, a hand, and a dove.",
            "Since Pentecost he has been poured out on the Church. He leads us into prayer, makes us one, gives his gifts, and makes Christ present in the sacraments."
        ], ask: "Where do I need the Spirit’s help this week?",
              practice: "Pray Come, Holy Spirit", "Before work, study, or a hard conversation", .prayer,
              related: [.prayer("prayer.come-holy-spirit")]),

        topic("church", .profession, "The holy catholic Church", "CCC 748–870", "Ephesians 4:1–6", [
            "The Church is the People of God, the Body of Christ, and the Temple of the Holy Spirit — “a sign and instrument, that is, of communion with God and of unity among all men” (CCC 775).",
            "She is one, holy, catholic, and apostolic. These marks come from Christ, not from us; she is “at once holy and always in need of purification” (CCC 827)."
        ], ask: "What do I bring to the Church, and what do I receive?",
              practice: "Pray for the Church", "For the Pope, your bishop, and your parish, by name", .prayer,
              related: [.missionTheme]),

        topic("faithful", .profession, "Christ’s faithful: clergy, laity, consecrated", "CCC 871–945", "1 Corinthians 12:4–27", [
            "Every baptized person shares in Christ’s office as priest, prophet, and king. Within the one Body, some are ordained as bishops, priests, and deacons; some consecrate themselves to God by the evangelical counsels; most are lay faithful.",
            "Lay people have their own mission: to bring Christ into family life, work, and society, from the inside (CCC 897–900)."
        ], ask: "Where am I sent that no priest or religious can go for me?",
              practice: "Offer your work", "Begin the day with the Morning Offering", .service,
              related: [.prayer("prayer.morning-offering"), .missionTheme]),

        topic("communion-of-saints", .profession, "The communion of saints", "CCC 946–962", "Hebrews 12:1–2", [
            "The communion of saints means two things: a sharing in holy things — the faith, the sacraments, the gifts of the Spirit, charity — and a communion among holy people (CCC 948).",
            "That communion reaches across death. The saints in heaven pray for us, we pray for those being purified, and we are all one family in Christ (CCC 954–959)."
        ], ask: "Which saint feels like a friend, and whom have I lost that I can pray for?",
              practice: "Remember the dead", "Pray the Eternal Rest for someone you have lost", .prayer,
              related: [.saints, .prayer("prayer.eternal-rest")]),

        topic("mary", .profession, "Mary, Mother of Christ, Mother of the Church", "CCC 963–975", "John 19:25–27", [
            "Mary is the Mother of God, because her Son is God. From the Cross, Jesus gave her to the beloved disciple, and to us.",
            "She is the Church’s model of faith and charity. Taken body and soul into heaven, she goes on caring for us. The Church’s devotion to her “is intrinsic to Christian worship” and always leads to her Son (CCC 971)."
        ], ask: "What would it mean to take Mary into my home, as John did?",
              practice: "Pray the Hail Mary slowly", "Once a day, attending to each word", .prayer,
              related: [.prayer("prayer.hail-mary")]),

        topic("forgiveness", .profession, "The forgiveness of sins", "CCC 976–987", "John 20:19–23", [
            "Christ gave his Church the power to forgive sins: first in Baptism, which washes away every sin, and after Baptism in the sacrament of Penance.",
            "“There is no offense, however serious, that the Church cannot forgive” (CCC 982), for anyone whose repentance is honest."
        ], ask: "Is there something I have not yet brought to God’s mercy?",
              practice: "Find confession times", "Look up your parish’s times this week", .prayer,
              related: [.sacrament(.penance)]),

        topic("resurrection-of-the-body", .profession, "The resurrection of the body", "CCC 988–1019", "1 Corinthians 15:12–20", [
            "We believe our bodies, too, will rise. Christ rose with his own body, and on the last day he will raise ours, transformed.",
            "Death ends our earthly pilgrimage. Because of Christ, “Christian death has a positive meaning” (CCC 1010): we die with him, hoping to live with him."
        ], ask: "How does the resurrection change the way I treat my body, and the bodies of others?",
              practice: "Visit a cemetery", "Pray for the dead buried there", .prayer),

        topic("life-everlasting", .profession, "Life everlasting. Amen.", "CCC 1020–1065", "Revelation 21:1–5", [
            "At death each of us meets Christ. Those who die in God’s grace and friendship, and are perfectly purified, live forever with him in heaven; those still in need of purification are purified first. To die in mortal sin without repenting is to remain separated from God by our own free choice (CCC 1023–1037).",
            "At the end of time Christ will come in glory, and God will make all things new. The Creed ends with “Amen”: yes, I believe."
        ], ask: "Does my hope of heaven shape my ordinary days?",
              practice: "Pray the Creed, meaning each line", "Once a day this week", .prayer,
              related: [.prayer("prayer.apostles-creed")])
    ]

    // MARK: II. The Celebration of the Christian Mystery

    static let celebration: [CatechismTopic] = [
        topic("liturgy", .celebration, "The liturgy, work of the Holy Trinity", "CCC 1066–1112", "Acts 2:42–47", [
            "In the liturgy the Church celebrates the paschal mystery — Christ’s Passion, Resurrection, and Ascension — by which he saved us. The word first meant “a public work,” a service on behalf of the people (CCC 1069).",
            "The Father is its source and goal; Christ acts in it; the Holy Spirit prepares us to meet Christ and makes his saving work present."
        ], ask: "Do I come to Mass to watch, or to take part?",
              practice: "Prepare for Sunday", "Read the readings before Mass", .scripture,
              related: [.sacramentsTheme]),

        topic("sacraments", .celebration, "The sacraments of Christ and of the Church", "CCC 1113–1134", "Luke 22:14–20", [
            "The sacraments are signs, instituted by Christ and entrusted to the Church, that truly give the grace they signify.",
            "They act ex opere operato — “by the very fact of the action’s being performed” (CCC 1128) — because Christ himself acts in them. The fruit they bear in us depends on how we receive them."
        ], ask: "Which sacrament do I most need to understand better?",
              practice: "Learn your baptism day", "Ask family, or find your certificate", .learning,
              related: [.sacramentsTheme]),

        topic("celebrating", .celebration, "Celebrating the liturgy", "CCC 1135–1209", "Psalm 122:1–4", [
            "The whole Body of Christ celebrates the liturgy, each member in his or her own role, with signs and symbols, words and actions, song, and images.",
            "It has its own times — Sunday, the liturgical year, the Liturgy of the Hours — and its own places: our churches, where we gather and where Christ is present in the tabernacle."
        ], ask: "Which sign or gesture at Mass speaks most to me?",
              practice: "Pray Morning or Evening Prayer", "Once this week, from the Liturgy of the Hours", .prayer,
              related: [.sacramentsTheme]),

        topic("baptism", .celebration, "Baptism", "CCC 1213–1284", "Romans 6:3–11", [
            "Baptism is “the gateway to life in the Spirit” and the door to the other sacraments. Through it we are freed from sin, reborn as children of God, made members of Christ, and joined to the Church (CCC 1213).",
            "It is given once and marks us forever. Parents, godparents, and the whole Church help the baptized grow into the grace they received."
        ], ask: "What did my Baptism make me?",
              practice: "Renew your baptismal promises", "On your baptism day, or at Easter", .prayer,
              related: [.sacrament(.baptism)]),

        topic("confirmation", .celebration, "Confirmation", "CCC 1285–1321", "Acts 8:14–17", [
            "Confirmation completes the grace of Baptism. It is “the full outpouring of the Holy Spirit” as at Pentecost (CCC 1302), and it strengthens us to bear witness to Christ.",
            "It is given once. In the Latin rite the bishop anoints with chrism and says, “Be sealed with the Gift of the Holy Spirit” (CCC 1300)."
        ], ask: "Where do I need courage to witness to Christ?",
              practice: "Pray for a gift of the Spirit", "Name the one you need today", .prayer,
              related: [.sacrament(.confirmation)]),

        topic("eucharist", .celebration, "The Eucharist", "CCC 1322–1419", "John 6:51–58", [
            "The Eucharist is “the source and summit of the Christian life” (CCC 1324). In it the body and blood, together with the soul and divinity, of our Lord Jesus Christ are truly, really, and substantially present (CCC 1374).",
            "The Mass makes present the one sacrifice of the Cross and feeds us with Christ himself. The Church asks us to come every Sunday and holy day, and to receive Communion in a state of grace."
        ], ask: "How do I prepare to receive him?",
              practice: "Make a visit", "Five minutes before the tabernacle", .prayer,
              related: [.sacrament(.eucharist), .course("course.theMass")]),

        topic("penance", .celebration, "Penance and Reconciliation", "CCC 1422–1498", "Luke 15:11–24", [
            "Christ gave us this sacrament for sins committed after Baptism. It is called the sacrament of conversion, of Penance, of confession, of forgiveness, and of Reconciliation (CCC 1423–1424).",
            "The penitent brings contrition, confession, and satisfaction; the priest gives absolution in Christ’s name and is bound to “absolute secrecy” about what he hears (CCC 1467)."
        ], ask: "What keeps me from going to confession more often?",
              practice: "Examine your conscience", "With the Commandments, before confession", .prayer,
              related: [.sacrament(.penance), .course("guide.generalConfession")]),

        topic("anointing", .celebration, "Anointing of the Sick", "CCC 1499–1532", "James 5:14–16", [
            "In this sacrament Christ gives the seriously ill and the frail elderly strength, peace, and courage (CCC 1520). It unites their suffering to his, forgives sins, and can restore health if God wills.",
            "It “is not a sacrament for those only who are at the point of death” (CCC 1514). It may be received again in a new illness, or when an illness grows worse."
        ], ask: "Who in my life is seriously ill, and have they been offered this sacrament?",
              practice: "Visit someone who is sick", "Or call, and offer to pray with them", .charity,
              related: [.sacrament(.anointingOfTheSick)]),

        topic("holy-orders", .celebration, "Holy Orders", "CCC 1536–1600", "Hebrews 5:1–6", [
            "Holy Orders is the sacrament through which the mission Christ gave his apostles continues in the Church until the end of time. It has three degrees: bishop, priest, and deacon (CCC 1536).",
            "The ordained serve the whole People of God, teaching, sanctifying, and governing in Christ’s name. The whole Church shares in praying for vocations."
        ], ask: "How can I support the priests and deacons who serve me?",
              practice: "Pray for vocations", "Once a week, for your parish", .prayer,
              related: [.sacrament(.holyOrders), .prayer("prayer.for-vocations")]),

        topic("matrimony", .celebration, "Matrimony", "CCC 1601–1666", "John 2:1–11", [
            "Marriage is a covenant in which a man and a woman form “a partnership of the whole of life,” ordered to their good and to the gift of children. Between the baptized, Christ raised it to a sacrament (CCC 1601).",
            "Married love is meant to be one, faithful, and open to life. A Christian home is a “domestic church,” the first school of prayer and virtue (CCC 1656–1657)."
        ], ask: "Which marriage around me could use my prayer or help?",
              practice: "Pray for married couples", "Name the marriages in your family", .prayer,
              related: [.sacrament(.matrimony)]),

        topic("sacramentals", .celebration, "Sacramentals and Christian funerals", "CCC 1667–1690", "Numbers 6:22–27", [
            "Sacramentals are sacred signs instituted by the Church — blessings above all, and blessed objects such as holy water and medals — that prepare us to receive grace and make ordinary moments holy (CCC 1667–1679).",
            "A Christian funeral commends the dead to God, comforts the living, and proclaims our hope in the resurrection."
        ], ask: "Which blessing could I bring into my home?",
              practice: "Bless your family", "A small sign of the cross before sleep", .prayer,
              related: [.sacramentsTheme])
    ]

    // MARK: III. Life in Christ

    static let life: [CatechismTopic] = [
        topic("dignity", .life, "The dignity of the human person", "CCC 1700–1715", "Psalm 8:3–9", [
            "Our dignity rests on being made in the image of God. Gifted with reason and free will, each person is called to share God’s own happiness.",
            "Christ “makes man fully manifest to himself and brings to light his exalted vocation” (CCC 1701). The moral life is how we grow into who God made us to be."
        ], ask: "Do I see myself, and others, the way God does?",
              practice: "Honor one person’s dignity", "Notice someone usually overlooked, and speak to them", .charity),

        topic("beatitudes", .life, "The Beatitudes", "CCC 1716–1729", "Matthew 5:1–12", [
            "The Beatitudes are at the heart of Jesus’ preaching. They “depict the countenance of Jesus Christ and portray his charity” (CCC 1717), and they answer the desire for happiness God placed in every heart.",
            "They teach that true happiness is not found in riches, fame, or power, but in God alone (CCC 1723)."
        ], ask: "Which Beatitude do I find hardest to want?",
              practice: "Live one Beatitude", "Choose one and keep it all week", .charity,
              related: [.virtueTheme]),

        topic("freedom", .life, "Freedom", "CCC 1730–1748", "Galatians 5:1–14", [
            "Freedom is “the power, rooted in reason and will, to act or not to act” (CCC 1731). It reaches its perfection when it is directed toward God.",
            "“The more one does what is good, the freer one becomes” (CCC 1733). Sin enslaves; grace sets us free."
        ], ask: "Where am I less free than I look?",
              practice: "Fast from one habit", "Something that controls more of your time than you want", .temperance),

        topic("human-acts", .life, "Human acts and the passions", "CCC 1749–1775", "Mark 7:14–23", [
            "Whether an act is good depends on what we choose, why we choose it, and the circumstances (CCC 1750). A good intention never makes a bad act good.",
            "The passions — love, desire, fear, joy, sadness, anger — “are neither good nor evil” in themselves (CCC 1767). They become good when reason and the will direct them to the good."
        ], ask: "Which feeling most often decides things for me?",
              practice: "Pause before reacting", "One breath and a short prayer when a strong feeling rises", .temperance),

        topic("conscience", .life, "Conscience", "CCC 1776–1802", "Romans 2:14–16", [
            "Conscience is a judgment of reason by which we recognize whether an act is good or evil. It is “man’s most secret core and his sanctuary,” where we are alone with God (CCC 1776).",
            "Conscience must be formed — by Scripture, prayer, the Church’s teaching, and good counsel — and then followed. Because it can be mistaken, forming it is a lifelong task (CCC 1783–1794)."
        ], ask: "What do I let form my conscience?",
              practice: "Read before you decide", "Before a hard choice, read what the Church teaches on it", .learning),

        topic("virtues", .life, "The virtues", "CCC 1803–1845", "Philippians 4:8–9", [
            "“A virtue is an habitual and firm disposition to do the good” (CCC 1803). The human virtues, grouped around prudence, justice, fortitude, and temperance, grow by effort and grace.",
            "The theological virtues — faith, hope, and charity — are given by God and lead us to him. The gifts of the Holy Spirit make us docile to his promptings."
        ], ask: "Which virtue do I most need to grow in this year?",
              practice: "Practice one virtue on purpose", "Name it in the morning, look back at night", .temperance,
              related: [.virtueTheme]),

        topic("sin", .life, "Sin", "CCC 1846–1876", "1 John 1:5–10", [
            "“The Gospel is the revelation in Jesus Christ of God’s mercy to sinners” (CCC 1846). Sin is an offense against God and a failure in genuine love.",
            "Mortal sin destroys charity in the heart; it requires grave matter, full knowledge, and deliberate consent. Venial sin wounds charity. God’s mercy is greater than any sin we confess (CCC 1854–1864)."
        ], ask: "Which sin do I keep returning to, and what would help me turn from it?",
              practice: "Examine your conscience", "Five minutes each night", .prayer,
              related: [.sacrament(.penance)]),

        topic("community", .life, "The human community", "CCC 1877–1948", "Acts 4:32–35", [
            "We are made for communion, not isolation. Families, societies, and nations exist for the good of persons, and authority serves the common good.",
            "Social justice respects the dignity of every person. Solidarity, which the Church also calls “social charity,” is “a direct demand of human and Christian brotherhood” (CCC 1939)."
        ], ask: "Which community around me needs what I can give?",
              practice: "Serve close to home", "One need in your street or parish", .service,
              related: [.charityTheme]),

        topic("moral-law", .life, "The moral law", "CCC 1950–1986", "Matthew 5:17–20", [
            "God’s law is a fatherly teaching that leads us to happiness. The natural law is written on every heart; the Old Law prepared for the Gospel.",
            "The New Law “is the grace of the Holy Spirit given to the faithful through faith in Christ” (CCC 1966). Besides its precepts, it includes the evangelical counsels: ways of greater love (CCC 1973–1974)."
        ], ask: "Do I see God’s law as a fence, or as a path?",
              practice: "Read the Sermon on the Mount", "Matthew 5–7, a chapter a day", .scripture,
              related: [.generousLife]),

        topic("grace", .life, "Grace and justification", "CCC 1987–2029", "Ephesians 2:4–10", [
            "Justification is God’s work: he frees us from sin and makes us righteous, through faith and Baptism. Grace is his free gift, a share in his own life.",
            "Even our first step toward God “is already a work of grace” (CCC 2001), and our merit comes from his choice to share his work with us (CCC 2008). All are called to holiness (CCC 2013)."
        ], ask: "Do I try to earn God’s love, or receive it?",
              practice: "Ask for grace first", "Before a good work, ask God to do it with you", .prayer,
              related: [.generousLife]),

        topic("mother-teacher", .life, "The Church, mother and teacher", "CCC 2030–2051", "1 Timothy 3:14–16", [
            "We live the moral life in the Church. She teaches us, gives us the sacraments, and sets before us the example of the saints.",
            "The precepts of the Church — Sunday Mass, yearly confession, Easter Communion, holy days, and fasting and abstinence — guarantee “the indispensable minimum” of prayer and moral effort (CCC 2041). They are a floor, not a ceiling."
        ], ask: "Do I keep the precepts as a minimum to clear, or a beginning to build on?",
              practice: "Keep the precepts well", "Check yourself against the five, then choose one to do more fully", .learning,
              related: [.generousLife]),

        topic("commandments", .life, "The Ten Commandments", "CCC 2052–2082", "Exodus 20:1–17", [
            "When a young man asked Jesus what he must do to have eternal life, Jesus pointed first to the commandments (CCC 2052).",
            "The Ten Commandments say what love of God and neighbor requires. They were given within the covenant, after God had set his people free, and they bind always and everywhere."
        ], ask: "Which commandment do I most need to understand better?",
              practice: "Learn the commandments by heart", "One a day, for ten days", .learning),

        topic("first-commandment", .life, "The first commandment: worship God alone", "CCC 2084–2141", "Deuteronomy 6:4–9", [
            "We are made to adore God and to believe, hope, and love him above all. We live this commandment in adoration, prayer, sacrifice, and keeping our promises to him.",
            "Superstition, idolatry, and irreligion turn us away. “Idolatry consists in divinizing what is not God” — power, pleasure, money, and the like (CCC 2113)."
        ], ask: "What competes with God for first place in my life?",
              practice: "Begin the day with God", "A short prayer before you look at your phone", .prayer),

        topic("second-commandment", .life, "The second commandment: God’s holy name", "CCC 2142–2167", "Luke 1:46–49", [
            "God’s name is holy. We honor it in prayer and praise, and in keeping the promises and vows we make in it.",
            "Blasphemy, false oaths, and careless use dishonor it. At Baptism we receive our own name in the Church, and God calls each of us by name (CCC 2156–2159)."
        ], ask: "How do I speak God’s name when I am not praying?",
              practice: "Speak his name with love", "Turn a careless word into a short prayer", .temperance),

        topic("third-commandment", .life, "The third commandment: keep the Lord’s day", "CCC 2168–2195", "Exodus 20:8–11", [
            "Sunday, the day of the Resurrection, is the heart of the Christian week. We keep it holy by taking part in Mass, and by rest, family, and works of mercy.",
            "The faithful are bound to take part in Mass on Sundays and holy days of obligation, unless excused for a serious reason such as illness or the care of infants (CCC 2180–2181)."
        ], ask: "What would make my Sunday different from the other six days?",
              practice: "Rest on Sunday", "Set aside one thing you would normally do for work", .other),

        topic("fourth-commandment", .life, "The fourth commandment: honor your father and mother", "CCC 2197–2257", "Ephesians 6:1–4", [
            "The family is the first community. Children owe their parents respect, gratitude, and care as they age; parents owe their children love, formation, and a witness of faith.",
            "The commandment reaches to all rightful authority, which exists to serve the common good."
        ], ask: "Whom in my family could I honor more this week?",
              practice: "Thank a parent or an elder", "A call, a letter, or a visit", .charity),

        topic("fifth-commandment", .life, "The fifth commandment: you shall not kill", "CCC 2258–2330", "Matthew 5:21–24", [
            "Human life is sacred from conception to natural death, because it belongs to God. Murder, abortion, euthanasia, and suicide are gravely contrary to this commandment.",
            "It also asks us to care for health, to respect the dignity of every person, to avoid scandal, and to work for peace. Jesus takes it to the heart: anger and hatred, too."
        ], ask: "Where is there anger in me that needs to become peace?",
              practice: "Make peace with someone", "Take one step toward reconciliation", .charity),

        topic("sixth-commandment", .life, "The sixth commandment: you shall not commit adultery", "CCC 2331–2400", "1 Corinthians 6:18–20", [
            "God made us male and female, and sexuality is good: a gift meant for the faithful, fruitful love of husband and wife.",
            "Every baptized person is called to chastity, the integration of sexuality within the whole person, lived in each state of life (CCC 2337–2350)."
        ], ask: "What helps me see others as persons, never as objects?",
              practice: "Guard your eyes", "Choose what you watch with care", .temperance),

        topic("seventh-commandment", .life, "The seventh commandment: you shall not steal", "CCC 2401–2463", "Luke 19:1–10", [
            "The goods of creation are meant for the whole human race. We respect others’ property, keep promises and contracts, pay and earn a just wage, and repair what we have taken.",
            "The commandment also asks for care for creation, a just economic life, and love for the poor (CCC 2443–2449)."
        ], ask: "Is there anything I owe, or need to return?",
              practice: "Repay or repair", "Return what you borrowed, or settle an old debt", .charity,
              related: [.charityTheme]),

        topic("eighth-commandment", .life, "The eighth commandment: you shall not bear false witness", "CCC 2464–2513", "Ephesians 4:25–32", [
            "We are made for the truth. Honesty, keeping what is entrusted to us in confidence, and witness to the faith all belong to this commandment.",
            "Lying, rash judgment, detraction, and calumny wound the truth and our neighbor (CCC 2477). Harm done to someone’s good name must be repaired."
        ], ask: "Do I speak of others as I would want them to speak of me?",
              practice: "Speak well of others", "A day without gossip", .temperance),

        topic("ninth-commandment", .life, "The ninth commandment: purity of heart", "CCC 2514–2533", "Matthew 5:8", [
            "The ninth commandment guards the heart against lust. Purity of heart lets us see as God sees, and receive others as persons.",
            "It is won by grace, prayer, modesty, and the virtue of chastity (CCC 2520–2527)."
        ], ask: "What do I let into my heart through my eyes?",
              practice: "Pray for a clean heart", "Pray Psalm 51:10 each morning", .prayer),

        topic("tenth-commandment", .life, "The tenth commandment: you shall not covet", "CCC 2534–2557", "Luke 12:13–21", [
            "The tenth commandment guards against greed and envy: the restless wanting of what belongs to others.",
            "Jesus calls his disciples to poverty of heart — to prefer him to everything, and so to be free. The desire it awakens is the true one: “I want to see God” (CCC 2548–2550)."
        ], ask: "What do I want that would not make me happier?",
              practice: "Give something away", "Something you like, to someone who needs it", .charity)
    ]

    // MARK: IV. Christian Prayer

    static let prayer: [CatechismTopic] = [
        topic("what-is-prayer", .prayer, "What prayer is", "CCC 2558–2565", "Matthew 6:5–8", [
            "“Prayer is the raising of one’s mind and heart to God or the requesting of good things from God” (CCC 2559). Humility is its foundation.",
            "Prayer is God’s gift before it is our work. Like Jesus at the well, God seeks us first: “Jesus thirsts; his asking arises from the depths of God’s desire for us” (CCC 2560)."
        ], ask: "Do I come to prayer to give, or to receive?",
              practice: "Keep a daily time of prayer", "The same time and place each day", .prayer,
              related: [.prayerTheme]),

        topic("prayer-old-testament", .prayer, "Prayer in the Old Testament", "CCC 2566–2597", "Genesis 18:16–33", [
            "From Abraham to Moses, David, Elijah, and the prophets, Scripture shows God calling people to prayer, and people answering with trust, intercession, and praise.",
            "The Psalms are “the masterwork of prayer in the Old Testament” (CCC 2585), prayed by Jesus himself and by the Church every day."
        ], ask: "Which psalm could become my own prayer?",
              practice: "Pray a psalm", "One a day, aloud, slowly", .prayer,
              related: [.scriptureTheme]),

        topic("jesus-prays", .prayer, "Jesus prays", "CCC 2598–2622", "Mark 1:35–39", [
            "The Son of God learned to pray as a boy at Nazareth. In the Gospels he prays before every decisive moment, and spends whole nights with his Father.",
            "He teaches us to pray with faith, a pure heart, and persistence, and he hears our prayer. Mary’s prayer, at the Annunciation and at Cana, is joined to his (CCC 2617–2619)."
        ], ask: "Do I pray before decisions, or only after?",
              practice: "Pray before a decision", "Ask God before you choose, not after", .prayer),

        topic("forms-of-prayer", .prayer, "Blessing, petition, intercession, thanksgiving, praise", "CCC 2623–2649", "Philippians 4:4–7", [
            "The Holy Spirit teaches the Church five basic forms of prayer: blessing and adoration, petition, intercession, thanksgiving, and praise.",
            "Petition begins with asking forgiveness. Intercession prays for others, even enemies. Thanksgiving and praise turn every event toward God."
        ], ask: "Which of the five forms is missing from my prayer?",
              practice: "Pray all five forms", "One line of each, once today", .prayer,
              related: [.prayerTheme]),

        topic("tradition-of-prayer", .prayer, "The tradition of prayer", "CCC 2650–2696", "Luke 11:9–13", [
            "We learn to pray in the Church: from the Word of God, from the liturgy, from faith, hope, and charity, and in the moments of each day (CCC 2652–2660).",
            "Christian prayer goes to the Father, through Jesus, in the Holy Spirit, in communion with Mary. Families, priests, religious, catechists, and prayer groups help teach it (CCC 2683–2696)."
        ], ask: "Who taught me to pray, and whom could I teach?",
              practice: "Pray with someone", "A family member or friend, once this week", .prayer),

        topic("expressions-of-prayer", .prayer, "Vocal prayer, meditation, contemplation", "CCC 2697–2724", "Luke 10:38–42", [
            "The Christian tradition keeps “three major expressions of prayer: vocal, meditative, and contemplative” (CCC 2699).",
            "Vocal prayer joins body and heart; meditation seeks with the mind and heart; contemplation is “a gaze of faith, fixed on Jesus” (CCC 2715)."
        ], ask: "Which kind of prayer is God inviting me into now?",
              practice: "Meditate on one passage", "Fifteen minutes with a Gospel scene", .prayer,
              related: [.prayerTheme]),

        topic("battle-of-prayer", .prayer, "The battle of prayer", "CCC 2725–2758", "Luke 18:1–8", [
            "Prayer is a gift and a battle. Distractions, dryness, discouragement, and lack of time are real, and everyone who prays meets them.",
            "The remedy is humility, trust, and perseverance. Jesus’ own prayer in his “hour” at the Last Supper shows us how to pray in love (CCC 2746–2751)."
        ], ask: "What happens to my prayer when it feels empty?",
              practice: "Keep a prayer time when it is dry", "Stay the full time, even if nothing seems to happen", .prayer),

        topic("our-father", .prayer, "Our Father, who art in heaven", "CCC 2759–2802", "Matthew 6:9–13", [
            "The Lord’s Prayer “is truly the summary of the whole gospel” (CCC 2761). Jesus gave it to his disciples, and the Church prays it at every Mass.",
            "To call God Father is to dare, as his children, to share his life. To say “our” is to pray with the whole Church. “In heaven” means not a distant place but God’s majesty, and his nearness to the humble heart (CCC 2794)."
        ], ask: "What changes when I call God “Father”?",
              practice: "Pray the Our Father slowly", "Once a day, one line at a time", .prayer,
              related: [.prayer("prayer.our-father")]),

        topic("seven-petitions", .prayer, "The seven petitions", "CCC 2803–2865", "Luke 11:1–4", [
            "The Our Father asks for seven things. The first three draw us to the Father’s glory: his name, his Kingdom, his will. The last four bring him our needs: bread, forgiveness, help in temptation, and deliverance from evil (CCC 2803).",
            "It ends with “Amen,” which means “So be it” (CCC 2856): our yes to everything we have asked."
        ], ask: "Which petition do I pray without meaning it?",
              practice: "One petition a day", "Pray the Our Father, resting on one line each day", .prayer,
              related: [.prayer("prayer.our-father")])
    ]

    // MARK: - The generous life

    /// Shown with every topic in The generous life.
    static let generousLifeNote = """
        Everything here is a free gift of love, never an obligation. Keep what \
        the Church asks first, then choose what fits your state of life — \
        ideally with a confessor or spiritual director. Grace comes first: we \
        give because God gave first (CCC 2001–2011).
        """

    static let generousLife: [CatechismTopic] = [
        topic("grace-first", nil, "Grace comes first", "CCC 1996–2011", "Ephesians 2:8–10", [
            "Everything in this section is a response, not a payment. “The preparation of man for the reception of grace is already a work of grace” (CCC 2001).",
            "We cannot put God in our debt: “With regard to God, there is no strict right to any merit on the part of man” (CCC 2007). St. Thérèse hoped to come before God “with empty hands,” trusting his love rather than her works (CCC 2011)."
        ], ask: "Am I trying to earn God’s love, or answer it?",
              practice: "Ask for the grace first", "Begin each good work with a short prayer", .prayer,
              further: [
                "Begin each practice by asking God for the grace to do it",
                "When you fail, begin again without discouragement",
                "Thank God for whatever good he does through you"
              ]),

        topic("call-to-holiness", nil, "The universal call to holiness", "CCC 2012–2016, 825", "Matthew 5:43–48", [
            "Holiness is not for a few. “All Christians in any state or walk of life are called to the fullness of Christian life and to the perfection of charity” (CCC 2013). The Second Vatican Council gave this call a whole chapter of Lumen Gentium, chapter 5.",
            "Charity is the soul of holiness (CCC 826). “To be holy does not require being a bishop, a priest or a religious” (Gaudete et Exsultate 14); it grows through small gestures in ordinary life (Gaudete et Exsultate 16)."
        ], ask: "Do I believe holiness is meant for me?",
              practice: "One small act of love, offered", "Each day, and tell no one", .charity,
              further: [
                "Read Lumen Gentium, chapter 5, a section a day",
                "Read Gaudete et Exsultate, chapter 1",
                "Name the place where holiness is asked of you now: home, work, or school",
                "Choose one small act of love each day, and offer it to God"
              ],
              sources: [lumenGentium, gaudeteEtExsultate]),

        topic("beatitudes-way", nil, "The Beatitudes as a way of life", "CCC 1716–1729", "Matthew 5:1–12", [
            "The commandments mark the boundaries of love; the Beatitudes show its shape. They “depict the countenance of Jesus Christ and portray his charity” (CCC 1717).",
            "No law could require them: poverty of spirit, meekness, mercy, peacemaking, joy under insult. They are the life of someone who has fallen in love with Christ."
        ], ask: "Which Beatitude is Jesus offering me now?",
              practice: "A Beatitude a week", "Eight weeks, one Beatitude each", .charity,
              further: [
                "Take one Beatitude a week for eight weeks",
                "Seek out someone who is mourning, and stay with them",
                "Be the one who makes peace in a quarrel",
                "Pray Matthew 5:1–12 before Sunday Mass"
              ],
              related: [.virtueTheme]),

        topic("minimum-and-more", nil, "The minimum, and the more", "CCC 2041–2043", "Luke 17:7–10", [
            "The precepts of the Church — Sunday Mass, yearly confession, Easter Communion, holy days, and fasting and abstinence — guarantee “the indispensable minimum” of prayer and moral effort (CCC 2041). With them comes the duty to help provide for the Church’s needs (CCC 2043). They are a floor to stand on.",
            "Love does not ask how little it may do. Jesus says that even after doing all we were commanded, we have only done our duty (Luke 17:10). Going further is love’s answer to love."
        ], ask: "Where am I asking “How little?” instead of “How much?”",
              practice: "One step past the minimum", "Choose one, and keep it for a month", .prayer,
              further: [
                "Keep the precepts faithfully first; they are the foundation",
                "Add one weekday Mass to your week",
                "Go to confession monthly, not only yearly",
                "Give to your parish before anything else in your budget"
              ],
              related: [.course("course.canonLaw")]),

        topic("counsels-and-commandments", nil, "The rich young man, and the counsels", "CCC 2052–2055", "Matthew 19:16–22", [
            "The young man had kept the commandments and asked what he still lacked. Jesus invited him further: “If you would be perfect…” In Mark’s telling, Jesus looked at him and loved him (Mark 10:21). “The evangelical counsels are inseparable from the Commandments” (CCC 2053).",
            "St. Thomas explains the difference: “a commandment implies obligation, whereas a counsel is left to the option of the one to whom it is given” (ST I-II q.108 a.4). Perfection itself is charity, which the commandments already ask without measure; the counsels are the readier means (ST II-II q.184 a.3; CCC 1974).",
            "The old word for going beyond is supererogation. It comes from the Latin of the Good Samaritan, who tells the innkeeper he will repay “whatever more you spend” — quodcumque supererogaveris (Luke 10:35)."
        ], ask: "What do I still lack — and is Jesus offering it to me with love?",
              practice: "Ask what you still lack", "Pray Matthew 19:16–22, then listen", .prayer,
              further: [
                "Read Matthew 19:16–22 and Mark 10:17–22 side by side",
                "Ask Jesus which counsel he is offering you now",
                "Give away something you would rather keep",
                "Read St. Thomas on the counsels (ST I-II q.108 a.4)"
              ],
              also: ["ST I-II q.108 a.4", "ST II-II q.184 a.3", "Luke 10:35"],
              sources: [summaCounsels, summaPerfection]),

        topic("counsels-in-lay-life", nil, "Poverty, chastity, and obedience in lay life", "CCC 915–916, 1973–1974", "Philippians 2:5–8", [
            "Christ proposes the evangelical counsels “to every disciple” (CCC 915). Religious profess them as vows in a permanent state of life. Lay people do not take those vows, but they can live the spirit of the counsels in their own vocation.",
            "Charity “is never satisfied with not giving more” (CCC 1974). Yet God “does not want each person to keep all the counsels, but only those appropriate to the diversity of persons, times, opportunities, and strengths, as charity requires” (CCC 1974, quoting St. Francis de Sales)."
        ], ask: "Which counsel fits my life now — and what would it look like?",
              practice: "Live one counsel this month", "Poverty, chastity, or obedience, in a small way", .temperance,
              further: [
                "Poverty: live simply, set your giving first, and let go of one possession a month",
                "Chastity: guard your eyes and words, and love faithfully in your state of life",
                "Obedience: welcome wise counsel, keep your commitments, and receive the Church’s teaching with an open heart",
                "Ask a spiritual director which of these fits your life now"
              ],
              sources: [lumenGentium]),

        topic("heroic-virtue", nil, "Heroic virtue and the saints", "CCC 828", "2 Timothy 4:6–8", [
            "When the Church canonizes saints, she proclaims that they “practiced heroic virtue and lived in fidelity to God’s grace” and offers them as models and intercessors (CCC 828).",
            "In a cause for canonization the Church studies a life closely. When the Pope recognizes that a person lived the virtues to a heroic degree, he or she is called Venerable; beatification and canonization ordinarily follow recognized miracles (Divinus Perfectionis Magister, 1983). Since 2017, the free offering of one’s life out of charity has been a path as well (Maiorem hac dilectionem)."
        ], ask: "Which saint’s ordinary virtue could I imitate this week?",
              practice: "Read a saint’s life", "A chapter a week, with a notebook", .learning,
              further: [
                "Read the life of one saint this month",
                "Notice the ordinary virtue in a saint’s life, not only the wonders",
                "Ask a saint to pray for you in the virtue you find hardest",
                "Pray for a cause for canonization from your own country"
              ],
              sources: [divinusPerfectionisMagister, maioremHacDilectionem],
              related: [.saints]),

        topic("gifts-and-fruits", nil, "The gifts and fruits of the Holy Spirit", "CCC 1830–1832", "Galatians 5:22–23", [
            "The seven gifts — wisdom, understanding, counsel, fortitude, knowledge, piety, and fear of the Lord — are “permanent dispositions which make man docile in following the promptings of the Holy Spirit” (CCC 1830–1831). They carry us further than our own strength.",
            "The fruits are “perfections that the Holy Spirit forms in us as the first fruits of eternal glory” (CCC 1832). The tradition names twelve, from charity and joy to chastity."
        ], ask: "Which gift of the Spirit do I most need?",
              practice: "Ask for one gift by name", "Every morning for a month", .prayer,
              further: [
                "Pray Come, Holy Spirit before every decision",
                "Ask for one gift by name for a month",
                "At night, notice where a fruit of the Spirit showed up today",
                "Read Isaiah 11:1–3 and Galatians 5:22–23 side by side"
              ],
              also: ["Isaiah 11:1–3"],
              related: [.virtueTheme, .prayer("prayer.come-holy-spirit")]),

        topic("voluntary-penance", nil, "Voluntary penance and fasting", "CCC 1434–1439", "Matthew 6:16–18", [
            "The Church asks Catholics of the Latin rite to fast on Ash Wednesday and Good Friday, and to keep every Friday as a day of penance — by abstaining from meat or, where the bishops allow, another penance (CIC 1249–1253). That is the minimum.",
            "Beyond it, the Church commends “voluntary self-denial such as fasting and almsgiving” (CCC 1438), done quietly and for love (Matthew 6:16–18). Taking up one’s cross each day is “the surest way of penance” (CCC 1435). Pope St. Paul VI’s Paenitemini (1966) explains why penance belongs to every Christian life."
        ], ask: "What small comfort could I offer, freely, for someone else?",
              practice: "A freely chosen fast", "One day a week, within the limits of your health", .temperance,
              further: [
                "Fast on Wednesdays as well as Fridays, an old Christian custom, if your health allows",
                "Give up a comfort and give what it costs to the poor",
                "Accept an inconvenience without complaint, and offer it",
                "Keep penance moderate; ask a priest or a doctor if you are unsure"
              ],
              also: ["CIC 1249–1253"],
              sources: [paenitemini]),

        topic("almsgiving", nil, "Generous almsgiving and the works of mercy", "CCC 2443–2449", "2 Corinthians 9:6–8", [
            "The Church asks each of us to help provide for her needs, according to our ability (CCC 2043). Love for the poor goes further: the works of mercy come to the aid of our neighbor in body and soul (CCC 2447).",
            "Giving alms to the poor “is one of the chief witnesses to fraternal charity: it is also a work of justice pleasing to God” (CCC 2447). God loves a cheerful giver (2 Corinthians 9:7)."
        ], ask: "Do I give from what is left, or first?",
              practice: "Give first", "Set your giving before other spending", .charity,
              further: [
                "Decide a share of your income to give before you spend, and review it each year",
                "Do one corporal and one spiritual work of mercy each week",
                "Visit someone who is sick, in prison, or alone",
                "Give quietly, without needing thanks"
              ],
              related: [.charityTheme]),

        topic("consecration-to-mary", nil, "Consecration to Jesus through Mary", "CCC 971", "Luke 1:38", [
            "St. Louis de Montfort taught a total consecration to Jesus through Mary: renewing our baptismal promises and giving ourselves to Christ with her help. St. John Paul II named him among the great teachers of Marian spirituality, describing his way as “consecration to Christ through the hands of Mary, as an effective means for Christians to live faithfully their baptismal commitments” (Redemptoris Mater 48).",
            "True devotion to Mary always leads to her Son (CCC 971). Consecration is a free act of love, never a requirement."
        ], ask: "What would it mean to give Jesus everything, with Mary’s help?",
              practice: "Pray the Rosary daily", "One set of mysteries each day", .prayer,
              further: [
                "Read St. Louis de Montfort’s True Devotion to Mary",
                "Prepare over several weeks with daily prayer and reading, then make the consecration on a feast of Mary",
                "Renew it each year on that feast",
                "Pray the Rosary daily"
              ],
              sources: [redemptorisMater, trueDevotion],
              related: [.prayerTheme]),

        topic("little-way", nil, "The little way of St. Thérèse", "CCC 826, 2011", "Matthew 18:1–4", [
            "St. Thérèse of Lisieux found her vocation in love: “love, in fact, is the vocation which includes all others” (CCC 826). Her little way is doing small things with great love and trusting God like a child.",
            "She did not try to earn heaven, but hoped to come before God “with empty hands” (CCC 2011). St. John Paul II named her a Doctor of the Church in 1997, and Pope Francis wrote of her confidence in God in C’est la confiance (2023)."
        ], ask: "Which small thing today could I do with great love?",
              practice: "A hidden kindness", "One small act of love each day that no one sees", .charity,
              further: [
                "Do one small, hidden kindness each day",
                "Offer small annoyances quietly, without complaint",
                "Smile at the person who tries your patience",
                "Read Story of a Soul, a chapter a week"
              ],
              sources: [divinisAmorisScientia, cestLaConfiance],
              related: [.saints]),

        topic("daily-mass-and-adoration", nil, "Daily Mass and Eucharistic adoration", "CCC 1378–1381, 1389", "Matthew 26:36–41", [
            "The Church asks us to come to Mass on Sundays and holy days and to receive Communion at least once a year. She also “strongly encourages” receiving “on Sundays and feast days, or more often still, even daily” (CCC 1389).",
            "Christ remains present in the tabernacle, and the Church has always adored him outside Mass (CCC 1378–1379). St. John Paul II called this worship “of inestimable value for the life of the Church” (Ecclesia de Eucharistia 25)."
        ], ask: "Could I keep watch with him one hour?",
              practice: "A weekly holy hour", "Or begin with fifteen minutes", .prayer,
              further: [
                "Add one weekday Mass to your week",
                "Make a holy hour, or begin with fifteen minutes before the tabernacle",
                "Stop into a church for a short visit when you pass one",
                "On days you cannot go, pray a spiritual communion"
              ],
              sources: [ecclesiaDeEucharistia],
              related: [.sacrament(.eucharist), .course("course.theMass")]),

        topic("spiritual-direction", nil, "Spiritual direction", "CCC 2690, 1435", "1 Samuel 3:1–10", [
            "The Holy Spirit gives some of the faithful “the gifts of wisdom, faith and discernment” to help others pray: this is spiritual direction (CCC 2690). The Catechism names it among the ways conversion is lived day to day (CCC 1435).",
            "A director is a priest, a religious, or a trained lay person who listens with you for God’s voice. Like Eli with the young Samuel, a good director helps you recognize who is calling."
        ], ask: "Who could help me hear God more clearly?",
              practice: "Ask about a director", "Ask your pastor whom he would recommend", .service,
              further: [
                "Ask your pastor whom he would recommend",
                "Keep a short prayer journal to bring to each meeting",
                "Meet regularly, often once a month",
                "Prepare with Andemos’s guide to spiritual direction"
              ],
              related: [.course("guide.spiritualDirection")]),

        topic("rule-of-life", nil, "A rule of life", "CCC 2697–2699", "Acts 2:42", [
            "“The Tradition of the Church proposes to the faithful certain rhythms of praying intended to nourish continual prayer” (CCC 2698): morning and evening prayer, grace at meals, the Liturgy of the Hours, Sunday, and the liturgical year.",
            "A rule of life gathers your own commitments — prayer, the sacraments, study, service, and rest — into a short plan you can keep. Start small and realistic. A rule serves love; it does not measure it."
        ], ask: "What could I keep every day, even on a hard day?",
              practice: "Write a rule of life", "Three to five commitments you can keep", .learning,
              further: [
                "Write three to five commitments you can keep on a hard day",
                "Pray morning and evening prayer",
                "Plan a monthly day of recollection and a yearly retreat",
                "Review your rule with a director every few months"
              ],
              related: [.course("guide.ruleOfLife"), .course("retreat.generousLife")])
    ]
}
