//
//  SaintLibrary.swift
//  Andemos
//
//  The Cloud of Witnesses: a narrative library of the saints in the calendar.
//
//  Not a collection to complete. Each saint is a story that ends in something
//  to do today and a question to bring to prayer — witness → virtue → practice
//  → reflection. Nothing is unlocked, counted, or collected.
//
//  Every profile is a study note (see `StudyNotes`) awaiting review. Prayers are
//  labelled honestly: a saint's own words, a prayer traditionally attributed to
//  them, a prayer from the Church's tradition, or a short prayer of intercession
//  written for Andemos. Quotations carry their source.
//

import Foundation

/// How the library groups its witnesses.
nonisolated enum SaintGroup: String, CaseIterable, Identifiable, Sendable {
    case holyFamily
    /// The patriarchs, prophets, kings, and holy women of the Old Testament,
    /// whom the Roman Martyrology remembers as saints.
    case oldTestament
    case apostles
    case martyrs
    case doctors
    case founders
    case americas
    case holyLives
    case angels

    var id: String { rawValue }

    var title: String {
        switch self {
        case .holyFamily: String(localized: "The Holy Family")
        case .oldTestament: String(localized: "Holy ones of the Old Testament")
        case .apostles: String(localized: "Apostles and Gospel witnesses")
        case .martyrs: String(localized: "Martyrs")
        case .doctors: String(localized: "Doctors of the Church")
        case .founders: String(localized: "Founders, monks, and pastors")
        case .americas: String(localized: "Saints of the Americas")
        case .holyLives: String(localized: "Holy women and men")
        case .angels: String(localized: "The holy angels")
        }
    }

    var subtitle: String {
        switch self {
        case .holyFamily: String(localized: "Mary, Joseph, and Mary’s parents")
        case .oldTestament: String(localized: "Patriarchs, prophets, and kings who prepared the way")
        case .apostles: String(localized: "Those who walked with him and told of it")
        case .martyrs: String(localized: "Witness unto blood")
        case .doctors: String(localized: "Teachers whose writing the Church holds up")
        case .founders: String(localized: "Those who shaped a way of life for others")
        case .americas: String(localized: "The saints of this hemisphere and of the United States")
        case .holyLives: String(localized: "Kings and queens, wives, mothers, sisters, and the young")
        case .angels: String(localized: "Messengers and guardians")
        }
    }

    var symbolName: String {
        switch self {
        case .holyFamily: "house"
        case .oldTestament: "scroll"
        case .apostles: "figure.walk"
        case .martyrs: "flame"
        case .doctors: "book.closed"
        case .founders: "building.columns"
        case .americas: "globe.americas"
        case .holyLives: "heart"
        case .angels: "wind"
        }
    }
}

/// A work a saint left behind: a book, a rule, a foundation, a deed.
nonisolated struct SaintWork: Hashable, Sendable {
    let title: String
    let note: String
}

/// Words a saint said or wrote, with where they come from.
nonisolated struct SaintQuote: Hashable, Sendable {
    let text: String
    let source: String
}

/// A prayer offered on a saint's page, labelled with its provenance.
nonisolated struct SaintPrayer: Hashable, Sendable {
    enum Provenance: String, Sendable {
        /// Written or spoken by the saint.
        case ownWords
        /// Long attributed to the saint; authorship is not certain.
        case attributed
        /// A prayer of the Church's tradition associated with this saint.
        case tradition
        /// A short prayer of intercession written for Andemos.
        case writtenForAndemos

        var label: String {
            switch self {
            case .ownWords: String(localized: "In the saint’s own words")
            case .attributed: String(localized: "Traditionally attributed")
            case .tradition: String(localized: "From the Church’s tradition")
            case .writtenForAndemos: String(localized: "A prayer of intercession, written for Andemos")
            }
        }
    }

    let title: String
    let text: String
    let provenance: Provenance
    /// A prayer in `PrayerLibrary` to open in full instead, where there is one.
    var libraryPrayerID: String?
}

/// One witness, fully told.
nonisolated struct SaintProfile: Identifiable, Hashable, Sendable {
    /// Stable identifier. Never reuse or rename.
    let id: String
    let name: String
    /// The one phrase that opens the story, e.g. "The Little Way".
    let epithet: String
    let lifespan: String
    let place: String
    let group: SaintGroup
    /// Every calendar celebration that remembers this person.
    let celebrationIDs: [String]
    let story: [String]
    /// The ordinary habits of their life with God.
    let habits: [String]
    /// Identifiers in `VirtueCatalog`.
    let virtueIDs: [String]
    let keyWorks: [SaintWork]
    let quote: SaintQuote?
    let prayer: SaintPrayer
    let practice: SuggestedPractice
    let reflection: String
    let patronage: [String]
    let symbolName: String
    /// For a saint the Church honors in the Roman Martyrology but not in the
    /// General Roman Calendar or the USCCB's proper calendar: the date of
    /// their feast there. It is shown on the saint's page only — the Mass
    /// calendar stays exactly as the USCCB publishes it.
    var martyrologyFeast: MonthDay? = nil

    /// Roughly how long the story takes to read, at an unhurried pace.
    var readingMinutes: Int {
        let words = story.joined(separator: " ").split(whereSeparator: \.isWhitespace).count
        return max(1, Int((Double(words) / 180).rounded(.up)))
    }

    var virtues: [Virtue] { virtueIDs.compactMap(VirtueCatalog.virtue(id:)) }

    /// The first fixed date in the calendar that remembers this saint.
    var feast: FixedCelebration? {
        SanctoralCalendar.fixedCelebrations.first { celebrationIDs.contains($0.celebration.id) }
    }

    var feastLabel: String? {
        let monthDay = feast.map { MonthDay(month: $0.month, day: $0.day) } ?? martyrologyFeast
        guard let monthDay,
              let date = Calendar.current.date(from: DateComponents(year: 2001, month: monthDay.month, day: monthDay.day))
        else { return nil }
        return date.formatted(.dateTime.month(.wide).day())
    }
}

/// A day of the year, without a year.
nonisolated struct MonthDay: Hashable, Sendable {
    let month: Int
    let day: Int
}

nonisolated enum SaintLibrary {

    static func profile(id: String) -> SaintProfile? {
        all.first { $0.id == id }
    }

    /// The witnesses remembered by a celebration, if any.
    static func profiles(forCelebrationID celebrationID: String) -> [SaintProfile] {
        all.filter { $0.celebrationIDs.contains(celebrationID) }
    }

    static func profiles(in group: SaintGroup) -> [SaintProfile] {
        all.filter { $0.group == group }
    }

    /// Searches names, epithets, places, patronage, and virtues.
    static func search(_ query: String) -> [SaintProfile] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else { return all }
        return all.filter { saint in
            let haystack = ([saint.name, saint.epithet, saint.place] + saint.patronage + saint.virtues.map(\.name))
                .joined(separator: " ")
            return haystack.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }

    /// A witness for a day: the saint of the day if the calendar has one,
    /// otherwise a deterministic choice so the library still offers someone.
    static func witness(for day: LiturgicalDay?, date: Date, calendar: Calendar = .current) -> SaintProfile? {
        if let day {
            for celebration in day.celebrations + day.optionalMemorials {
                if let saint = profiles(forCelebrationID: celebration.id).first { return saint }
            }
        }
        guard !all.isEmpty else { return nil }
        return all[abs(PracticeDay.key(for: date, in: calendar)) % all.count]
    }

    /// The saints remembered in the coming days, soonest first.
    ///
    /// Read from the resolved calendar, so a saint appears on the day the
    /// Church actually keeps them this year — not on a Sunday or in Holy Week,
    /// where the season sets the memorial aside.
    static func upcoming(
        from date: Date,
        days: Int,
        liturgicalCalendar: LiturgicalCalendar = LiturgicalCalendar()
    ) -> [(date: Date, saint: SaintProfile)] {
        var result: [(date: Date, saint: SaintProfile)] = []
        for day in liturgicalCalendar.days(from: date, count: days) {
            for celebration in day.celebrations + day.optionalMemorials {
                for saint in profiles(forCelebrationID: celebration.id)
                where !result.contains(where: { $0.saint.id == saint.id }) {
                    result.append((date: day.date, saint: saint))
                }
            }
        }
        return result
    }

    static let introduction = """
        The saints are friends who went ahead of us, each showing one face \
        of Christ. Read one life, take one \
        practice into today, and bring one question to prayer.
        """

    static let citation = "Hebrews 12:1 · CCC 828, 956–957, 2683"

    static let sources: [StudySource] = [.catechism, .bible]

    // MARK: - The library

    /// Every witness: the full stories below, and the rest of the USCCB
    /// calendar's saints in `SaintLibrary+Calendar*.swift`, every one of them
    /// in the same shape.
    static let all: [SaintProfile] = holyFamily + apostles + martyrs + doctors + founders + angels
        + calendarJanuaryToApril + calendarMayToAugust + calendarSeptemberToDecember
        + martyrologyWitnesses + scriptureAfricaAndJesuitWitnesses + apostolateCenterWitnesses

    /// Builds a witness from the USCCB calendar in the library's shape. Every
    /// identifier is prefixed `saint.`, and every celebration `sanctoral.`.
    static func witness(
        _ id: String,
        _ name: String,
        epithet: String,
        lifespan: String,
        place: String,
        group: SaintGroup,
        feasts: [String],
        story: [String],
        habits: [String],
        virtues: [String],
        works: [SaintWork],
        quote: SaintQuote? = nil,
        prayer: String,
        practice: SuggestedPractice,
        reflection: String,
        patronage: [String],
        symbol: String,
        martyrology: MonthDay? = nil
    ) -> SaintProfile {
        SaintProfile(
            id: "saint.\(id)",
            name: name,
            epithet: epithet,
            lifespan: lifespan,
            place: place,
            group: group,
            celebrationIDs: feasts.map { "sanctoral.\($0)" },
            story: story,
            habits: habits,
            virtueIDs: virtues.map { $0.contains(".") ? $0 : "virtue.\($0)" },
            keyWorks: works,
            quote: quote,
            prayer: SaintPrayer(title: "A prayer with \(name)", text: prayer, provenance: .writtenForAndemos),
            practice: practice,
            reflection: reflection,
            patronage: patronage,
            symbolName: symbol,
            martyrologyFeast: martyrology
        )
    }

    // MARK: Mary and Joseph

    private static let holyFamily: [SaintProfile] = [
        SaintProfile(
            id: "saint.mary",
            name: "The Blessed Virgin Mary",
            epithet: "Let it be done to me",
            lifespan: "First century",
            place: "Nazareth, Bethlehem, Jerusalem",
            group: .holyFamily,
            celebrationIDs: [
                "sanctoral.maryMotherOfGod", "sanctoral.ourLadyOfLourdes", "sanctoral.annunciation",
                "sanctoral.ourLadyOfFatima", "sanctoral.visitation", "sanctoral.assumption",
                "sanctoral.nativityOfMary", "sanctoral.ourLadyOfTheRosary", "sanctoral.immaculateConception",
                "sanctoral.guadalupe", "ordinary.immaculateHeart", "christmas.holyFamily",
                "ordinary.maryMotherOfTheChurch", "sanctoral.ourLadyOfMountCarmel", "sanctoral.maryMajor",
                "sanctoral.queenshipOfMary", "sanctoral.holyNameOfMary", "sanctoral.ourLadyOfSorrows",
                "sanctoral.presentationOfMary", "sanctoral.ourLadyOfLoreto"
            ],
            story: [
                "A young woman of Nazareth, betrothed to a carpenter named Joseph, was greeted by the angel Gabriel as “full of grace” and asked to become the mother of the Son of God. Her answer — “Behold, I am the handmaid of the Lord; may it be done to me according to your word” — is the hinge on which the Incarnation turns.",
                "She went in haste to help her cousin Elizabeth, gave birth in Bethlehem, fled with Joseph into Egypt, and searched three days for the twelve-year-old Jesus in the Temple. Scripture says twice that she “kept all these things, reflecting on them in her heart.” At Cana she told the servants, “Do whatever he tells you.” At the Cross she stood, and there her Son gave her to the beloved disciple as mother.",
                "She was with the Apostles in prayer when the Spirit came at Pentecost. The Church confesses that she was preserved from original sin from her conception, that she is truly the Mother of God, and that at the end of her earthly life she was taken up body and soul into heavenly glory. Every Marian feast, from Guadalupe to Lourdes to Fatima, is one way of saying what she said first: look at him."
            ],
            habits: [
                "Pondering events in prayer before speaking about them",
                "Going in haste to serve someone who needed help",
                "Faithfulness to the prayer of her people — the Temple, the feasts, the psalms",
                "Staying present to suffering she could not take away"
            ],
            virtueIDs: ["virtue.faith", "virtue.humility", "virtue.obedience", "virtue.charity"],
            keyWorks: [
                SaintWork(title: "The Magnificat", note: "Her song of praise in Luke 1:46–55, prayed every evening in the Liturgy of the Hours."),
                SaintWork(title: "Her yes at the Annunciation", note: "Consent freely given, by which the Word became flesh."),
                SaintWork(title: "Cana", note: "Her intercession at the wedding led to the first of Jesus’ signs.")
            ],
            quote: SaintQuote(text: "Behold, I am the handmaid of the Lord. May it be done to me according to your word.", source: "Luke 1:38"),
            prayer: SaintPrayer(title: "The Memorare", text: "Remember, O most gracious Virgin Mary, that never was it known that anyone who fled to thy protection, implored thy help, or sought thine intercession was left unaided.", provenance: .tradition, libraryPrayerID: "prayer.memorare"),
            practice: SuggestedPractice(title: "Ponder before you speak", detail: "Keep one thing in your heart today instead of reacting", category: .prayer),
            reflection: "Where is God asking for my yes today, before I understand everything?",
            patronage: ["Mothers", "The Church", "The Americas (as Our Lady of Guadalupe)"],
            symbolName: "star"
        ),
        SaintProfile(
            id: "saint.joseph",
            name: "Saint Joseph",
            epithet: "The just man who said nothing",
            lifespan: "First century",
            place: "Nazareth and Bethlehem",
            group: .holyFamily,
            celebrationIDs: ["sanctoral.joseph", "sanctoral.josephTheWorker", "christmas.holyFamily"],
            story: [
                "Scripture records not one word spoken by Joseph. It records instead what he did. Betrothed to Mary and finding her with child, he resolved to divorce her quietly so as not to expose her to shame — and then, told in a dream that the child was of the Holy Spirit, “he did as the angel of the Lord had commanded him and took his wife into his home.”",
                "He named the child Jesus, as a father does. He led his family to Bethlehem for the census, and then by night into Egypt to escape Herod, and back again to Nazareth. He taught Jesus his trade: the people of Nazareth called Jesus “the carpenter’s son.” With Mary he searched for the boy in Jerusalem.",
                "Joseph disappears from the Gospels before Jesus’ public ministry, and tradition holds that he died in the arms of Jesus and Mary. Pope Pius IX declared him Patron of the Universal Church in 1870, and Pope Francis called him a “creatively courageous” father whose greatness lay in ordinary, hidden faithfulness."
            ],
            habits: [
                "Acting promptly on what God made clear",
                "Honest daily work with his hands",
                "Protecting those entrusted to him before himself",
                "Silence that listens"
            ],
            virtueIDs: ["virtue.obedience", "virtue.justice", "virtue.diligence", "virtue.chastity"],
            keyWorks: [
                SaintWork(title: "The flight into Egypt", note: "He rose at night and took the child and his mother to safety (Matthew 2:13–15)."),
                SaintWork(title: "Naming Jesus", note: "By giving the name, he took the child as his own in the eyes of the law."),
                SaintWork(title: "The workshop at Nazareth", note: "Where the Son of God learned a trade.")
            ],
            quote: SaintQuote(text: "When Joseph awoke, he did as the angel of the Lord had commanded him.", source: "Matthew 1:24"),
            prayer: SaintPrayer(title: "A prayer to Saint Joseph", text: "Saint Joseph, guardian of the Redeemer and spouse of the Virgin Mary, you listened in the night and rose to act. Watch over my family and my work. Teach me to do what God asks without needing to be seen, and be with me at the hour of my death. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Do one task quietly well", detail: "Finish it fully, and tell no one", category: .service),
            reflection: "What would change if I did today’s work as though it were done in the house at Nazareth?",
            patronage: ["The Universal Church", "Fathers", "Workers", "A happy death"],
            symbolName: "hammer"
        )
    ]

    // MARK: Apostles and Gospel witnesses

    private static let apostles: [SaintProfile] = [
        SaintProfile(
            id: "saint.peter",
            name: "Saint Peter",
            epithet: "The rock who wept",
            lifespan: "d. c. 64",
            place: "Galilee, Jerusalem, Antioch, Rome",
            group: .apostles,
            celebrationIDs: ["sanctoral.chairOfPeter", "sanctoral.peterAndPaul", "sanctoral.dedicationPeterPaul"],
            story: [
                "Simon was a fisherman of Galilee, brought to Jesus by his brother Andrew. Jesus gave him a new name — Cephas, Peter, rock — and, after Peter confessed him as “the Christ, the Son of the living God,” promised: “on this rock I will build my Church.”",
                "Peter was impulsive and brave and frequently wrong. He stepped out of the boat onto the water and began to sink. He rebuked Jesus for speaking of the Cross. He swore he would never deny him, and then denied him three times before the cock crowed — and went out and wept bitterly. After the Resurrection, by the lakeshore, Jesus asked him three times, “Do you love me?” and three times gave him the charge: “Feed my sheep.”",
                "At Pentecost Peter preached and three thousand were baptized. He led the Church in Jerusalem, welcomed the first Gentile convert, Cornelius, and went at last to Rome. There, tradition holds, he was crucified under Nero — upside down, at his own request, judging himself unworthy to die as his Lord had."
            ],
            habits: [
                "Speaking honestly to Jesus, even clumsily",
                "Returning after failure rather than hiding",
                "Strengthening his brothers in faith",
                "Prayer at the set hours — he was going up to pray at noon when the vision of Cornelius came"
            ],
            virtueIDs: ["virtue.faith", "virtue.humility", "virtue.fortitude"],
            keyWorks: [
                SaintWork(title: "The First Letter of Peter", note: "Written to scattered Christians: “Always be ready to give an explanation… for your hope.”"),
                SaintWork(title: "The sermon at Pentecost", note: "The first proclamation of the risen Christ (Acts 2)."),
                SaintWork(title: "The welcome of Cornelius", note: "Opening the Church to the Gentiles (Acts 10).")
            ],
            quote: SaintQuote(text: "Lord, you know everything; you know that I love you.", source: "John 21:17"),
            prayer: SaintPrayer(title: "A prayer with Saint Peter", text: "Saint Peter, you sank and were caught, you denied and were forgiven, you were asked three times and three times you answered. Pray for me when I fail, that I may come back quickly, and for the Pope, your successor, that he may strengthen his brothers. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Begin again", detail: "Name one failure to God and start over today", category: .prayer),
            reflection: "If Jesus asked me today, “Do you love me?”, what would my day so far answer?",
            patronage: ["The Pope", "Fishermen"],
            symbolName: "key"
        ),
        SaintProfile(
            id: "saint.paul",
            name: "Saint Paul",
            epithet: "Apostle to the Gentiles",
            lifespan: "d. c. 64–67",
            place: "Tarsus, Damascus, the Mediterranean, Rome",
            group: .apostles,
            celebrationIDs: ["sanctoral.conversionOfPaul", "sanctoral.peterAndPaul", "sanctoral.dedicationPeterPaul"],
            story: [
                "Saul of Tarsus was a Pharisee, zealous for the law, who approved of the stoning of Stephen and set out for Damascus to arrest followers of Jesus. On the road a light flashed around him and a voice asked, “Saul, Saul, why are you persecuting me?” Blinded, he was led into the city, where a disciple named Ananias laid hands on him; something like scales fell from his eyes, and he was baptized.",
                "The persecutor became the great missionary. Over three long journeys and more, Paul carried the Gospel through Asia Minor and Greece, founding communities in Philippi, Thessalonica, Corinth, and Ephesus. He was beaten, stoned, shipwrecked, imprisoned, and never stopped writing to the churches he loved.",
                "Arrested in Jerusalem, he appealed to Caesar and was taken to Rome. Tradition holds that he was beheaded there under Nero, around the same time as Peter. His letters are the oldest writings of the New Testament."
            ],
            habits: [
                "Working with his hands so as not to burden the churches",
                "Unceasing prayer for the communities he founded, by name",
                "Writing letters of encouragement and correction",
                "Boasting only of his weakness"
            ],
            virtueIDs: ["virtue.charity", "virtue.fortitude", "virtue.perseverance", "virtue.magnanimity"],
            keyWorks: [
                SaintWork(title: "The Letter to the Romans", note: "His fullest account of grace and faith."),
                SaintWork(title: "1 Corinthians 13", note: "The hymn to love: “Love is patient, love is kind.”"),
                SaintWork(title: "The missionary journeys", note: "Recorded by his companion Luke in the Acts of the Apostles.")
            ],
            quote: SaintQuote(text: "I live, no longer I, but Christ lives in me.", source: "Galatians 2:20"),
            prayer: SaintPrayer(title: "A prayer with Saint Paul", text: "Saint Paul, you were knocked from your certainty and given new sight. Pray that I may see where I have been wrong, that I may not be ashamed of the Gospel, and that the love of Christ may urge me on. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Write one letter", detail: "Encourage someone by name, in writing", category: .charity),
            reflection: "What am I zealous for that Christ might be asking me to see differently?",
            patronage: ["Missionaries", "Writers", "Evangelists"],
            symbolName: "envelope"
        ),
        SaintProfile(
            id: "saint.andrew",
            name: "Saint Andrew",
            epithet: "We have found the Messiah",
            lifespan: "d. c. 60",
            place: "Bethsaida, Galilee, Greece",
            group: .apostles,
            celebrationIDs: ["sanctoral.andrew"],
            story: [
                "Andrew was a disciple of John the Baptist. When John pointed to Jesus and said, “Behold, the Lamb of God,” Andrew followed him and stayed with him that day. The first thing he did afterward was find his brother Simon and say, “We have found the Messiah” — and he brought him to Jesus. The Eastern Churches call him the Protoklitos, the First-Called.",
                "In the Gospels Andrew keeps bringing people to Jesus: his brother, the boy with five loaves and two fish, the Greeks who wished to see Jesus. He is never the center of a scene; he is always the one who introduces.",
                "Tradition holds that he preached around the Black Sea and in Greece and was martyred at Patras on an X-shaped cross, which is why that cross bears his name. He is patron of Scotland, Greece, and Russia, and of the Ecumenical Patriarchate of Constantinople."
            ],
            habits: [
                "Bringing others to Jesus rather than to himself",
                "Noticing small resources — five loaves — and offering them",
                "Staying with Jesus to learn where he lived"
            ],
            virtueIDs: ["virtue.charity", "virtue.humility"],
            keyWorks: [
                SaintWork(title: "Bringing Peter to Jesus", note: "John 1:40–42."),
                SaintWork(title: "The boy with the loaves", note: "He noticed what was there and brought it (John 6:8–9).")
            ],
            quote: SaintQuote(text: "We have found the Messiah.", source: "John 1:41"),
            prayer: SaintPrayer(title: "A prayer with Saint Andrew", text: "Saint Andrew, first to follow and first to bring another, pray that I may stay with Jesus long enough to know him, and then go and tell someone. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Make one introduction", detail: "Connect someone with a person who can help them", category: .service),
            reflection: "Who has brought me to Christ, and have I ever thanked them?",
            patronage: ["Scotland", "Greece", "Fishermen"],
            symbolName: "xmark"
        ),
        SaintProfile(
            id: "saint.james",
            name: "Saint James the Greater",
            epithet: "Son of Thunder",
            lifespan: "d. 44",
            place: "Galilee and Jerusalem",
            group: .apostles,
            celebrationIDs: ["sanctoral.james"],
            story: [
                "James, son of Zebedee and brother of John, was mending nets with his father when Jesus called him, and he left the boat at once. With Peter and John he formed the inner circle that saw the raising of Jairus’ daughter, the Transfiguration, and the agony in Gethsemane.",
                "Jesus called the brothers Boanerges, “sons of thunder.” They wanted to call down fire on a Samaritan village that refused them, and their mother asked that they sit at Jesus’ right and left. Jesus asked them, “Can you drink the cup that I drink?” They said they could. James did.",
                "He was the first of the Twelve to be martyred, beheaded by Herod Agrippa I in Jerusalem around the year 44 (Acts 12:2). A strong tradition links him with Spain, and pilgrims have walked the Camino to Santiago de Compostela for more than a thousand years."
            ],
            habits: [
                "Leaving work at once when called",
                "Staying awake — or trying to — beside Jesus in prayer",
                "Learning that ambition must become service"
            ],
            virtueIDs: ["virtue.fortitude", "virtue.meekness"],
            keyWorks: [
                SaintWork(title: "Witness of the Transfiguration", note: "One of three who saw Christ’s glory on the mountain."),
                SaintWork(title: "The first apostolic martyrdom", note: "He drank the cup he had promised to drink."),
                SaintWork(title: "The Way of Saint James", note: "The pilgrimage to Compostela that bears his name.")
            ],
            quote: SaintQuote(text: "“Can you drink the cup that I drink?” They said to him, “We can.”", source: "Mark 10:38–39"),
            prayer: SaintPrayer(title: "A pilgrim’s prayer", text: "Saint James, you left your nets and walked with the Lord to the end. Pray for all who are on the road today, and turn my ambition into service. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Walk and pray", detail: "Fifteen minutes on foot, offered as a pilgrimage", category: .prayer),
            reflection: "Where does my wish to be first need to become a wish to serve?",
            patronage: ["Pilgrims", "Spain"],
            symbolName: "figure.hiking"
        ),
        SaintProfile(
            id: "saint.johnApostle",
            name: "Saint John the Apostle",
            epithet: "The disciple whom Jesus loved",
            lifespan: "d. c. 100",
            place: "Galilee, Jerusalem, Ephesus, Patmos",
            group: .apostles,
            celebrationIDs: ["sanctoral.johnApostle"],
            story: [
                "John was the younger brother of James and, by long tradition, the “disciple whom Jesus loved” of the Fourth Gospel. At the Last Supper he reclined close to Jesus’ chest. Of the Twelve, he alone is recorded at the foot of the Cross, where Jesus entrusted his mother to him: “Behold, your mother.” And from that hour he took her into his home.",
                "On Easter morning he outran Peter to the tomb, looked in, “and saw and believed.” Later, fishing with the others, he was the first to recognize the figure on the shore: “It is the Lord.”",
                "Tradition holds that he lived long, cared for Mary, led the church at Ephesus, and was exiled to the island of Patmos. The Gospel of John, three letters, and the Book of Revelation are attributed to him. In old age, it is said, he would only repeat: “Little children, love one another.”"
            ],
            habits: [
                "Staying close — at the table, at the Cross",
                "Contemplating before explaining",
                "Caring for Mary as his own mother"
            ],
            virtueIDs: ["virtue.charity", "virtue.faith", "virtue.perseverance"],
            keyWorks: [
                SaintWork(title: "The Gospel of John", note: "“In the beginning was the Word.”"),
                SaintWork(title: "The First Letter of John", note: "“God is love.”"),
                SaintWork(title: "The Book of Revelation", note: "Attributed to John of Patmos by long tradition.")
            ],
            quote: SaintQuote(text: "God is love, and whoever remains in love remains in God and God in him.", source: "1 John 4:16"),
            prayer: SaintPrayer(title: "A prayer with Saint John", text: "Saint John, beloved disciple, you stayed when the others fled. Pray that I may rest close to the heart of Christ and stand by those who suffer. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Stay with someone", detail: "Be present to a person who is suffering", category: .charity),
            reflection: "Do I know myself as someone Jesus loves — not only as someone who tries to love him?",
            patronage: ["Writers", "Friendship", "Theologians"],
            symbolName: "bird"
        ),
        SaintProfile(
            id: "saint.thomas",
            name: "Saint Thomas the Apostle",
            epithet: "My Lord and my God",
            lifespan: "d. c. 72",
            place: "Galilee, Jerusalem, India",
            group: .apostles,
            celebrationIDs: ["sanctoral.thomas"],
            story: [
                "Thomas, called Didymus, the Twin, is remembered for his doubt, but the Gospel first shows his courage: when Jesus decided to return to Judea, where he had nearly been stoned, Thomas said, “Let us also go to die with him.” At the Last Supper it was Thomas who asked, “Master, we do not know where you are going; how can we know the way?” — and received the answer, “I am the way and the truth and the life.”",
                "He was absent when the risen Jesus first appeared to the disciples, and refused to believe without touching the wounds. A week later Jesus came again and invited him to do just that. Thomas made the highest confession of faith in the Gospels: “My Lord and my God!”",
                "Strong tradition, kept above all by the Saint Thomas Christians of Kerala, holds that he carried the Gospel to India and was martyred near Chennai."
            ],
            habits: [
                "Asking the question others were afraid to ask",
                "Bringing doubt into the community rather than walking away",
                "Following into danger"
            ],
            virtueIDs: ["virtue.faith", "virtue.truthfulness", "virtue.fortitude"],
            keyWorks: [
                SaintWork(title: "The confession “My Lord and my God”", note: "John 20:28."),
                SaintWork(title: "The Church in India", note: "The Saint Thomas Christians trace their faith to him.")
            ],
            quote: SaintQuote(text: "My Lord and my God!", source: "John 20:28"),
            prayer: SaintPrayer(title: "A prayer in doubt", text: "Saint Thomas, you said aloud what you could not yet believe, and stayed. Pray for me in my questions, that I may bring them to the Lord and not away from him. My Lord and my God. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Bring one question", detail: "Take a doubt to Scripture or a trusted person", category: .learning),
            reflection: "What question about faith have I been carrying alone?",
            patronage: ["India", "Architects", "Those who doubt"],
            symbolName: "hand.raised"
        ),
        SaintProfile(
            id: "saint.matthew",
            name: "Saint Matthew",
            epithet: "He got up and followed him",
            lifespan: "First century",
            place: "Capernaum",
            group: .apostles,
            celebrationIDs: ["sanctoral.matthew"],
            story: [
                "Matthew, also called Levi, collected taxes at Capernaum for the Roman-backed authorities — a trade that made him rich and despised. Jesus passed his booth and said two words: “Follow me.” And he got up and followed him.",
                "That evening Matthew gave a banquet at his house for Jesus and for many tax collectors and sinners. When the Pharisees objected, Jesus answered: “Those who are well do not need a physician, but the sick do. I did not come to call the righteous but sinners.”",
                "The first Gospel is attributed to him. It is the Gospel of the Sermon on the Mount and of the last judgment in Matthew 25. Tradition differs on where he preached and died. Caravaggio’s Calling of Saint Matthew, in Rome, captures the moment of being chosen."
            ],
            habits: [
                "Prompt response to a call",
                "Hospitality to those others avoided",
                "Careful recording of what Jesus taught"
            ],
            virtueIDs: ["virtue.obedience", "virtue.generosity", "virtue.justice"],
            keyWorks: [
                SaintWork(title: "The Gospel according to Matthew", note: "Including the Beatitudes and the Our Father."),
                SaintWork(title: "The banquet at his house", note: "Where Jesus ate with sinners (Matthew 9:10–13).")
            ],
            quote: SaintQuote(text: "Jesus said to him, “Follow me.” And he got up and followed him.", source: "Matthew 9:9"),
            prayer: SaintPrayer(title: "A prayer with Saint Matthew", text: "Saint Matthew, you left your counting-table when he called. Pray that I may hold money loosely, answer promptly, and welcome those others keep away. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Invite someone to the table", detail: "Share a meal with someone often left out", category: .charity),
            reflection: "What would I have to get up from to follow more freely?",
            patronage: ["Accountants", "Bankers", "Tax collectors"],
            symbolName: "banknote"
        ),
        SaintProfile(
            id: "saint.mark",
            name: "Saint Mark",
            epithet: "The beginning of the Gospel",
            lifespan: "First century",
            place: "Jerusalem, Rome, Alexandria",
            group: .apostles,
            celebrationIDs: ["sanctoral.mark"],
            story: [
                "Mark is usually identified with the John Mark of Acts, whose mother’s house in Jerusalem was a gathering place for the first disciples. He set out with Paul and his cousin Barnabas on their first missionary journey but turned back partway, and Paul refused to take him the second time.",
                "The story did not end there. Years later Paul wrote from prison asking for Mark, “for he is helpful to me in the ministry,” and Peter called him “my son.” Early tradition, from Papias in the second century, says Mark wrote down Peter’s preaching in Rome — the Gospel that bears his name, the shortest and probably the earliest.",
                "Tradition makes him the founder of the Church in Alexandria and a martyr there. His relics were taken to Venice in the ninth century, and the winged lion, his symbol, became the city’s."
            ],
            habits: [
                "Faithful service in a supporting role",
                "Accepting correction and coming back",
                "Telling the story plainly and urgently"
            ],
            virtueIDs: ["virtue.perseverance", "virtue.humility", "virtue.diligence"],
            keyWorks: [
                SaintWork(title: "The Gospel according to Mark", note: "Sixteen chapters, read straight through in under two hours."),
                SaintWork(title: "The Church of Alexandria", note: "Tradition names him its first bishop.")
            ],
            quote: SaintQuote(text: "The beginning of the gospel of Jesus Christ the Son of God.", source: "Mark 1:1"),
            prayer: SaintPrayer(title: "A prayer with Saint Mark", text: "Saint Mark, you turned back once and were welcomed again. Pray for all who have failed at a first attempt, and help me to tell the Gospel simply. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Read a chapter of Mark", detail: "Straight through, in one sitting", category: .scripture),
            reflection: "Is there someone I have written off after one failure?",
            patronage: ["Venice", "Notaries", "Egypt"],
            symbolName: "text.book.closed"
        ),
        SaintProfile(
            id: "saint.luke",
            name: "Saint Luke",
            epithet: "The beloved physician",
            lifespan: "First century",
            place: "Antioch and the journeys of Paul",
            group: .apostles,
            celebrationIDs: ["sanctoral.luke"],
            story: [
                "Luke was a Gentile, by tradition from Antioch, and Paul calls him “the beloved physician.” He travelled with Paul — the “we” passages of Acts are his — and stayed with him to the end: “Luke is the only one with me.”",
                "He is the author of the Gospel that bears his name and of its sequel, the Acts of the Apostles, together more than a quarter of the New Testament. He tells us he investigated everything carefully from the beginning. Only Luke gives us the Annunciation, the Visitation, the Magnificat, the shepherds, the Good Samaritan, the prodigal son, and the road to Emmaus.",
                "His Gospel is the Gospel of mercy, of the poor, of women, and of prayer. A later tradition says he painted the first icon of the Virgin Mary; whether or not he did, no one painted her in words as he did."
            ],
            habits: [
                "Careful investigation before writing",
                "Faithful companionship in another’s mission",
                "Attention to those on the margins"
            ],
            virtueIDs: ["virtue.mercy", "virtue.studiousness", "virtue.perseverance"],
            keyWorks: [
                SaintWork(title: "The Gospel according to Luke", note: "The parables of mercy (Luke 15)."),
                SaintWork(title: "The Acts of the Apostles", note: "From the Ascension to Paul in Rome.")
            ],
            quote: SaintQuote(text: "The Son of Man has come to seek and to save what was lost.", source: "Luke 19:10"),
            prayer: SaintPrayer(title: "A prayer with Saint Luke", text: "Saint Luke, physician and evangelist, pray for all who care for the sick, and help me to see the lost and the poor as the Lord sees them. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Care for someone unwell", detail: "A call, a meal, or an errand", category: .charity),
            reflection: "Whom would Luke have noticed in my day that I walked past?",
            patronage: ["Physicians", "Artists", "Surgeons"],
            symbolName: "cross.case"
        ),
        SaintProfile(
            id: "saint.johnBaptist",
            name: "Saint John the Baptist",
            epithet: "He must increase",
            lifespan: "d. c. 30",
            place: "The Judean wilderness and the Jordan",
            group: .apostles,
            celebrationIDs: ["sanctoral.birthOfJohnBaptist", "sanctoral.passionOfJohnBaptist"],
            story: [
                "John was the son of the priest Zechariah and of Elizabeth, Mary’s kinswoman, born to them in old age. He leapt in his mother’s womb when Mary, carrying Jesus, came to visit. The Church celebrates his birth as a solemnity — one of only three births it keeps, with Christ’s and Mary’s.",
                "He lived in the desert, clothed in camel’s hair, eating locusts and wild honey, and preached a baptism of repentance at the Jordan. Crowds came. When Jesus came, John tried to refuse — “I need to be baptized by you” — and then baptized him, and pointed his own disciples to him: “Behold, the Lamb of God.”",
                "He told Herod Antipas that it was unlawful to have his brother’s wife, and was imprisoned and beheaded for it. Jesus said that among those born of women no one was greater than John."
            ],
            habits: [
                "Simplicity of food and dress",
                "Pointing away from himself",
                "Speaking the truth to the powerful"
            ],
            virtueIDs: ["virtue.humility", "virtue.temperance", "virtue.truthfulness", "virtue.fortitude"],
            keyWorks: [
                SaintWork(title: "The baptism of Jesus", note: "At the Jordan, where the Spirit descended (Matthew 3)."),
                SaintWork(title: "“Behold, the Lamb of God”", note: "Words still spoken at every Mass before Communion.")
            ],
            quote: SaintQuote(text: "He must increase; I must decrease.", source: "John 3:30"),
            prayer: SaintPrayer(title: "A prayer with Saint John the Baptist", text: "Saint John, voice in the wilderness, prepare a way in me for the Lord. Help me to point to him and not to myself, and give me courage to speak the truth. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Give the credit away", detail: "Point to someone else’s good work today", category: .charity),
            reflection: "Where do I need to decrease so that Christ can increase?",
            patronage: ["Baptism", "Prophets"],
            symbolName: "drop"
        ),
        SaintProfile(
            id: "saint.maryMagdalene",
            name: "Saint Mary Magdalene",
            epithet: "Apostle to the Apostles",
            lifespan: "First century",
            place: "Magdala, Galilee, Jerusalem",
            group: .apostles,
            celebrationIDs: ["sanctoral.maryMagdalene"],
            story: [
                "Mary of Magdala, on the Sea of Galilee, was healed by Jesus — Luke says seven demons had gone out of her — and became one of the women who followed him and provided for the disciples out of their own means.",
                "When the men fled, she stayed at the Cross. On the first day of the week she came to the tomb while it was still dark and found it empty. Weeping, she did not recognize the risen Jesus until he spoke her name: “Mary.” He sent her to tell the others, and she went and announced, “I have seen the Lord.”",
                "For that reason the early Church called her the apostle to the apostles, and in 2016 Pope Francis raised her memorial to a feast. Western tradition long identified her with the sinful woman of Luke 7 and with Mary of Bethany; the Gospels themselves do not say so."
            ],
            habits: [
                "Generous support of the mission from her own means",
                "Faithfulness when others had left",
                "Seeking the Lord even in grief"
            ],
            virtueIDs: ["virtue.charity", "virtue.perseverance", "virtue.hope"],
            keyWorks: [
                SaintWork(title: "The first witness of the Resurrection", note: "John 20:11–18."),
                SaintWork(title: "Support of the disciples", note: "Luke 8:1–3.")
            ],
            quote: SaintQuote(text: "I have seen the Lord.", source: "John 20:18"),
            prayer: SaintPrayer(title: "A prayer with Saint Mary Magdalene", text: "Saint Mary Magdalene, you stayed at the Cross and came early to the tomb. Pray that I may hear the Lord call me by name, and run to tell others. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Stay when it is hard", detail: "Keep a commitment someone else has dropped", category: .service),
            reflection: "Have I heard the Lord speak my name, or only spoken his?",
            patronage: ["Converts", "Women", "Perfumers"],
            symbolName: "sunrise"
        )
    ]

    // MARK: Martyrs

    private static let martyrs: [SaintProfile] = [
        SaintProfile(
            id: "saint.stephen",
            name: "Saint Stephen",
            epithet: "The first martyr",
            lifespan: "d. c. 34",
            place: "Jerusalem",
            group: .martyrs,
            celebrationIDs: ["sanctoral.stephen"],
            story: [
                "When the Greek-speaking widows of the Jerusalem church were being neglected in the daily distribution of food, the Apostles chose seven men “full of the Spirit and wisdom” to serve them. Stephen was the first named — one of the Church’s first deacons.",
                "He also preached, and with such power that his opponents could not answer him. Brought before the Sanhedrin, he gave a long account of Israel’s history ending in Christ, and then, looking up, said he saw the heavens opened and the Son of Man standing at God’s right hand.",
                "They dragged him out and stoned him. A young man named Saul kept their cloaks. Stephen died praying, as Jesus had, for those who killed him: “Lord, do not hold this sin against them.” The Church keeps his feast the day after Christmas: the birth of Christ and the first birth into heaven for him."
            ],
            habits: [
                "Practical service at the tables of the poor",
                "Knowing Scripture well enough to tell its whole story",
                "Praying for enemies"
            ],
            virtueIDs: ["virtue.fortitude", "virtue.charity", "virtue.mercy"],
            keyWorks: [
                SaintWork(title: "The service of the widows", note: "Acts 6:1–6."),
                SaintWork(title: "His speech before the Sanhedrin", note: "Acts 7.")
            ],
            quote: SaintQuote(text: "Lord, do not hold this sin against them.", source: "Acts 7:60"),
            prayer: SaintPrayer(title: "A prayer with Saint Stephen", text: "Saint Stephen, deacon and martyr, you served at table and died forgiving. Pray for deacons and for all who serve the poor, and give me a heart that forgives. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Pray for someone who hurt you", detail: "By name, and wish them good", category: .prayer),
            reflection: "Is there someone I have not yet forgiven, and could I pray for them tonight?",
            patronage: ["Deacons", "Stonemasons"],
            symbolName: "circle.hexagongrid"
        ),
        SaintProfile(
            id: "saint.holyInnocents",
            name: "The Holy Innocents",
            epithet: "Rachel weeping for her children",
            lifespan: "c. 4 BC",
            place: "Bethlehem",
            group: .martyrs,
            celebrationIDs: ["sanctoral.holyInnocents"],
            story: [
                "When the Magi did not return to tell him where the newborn king could be found, Herod ordered the killing of all the boys in and around Bethlehem two years old and under. Joseph, warned in a dream, had already taken Jesus and Mary into Egypt.",
                "Matthew sees in the massacre the fulfillment of Jeremiah’s lament: “Rachel weeping for her children, and she would not be consoled.” The children did not know Christ, and could not choose him, yet the Church has honored them as martyrs since the earliest centuries, for they died in his place.",
                "Their feast falls within the Christmas octave as a reminder that the coming of Christ did not end the world’s violence against the small. It is a day to pray for children who suffer and for parents who grieve."
            ],
            habits: [
                "The Church remembers them in her prayer every year, within Christmas joy"
            ],
            virtueIDs: ["virtue.hope", "virtue.mercy"],
            keyWorks: [
                SaintWork(title: "Their witness", note: "Matthew 2:16–18.")
            ],
            quote: SaintQuote(text: "Rachel weeping for her children, and she would not be consoled, since they were no more.", source: "Matthew 2:18"),
            prayer: SaintPrayer(title: "A prayer for children", text: "Holy Innocents, who died in the place of Christ, pray for every child who is endangered, abandoned, or unborn, and for every parent who grieves. Lord, console them. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Protect a child", detail: "Support a family, a school, or a pregnancy center", category: .charity),
            reflection: "Which children in my world are most vulnerable, and what can I do for one of them?",
            patronage: ["Children", "Babies", "The unborn"],
            symbolName: "heart"
        ),
        SaintProfile(
            id: "saint.agnes",
            name: "Saint Agnes",
            epithet: "The lamb who would not be moved",
            lifespan: "d. c. 304",
            place: "Rome",
            group: .martyrs,
            celebrationIDs: ["sanctoral.agnes"],
            story: [
                "Agnes was a girl of perhaps twelve or thirteen, of a Roman family, during the persecution under Diocletian. Tradition says she refused the suitors who sought her because she had already given herself to Christ, and that one of them denounced her as a Christian.",
                "Threatened, mocked, and exposed, she would not offer incense to the gods. Saint Ambrose, writing within a century of her death, marveled that one too young to be a witness in court could be a witness to Christ. She was put to death, probably by the sword.",
                "Her name is in the Roman Canon of the Mass. On her feast two lambs are blessed in Rome, and their wool is woven into the pallium, the stole the Pope gives to new archbishops — so the youngest of martyrs is woven into the government of the Church."
            ],
            habits: [
                "A clear, early, and complete gift of herself to Christ",
                "Steadiness under pressure from those older and stronger"
            ],
            virtueIDs: ["virtue.chastity", "virtue.fortitude", "virtue.faith"],
            keyWorks: [
                SaintWork(title: "Her witness, praised by Saint Ambrose", note: "In his treatise On Virgins."),
                SaintWork(title: "The pallium", note: "Woven from lambs blessed on her feast.")
            ],
            quote: SaintQuote(text: "A new kind of martyrdom! Too young to be punished, yet old enough for a martyr’s crown.", source: "Saint Ambrose, On Virgins, of Agnes"),
            prayer: SaintPrayer(title: "A prayer with Saint Agnes", text: "Saint Agnes, young and unafraid, pray for every young person under pressure to give up what they love most. Make me steady in what I have promised to Christ. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Stand firm once", detail: "Say no to one thing you know is wrong", category: .temperance),
            reflection: "What pressure am I under to give up what I know is good?",
            patronage: ["Young girls", "Purity", "Engaged couples"],
            symbolName: "heart.circle"
        ),
        SaintProfile(
            id: "saint.cecilia",
            name: "Saint Cecilia",
            epithet: "Singing in her heart to God",
            lifespan: "d. c. 230",
            place: "Rome",
            group: .martyrs,
            celebrationIDs: ["sanctoral.cecilia"],
            story: [
                "Cecilia was a Roman martyr of the early centuries whose name is in the Roman Canon of the Mass. Much of her story comes from a fifth-century account that mixes memory with legend, but her cult is ancient and her church in Trastevere stands where her house is said to have been.",
                "According to that account, she was a noblewoman who had consecrated herself to God and was married against her will to a young man named Valerian. She told him of her vow and of the angel who guarded her, and he and his brother Tiburtius were converted and later martyred.",
                "The account says that on her wedding day, while the instruments played, Cecilia sang in her heart to God alone — which is why she became the patron of music and musicians. She was martyred for burying the Christian dead and for refusing to sacrifice to the gods."
            ],
            habits: [
                "Interior prayer amid noise and celebration",
                "Drawing others to faith by her own conviction",
                "Burying the dead — a work of mercy"
            ],
            virtueIDs: ["virtue.religion", "virtue.chastity", "virtue.fortitude"],
            keyWorks: [
                SaintWork(title: "The conversion of Valerian and Tiburtius", note: "As her early account tells it."),
                SaintWork(title: "Santa Cecilia in Trastevere", note: "The Roman basilica on the site of her house.")
            ],
            quote: nil,
            prayer: SaintPrayer(title: "A prayer with Saint Cecilia", text: "Saint Cecilia, you sang to God in your heart while the world made its own music. Pray for all who make music for the liturgy, and keep my heart turned to God in the noise. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Pray with music", detail: "Listen to one sacred piece, attentively", category: .prayer),
            reflection: "What song is my heart singing beneath the noise of today?",
            patronage: ["Musicians", "Singers", "Composers"],
            symbolName: "music.note"
        ),
        SaintProfile(
            id: "saint.maximilianKolbe",
            name: "Saint Maximilian Kolbe",
            epithet: "A life for a life",
            lifespan: "1894–1941",
            place: "Poland, Japan, Auschwitz",
            group: .martyrs,
            celebrationIDs: ["sanctoral.maximilianKolbe"],
            story: [
                "Raymond Kolbe was born in Poland in 1894 and became a Conventual Franciscan, taking the name Maximilian. As a student in Rome he founded the Militia Immaculatae, a movement of total consecration to Christ through Mary. Back in Poland he built Niepokalanów, the City of the Immaculate — a friary of hundreds of friars that printed Catholic newspapers and magazines by the hundred thousand. He also founded a mission in Nagasaki, Japan.",
                "During the Nazi occupation the friary sheltered refugees, among them many Jews. Kolbe was arrested in February 1941 and sent to Auschwitz as prisoner 16670.",
                "That summer a prisoner escaped, and the commandant chose ten men to starve to death in reprisal. One of them, Franciszek Gajowniczek, cried out for his wife and children. Kolbe stepped forward and asked to take his place. In the starvation bunker he led the others in prayer and hymns. After two weeks he was the last alive and was killed by lethal injection on 14 August 1941. Gajowniczek survived the war and was present when John Paul II canonized Kolbe as a martyr of charity in 1982."
            ],
            habits: [
                "Consecration of every work to Christ through Mary",
                "Using the newest means — printing, radio — to spread the Gospel",
                "Hearing confessions and comforting others even in the camp"
            ],
            virtueIDs: ["virtue.charity", "virtue.fortitude", "virtue.generosity"],
            keyWorks: [
                SaintWork(title: "The Militia Immaculatae", note: "Founded in Rome in 1917."),
                SaintWork(title: "Niepokalanów", note: "The friary and press near Warsaw."),
                SaintWork(title: "The exchange at Auschwitz", note: "His life for Franciszek Gajowniczek’s.")
            ],
            quote: SaintQuote(text: "Hatred is not a creative force. Only love is creative.", source: "Attributed, from his time in Auschwitz"),
            prayer: SaintPrayer(title: "A prayer with Saint Maximilian", text: "Saint Maximilian, you stepped forward when no one else could. Pray for all who suffer in prisons and camps, and give me the courage to make one generous choice for another. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "One generous choice", detail: "Make it for someone else, and tell no one", category: .charity),
            reflection: "What made generosity difficult today, and what made it possible?",
            patronage: ["Prisoners", "Families", "Journalists", "Those struggling with addiction"],
            symbolName: "person.2.wave.2"
        )
    ]

    // MARK: Doctors of the Church

    private static let doctors: [SaintProfile] = [
        SaintProfile(
            id: "saint.basilGregory",
            name: "Saints Basil the Great and Gregory Nazianzen",
            epithet: "Friends in the truth",
            lifespan: "c. 329–379 and c. 329–390",
            place: "Cappadocia, Athens, Constantinople",
            group: .doctors,
            celebrationIDs: ["sanctoral.basilGregory"],
            story: [
                "Basil and Gregory met as students in Athens and became lifelong friends. Gregory later wrote that they knew only two streets: the one to the church and the one to their teachers. Both were drawn to monastic life and spent time together in prayer and study at Basil’s retreat in Pontus.",
                "Basil became bishop of Caesarea in Cappadocia. He organized monastic life with rules still followed in the East, defended the divinity of the Holy Spirit against the Arians, and built the Basiliad, a complex of hospital, hospice, and poorhouse outside the city — one of the first of its kind.",
                "Gregory was a poet and theologian of great delicacy who preferred solitude, yet he was made bishop of Constantinople and presided for a time at the Council of 381. His five Theological Orations earned him the title “the Theologian.” They are honored together because together they defended the faith in the Trinity that the Church confesses in the Creed."
            ],
            habits: [
                "Shared study and prayer in friendship",
                "A rule of life balancing prayer and work",
                "Direct service of the poor and the sick"
            ],
            virtueIDs: ["virtue.studiousness", "virtue.charity", "virtue.faith"],
            keyWorks: [
                SaintWork(title: "On the Holy Spirit", note: "Basil’s defense of the Spirit’s divinity."),
                SaintWork(title: "The Basiliad", note: "Basil’s hospital and poorhouse at Caesarea."),
                SaintWork(title: "The Theological Orations", note: "Gregory’s five sermons on the Trinity.")
            ],
            quote: SaintQuote(text: "The bread you store up belongs to the hungry; the coat that hangs unused in your closet belongs to the one who needs it.", source: "Attributed to Saint Basil, from his homilies on wealth"),
            prayer: SaintPrayer(title: "A prayer with Saints Basil and Gregory", text: "Saints Basil and Gregory, friends in Christ, pray for my friendships, that they may lead to God. Give me love for the truth and open hands toward the poor. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Give from the closet", detail: "One good coat or garment to someone who needs it", category: .charity),
            reflection: "Which of my friendships helps me toward God, and have I told that friend?",
            patronage: ["Hospital administrators", "Monks", "Poets"],
            symbolName: "person.2"
        ),
        SaintProfile(
            id: "saint.augustine",
            name: "Saint Augustine of Hippo",
            epithet: "Restless until it rests in you",
            lifespan: "354–430",
            place: "Thagaste, Carthage, Milan, Hippo",
            group: .doctors,
            celebrationIDs: ["sanctoral.augustine"],
            story: [
                "Augustine was born in North Africa to a pagan father and a Christian mother, Monica, who prayed for him for years. Brilliant and ambitious, he became a teacher of rhetoric, lived for years with a woman to whom he was not married, had a son, and searched for truth through Manichaeism and philosophy.",
                "In Milan he heard the bishop Ambrose preach and began to see Scripture differently. In a garden, torn by his inability to change, he heard a child’s voice chanting “Take up and read,” opened Paul’s Letter to the Romans, and read: “Put on the Lord Jesus Christ.” He was baptized by Ambrose at the Easter Vigil of 387.",
                "He returned to Africa, formed a community, and was made bishop of Hippo, where he served for more than thirty years — preaching, judging disputes, and writing more than almost anyone in antiquity. He died as the Vandals besieged the city. His Confessions, written as a prayer to God, remain one of the great books of the world."
            ],
            habits: [
                "Praying his own life back to God in honest words",
                "Common life with his clergy",
                "Preaching daily, plainly, to ordinary people",
                "Writing as a way of seeking"
            ],
            virtueIDs: ["virtue.humility", "virtue.charity", "virtue.studiousness", "virtue.truthfulness"],
            keyWorks: [
                SaintWork(title: "The Confessions", note: "His life told as a prayer."),
                SaintWork(title: "The City of God", note: "History seen as two loves building two cities."),
                SaintWork(title: "The Rule of Saint Augustine", note: "Still followed by many religious communities.")
            ],
            quote: SaintQuote(text: "You have made us for yourself, O Lord, and our heart is restless until it rests in you.", source: "Confessions, Book I"),
            prayer: SaintPrayer(title: "Late have I loved you", text: "Late have I loved you, O Beauty ever ancient, ever new, late have I loved you! You were within me, and I was outside, and there I searched for you. You called, you shouted, and you broke through my deafness. You breathed your fragrance on me, and I drew in breath and now I pant for you. I tasted you, and now I hunger and thirst for more. You touched me, and I burned for your peace.", provenance: .ownWords),
            practice: SuggestedPractice(title: "Pray your own story", detail: "Tell God honestly about one chapter of your life", category: .prayer),
            reflection: "What is my heart restless for today, and is it the thing that can give it rest?",
            patronage: ["Theologians", "Printers", "Those seeking God"],
            symbolName: "heart.text.square"
        ),
        SaintProfile(
            id: "saint.thomasAquinas",
            name: "Saint Thomas Aquinas",
            epithet: "Nothing but you, Lord",
            lifespan: "1225–1274",
            place: "Roccasecca, Naples, Paris, Cologne",
            group: .doctors,
            celebrationIDs: ["sanctoral.thomasAquinas"],
            story: [
                "Thomas was born into a noble family near Aquino and sent as a boy to the abbey of Monte Cassino. When he chose instead to join the new Order of Preachers, his family kidnapped him and held him for about a year. He would not be moved, and they let him go.",
                "He studied under Saint Albert the Great, who, when classmates called the large, quiet Thomas “the dumb ox,” replied that his bellowing would one day be heard throughout the world. He taught in Paris and in Italy and wrote an enormous body of work, above all the Summa Theologiae, which seeks to show how faith and reason belong together.",
                "Asked by the Pope, he composed the Mass and Office for the new feast of Corpus Christi, including the hymns still sung at Benediction. Near the end of his life, after an experience at Mass, he stopped writing, saying that all he had written seemed like straw compared with what he had seen. He died on the way to the Council of Lyons."
            ],
            habits: [
                "Prayer before every period of study",
                "Resting his head against the tabernacle when a question would not yield",
                "Dictating to several secretaries at once",
                "Gentleness in disagreement — he stated opponents’ arguments at their strongest"
            ],
            virtueIDs: ["virtue.studiousness", "virtue.humility", "virtue.chastity", "virtue.prudence"],
            keyWorks: [
                SaintWork(title: "Summa Theologiae", note: "The source Andemos’s virtue notes cite as “ST”."),
                SaintWork(title: "Summa contra Gentiles", note: "Faith explained to those who do not share it."),
                SaintWork(title: "Pange Lingua and Tantum Ergo", note: "His Eucharistic hymns for Corpus Christi.")
            ],
            quote: SaintQuote(text: "Nothing but you, Lord.", source: "His reported reply when Christ asked what reward he desired"),
            prayer: SaintPrayer(title: "A prayer before study", text: "Grant me, O Lord my God, a mind to know you, a heart to seek you, wisdom to find you, conduct pleasing to you, faithful perseverance in waiting for you, and a hope of finally embracing you. Amen.", provenance: .attributed),
            practice: SuggestedPractice(title: "Pray before you study or work", detail: "One sentence asking for light", category: .learning),
            reflection: "What do I most want from God — his gifts, or him?",
            patronage: ["Students", "Universities", "Philosophers"],
            symbolName: "graduationcap"
        ),
        SaintProfile(
            id: "saint.catherineOfSiena",
            name: "Saint Catherine of Siena",
            epithet: "Set the world on fire",
            lifespan: "1347–1380",
            place: "Siena, Avignon, Rome",
            group: .doctors,
            celebrationIDs: ["sanctoral.catherineOfSiena"],
            story: [
                "Catherine was the twenty-fourth child of a dyer in Siena. Against her family’s wishes she refused marriage and became a lay Dominican, living at home in prayer and silence for three years before going out to nurse the sick and serve the poor during plague.",
                "She never learned to write until late, but she dictated hundreds of letters to popes, kings, mercenaries, and ordinary people, urging peace and reform. In 1376 she travelled to Avignon and urged Pope Gregory XI to return the papacy to Rome, which he did.",
                "Her Dialogue, dictated in ecstasy, is a conversation between the soul and God. She died in Rome at thirty-three, worn out by labor for the Church during the Great Schism. Paul VI declared her a Doctor of the Church in 1970, among the first women so named."
            ],
            habits: [
                "Making an “inner cell” of self-knowledge wherever she was",
                "Candid speech to the powerful, offered with love",
                "Nursing the sick no one else would touch",
                "Frequent reception of Communion at a time when that was rare"
            ],
            virtueIDs: ["virtue.charity", "virtue.truthfulness", "virtue.fortitude", "virtue.humility"],
            keyWorks: [
                SaintWork(title: "The Dialogue", note: "The soul’s conversation with God."),
                SaintWork(title: "Her letters", note: "Nearly four hundred survive."),
                SaintWork(title: "The return of the papacy to Rome", note: "1377.")
            ],
            quote: SaintQuote(text: "Be who God meant you to be and you will set fire to the world.", source: "Attributed, from her letters"),
            prayer: SaintPrayer(title: "A prayer with Saint Catherine", text: "Saint Catherine, you spoke truth to popes and nursed the dying. Pray for the Church in every time of division, and give me courage to say what is true, with love. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Say the true thing kindly", detail: "One honest word you have been avoiding", category: .charity),
            reflection: "Where am I being asked to become more fully who God made me?",
            patronage: ["Italy", "Europe", "Nurses", "Against fire"],
            symbolName: "flame"
        ),
        SaintProfile(
            id: "saint.anthonyOfPadua",
            name: "Saint Anthony of Padua",
            epithet: "The hammer of the heretics, and the finder of what is lost",
            lifespan: "1195–1231",
            place: "Lisbon, Morocco, Italy, Padua",
            group: .doctors,
            celebrationIDs: ["sanctoral.anthonyOfPadua"],
            story: [
                "Born Fernando in Lisbon, he became an Augustinian canon and a keen student of Scripture. When the relics of five Franciscan friars martyred in Morocco were brought through Portugal, he was so moved that he joined the Franciscans, took the name Anthony, and sailed for Morocco to be a martyr himself.",
                "He fell ill and was sent home, but storms drove his ship to Sicily. He lived in obscurity in a hermitage until, at an ordination, he was told without warning to preach — and astonished everyone. Saint Francis himself asked him to teach theology to the friars.",
                "He preached across Italy and southern France with such force that crowds filled the piazzas, and he spent his last years in Padua, defending the poor against usurers. He died at thirty-six and was canonized within a year. Pius XII named him a Doctor of the Church."
            ],
            habits: [
                "Deep, memorized knowledge of Scripture",
                "Preaching to whoever would listen",
                "Defending debtors and the poor"
            ],
            virtueIDs: ["virtue.humility", "virtue.charity", "virtue.studiousness"],
            keyWorks: [
                SaintWork(title: "His Sermons", note: "Written for preachers, rich in Scripture."),
                SaintWork(title: "Saint Anthony’s Bread", note: "Alms for the poor given in his name.")
            ],
            quote: SaintQuote(text: "Actions speak louder than words; let your words teach and your actions speak.", source: "Attributed, from his sermons"),
            prayer: SaintPrayer(title: "A prayer with Saint Anthony", text: "Saint Anthony, you were hidden until you were needed, and you gave your preaching to the poor. Help me find what I have lost — above all the love I had at first — and teach me to give bread to the hungry. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Saint Anthony’s Bread", detail: "Give alms for food to someone in need", category: .charity),
            reflection: "What have I lost — a habit of prayer, a friendship — that I could ask God to help me find?",
            patronage: ["Lost things", "The poor", "Portugal"],
            symbolName: "magnifyingglass"
        ),
        SaintProfile(
            id: "saint.thereseOfLisieux",
            name: "Saint Thérèse of Lisieux",
            epithet: "The Little Way",
            lifespan: "1873–1897",
            place: "Alençon and Lisieux, France",
            group: .doctors,
            celebrationIDs: ["sanctoral.thereseOfLisieux"],
            story: [
                "Thérèse Martin was the youngest of five surviving daughters of Louis and Zélie Martin, both now canonized. Her mother died when she was four. She was a sensitive child, given to tears, until a Christmas Eve at fourteen when, she said, Jesus changed her heart in an instant.",
                "She longed to enter the Carmel at Lisieux, where two of her sisters already were, and at fifteen, after appealing to the bishop and even to the Pope, she was admitted. There she lived nine hidden years of ordinary convent life — laundry, sacristy, community quarrels — and discovered what she called her “little way”: not great deeds, but small acts done with great love, trusting God as a child trusts a father.",
                "She died of tuberculosis at twenty-four, after a long darkness of faith. Her autobiography, Story of a Soul, became one of the most widely read spiritual books of the modern age. She was named co-patron of the missions in 1927 and a Doctor of the Church in 1997."
            ],
            habits: [
                "Offering small sacrifices no one noticed",
                "Smiling at the sister she found most difficult",
                "Praying for one particular sinner, and for missionaries by name",
                "Trusting God in darkness"
            ],
            virtueIDs: ["virtue.humility", "virtue.charity", "virtue.hope", "virtue.patience"],
            keyWorks: [
                SaintWork(title: "Story of a Soul", note: "Written under obedience; published after her death."),
                SaintWork(title: "The Little Way", note: "Holiness through small acts of love and trust.")
            ],
            quote: SaintQuote(text: "My vocation is love!", source: "Story of a Soul, Manuscript B"),
            prayer: SaintPrayer(title: "A prayer with Saint Thérèse", text: "Saint Thérèse, little flower of Jesus, you found heaven in small things done with love. Pray that I may not wait for great opportunities, but love well in the one in front of me. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "One small act of love", detail: "Do it without seeking recognition", category: .charity),
            reflection: "Which small, unseen moment today could become an act of love?",
            patronage: ["Missions", "Florists", "France", "The sick"],
            symbolName: "camera.macro"
        ),
        SaintProfile(
            id: "saint.teresaOfAvila",
            name: "Saint Teresa of Jesus (Ávila)",
            epithet: "God alone suffices",
            lifespan: "1515–1582",
            place: "Ávila and the cities of Spain",
            group: .doctors,
            celebrationIDs: ["sanctoral.teresaOfAvila"],
            story: [
                "Teresa de Ahumada entered the Carmelite Convent of the Incarnation in Ávila at twenty. For nearly two decades she lived a divided life, genuinely religious but drawn to conversation and comfort, and found prayer a struggle. In her late thirties, before an image of the wounded Christ, she was converted to a wholehearted life of prayer.",
                "She came to believe that the Carmelites needed to return to a simpler, poorer, more prayerful life. Against fierce opposition, she founded the reformed convent of Saint Joseph in Ávila in 1562 and went on to found more than a dozen others across Spain, travelling by cart over rough roads in all weathers, with humor and stubbornness. With Saint John of the Cross she extended the reform to the friars.",
                "Her books on prayer, written for her sisters, remain classics: The Way of Perfection and The Interior Castle, which describes the soul as a castle of many rooms with God at the center. In 1970 she became the first woman named a Doctor of the Church."
            ],
            habits: [
                "Mental prayer daily, which she called friendship with God",
                "Humor in hardship",
                "Writing honestly about her own failures in prayer",
                "Practical attention to her sisters’ health and rest"
            ],
            virtueIDs: ["virtue.perseverance", "virtue.magnanimity", "virtue.humility", "virtue.fortitude"],
            keyWorks: [
                SaintWork(title: "The Interior Castle", note: "The seven dwelling places of the soul."),
                SaintWork(title: "The Way of Perfection", note: "A teaching on prayer built on the Our Father."),
                SaintWork(title: "The Discalced Carmelite reform", note: "Seventeen foundations in her lifetime.")
            ],
            quote: SaintQuote(text: "Mental prayer is nothing else than a close sharing between friends; it means taking time frequently to be alone with him who we know loves us.", source: "The Book of Her Life, 8"),
            prayer: SaintPrayer(title: "Let nothing disturb you", text: "Let nothing disturb you,\nlet nothing frighten you.\nAll things pass away;\nGod never changes.\nPatience obtains all things.\nWhoever has God lacks nothing.\nGod alone suffices.", provenance: .ownWords),
            practice: SuggestedPractice(title: "Ten minutes as with a friend", detail: "Speak to Christ simply, as to someone who loves you", category: .prayer),
            reflection: "If prayer is friendship, what kind of friend have I been to God this week?",
            patronage: ["Spain", "Headache sufferers", "People in religious orders"],
            symbolName: "building.columns"
        ),
        SaintProfile(
            id: "saint.johnOfTheCross",
            name: "Saint John of the Cross",
            epithet: "The dark night",
            lifespan: "1542–1591",
            place: "Castile and Andalusia, Spain",
            group: .doctors,
            celebrationIDs: ["sanctoral.johnOfTheCross"],
            story: [
                "Juan de Yepes grew up in poverty after his father’s early death and worked in a hospital as a boy. He joined the Carmelites and was about to leave for a stricter order when he met Teresa of Ávila, who persuaded him to help her reform the friars.",
                "The reform was resisted. In 1577 friars opposed to it kidnapped John and imprisoned him in a tiny cell in Toledo for nine months, beating him regularly. In that darkness he composed some of the finest poetry in the Spanish language, including much of the Spiritual Canticle. He escaped at night by lowering himself from a window on a rope of torn blankets.",
                "He later served as prior and spiritual director, wrote commentaries on his poems — The Ascent of Mount Carmel and The Dark Night — and died after harsh treatment from a superior, forgiving him. He teaches that God can lead a soul through darkness, stripping away lesser attachments, into union with him."
            ],
            habits: [
                "Long hours of contemplative prayer, often outdoors",
                "Detachment from comforts, even spiritual ones",
                "Gentle spiritual direction of others",
                "Forgiving those who mistreated him"
            ],
            virtueIDs: ["virtue.hope", "virtue.temperance", "virtue.patience", "virtue.meekness"],
            keyWorks: [
                SaintWork(title: "The Dark Night", note: "The soul’s purification on the way to God."),
                SaintWork(title: "The Spiritual Canticle", note: "Composed largely in his Toledo prison."),
                SaintWork(title: "The Ascent of Mount Carmel", note: "On the active purification of the senses and spirit.")
            ],
            quote: SaintQuote(text: "In the evening of life, we will be judged on love alone.", source: "Sayings of Light and Love, 64"),
            prayer: SaintPrayer(title: "A prayer in darkness", text: "Saint John of the Cross, you found God in a prison cell and sang of him in the dark. Pray for all who cannot feel God’s presence, and teach me to trust the night. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Five minutes of silence", detail: "No words, no music — simply present to God", category: .prayer),
            reflection: "What attachment, even a good one, might God be asking me to loosen?",
            patronage: ["Mystics", "Poets", "Contemplatives"],
            symbolName: "moon.stars"
        )
    ]

    // MARK: Founders, monks, and pastors

    private static let founders: [SaintProfile] = [
        SaintProfile(
            id: "saint.anthonyAbbot",
            name: "Saint Anthony the Abbot",
            epithet: "Father of monks",
            lifespan: "c. 251–356",
            place: "The Egyptian desert",
            group: .founders,
            celebrationIDs: ["sanctoral.anthonyAbbot"],
            story: [
                "Anthony was a young Egyptian Christian, orphaned at about twenty, with a younger sister to care for. In church one day he heard the Gospel: “If you wish to be perfect, go, sell what you have and give to the poor.” He took it as spoken to him. He provided for his sister, gave the rest away, and went to live alone, at first near his village and then deep in the desert.",
                "For decades he lived in prayer, fasting, and manual work, wrestling with temptation. Others came to learn from him, and colonies of hermits grew up around him. He left the desert twice: to strengthen Christians during persecution, and to support Athanasius against the Arians.",
                "He lived, it is said, to about a hundred and five. Athanasius’ Life of Anthony made his way of life known across the Christian world, and it was reading of Anthony that helped bring Augustine to conversion."
            ],
            habits: [
                "Manual work — weaving mats — alongside prayer",
                "Simple food, taken once a day",
                "Memorizing Scripture so that his memory served as his books",
                "Receiving visitors with patience and good humor"
            ],
            virtueIDs: ["virtue.temperance", "virtue.humility", "virtue.perseverance"],
            keyWorks: [
                SaintWork(title: "The first communities of desert monks", note: "The roots of Christian monasticism."),
                SaintWork(title: "The Life of Anthony", note: "Written by Saint Athanasius.")
            ],
            quote: SaintQuote(text: "I saw the snares that the enemy spreads over the world and I said, groaning, “What can get through from such snares?” Then I heard a voice saying to me, “Humility.”", source: "Sayings of the Desert Fathers"),
            prayer: SaintPrayer(title: "A prayer with Saint Anthony", text: "Saint Anthony, you heard the Gospel and did it. Pray that I may hear one word of Christ today as spoken to me, and let go of what keeps me from following. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Give one thing away", detail: "Something you own but do not need", category: .temperance),
            reflection: "Which word of the Gospel have I heard so often that I no longer hear it as spoken to me?",
            patronage: ["Monks", "Gravediggers", "Animals"],
            symbolName: "sun.dust"
        ),
        SaintProfile(
            id: "saint.benedict",
            name: "Saint Benedict of Nursia",
            epithet: "Pray and work",
            lifespan: "c. 480–547",
            place: "Nursia, Subiaco, Monte Cassino",
            group: .founders,
            celebrationIDs: ["sanctoral.benedict"],
            story: [
                "Benedict was sent from Nursia to study in Rome, where, disgusted by the city’s corruption, he left for the hills and lived as a hermit in a cave at Subiaco. Monks nearby asked him to be their abbot; his discipline was too much for them and they tried to poison him. He left, and gradually founded a dozen small monasteries.",
                "Around 529 he went to Monte Cassino and founded the monastery where he wrote his Rule — a short, humane guide to community life built on prayer, work, study, hospitality, and stability. “Listen,” it begins.",
                "His sister Scholastica founded a community of nuns nearby. The Rule spread across Europe, and Benedictine monasteries preserved learning, farming, and the liturgy through centuries of disorder. Paul VI named him Patron of Europe in 1964."
            ],
            habits: [
                "Praying the hours of the Divine Office, day and night",
                "Daily manual work",
                "Lectio divina — slow, prayerful reading of Scripture",
                "Receiving every guest as Christ"
            ],
            virtueIDs: ["virtue.obedience", "virtue.humility", "virtue.diligence", "virtue.religion"],
            keyWorks: [
                SaintWork(title: "The Rule of Saint Benedict", note: "Still followed by Benedictines, Cistercians, and Trappists."),
                SaintWork(title: "Monte Cassino", note: "The monastery he founded around 529.")
            ],
            quote: SaintQuote(text: "Listen carefully, my child, to the master’s instructions, and attend to them with the ear of your heart.", source: "Rule of Saint Benedict, Prologue"),
            prayer: SaintPrayer(title: "A prayer for wisdom", text: "Gracious and holy Father, give us the wisdom to discover you, the intelligence to understand you, the diligence to seek you, the patience to wait for you, eyes to behold you, a heart to meditate upon you, and a life to proclaim you; through the power of the Spirit of Jesus Christ our Lord. Amen.", provenance: .attributed),
            practice: SuggestedPractice(title: "Welcome a guest as Christ", detail: "Give someone your full, unhurried attention", category: .charity),
            reflection: "What would a rule of life look like for me — not stricter, but more ordered?",
            patronage: ["Europe", "Monks", "Students", "Farmers"],
            symbolName: "bell"
        ),
        SaintProfile(
            id: "saint.dominic",
            name: "Saint Dominic",
            epithet: "To praise, to bless, to preach",
            lifespan: "1170–1221",
            place: "Castile, Languedoc, Bologna",
            group: .founders,
            celebrationIDs: ["sanctoral.dominic"],
            story: [
                "Dominic de Guzmán was a Castilian priest and canon. As a student during a famine, he sold his precious annotated books to feed the poor, saying he would not study on dead skins while living men starved.",
                "Travelling through southern France with his bishop, he met the Albigensians, whose leaders lived austerely while the Church’s representatives arrived with fine horses. Dominic concluded that the Gospel had to be preached by men who lived it: poor, on foot, and well educated. He spent years preaching there in poverty and founded a community of women converts at Prouille.",
                "In 1216 the Pope approved his Order of Preachers. Dominic sent his friars to the university cities — Paris, Bologna — so that they would study and teach. He died in Bologna. The Rosary has long been associated with him and his order."
            ],
            habits: [
                "Speaking only with God or of God, his brothers said",
                "Nights of prayer in the church, with his own distinctive gestures",
                "Study as a form of charity",
                "Walking barefoot between towns, singing"
            ],
            virtueIDs: ["virtue.charity", "virtue.studiousness", "virtue.religion"],
            keyWorks: [
                SaintWork(title: "The Order of Preachers", note: "The Dominicans, approved in 1216."),
                SaintWork(title: "The Nine Ways of Prayer", note: "Recorded by his brothers after his death.")
            ],
            quote: SaintQuote(text: "Do not weep, for I shall be more useful to you after my death, and I shall help you then more effectively than during my life.", source: "His dying words, recorded by Jordan of Saxony"),
            prayer: SaintPrayer(title: "A prayer with Saint Dominic", text: "Saint Dominic, you sold your books to feed the hungry and walked singing to preach. Pray that I may study the truth for the sake of others, and share it with joy. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "A decade of the Rosary", detail: "Prayed slowly, with the Dominicans", category: .prayer),
            reflection: "What do I know of the faith that I have never shared with anyone?",
            patronage: ["Astronomers", "Preachers", "The Dominican Republic"],
            symbolName: "star.circle"
        ),
        SaintProfile(
            id: "saint.francisOfAssisi",
            name: "Saint Francis of Assisi",
            epithet: "Lady Poverty and Brother Sun",
            lifespan: "1181/82–1226",
            place: "Assisi and Umbria",
            group: .founders,
            celebrationIDs: ["sanctoral.francisOfAssisi"],
            story: [
                "Francis was the son of a wealthy cloth merchant, a cheerful leader of Assisi’s young men, who dreamed of knighthood. After a year as a prisoner of war and a long illness, he began to change. He embraced a leper he had always found repulsive, and found the bitterness turned to sweetness.",
                "Praying in the ruined chapel of San Damiano, he heard the crucifix say, “Francis, go and repair my house.” He began by rebuilding the chapel stone by stone, selling his father’s cloth to pay for it. When his father took him to the bishop, Francis returned even his clothes and declared that from then on he would say only “Our Father who art in heaven.”",
                "Companions joined him, living in radical poverty and preaching penance and peace. Pope Innocent III approved their way of life in 1209 or 1210. With Clare he founded the Poor Clares. He went to Egypt during the Crusade to speak with the Sultan, created the first Christmas crèche at Greccio, and received the stigmata on Mount La Verna two years before his death."
            ],
            habits: [
                "Joyful poverty — owning nothing, in common or alone",
                "Praising God through creation",
                "Care for lepers and the outcast",
                "Retreats into solitude between seasons of preaching"
            ],
            virtueIDs: ["virtue.humility", "virtue.generosity", "virtue.charity", "virtue.meekness"],
            keyWorks: [
                SaintWork(title: "The Canticle of the Creatures", note: "One of the first poems in the Italian language."),
                SaintWork(title: "The Franciscan Order", note: "The Friars Minor, the Poor Clares, and the Third Order."),
                SaintWork(title: "The crèche at Greccio", note: "Christmas, 1223.")
            ],
            quote: SaintQuote(text: "Praised be you, my Lord, with all your creatures, especially Sir Brother Sun, who is the day and through whom you give us light.", source: "The Canticle of the Creatures"),
            prayer: SaintPrayer(title: "From the Canticle of the Creatures", text: "Most High, all-powerful, good Lord, yours are the praises, the glory, and the honor, and all blessing. Praised be you, my Lord, with all your creatures, especially Sir Brother Sun. Praised be you, my Lord, through Sister Moon and the stars. Praised be you, my Lord, through our Sister Mother Earth, who sustains and governs us. Praise and bless my Lord, and give him thanks, and serve him with great humility.", provenance: .ownWords),
            practice: SuggestedPractice(title: "Praise God outdoors", detail: "Ten minutes noticing creation and giving thanks", category: .prayer),
            reflection: "What do I own that owns me?",
            patronage: ["Italy", "Animals", "Ecology", "Merchants"],
            symbolName: "leaf"
        ),
        SaintProfile(
            id: "saint.ignatiusLoyola",
            name: "Saint Ignatius of Loyola",
            epithet: "For the greater glory of God",
            lifespan: "1491–1556",
            place: "Loyola, Manresa, Paris, Rome",
            group: .founders,
            celebrationIDs: ["sanctoral.ignatiusLoyola"],
            story: [
                "Íñigo López de Loyola was a Basque nobleman and soldier, vain and brave. In 1521 a cannonball shattered his leg at the siege of Pamplona. During a long convalescence he asked for romances to read; the only books in the house were a life of Christ and lives of the saints. He noticed that daydreams of glory left him empty, while thoughts of following Christ left him at peace — the beginning of what he would call the discernment of spirits.",
                "He hung up his sword before an image of Our Lady at Montserrat and spent most of a year in prayer and penance at Manresa, where he began writing down the Spiritual Exercises. Then, in his thirties, he went back to school — finally to the University of Paris, where he gathered companions including Francis Xavier and Peter Faber.",
                "In 1540 the Pope approved their Society of Jesus. Ignatius spent his last fifteen years in Rome directing it by letter as it grew to a thousand members, founding schools and sending missionaries across the world."
            ],
            habits: [
                "The daily Examen, twice a day",
                "Noticing consolation and desolation, and deciding accordingly",
                "Imaginative prayer with the Gospels",
                "Finding God in all things"
            ],
            virtueIDs: ["virtue.prudence", "virtue.obedience", "virtue.magnanimity", "virtue.humility"],
            keyWorks: [
                SaintWork(title: "The Spiritual Exercises", note: "A month-long retreat still given around the world."),
                SaintWork(title: "The Society of Jesus", note: "The Jesuits, approved in 1540."),
                SaintWork(title: "The daily Examen", note: "Andemos’s guided Examen follows his pattern.")
            ],
            quote: SaintQuote(text: "Ad maiorem Dei gloriam — for the greater glory of God.", source: "The motto of the Society of Jesus"),
            prayer: SaintPrayer(title: "Suscipe", text: "Take, Lord, and receive all my liberty, my memory, my understanding, and my entire will, all I have and call my own. You have given all to me. To you, Lord, I return it. Everything is yours; do with it what you will. Give me only your love and your grace; that is enough for me.", provenance: .ownWords),
            practice: SuggestedPractice(title: "Pray the Examen tonight", detail: "Five movements, ten minutes", category: .prayer),
            reflection: "When today did I feel most alive and close to God, and when least?",
            patronage: ["Soldiers", "Retreats", "The Society of Jesus"],
            symbolName: "shield"
        ),
        SaintProfile(
            id: "saint.vincentDePaul",
            name: "Saint Vincent de Paul",
            epithet: "Love is inventive",
            lifespan: "1581–1660",
            place: "Gascony and Paris",
            group: .founders,
            celebrationIDs: ["sanctoral.vincentDePaul"],
            story: [
                "Vincent was a peasant’s son who became a priest partly to escape poverty and spent his early ministry seeking a comfortable living. A turning point came in 1617, when he heard the confession of a dying peasant who had never been able to confess honestly to his own parish priest; Vincent saw how spiritually neglected the rural poor were. Soon after, in a parish near Lyon, he organized women to care for a sick family in a way that would last.",
                "From then on he gave himself to the poor. With Louise de Marillac he founded the Daughters of Charity, women who would serve the poor in their homes and the streets rather than in a cloister — “their convent the houses of the sick, their cloister the streets of the city.” He founded the Congregation of the Mission to preach to the rural poor and form good priests.",
                "He organized relief for war-ravaged provinces, cared for galley slaves and foundlings, and persuaded the wealthy of Paris to give. Two centuries later Frédéric Ozanam named his Society of St. Vincent de Paul after him."
            ],
            habits: [
                "Organizing charity so that it would last beyond the first enthusiasm",
                "Seeing Christ in the poor — “they are our masters”",
                "Patience and gentleness, learned by struggle against a quick temper"
            ],
            virtueIDs: ["virtue.charity", "virtue.mercy", "virtue.prudence", "virtue.meekness"],
            keyWorks: [
                SaintWork(title: "The Daughters of Charity", note: "Founded with Saint Louise de Marillac, 1633."),
                SaintWork(title: "The Congregation of the Mission", note: "The Vincentians, founded 1625."),
                SaintWork(title: "The Ladies of Charity", note: "Laywomen organized to serve the sick poor.")
            ],
            quote: SaintQuote(text: "Love is inventive, even to infinity.", source: "Attributed, from his conferences"),
            prayer: SaintPrayer(title: "A prayer with Saint Vincent", text: "Saint Vincent de Paul, you saw Christ in the poor and organized love so that it would last. Pray that my charity may be practical, faithful, and humble. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Serve in person", detail: "Help at a pantry, shelter, or home visit", category: .service),
            reflection: "Is my charity something I do occasionally, or something I have organized my life around?",
            patronage: ["Charitable societies", "Hospitals", "Prisoners"],
            symbolName: "hands.sparkles"
        ),
        SaintProfile(
            id: "saint.johnBosco",
            name: "Saint John Bosco",
            epithet: "Father and teacher of the young",
            lifespan: "1815–1888",
            place: "Piedmont and Turin",
            group: .founders,
            celebrationIDs: ["sanctoral.johnBosco"],
            story: [
                "John Bosco grew up poor on a farm in Piedmont; his father died when he was two. As a boy he learned juggling and acrobatics to draw other children, and then repeated the Sunday sermon to them. He became a priest in 1841 in Turin, a city filling with boys who had come from the countryside to find work and found only streets and prisons.",
                "He gathered them on Sundays in what he called an oratory — a place of prayer, games, school, and friendship — and eventually gave them a home, workshops, and trades. His method of education rested on “reason, religion, and loving-kindness,” prevention rather than punishment.",
                "In 1859 he founded the Salesians, named for Saint Francis de Sales, and with Saint Mary Mazzarello the Salesian Sisters. At his death there were Salesian houses across Europe and South America. Salesian Missions, in Andemos’s mission directory, carries on his work."
            ],
            habits: [
                "Being present on the playground, not only in the chapel",
                "Cheerfulness as a duty",
                "Frequent confession and Communion, and teaching the young to love them",
                "Trust in Providence when money ran out"
            ],
            virtueIDs: ["virtue.kindness", "virtue.patience", "virtue.hope", "virtue.charity"],
            keyWorks: [
                SaintWork(title: "The Oratory of Valdocco", note: "His home and school for boys in Turin."),
                SaintWork(title: "The Salesians of Don Bosco", note: "Founded 1859."),
                SaintWork(title: "The Preventive System", note: "Education through reason, religion, and kindness.")
            ],
            quote: SaintQuote(text: "Run, jump, shout, but do not sin.", source: "Attributed, to his boys"),
            prayer: SaintPrayer(title: "A prayer with Saint John Bosco", text: "Saint John Bosco, friend of the young, pray for every child without a home or a hope. Make me cheerful, patient, and present to the young people in my life. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "Time with a young person", detail: "Play, listen, or help with homework", category: .service),
            reflection: "Which young person in my life needs my presence more than my advice?",
            patronage: ["Young people", "Apprentices", "Editors"],
            symbolName: "figure.and.child.holdinghands"
        ),
        SaintProfile(
            id: "saint.nicholas",
            name: "Saint Nicholas of Myra",
            epithet: "The secret giver",
            lifespan: "d. c. 343",
            place: "Myra, in Lycia (modern Turkey)",
            group: .founders,
            celebrationIDs: ["sanctoral.nicholas"],
            story: [
                "Nicholas was bishop of Myra in the fourth century. Few facts of his life are certain, but his cult is among the most widespread in Christendom, East and West, and the stories told of him all point the same way: toward generosity given quietly.",
                "The best known tells of a poor man with three daughters who could not afford their dowries and feared he would have to sell them. Three nights in a row, the story goes, Nicholas tossed a bag of gold through the window so that no one would know the gift was his.",
                "He is said to have suffered imprisonment under Diocletian and to have defended the faith of Nicaea. His relics were taken to Bari in Italy in 1087. From his feast, with its secret gifts, came Sinterklaas and, at length, Santa Claus."
            ],
            habits: [
                "Giving secretly",
                "Defending the innocent",
                "Pastoral care for sailors and travellers"
            ],
            virtueIDs: ["virtue.generosity", "virtue.justice", "virtue.kindness"],
            keyWorks: [
                SaintWork(title: "The three dowries", note: "The gift that made him patron of secret giving."),
                SaintWork(title: "The Basilica of Saint Nicholas, Bari", note: "Where his relics have rested since 1087.")
            ],
            quote: nil,
            prayer: SaintPrayer(title: "A prayer with Saint Nicholas", text: "Saint Nicholas, you gave in secret so that the poor might keep their dignity. Pray for children and travellers, and teach me to give without being seen. Amen.", provenance: .writtenForAndemos),
            practice: SuggestedPractice(title: "A secret gift", detail: "Give something no one can trace to you", category: .charity),
            reflection: "When I give, how much do I want to be thanked?",
            patronage: ["Children", "Sailors", "Russia", "Greece"],
            symbolName: "gift"
        )
    ]

    // MARK: The holy angels

    private static let angels: [SaintProfile] = [
        SaintProfile(
            id: "saint.archangels",
            name: "Saints Michael, Gabriel, and Raphael",
            epithet: "Who is like God?",
            lifespan: "Created spirits",
            place: "Before the throne of God",
            group: .angels,
            celebrationIDs: ["sanctoral.archangels"],
            story: [
                "Angels are spiritual, personal, and immortal creatures who serve God as messengers. The Church names three archangels from Scripture, and keeps them together on one feast.",
                "Michael, whose name asks “Who is like God?”, appears in Daniel as the protector of God’s people and in Revelation leading the battle against the dragon. Gabriel, “God is my strength,” brings Daniel understanding, announces to Zechariah the birth of John the Baptist, and greets Mary at the Annunciation. Raphael, “God heals,” accompanies young Tobias on his journey in the Book of Tobit, heals his father’s blindness, and reveals himself only at the end.",
                "Together they show three ways God cares for us through his angels: defense against evil, the announcement of his word, and companionship and healing on the road."
            ],
            habits: [
                "Constant adoration of God",
                "Swift obedience to his commands",
                "Service of human beings for God’s sake"
            ],
            virtueIDs: ["virtue.religion", "virtue.obedience", "virtue.fortitude"],
            keyWorks: [
                SaintWork(title: "Michael’s victory", note: "Revelation 12:7–9."),
                SaintWork(title: "Gabriel’s Annunciation", note: "Luke 1:26–38."),
                SaintWork(title: "Raphael and Tobias", note: "The Book of Tobit.")
            ],
            quote: SaintQuote(text: "I am Raphael, one of the seven angels who stand ready and enter before the glory of the Lord.", source: "Tobit 12:15"),
            prayer: SaintPrayer(title: "Prayer to Saint Michael", text: "Saint Michael the Archangel, defend us in battle. Be our protection against the wickedness and snares of the devil.", provenance: .tradition, libraryPrayerID: "prayer.st-michael"),
            practice: SuggestedPractice(title: "Pray the Saint Michael prayer", detail: "Once, for someone who is struggling", category: .prayer),
            reflection: "Where do I need God’s defense, his word, or his healing today?",
            patronage: ["Police and soldiers (Michael)", "Messengers (Gabriel)", "Travellers and the sick (Raphael)"],
            symbolName: "shield.lefthalf.filled"
        ),
        SaintProfile(
            id: "saint.guardianAngels",
            name: "The Holy Guardian Angels",
            epithet: "Beside each believer",
            lifespan: "Created spirits",
            place: "At our side",
            group: .angels,
            celebrationIDs: ["sanctoral.guardianAngels"],
            story: [
                "From its beginning until death, the Catechism teaches, human life is surrounded by the watchful care and intercession of angels. Jesus warned against despising the little ones, “for their angels in heaven always look upon the face of my heavenly Father.”",
                "Saint Basil wrote that beside each believer stands an angel as protector and shepherd leading him to life. Christian tradition has always understood this personally: each of us has a guardian.",
                "The memorial was extended to the whole Church in 1670. It is a day for gratitude for unseen help, and for the simple prayer many Catholics learned as children."
            ],
            habits: [
                "Watching over those in their care",
                "Constantly beholding the face of God"
            ],
            virtueIDs: ["virtue.gratitude", "virtue.religion"],
            keyWorks: [
                SaintWork(title: "The angels of the little ones", note: "Matthew 18:10.")
            ],
            quote: SaintQuote(text: "Beside each believer stands an angel as protector and shepherd leading him to life.", source: "Saint Basil, quoted in CCC 336"),
            prayer: SaintPrayer(title: "Prayer to one’s guardian angel", text: "Angel of God, my guardian dear, to whom God’s love commits me here, ever this day be at my side, to light and guard, to rule and guide. Amen.", provenance: .tradition, libraryPrayerID: "prayer.guardian-angel"),
            practice: SuggestedPractice(title: "Thank God for unseen help", detail: "Name one rescue you did not arrange", category: .prayer),
            reflection: "When have I been protected without knowing it at the time?",
            patronage: ["Children", "Travellers"],
            symbolName: "sparkles"
        )
    ]
}

// MARK: - Witnesses of the Roman Martyrology

nonisolated extension SaintLibrary {

    /// Saints and blesseds much loved by Catholics who are honored in the
    /// Roman Martyrology and in local calendars, but not in the General Roman
    /// Calendar or the USCCB's proper calendar. They are given a page here
    /// with their Martyrology date; the Mass calendar is not changed.
    static let martyrologyWitnesses: [SaintProfile] = [
        witness(
            "carloAcutis", "Saint Carlo Acutis",
            epithet: "God’s influencer", lifespan: "1991–2006", place: "London, Milan, and Assisi",
            group: .holyLives, feasts: [],
            story: [
                "Carlo Acutis was born in London to Italian parents and grew up in Milan, an ordinary teenager who loved video games, soccer, and his dogs. From the time of his First Communion he went to Mass every day and prayed the Rosary, and he spoke of the Eucharist as “my highway to heaven.”",
                "Gifted with computers, he built a website cataloguing the Eucharistic miracles of the world, which has since traveled as an exhibition to parishes on every continent. He spent his pocket money on the poor of his neighborhood and defended classmates who were bullied.",
                "He died of leukemia at fifteen, offering his suffering for the Pope and the Church, and was buried in Assisi. Pope Leo XIV canonized him on September 7, 2025 — the first saint of the millennial generation."
            ],
            habits: ["Daily Mass and adoration", "The Rosary every day", "Using technology to share the faith", "Weekly confession"],
            virtues: ["piety", "charity", "diligence"],
            works: [SaintWork(title: "The Eucharistic Miracles of the World", note: "An online exhibition he designed and built as a teenager.")],
            quote: SaintQuote(text: "All people are born as originals, but many die as photocopies.", source: "Attributed to Carlo Acutis"),
            prayer: "Saint Carlo, you found your way to heaven through the Eucharist. Help me use the gifts and tools of my time to bring others to Christ. Amen.",
            practice: SuggestedPractice(title: "A visit to the Blessed Sacrament", detail: "Stop in a church for five quiet minutes", category: .prayer),
            reflection: "How could I use my phone or computer today to bring someone closer to God?",
            patronage: ["Young people", "Computer programmers", "The internet"], symbol: "desktopcomputer",
            martyrology: MonthDay(month: 10, day: 12)
        ),
        witness(
            "pierGiorgioFrassati", "Saint Pier Giorgio Frassati",
            epithet: "Verso l’alto — to the heights", lifespan: "1901–1925", place: "Turin, Italy",
            group: .holyLives, feasts: [],
            story: [
                "Pier Giorgio Frassati was the son of a wealthy Turin newspaper founder and senator. He was a mountaineer, a prankster, and an engineering student, and his friends called him “Terror.” He belonged to the Dominican laity and to the Society of St. Vincent de Paul.",
                "Quietly, he gave away his allowance, his bus fare, and even his shoes to the poor of Turin, visiting their homes after classes. His family had no idea how many people he helped until thousands of the city’s poor lined the streets at his funeral.",
                "He died at twenty-four of polio, probably caught on his visits to the sick. Pope Leo XIV canonized him on September 7, 2025, together with Carlo Acutis."
            ],
            habits: ["Climbing mountains with friends", "Visiting the poor in their homes", "Daily Mass and Communion", "Night adoration"],
            virtues: ["charity", "fortitude", "generosity"],
            works: [SaintWork(title: "Service with the St. Vincent de Paul Society", note: "Home visits to the poor and sick of Turin.")],
            quote: SaintQuote(text: "To live without faith, without a heritage to defend, without a constant struggle for truth, is not living but existing.", source: "Letter to Isidoro Bonini, 1925"),
            prayer: "Saint Pier Giorgio, you climbed toward the heights and stooped to the poor. Give me your joy, your courage, and your hidden generosity. Amen.",
            practice: SuggestedPractice(title: "A hidden kindness", detail: "Help someone today without telling anyone", category: .charity),
            reflection: "What would it look like to live “toward the heights” today?",
            patronage: ["Young adults", "Mountaineers", "Students"], symbol: "mountain.2",
            martyrology: MonthDay(month: 7, day: 4)
        ),
        witness(
            "giannaBerettaMolla", "Saint Gianna Beretta Molla",
            epithet: "A mother who chose life", lifespan: "1922–1962", place: "Magenta and Mesero, Italy",
            group: .holyLives, feasts: [],
            story: [
                "Gianna Beretta grew up in a large, devout family near Milan, became a pediatrician, and served the mothers, children, and elderly of her town. She skied, painted, played the piano, and loved the mountains.",
                "She married the engineer Pietro Molla in 1955, and they had three children. During her fourth pregnancy a tumor was found in her uterus. She asked the doctors to save her baby above all, refusing treatment that would have ended the pregnancy.",
                "Her daughter Gianna Emanuela was born healthy in April 1962; Gianna died a week later. Pope John Paul II canonized her in 2004, with her husband and children present."
            ],
            habits: ["Caring for patients as for Christ", "Prayer as a family", "Joy in ordinary pleasures"],
            virtues: ["fortitude", "charity", "hope"],
            works: [SaintWork(title: "Her letters to Pietro", note: "Published love letters showing a holy marriage.")],
            prayer: "Saint Gianna, wife, mother, and doctor, pray for every mother who is expecting and every family in a hard choice. Help me love as generously as you. Amen.",
            practice: SuggestedPractice(title: "Pray for a mother", detail: "Pray for an expectant mother you know", category: .prayer),
            reflection: "Whom am I being asked to put before myself today?",
            patronage: ["Mothers", "Physicians", "Unborn children"], symbol: "heart.circle",
            martyrology: MonthDay(month: 4, day: 28)
        ),
        witness(
            "bernadette", "Saint Bernadette Soubirous",
            epithet: "The visionary of Lourdes", lifespan: "1844–1879", place: "Lourdes and Nevers, France",
            group: .holyLives, feasts: [],
            story: [
                "Bernadette was the eldest child of a poor miller’s family in Lourdes, sickly and barely schooled. In 1858, at the grotto of Massabielle, she saw a Lady eighteen times, who asked for prayer and penance and named herself “the Immaculate Conception.”",
                "She held to her account through questioning by police, clergy, and crowds. The spring that appeared at the grotto became a place of healing visited by millions.",
                "She joined the Sisters of Charity at Nevers, where she served in the infirmary and bore long illness patiently, saying her job was to be sick. She was canonized in 1933."
            ],
            habits: ["The Rosary", "Simple obedience", "Offering up illness"],
            virtues: ["humility", "truthfulness", "patience"],
            works: [SaintWork(title: "The Sanctuary of Our Lady of Lourdes", note: "Built at the grotto where Our Lady appeared to her.")],
            quote: SaintQuote(text: "I do not promise to make you happy in this world, but in the next.", source: "Our Lady to Bernadette, February 18, 1858"),
            prayer: "Saint Bernadette, you trusted the Lady and told the truth plainly. Pray for the sick, and teach me to be small and faithful. Amen.",
            practice: SuggestedPractice(title: "A Rosary for the sick", detail: "Pray one decade for someone who is ill", category: .prayer),
            reflection: "Where do I need the courage to tell the truth simply?",
            patronage: ["The sick", "The poor", "Lourdes"], symbol: "drop",
            martyrology: MonthDay(month: 4, day: 16)
        ),
        witness(
            "joanOfArc", "Saint Joan of Arc",
            epithet: "The Maid of Orléans", lifespan: "c. 1412–1431", place: "Domrémy, Orléans, and Rouen, France",
            group: .martyrs, feasts: [],
            story: [
                "A peasant girl from Domrémy, Joan heard the voices of St. Michael, St. Catherine, and St. Margaret telling her to help the Dauphin and free France during the Hundred Years’ War.",
                "At seventeen she led French troops to lift the siege of Orléans and saw Charles VII crowned at Reims. Captured in 1430, she was tried by a pro-English church court, condemned, and burned at Rouen at nineteen, calling on the name of Jesus.",
                "A retrial ordered by the Pope declared her innocent in 1456. She was canonized in 1920."
            ],
            habits: ["Frequent confession and Communion", "Courage before powerful men", "The name of Jesus on her banner and lips"],
            virtues: ["fortitude", "faith", "obedience"],
            works: [SaintWork(title: "The relief of Orléans", note: "May 1429, the turning point of the war.")],
            quote: SaintQuote(text: "I am not afraid; I was born to do this.", source: "Attributed to Joan of Arc"),
            prayer: "Saint Joan, you followed God’s call with a brave heart. Give me courage to do what is right when it costs me. Amen.",
            practice: SuggestedPractice(title: "One brave thing", detail: "Do the right thing you have been putting off", category: .temperance),
            reflection: "What is God asking me to be brave about?",
            patronage: ["France", "Soldiers", "Those ridiculed for their faith"], symbol: "flag",
            martyrology: MonthDay(month: 5, day: 30)
        ),
        witness(
            "dominicSavio", "Saint Dominic Savio",
            epithet: "Death rather than sin", lifespan: "1842–1857", place: "Turin, Italy",
            group: .holyLives, feasts: [],
            story: [
                "Dominic Savio was a peasant boy who entered St. John Bosco’s Oratory in Turin at twelve. At his First Communion he wrote his resolutions, ending with “Death, but not sin.”",
                "Don Bosco taught him that holiness meant being cheerful and doing ordinary duties well. Dominic kept peace among the boys, cared for the sick during a cholera outbreak, and founded the Company of the Immaculate Conception to help younger students.",
                "He died of illness at fourteen. Don Bosco wrote his life, and he was canonized in 1954, one of the youngest non-martyr saints."
            ],
            habits: ["Cheerfulness", "Doing small duties well", "Making peace between friends"],
            virtues: ["chastity", "kindness", "piety"],
            works: [SaintWork(title: "The Company of the Immaculate Conception", note: "A student group he founded at the Oratory.")],
            quote: SaintQuote(text: "Here we make holiness consist in being very cheerful.", source: "Quoted in St. John Bosco’s Life of Dominic Savio"),
            prayer: "Saint Dominic Savio, you found holiness in joy and in small duties. Help young people, and me, to choose what is good with a cheerful heart. Amen.",
            practice: SuggestedPractice(title: "Do one duty cheerfully", detail: "A chore you dislike, done gladly", category: .temperance),
            reflection: "Which ordinary duty could I offer to God today?",
            patronage: ["Choirboys", "Young people", "Expectant mothers"], symbol: "face.smiling",
            martyrology: MonthDay(month: 3, day: 9)
        ),
        witness(
            "gemmaGalgani", "Saint Gemma Galgani",
            epithet: "Daughter of the Passion", lifespan: "1878–1903", place: "Lucca, Italy",
            group: .holyLives, feasts: [],
            story: [
                "Gemma Galgani lost her mother as a child and her father to bankruptcy and death as a young woman. Poor and often ill, she was taken in by a family in Lucca.",
                "Her life of prayer centered on the Passion of Christ. She received the stigmata, spoke often with her guardian angel, and offered her sufferings for sinners, guided by the Passionist priest Germano Ruoppolo.",
                "She longed to be a Passionist nun but was refused because of her health. She died at twenty-five on Holy Saturday and was canonized in 1940."
            ],
            habits: ["Meditating on the Passion", "Friendship with her guardian angel", "Offering suffering for sinners"],
            virtues: ["patience", "humility", "piety"],
            works: [SaintWork(title: "Her letters and diary", note: "Published after her death.")],
            prayer: "Saint Gemma, you loved Christ crucified. Pray for those who suffer in body or spirit, and help me unite my troubles with his. Amen.",
            practice: SuggestedPractice(title: "Pray before a crucifix", detail: "Five minutes with the Passion", category: .prayer),
            reflection: "What suffering could I offer for someone else today?",
            patronage: ["Students", "Pharmacists", "Those with back pain"], symbol: "cross",
            martyrology: MonthDay(month: 4, day: 11)
        ),
        witness(
            "louisAndZelieMartin", "Saints Louis and Zélie Martin",
            epithet: "A holy marriage", lifespan: "1823–1894 and 1831–1877", place: "Alençon and Lisieux, France",
            group: .holyLives, feasts: [],
            story: [
                "Louis Martin was a watchmaker and Zélie Guérin a lacemaker in Alençon. Each had hoped to enter religious life; instead they married in 1858 and had nine children, four of whom died young.",
                "They went to early Mass every day, kept Sunday holy, and cared for the poor. All five surviving daughters became nuns, among them St. Thérèse of Lisieux.",
                "Zélie died of breast cancer in 1877; Louis moved the family to Lisieux and bore a long final illness. In 2015 they became the first married couple canonized together."
            ],
            habits: ["Daily Mass together", "Keeping Sunday holy", "Welcoming the poor at home"],
            virtues: ["charity", "faith", "perseverance"],
            works: [SaintWork(title: "Their family letters", note: "Zélie’s letters show the faith of their home.")],
            prayer: "Saints Louis and Zélie, you made your home a school of holiness. Pray for married couples and families, and for every parent who grieves a child. Amen.",
            practice: SuggestedPractice(title: "Pray as a family", detail: "A short prayer together at a meal", category: .prayer),
            reflection: "How can my home make room for God this week?",
            patronage: ["Married couples", "Parents", "Families"], symbol: "figure.2.and.child.holdinghands",
            martyrology: MonthDay(month: 7, day: 12)
        ),
        witness(
            "oscarRomero", "Saint Óscar Romero",
            epithet: "The voice of the voiceless", lifespan: "1917–1980", place: "San Salvador, El Salvador",
            group: .martyrs, feasts: [],
            story: [
                "Óscar Romero was a quiet, studious priest who became Archbishop of San Salvador in 1977, as the country slid toward civil war.",
                "After the murder of his friend Fr. Rutilio Grande, he spoke out on the radio each Sunday against the killing and torture of the poor, calling soldiers to obey God rather than orders to kill.",
                "On March 24, 1980, he was shot while celebrating Mass in a hospital chapel. Pope Francis canonized him in 2018."
            ],
            habits: ["Weekly homilies broadcast to the nation", "Listening to the poor", "Prayer before decisions"],
            virtues: ["justice", "fortitude", "solidarity"],
            works: [SaintWork(title: "His Sunday homilies", note: "Broadcast on the archdiocesan radio station.")],
            prayer: "Saint Óscar Romero, you spoke for those no one heard and gave your life at the altar. Help me stand with the poor and speak the truth with love. Amen.",
            practice: SuggestedPractice(title: "Stand with someone unheard", detail: "Listen to, or speak up for, someone overlooked", category: .charity),
            reflection: "Whose voice is no one listening to near me?",
            patronage: ["El Salvador", "The Americas", "Persecuted Christians"], symbol: "megaphone",
            martyrology: MonthDay(month: 3, day: 24)
        ),
        witness(
            "joseSanchezDelRio", "Saint José Sánchez del Río",
            epithet: "¡Viva Cristo Rey!", lifespan: "1913–1928", place: "Sahuayo, Mexico",
            group: .martyrs, feasts: [],
            story: [
                "During the Cristero War, when the Mexican government persecuted the Church, fourteen-year-old José joined the Cristeros as a flag bearer.",
                "Captured in 1928, he refused every offer of freedom in exchange for renouncing his faith. He was tortured and made to walk to the cemetery on cut feet.",
                "He was killed there, shouting “¡Viva Cristo Rey!” — “Long live Christ the King!” Pope Francis canonized him in 2016."
            ],
            habits: ["The Rosary in prison", "Letters of faith to his mother", "Courage under pressure"],
            virtues: ["fortitude", "faith", "perseverance"],
            works: [SaintWork(title: "His letter to his mother", note: "Written in prison before his death.")],
            prayer: "Saint José, you would not deny Christ the King. Give young people your courage, and help me stay faithful when it is hard. Amen.",
            practice: SuggestedPractice(title: "Stay faithful in a small thing", detail: "Keep a promise to God that you have let slip", category: .prayer),
            reflection: "Where am I tempted to hide my faith?",
            patronage: ["Mexico", "Young people", "Persecuted Christians"], symbol: "crown",
            martyrology: MonthDay(month: 2, day: 10)
        ),
        witness(
            "valentine", "Saint Valentine",
            epithet: "Priest and martyr of Rome", lifespan: "Died c. 269", place: "Rome, Italy",
            group: .martyrs, feasts: [],
            story: [
                "The Roman Martyrology remembers Valentine on February 14 as a martyr buried on the Via Flaminia, outside Rome, in the third century.",
                "Little is known for certain about his life. Later tradition remembers him as a priest who helped persecuted Christians and married couples in secret.",
                "His feast became tied to love and marriage in the Middle Ages, and his relics are venerated in several churches, among them Whitefriar Street in Dublin."
            ],
            habits: ["Serving persecuted Christians", "Witnessing to Christ unto death"],
            virtues: ["charity", "fortitude"],
            works: [SaintWork(title: "His tomb on the Via Flaminia", note: "A basilica was built over it.")],
            prayer: "Saint Valentine, pray for every couple and for those who long to be loved. Teach me the love that gives itself, as Christ’s does. Amen.",
            practice: SuggestedPractice(title: "Love that gives", detail: "Do something for someone you love that costs you", category: .charity),
            reflection: "How do I show love that is more than a feeling?",
            patronage: ["Engaged and married couples", "Beekeepers"], symbol: "heart",
            martyrology: MonthDay(month: 2, day: 14)
        ),
        witness(
            "teresaOfTheAndes", "Saint Teresa of the Andes",
            epithet: "Chile’s first saint", lifespan: "1900–1920", place: "Santiago and Los Andes, Chile",
            group: .americas, feasts: [],
            story: [
                "Juana Fernández Solar grew up in a well-to-do family in Santiago, loved horseback riding and swimming, and struggled with a proud temper.",
                "Reading St. Thérèse of Lisieux and St. Elizabeth of the Trinity, she resolved to give herself entirely to God, and at nineteen entered the Discalced Carmelites at Los Andes, taking the name Teresa of Jesus.",
                "She died of typhus less than a year later, at nineteen. Her letters inspired thousands, and in 1993 she became the first Chilean to be canonized."
            ],
            habits: ["Writing letters about prayer", "Fighting her temper with small sacrifices", "Love of the Eucharist"],
            virtues: ["humility", "piety", "temperance"],
            works: [SaintWork(title: "Her letters and diary", note: "Widely read in Latin America.")],
            prayer: "Saint Teresa of the Andes, you gave your young heart wholly to God. Help me grow in prayer and overcome my faults with patience. Amen.",
            practice: SuggestedPractice(title: "Write a letter of faith", detail: "Encourage a friend by message or letter", category: .charity),
            reflection: "What fault could I hand to God today?",
            patronage: ["Chile", "Young people", "The sick"], symbol: "mountain.2",
            martyrology: MonthDay(month: 4, day: 12)
        ),
        witness(
            "josemariaEscriva", "Saint Josemaría Escrivá",
            epithet: "Holiness in ordinary work", lifespan: "1902–1975", place: "Barbastro, Madrid, and Rome",
            group: .founders, feasts: [],
            story: [
                "Josemaría Escrivá was born in Barbastro, Spain, and ordained a priest in 1925. While on retreat in Madrid in 1928, he saw that ordinary people could become saints through their daily work and family life.",
                "He founded Opus Dei to spread that message, and kept working through the Spanish Civil War, when he had to hide and escape across the Pyrenees.",
                "He moved to Rome in 1946 and died there in 1975. Pope John Paul II canonized him in 2002."
            ],
            habits: ["Offering each day’s work to God", "Daily Mass and mental prayer", "Small mortifications"],
            virtues: ["diligence", "faith", "perseverance"],
            works: [SaintWork(title: "The Way", note: "A book of 999 short points for prayer."), SaintWork(title: "Opus Dei", note: "Founded in Madrid, 1928.")],
            prayer: "Saint Josemaría, you taught that daily work can be a path to God. Help me do my ordinary tasks well and offer them with love. Amen.",
            practice: SuggestedPractice(title: "Offer your work", detail: "Begin today’s work with a short prayer", category: .prayer),
            reflection: "How can today’s ordinary work become a prayer?",
            patronage: ["Ordinary workers", "Diabetics"], symbol: "briefcase",
            martyrology: MonthDay(month: 6, day: 26)
        )
    ]
}

// MARK: - Saints of Scripture, Africa, and the Society of Jesus

nonisolated extension SaintLibrary {

    /// Holy men and women from the Roman Martyrology's saints of Scripture,
    /// the proper calendar of the Southern African bishops, and the calendar
    /// of the Society of Jesus. Each keeps the date those calendars give;
    /// none is added to the USCCB Mass calendar.
    static let scriptureAfricaAndJesuitWitnesses: [SaintProfile] = [
        // MARK: Old Testament
        witness(
            "abraham", "Abraham",
            epithet: "Our father in faith", lifespan: "c. 2000–1800 BC", place: "Ur, Haran, and Canaan",
            group: .oldTestament, feasts: [],
            story: [
                "God called Abram to leave his land and his father’s house for a country he would be shown, promising to make of him a great nation. He went, as the Lord told him, with his wife Sarah.",
                "In old age they were given a son, Isaac, as God had promised. When God tested him, Abraham was ready to give even Isaac back, trusting God to provide. The Church calls him “our father in faith” (Eucharistic Prayer I)."
            ],
            habits: ["Going where God led", "Hospitality to strangers", "Interceding for others"],
            virtues: ["faith", "obedience", "hope"],
            works: [SaintWork(title: "The covenant with God", note: "Genesis 12–25.")],
            prayer: "Abraham, father in faith, pray for me when God asks me to step into the unknown. Help me trust his promises. Amen.",
            practice: SuggestedPractice(title: "Welcome a stranger", detail: "Make someone new feel at home", category: .charity),
            reflection: "Where is God asking me to go without knowing the whole road?",
            patronage: ["Travelers", "Those who wait on God’s promises"], symbol: "star.circle",
            martyrology: MonthDay(month: 10, day: 9)
        ),
        witness(
            "moses", "Moses",
            epithet: "Lawgiver and friend of God", lifespan: "c. 13th century BC", place: "Egypt and Sinai",
            group: .oldTestament, feasts: [],
            story: [
                "Saved as a baby in a basket on the Nile and raised in Pharaoh’s house, Moses fled to Midian, where God spoke to him from a burning bush and sent him to free his people.",
                "He led Israel out of Egypt, through the sea, and across the desert for forty years, received the Ten Commandments on Sinai, and spoke with God “face to face, as a man speaks to his friend” (Exodus 33:11). He died within sight of the Promised Land."
            ],
            habits: ["Speaking with God in the tent of meeting", "Interceding for a stubborn people", "Patience in the desert"],
            virtues: ["meekness", "obedience", "perseverance"],
            works: [SaintWork(title: "The Ten Commandments", note: "Exodus 20; Deuteronomy 5.")],
            prayer: "Moses, friend of God, pray for leaders and for all who feel unready for what God asks. Help me keep his commandments with a free heart. Amen.",
            practice: SuggestedPractice(title: "Pray the Commandments", detail: "Read Exodus 20 slowly as an examination", category: .scripture),
            reflection: "What “burning bush” has caught my attention lately?",
            patronage: ["Lawgivers", "Leaders"], symbol: "flame",
            martyrology: MonthDay(month: 9, day: 4)
        ),
        witness(
            "elijah", "Elijah the Prophet",
            epithet: "The still, small voice", lifespan: "9th century BC", place: "Israel and Mount Carmel",
            group: .oldTestament, feasts: [],
            story: [
                "Elijah stood against King Ahab and the prophets of Baal on Mount Carmel, calling down fire to show that the Lord alone is God.",
                "Fleeing for his life, he heard God not in wind, earthquake, or fire but in “a still small voice” on Mount Horeb. He was taken up to heaven in a chariot of fire, and he appeared with Moses beside Jesus at the Transfiguration. Carmelites honor him as their spiritual father."
            ],
            habits: ["Listening for God in silence", "Courage before kings", "Solitude on the mountain"],
            virtues: ["fortitude", "faith", "religion"],
            works: [SaintWork(title: "The contest on Mount Carmel", note: "1 Kings 18.")],
            prayer: "Elijah, prophet of fire and of silence, help me hear the quiet voice of God and speak the truth bravely. Amen.",
            practice: SuggestedPractice(title: "Five minutes of silence", detail: "Sit quietly and listen for God", category: .prayer),
            reflection: "Am I listening for God only in the dramatic, or in the quiet?",
            patronage: ["Carmelites", "Prophets"], symbol: "flame.fill",
            martyrology: MonthDay(month: 7, day: 20)
        ),
        witness(
            "kingDavid", "King David",
            epithet: "A man after God’s own heart", lifespan: "c. 1040–970 BC", place: "Bethlehem and Jerusalem",
            group: .oldTestament, feasts: [],
            story: [
                "The youngest son of Jesse, David was a shepherd boy from Bethlehem anointed by Samuel, who killed the giant Goliath with a sling and became king of Israel.",
                "He made Jerusalem his capital and brought the Ark of the Covenant there, dancing before it. He sinned gravely with Bathsheba, repented with his whole heart, and is remembered as the singer of the Psalms. Jesus is called the Son of David."
            ],
            habits: ["Praying in song", "Honest repentance", "Trust in battle"],
            virtues: ["piety", "fortitude", "humility"],
            works: [SaintWork(title: "The Psalms", note: "Many are attributed to him, among them Psalm 51, the Miserere.")],
            prayer: "King David, singer of the Psalms, teach me to praise God with my whole heart and to repent honestly when I fall. Amen.",
            practice: SuggestedPractice(title: "Pray a psalm", detail: "Pray Psalm 23 or Psalm 51", category: .scripture),
            reflection: "What would I say to God if I wrote him a song today?",
            patronage: ["Musicians", "Poets", "Penitents"], symbol: "music.note",
            martyrology: MonthDay(month: 12, day: 29)
        ),
        witness(
            "noah", "Noah",
            epithet: "He walked with God", lifespan: "Before recorded history", place: "The ark",
            group: .oldTestament, feasts: [],
            story: [
                "In a world filled with violence, Genesis says, “Noah was a just and perfect man, and walked with God.” God told him to build an ark for his family and every kind of living creature.",
                "After the flood, God made a covenant with Noah and with all the earth, setting the rainbow in the sky as its sign. The Church sees in the ark a figure of Baptism and of the Church herself."
            ],
            habits: ["Obeying when others mocked", "Patient, steady work", "Care for God’s creatures"],
            virtues: ["obedience", "perseverance", "faith"],
            works: [SaintWork(title: "The ark", note: "Genesis 6–9.")],
            prayer: "Noah, just man, pray for me when doing right is unpopular. Help me care for all of God’s creation. Amen.",
            practice: SuggestedPractice(title: "Care for creation", detail: "Do one thing today to care for the earth", category: .service),
            reflection: "What good work is God asking me to keep building, even if no one understands?",
            patronage: ["Shipbuilders", "Sailors"], symbol: "rainbow",
            martyrology: MonthDay(month: 11, day: 18)
        ),
        witness(
            "adamAndEve", "Adam and Eve",
            epithet: "Our first parents", lifespan: "The beginning", place: "The garden of Eden",
            group: .oldTestament, feasts: [],
            story: [
                "God made man and woman in his own image and set them in the garden. By their disobedience, sin and death entered the world.",
                "Yet God promised them a Redeemer (Genesis 3:15). Eastern and Western tradition remember them on December 24, the eve of Christ’s birth, as the first to be redeemed by the New Adam."
            ],
            habits: ["Tending the garden", "Beginning again after a fall"],
            virtues: ["hope", "humility"],
            works: [SaintWork(title: "The first promise of a Savior", note: "Genesis 3:15, the Protoevangelium.")],
            prayer: "Adam and Eve, our first parents, pray for all who have fallen and long to begin again. Help me trust the mercy of the New Adam. Amen.",
            practice: SuggestedPractice(title: "Begin again", detail: "Go to confession, or make an act of contrition", category: .prayer),
            reflection: "Where do I need to stop hiding from God?",
            patronage: ["Gardeners", "Married couples"], symbol: "leaf",
            martyrology: MonthDay(month: 12, day: 24)
        ),
        witness(
            "samuel", "Samuel the Prophet",
            epithet: "Speak, Lord, for your servant is listening", lifespan: "11th century BC", place: "Shiloh and Ramah",
            group: .oldTestament, feasts: [],
            story: [
                "Samuel was the son of Hannah, who had prayed for a child for years and gave him to serve the Lord at Shiloh. As a boy he heard God call his name in the night and answered, “Speak, Lord, for thy servant heareth.”",
                "He became prophet and judge over Israel, anointed Saul as its first king, and later anointed the shepherd boy David."
            ],
            habits: ["Listening for God’s call", "Praying for his people"],
            virtues: ["obedience", "justice", "piety"],
            works: [SaintWork(title: "The anointing of David", note: "1 Samuel 16.")],
            prayer: "Samuel, you answered God’s call as a child. Pray for young people listening for their vocation, and help me say, “Speak, Lord, I am listening.” Amen.",
            practice: SuggestedPractice(title: "Pray for vocations", detail: "Pray for someone discerning their call", category: .prayer),
            reflection: "Is God calling my name in some way I haven’t noticed?",
            patronage: ["Those discerning a vocation"], symbol: "ear",
            martyrology: MonthDay(month: 8, day: 20)
        ),
        witness(
            "jonah", "Jonah the Prophet",
            epithet: "The prophet who ran away", lifespan: "8th century BC", place: "Joppa and Nineveh",
            group: .oldTestament, feasts: [],
            story: [
                "Told to preach to Nineveh, Israel’s enemy, Jonah fled by ship in the other direction. Thrown overboard in a storm, he was swallowed by a great fish and prayed from its belly for three days.",
                "Set on dry land, he preached, and all Nineveh repented. Jonah sulked at God’s mercy, and God gently taught him to love what God loves. Jesus called his three days in the fish a sign of the Resurrection."
            ],
            habits: ["Praying from the depths", "Learning mercy"],
            virtues: ["mercy", "obedience"],
            works: [SaintWork(title: "The repentance of Nineveh", note: "Jonah 3.")],
            prayer: "Jonah, you ran from God and were found. Pray for me when I resist his call, and teach me to rejoice in his mercy for others. Amen.",
            practice: SuggestedPractice(title: "Pray for an enemy", detail: "Ask God’s mercy for someone you resent", category: .prayer),
            reflection: "Whom do I secretly wish God would not forgive?",
            patronage: ["Sailors", "Those running from God"], symbol: "water.waves",
            martyrology: MonthDay(month: 9, day: 21)
        ),
        witness(
            "esther", "Queen Esther",
            epithet: "For such a time as this", lifespan: "5th century BC", place: "Susa, Persia",
            group: .oldTestament, feasts: [],
            story: [
                "Esther was a young Jewish woman raised by her cousin Mordecai, who became queen of Persia. When a royal official plotted to destroy her people, Mordecai told her she may have come to the kingdom “for such a time as this.”",
                "After three days of fasting and prayer, she went to the king unbidden, at the risk of her life, and saved her people. The Church sees in her a figure of Mary, who intercedes for us."
            ],
            habits: ["Fasting before decisions", "Courage to speak", "Prayer in distress"],
            virtues: ["fortitude", "prudence", "piety"],
            works: [SaintWork(title: "Her prayer", note: "Esther 14 (Greek text): “Help me, who am alone and have no helper but thee.”")],
            prayer: "Queen Esther, you spoke up when silence was safer. Help me use whatever place I have to protect those in danger. Amen.",
            practice: SuggestedPractice(title: "Speak up for someone", detail: "Defend someone who cannot defend themselves", category: .charity),
            reflection: "Why might God have put me where I am “for such a time as this”?",
            patronage: ["Queens", "The Jewish people"], symbol: "crown",
            martyrology: MonthDay(month: 7, day: 1)
        ),
        witness(
            "jobOfUz", "Job",
            epithet: "The Lord gave, and the Lord hath taken away", lifespan: "Ancient Israel’s wisdom", place: "The land of Uz",
            group: .oldTestament, feasts: [],
            story: [
                "Job was a just and wealthy man who lost his children, his goods, and his health in a single season. Sitting in ashes, he said, “The Lord gave, and the Lord hath taken away: blessed be the name of the Lord.”",
                "He argued honestly with God and refused his friends’ easy explanations, until God spoke to him from the whirlwind. Job is the Bible’s great witness that suffering is not always punishment, and that we may bring our questions to God."
            ],
            habits: ["Honest prayer in grief", "Refusing to curse God"],
            virtues: ["patience", "perseverance", "faith"],
            works: [SaintWork(title: "The Book of Job", note: "Wisdom literature of the Old Testament.")],
            prayer: "Job, patient sufferer, pray for all who are grieving or sick. Help me bring my hardest questions to God and not walk away. Amen.",
            practice: SuggestedPractice(title: "Sit with someone suffering", detail: "Visit or call someone who is grieving", category: .charity),
            reflection: "What question am I afraid to ask God out loud?",
            patronage: ["The suffering", "The grieving"], symbol: "cloud.rain",
            martyrology: MonthDay(month: 5, day: 10)
        ),
        // MARK: New Testament
        witness(
            "zechariahAndElizabeth", "Saints Zechariah and Elizabeth",
            epithet: "Parents of John the Baptist", lifespan: "1st century BC", place: "The hill country of Judea",
            group: .apostles, feasts: [],
            story: [
                "Zechariah was a priest and Elizabeth his wife, “both just before God,” but childless into old age. While Zechariah served in the Temple, the angel Gabriel told him they would have a son, and he was struck mute for doubting.",
                "Elizabeth conceived, and when her cousin Mary came to visit, the child leapt in her womb and she cried out, “Blessed art thou among women.” At John’s naming, Zechariah’s voice returned and he sang the Benedictus, prayed by the Church every morning."
            ],
            habits: ["Faithful Temple service", "Waiting on God in old age"],
            virtues: ["hope", "patience", "piety"],
            works: [SaintWork(title: "The Benedictus", note: "Luke 1:68–79, the Church’s morning canticle.")],
            prayer: "Saints Zechariah and Elizabeth, pray for couples longing for a child and for all who wait on God. Help me greet Christ with joy. Amen.",
            practice: SuggestedPractice(title: "Pray the Benedictus", detail: "Pray Luke 1:68–79 in the morning", category: .prayer),
            reflection: "What have I stopped hoping God will do?",
            patronage: ["Expectant parents", "Couples hoping for a child"], symbol: "person.2",
            martyrology: MonthDay(month: 9, day: 23)
        ),
        witness(
            "dismas", "Saint Dismas",
            epithet: "The Good Thief", lifespan: "Died c. AD 30", place: "Calvary, Jerusalem",
            group: .apostles, feasts: [],
            story: [
                "Crucified beside Jesus, one of two criminals mocked him. The other — remembered by tradition as Dismas — rebuked him, admitted his own guilt, and said, “Lord, remember me when thou shalt come into thy kingdom.”",
                "Jesus answered, “This day thou shalt be with me in paradise” (Luke 23:43). He is the only person in the Gospels whom Jesus promised heaven by name and day."
            ],
            habits: ["Admitting his guilt", "Turning to Jesus at the last"],
            virtues: ["humility", "hope", "truthfulness"],
            works: [SaintWork(title: "His prayer on the cross", note: "Luke 23:42.")],
            prayer: "Saint Dismas, you turned to Jesus at the very end. Pray for prisoners, for the dying, and for me: Jesus, remember me. Amen.",
            practice: SuggestedPractice(title: "Pray for prisoners", detail: "Remember those in prison in your prayer", category: .prayer),
            reflection: "Is it too late for anyone I know? Is it too late for me?",
            patronage: ["Prisoners", "The dying", "Repentant sinners"], symbol: "cross",
            martyrology: MonthDay(month: 3, day: 25)
        ),
        witness(
            "veronica", "Saint Veronica",
            epithet: "She wiped the face of Jesus", lifespan: "1st century", place: "Jerusalem",
            group: .apostles, feasts: [],
            story: [
                "Tradition remembers Veronica as a woman of Jerusalem who, as Jesus carried his cross, stepped out of the crowd and wiped his face with her veil, and found his image left upon it.",
                "Her act is the Sixth Station of the Cross. Her name is often read as “true image,” and her small, brave kindness is a model for comforting Christ in the suffering."
            ],
            habits: ["Stepping out of the crowd", "Comforting the suffering"],
            virtues: ["kindness", "fortitude", "mercy"],
            works: [SaintWork(title: "The Sixth Station of the Cross", note: "Veronica wipes the face of Jesus.")],
            prayer: "Saint Veronica, you comforted Jesus when no one else would. Help me see his face in those who suffer, and not look away. Amen.",
            practice: SuggestedPractice(title: "A small comfort", detail: "Do one kind thing for someone who is struggling", category: .charity),
            reflection: "Whose face of suffering is God asking me to notice today?",
            patronage: ["Photographers", "Laundry workers"], symbol: "hand.raised",
            martyrology: MonthDay(month: 7, day: 12)
        ),
        witness(
            "zacchaeus", "Saint Zacchaeus",
            epithet: "Come down, for today I must stay at your house", lifespan: "1st century", place: "Jericho",
            group: .apostles, feasts: [],
            story: [
                "Zacchaeus was a rich chief tax collector of Jericho, too short to see Jesus over the crowd, so he climbed a sycamore tree.",
                "Jesus stopped, called him by name, and invited himself to his house. Zacchaeus gave half his goods to the poor and repaid fourfold anyone he had cheated. “This day is salvation come to this house,” Jesus said (Luke 19:9)."
            ],
            habits: ["Seeking Jesus eagerly", "Making restitution"],
            virtues: ["justice", "generosity", "humility"],
            works: [SaintWork(title: "His restitution", note: "Luke 19:1–10.")],
            prayer: "Saint Zacchaeus, you climbed a tree to see Jesus and came down changed. Help me make right what I have done wrong. Amen.",
            practice: SuggestedPractice(title: "Make something right", detail: "Repay or apologize for a wrong you did", category: .charity),
            reflection: "What tree do I need to climb to see Jesus more clearly?",
            patronage: ["Tax collectors", "Those who seek Christ"], symbol: "tree",
            martyrology: MonthDay(month: 8, day: 20)
        ),
        witness(
            "lydia", "Saint Lydia",
            epithet: "The first convert in Europe", lifespan: "1st century", place: "Philippi, Macedonia",
            group: .apostles, feasts: [],
            story: [
                "Lydia was a businesswoman from Thyatira, a seller of purple cloth, who prayed with other women by the river at Philippi. “The Lord opened her heart” to Paul’s preaching (Acts 16:14).",
                "She and her household were baptized — the first recorded converts in Europe — and she opened her home to Paul and his companions, where the church of Philippi gathered."
            ],
            habits: ["Prayer by the river", "Hospitality", "Using her business for the Church"],
            virtues: ["generosity", "faith"],
            works: [SaintWork(title: "The house church at Philippi", note: "Acts 16:11–15, 40.")],
            prayer: "Saint Lydia, the Lord opened your heart. Open mine, and help me use my work and my home to serve his Church. Amen.",
            practice: SuggestedPractice(title: "Open your home", detail: "Invite someone for a meal", category: .charity),
            reflection: "How could my work or my home serve God’s people?",
            patronage: ["Businesswomen", "Dyers"], symbol: "briefcase",
            martyrology: MonthDay(month: 8, day: 3)
        ),
        witness(
            "aquilaAndPriscilla", "Saints Aquila and Priscilla",
            epithet: "Co-workers in Christ Jesus", lifespan: "1st century", place: "Rome, Corinth, and Ephesus",
            group: .apostles, feasts: [],
            story: [
                "Aquila and his wife Priscilla were Jewish Christian tentmakers expelled from Rome under the emperor Claudius. In Corinth they took Paul in, worked beside him, and travelled with him to Ephesus.",
                "They taught the gifted preacher Apollos “the way of God more perfectly,” and hosted a church in their home. Paul says they “risked their own necks” for his life (Romans 16:3–4)."
            ],
            habits: ["Working side by side", "Teaching with gentleness", "A home open to the Church"],
            virtues: ["generosity", "fortitude", "charity"],
            works: [SaintWork(title: "The house church", note: "Romans 16:3–5; 1 Corinthians 16:19.")],
            prayer: "Saints Aquila and Priscilla, pray for married couples who serve the Church together. Help us make our homes places of faith. Amen.",
            practice: SuggestedPractice(title: "Serve together", detail: "Volunteer with your spouse or a friend", category: .service),
            reflection: "Whom could I help to understand the faith a little better?",
            patronage: ["Married couples", "Tentmakers"], symbol: "person.2",
            martyrology: MonthDay(month: 7, day: 8)
        ),
        // MARK: Africa
        witness(
            "benedictDaswa", "Blessed Benedict Daswa",
            epithet: "South Africa’s first blessed", lifespan: "1946–1990", place: "Limpopo, South Africa",
            group: .martyrs, feasts: [],
            story: [
                "Tshimangadzo Samuel Daswa was raised in the traditional religion of the Venda people, became Catholic as a young man, and took the name Benedict. He was a school principal, catechist, husband, and father of eight.",
                "When his village paid a witch doctor to find who had caused lightning strikes, Benedict refused to take part, teaching that witchcraft has no power over God’s creation. On February 2, 1990, he was ambushed and killed. He was beatified in 2015."
            ],
            habits: ["Teaching the faith in his village", "Sharing household work with his wife", "Refusing to compromise with fear"],
            virtues: ["fortitude", "faith", "justice"],
            works: [SaintWork(title: "His school and parish", note: "He led a school and helped build the church at Nweli.")],
            prayer: "Blessed Benedict Daswa, you would not give in to fear. Pray for families, teachers, and all who stand firm for the faith. Amen.",
            practice: SuggestedPractice(title: "Help at home", detail: "Take on a chore that usually falls to someone else", category: .service),
            reflection: "Where does fear push me to go along with the crowd?",
            patronage: ["Teachers", "Families", "South Africa"], symbol: "graduationcap",
            martyrology: MonthDay(month: 2, day: 1)
        ),
        witness(
            "isidoreBakanja", "Blessed Isidore Bakanja",
            epithet: "Martyr of the scapular", lifespan: "c. 1887–1909", place: "Belgian Congo",
            group: .martyrs, feasts: [],
            story: [
                "Isidore Bakanja was a young Congolese convert who worked on a rubber plantation. He wore the brown scapular of Our Lady of Mount Carmel and taught the other workers to pray.",
                "His employer, who hated the faith, ordered him to remove it. When he refused, he was beaten so badly he died of his wounds months later, forgiving the man who beat him. He was beatified in 1994."
            ],
            habits: ["Wearing the scapular", "Teaching coworkers to pray", "Forgiving his persecutor"],
            virtues: ["fortitude", "mercy", "faith"],
            works: [SaintWork(title: "His witness to fellow workers", note: "He catechized laborers on the plantation.")],
            prayer: "Blessed Isidore, you forgave the one who struck you. Pray for workers who are mistreated, and help me forgive. Amen.",
            practice: SuggestedPractice(title: "Forgive someone", detail: "Pray for a person who has hurt you", category: .prayer),
            reflection: "Whom do I need to forgive?",
            patronage: ["Catechists", "Workers", "Congo"], symbol: "cross",
            martyrology: MonthDay(month: 8, day: 12)
        ),
        witness(
            "anuarite", "Blessed Clementine Anuarite Nengapeta",
            epithet: "Virgin and martyr of Congo", lifespan: "1939–1964", place: "Isiro, Congo",
            group: .martyrs, feasts: [],
            story: [
                "Anuarite joined the Holy Family Sisters (Jamaa Takatifu) in the Congo and taught children. During the Simba rebellion of 1964, rebels seized her community.",
                "A rebel officer demanded she become his wife. She refused, saying she had given herself to Christ, and was killed on December 1, 1964, forgiving her killer. Pope John Paul II beatified her in Kinshasa in 1985."
            ],
            habits: ["Teaching children", "Joyful community life", "Forgiving at the last"],
            virtues: ["chastity", "fortitude", "mercy"],
            works: [SaintWork(title: "Her witness of consecrated life", note: "The first Bantu woman beatified.")],
            prayer: "Blessed Anuarite, pray for women in danger and for all religious sisters. Help me stay faithful to what I have promised God. Amen.",
            practice: SuggestedPractice(title: "Pray for religious sisters", detail: "Pray for the sisters who serve near you", category: .prayer),
            reflection: "What promise to God do I need to renew?",
            patronage: ["Religious sisters", "Congo", "Women in danger"], symbol: "heart",
            martyrology: MonthDay(month: 12, day: 1)
        ),
        witness(
            "cyprianTansi", "Blessed Cyprian Michael Iwene Tansi",
            epithet: "Nigerian priest and monk", lifespan: "1903–1964", place: "Nigeria and Leicestershire, England",
            group: .founders, feasts: [],
            story: [
                "Iwene Tansi was born in Igboezunu, Nigeria, became a teacher, and in 1937 was among the first priests ordained in the Archdiocese of Onitsha. He was known for tireless visits to his parishioners and for his care for women and families.",
                "In 1950 he entered the Cistercian abbey of Mount Saint Bernard in England as Father Cyprian, hoping to bring monastic life back to Africa. He died there in 1964 and was beatified by Pope John Paul II in Nigeria in 1998."
            ],
            habits: ["Walking miles to visit his people", "Long hours of prayer", "Monastic silence"],
            virtues: ["piety", "humility", "diligence"],
            works: [SaintWork(title: "His parishes in Onitsha", note: "Where he built schools and churches.")],
            prayer: "Blessed Cyprian, priest and monk, pray for the Church in Africa and for priests. Help me find God in work and in silence. Amen.",
            practice: SuggestedPractice(title: "Pray for priests", detail: "Pray for your parish priest by name", category: .prayer),
            reflection: "Where could I make room for silence today?",
            patronage: ["Nigeria", "Priests"], symbol: "building.columns",
            martyrology: MonthDay(month: 1, day: 20)
        ),
        witness(
            "victoriaRasoamanarivo", "Blessed Victoria Rasoamanarivo",
            epithet: "Pillar of the Church in Madagascar", lifespan: "1848–1894", place: "Antananarivo, Madagascar",
            group: .holyLives, feasts: [],
            story: [
                "Born into a noble Malagasy family, Victoria became Catholic as a girl through the Sisters of St. Joseph of Cluny. She was married to a cruel and unfaithful husband and stayed with him, praying for his conversion until he was baptized before he died.",
                "When the French missionaries were expelled from 1883 to 1886, she organized the Catholic laity, kept the churches open, and protected the faithful. She was beatified in 1989."
            ],
            habits: ["Daily Mass and long prayer", "Faithfulness in a hard marriage", "Leading the laity"],
            virtues: ["fortitude", "patience", "faith"],
            works: [SaintWork(title: "The Catholic Union", note: "Lay leadership that kept the Church alive in Madagascar.")],
            prayer: "Blessed Victoria, you kept the faith alive when the priests were gone. Pray for lay leaders and for those in difficult marriages. Amen.",
            practice: SuggestedPractice(title: "Serve your parish", detail: "Offer to help with one parish task", category: .service),
            reflection: "What could I do for my parish that no one is asking me to do?",
            patronage: ["Madagascar", "Lay leaders", "Wives"], symbol: "building.columns",
            martyrology: MonthDay(month: 8, day: 21)
        ),
        witness(
            "daudiOkeloJildoIrwa", "Blessed Daudi Okelo and Jildo Irwa",
            epithet: "Young catechists of Uganda", lifespan: "Died 1918", place: "Paimol, Uganda",
            group: .martyrs, feasts: [],
            story: [
                "Daudi Okelo and Jildo Irwa were young Acholi catechists, about sixteen and twelve, trained by the Comboni Missionaries and sent to teach the faith in the village of Paimol.",
                "In October 1918 they refused to stop teaching when threatened and were killed with spears. Pope John Paul II beatified them in 2002."
            ],
            habits: ["Teaching prayers and catechism", "Courage together"],
            virtues: ["fortitude", "faith", "perseverance"],
            works: [SaintWork(title: "Their catechism in Paimol", note: "Teaching children and families to pray.")],
            prayer: "Blessed Daudi and Jildo, young catechists, pray for children and teenagers who share their faith. Give me your courage. Amen.",
            practice: SuggestedPractice(title: "Teach a prayer", detail: "Teach a child the Our Father or Hail Mary", category: .service),
            reflection: "Who taught me the faith, and whom am I teaching?",
            patronage: ["Catechists", "Uganda", "Young people"], symbol: "book",
            martyrology: MonthDay(month: 10, day: 20)
        ),
        // MARK: Society of Jesus
        witness(
            "albertoHurtado", "Saint Alberto Hurtado",
            epithet: "Christ goes about our streets", lifespan: "1901–1952", place: "Santiago, Chile",
            group: .americas, feasts: [],
            story: [
                "Alberto Hurtado grew up poor after his father’s early death, studied law, and entered the Jesuits. Back in Chile he taught, wrote, and challenged comfortable Catholics to see Christ in the poor.",
                "In 1944 he founded the Hogar de Cristo, homes for the homeless, driving his green pickup truck through Santiago at night to gather children from the streets. He died of cancer at fifty-one and was canonized in 2005."
            ],
            habits: ["Night rounds for the homeless", "Retreats for young people", "Joy under pressure"],
            virtues: ["charity", "justice", "solidarity"],
            works: [SaintWork(title: "Hogar de Cristo", note: "Founded 1944; still one of Chile’s largest charities.")],
            quote: SaintQuote(text: "Content, Lord, content.", source: "His usual answer when asked how he was"),
            prayer: "Saint Alberto, you saw Christ on the streets of Santiago. Help me see him in the homeless and answer with joy. Amen.",
            practice: SuggestedPractice(title: "Help someone without a home", detail: "Give to a shelter or bring food to someone", category: .charity),
            reflection: "What would Christ do in my place today?",
            patronage: ["Chile", "Social workers", "The homeless"], symbol: "car",
            martyrology: MonthDay(month: 8, day: 18)
        ),
        witness(
            "peterFaber", "Saint Peter Faber",
            epithet: "The quiet companion", lifespan: "1506–1546", place: "Savoy, Paris, and across Europe",
            group: .founders, feasts: [],
            story: [
                "Peter Faber was a shepherd boy from Savoy who roomed with Ignatius of Loyola and Francis Xavier at the University of Paris. He was the first of the companions to be ordained a priest, and he said the Mass at which they made their vows in 1534.",
                "He traveled across Germany, Spain, and Portugal, renewing the Church through conversation, retreats, and gentleness rather than argument. Pope Francis canonized him in 2013."
            ],
            habits: ["Giving the Spiritual Exercises", "Gentle conversation", "Keeping a spiritual diary"],
            virtues: ["meekness", "kindness", "humility"],
            works: [SaintWork(title: "The Memoriale", note: "His spiritual diary.")],
            prayer: "Saint Peter Faber, you won hearts by gentleness. Help me speak of God with kindness and listen well. Amen.",
            practice: SuggestedPractice(title: "A gentle conversation", detail: "Listen fully to someone before you answer", category: .charity),
            reflection: "Do I argue people toward God, or love them toward him?",
            patronage: ["Retreat directors"], symbol: "bubble.left.and.bubble.right",
            martyrology: MonthDay(month: 8, day: 2)
        ),
        witness(
            "stanislausKostka", "Saint Stanislaus Kostka",
            epithet: "I was born for greater things", lifespan: "1550–1568", place: "Poland, Vienna, and Rome",
            group: .holyLives, feasts: [],
            story: [
                "Stanislaus was the son of a Polish noble, sent to school in Vienna, where his brother mocked his piety. Refused by the Jesuits there without his father’s consent, he walked some 450 miles to Germany and on to Rome.",
                "St. Francis Borgia received him into the novitiate in Rome. He died there at eighteen, nine months later, on the feast of the Assumption. He was canonized in 1726."
            ],
            habits: ["Devotion to the Eucharist and to Mary", "Steady through mockery"],
            virtues: ["perseverance", "piety", "chastity"],
            works: [SaintWork(title: "His walk to Rome", note: "From Vienna to the Jesuit novitiate.")],
            quote: SaintQuote(text: "I was born for greater things.", source: "Attributed to Stanislaus Kostka"),
            prayer: "Saint Stanislaus, you followed God’s call at any cost. Pray for young people seeking their vocation. Amen.",
            practice: SuggestedPractice(title: "Pray for young people", detail: "Pray for a teenager you know", category: .prayer),
            reflection: "What greater thing might God be calling me to?",
            patronage: ["Novices", "Students", "Poland"], symbol: "figure.walk",
            martyrology: MonthDay(month: 11, day: 13)
        ),
        witness(
            "johnBerchmans", "Saint John Berchmans",
            epithet: "Holiness in little things", lifespan: "1599–1621", place: "Diest, Belgium, and Rome",
            group: .holyLives, feasts: [],
            story: [
                "John Berchmans was the son of a shoemaker in Flanders. He entered the Jesuits and was sent to study in Rome.",
                "He was known not for great deeds but for doing ordinary things perfectly and cheerfully, saying that his greatest penance was common life. He died at twenty-two and was canonized in 1888."
            ],
            habits: ["Doing small duties well", "Serving at the altar", "Cheerfulness in community"],
            virtues: ["diligence", "humility", "obedience"],
            works: [SaintWork(title: "His rosary, crucifix, and rule book", note: "Held at his deathbed: “These are my three treasures.”")],
            prayer: "Saint John Berchmans, you served God in little things. Pray for altar servers, and help me do my ordinary work with love. Amen.",
            practice: SuggestedPractice(title: "Do one small thing perfectly", detail: "Give full care to an ordinary task", category: .temperance),
            reflection: "What little thing could I do with great love today?",
            patronage: ["Altar servers", "Young people"], symbol: "flame",
            martyrology: MonthDay(month: 11, day: 26)
        ),
        witness(
            "edmundCampion", "Saint Edmund Campion",
            epithet: "The cost is reckoned", lifespan: "1540–1581", place: "London and Oxford, England",
            group: .martyrs, feasts: [],
            story: [
                "Edmund Campion was the brightest scholar of his generation at Oxford, admired by Queen Elizabeth I. Troubled in conscience, he left England, became Catholic, and joined the Jesuits.",
                "In 1580 he returned secretly to England to minister to Catholics, wrote his “Challenge to the Privy Council,” and was betrayed, tortured, and executed at Tyburn on December 1, 1581. He was canonized in 1970 among the Forty Martyrs of England and Wales."
            ],
            habits: ["Preaching in secret", "Celebrating Mass at great risk", "Courtesy toward his accusers"],
            virtues: ["fortitude", "truthfulness", "faith"],
            works: [SaintWork(title: "Campion’s Brag", note: "His open letter to the Privy Council, 1580.")],
            quote: SaintQuote(text: "The expense is reckoned, the enterprise is begun; it is of God, it cannot be withstood.", source: "Challenge to the Privy Council, 1580"),
            prayer: "Saint Edmund Campion, you counted the cost and gave everything. Pray for persecuted Christians, and make me brave. Amen.",
            practice: SuggestedPractice(title: "Pray for persecuted Christians", detail: "Remember them at your next Mass", category: .prayer),
            reflection: "What would it cost me to live my faith openly?",
            patronage: ["England", "Persecuted Catholics"], symbol: "scroll",
            martyrology: MonthDay(month: 12, day: 1)
        ),
        witness(
            "claudeLaColombiere", "Saint Claude La Colombière",
            epithet: "Apostle of the Sacred Heart", lifespan: "1641–1682", place: "Paray-le-Monial, France, and London",
            group: .founders, feasts: [],
            story: [
                "A French Jesuit priest, Claude La Colombière was sent to Paray-le-Monial as confessor to the Visitation nuns, where he became the spiritual director of St. Margaret Mary Alacoque and helped spread the devotion to the Sacred Heart of Jesus.",
                "As chaplain in London he was imprisoned during the anti-Catholic panic of 1678 and expelled, his health ruined. He died at forty-one and was canonized in 1992."
            ],
            habits: ["Trust in the Sacred Heart", "Careful spiritual direction", "A retreat journal"],
            virtues: ["hope", "humility", "faith"],
            works: [SaintWork(title: "Act of Confidence in God", note: "His prayer of trust, still widely prayed.")],
            prayer: "Saint Claude, apostle of the Sacred Heart, teach me to trust Jesus completely. Amen.",
            practice: SuggestedPractice(title: "The Sacred Heart novena", detail: "Pray it today from Practice", category: .prayer),
            reflection: "What am I still trying to carry without trusting God?",
            patronage: ["Spiritual directors", "Devotees of the Sacred Heart"], symbol: "heart",
            martyrology: MonthDay(month: 2, day: 15)
        )
    ]
}

// MARK: - Witnesses from the Catholic Apostolate Center calendar

nonisolated extension SaintLibrary {

    /// Saints and blesseds from the Catholic Apostolate Center’s feast-day
    /// calendar who are not in the USCCB Mass calendar, each with the day
    /// they are remembered.
    static let apostolateCenterWitnesses: [SaintProfile] = [
        witness(
            "margueriteBourgeoys", "Saint Marguerite Bourgeoys",
            epithet: "Teacher of New France", lifespan: "1620–1700", place: "Troyes, France, and Montréal",
            group: .americas, feasts: [],
            story: [
                "Marguerite Bourgeoys left France in 1653 for the small colony of Ville-Marie, now Montréal, and opened its first school in a stone stable in 1658.",
                "She founded the Congregation of Notre-Dame, sisters who lived among the people rather than in a cloister, teaching girls of French and First Nations families. She was canonized in 1982."
            ],
            habits: ["Teaching the poor", "Living among ordinary people", "Trust in hardship"],
            virtues: ["diligence", "charity", "humility"],
            works: [SaintWork(title: "The Congregation of Notre-Dame", note: "Founded in Montréal, 1658 onward.")],
            prayer: "Saint Marguerite, teacher and pioneer, pray for teachers and for all who start something new for God. Amen.",
            practice: SuggestedPractice(title: "Help someone learn", detail: "Tutor, read with, or teach someone", category: .service),
            reflection: "Where could I bring the Gospel simply by being present?",
            patronage: ["Teachers", "Canada"], symbol: "graduationcap",
            martyrology: MonthDay(month: 1, day: 12)
        ),
        witness(
            "vincentPallotti", "Saint Vincent Pallotti",
            epithet: "Every Christian an apostle", lifespan: "1795–1850", place: "Rome, Italy",
            group: .founders, feasts: [],
            story: [
                "Vincent Pallotti was a Roman priest who taught that every baptized person, lay or ordained, is called to be an apostle.",
                "In 1835 he founded the Union of Catholic Apostolate, from which grew the Pallottine priests, brothers, and sisters. He served the poor, the sick, and soldiers, and was canonized in 1963."
            ],
            habits: ["Hearing confessions for hours", "Organizing lay people", "Caring for the poor of Rome"],
            virtues: ["charity", "humility", "diligence"],
            works: [SaintWork(title: "The Union of Catholic Apostolate", note: "Founded 1835.")],
            prayer: "Saint Vincent Pallotti, help me see that I am sent to share Christ wherever I am. Amen.",
            practice: SuggestedPractice(title: "Invite someone", detail: "Invite a friend to Mass or a parish event", category: .service),
            reflection: "Do I think of myself as an apostle?",
            patronage: ["Lay apostolate"], symbol: "person.3",
            martyrology: MonthDay(month: 1, day: 22)
        ),
        witness(
            "simeonStylites", "Saint Simeon Stylites",
            epithet: "The saint on the pillar", lifespan: "c. 390–459", place: "Near Aleppo, Syria",
            group: .holyLives, feasts: [],
            story: [
                "Simeon was a shepherd’s son who became a monk and, seeking solitude, began to live on top of a stone pillar, raising it higher over the years.",
                "He lived there for about thirty-seven years, praying and preaching to the crowds who came for counsel, among them emperors and pilgrims."
            ],
            habits: ["Constant prayer", "Counseling visitors", "Fasting"],
            virtues: ["perseverance", "religion", "temperance"],
            works: [SaintWork(title: "The pillar at Qal’at Sim’an", note: "Its ruins still stand in Syria.")],
            prayer: "Saint Simeon, you gave your whole life to prayer. Help me lift my heart to God above the noise of the day. Amen.",
            practice: SuggestedPractice(title: "Step away from noise", detail: "Spend an hour without your phone", category: .temperance),
            reflection: "What noise keeps me from praying?",
            patronage: ["Hermits"], symbol: "building.columns",
            martyrology: MonthDay(month: 1, day: 5)
        ),
        witness(
            "franciscoAndJacintaMarto", "Saints Francisco and Jacinta Marto",
            epithet: "The shepherd children of Fátima", lifespan: "1908–1919 and 1910–1920", place: "Fátima, Portugal",
            group: .holyLives, feasts: [],
            story: [
                "Francisco and Jacinta Marto were a brother and sister who, with their cousin Lúcia, saw the Blessed Virgin Mary six times at Fátima in 1917. She asked them to pray the Rosary for peace and the conversion of sinners.",
                "Francisco longed to console Jesus in the tabernacle; Jacinta offered sacrifices for sinners. Both died young in the influenza pandemic, and Pope Francis canonized them at Fátima in 2017."
            ],
            habits: ["The Rosary every day", "Small sacrifices for sinners", "Visits to the Blessed Sacrament"],
            virtues: ["piety", "charity", "patience"],
            works: [SaintWork(title: "The message of Fátima", note: "Prayer, penance, and the Rosary for peace.")],
            prayer: "Saints Francisco and Jacinta, pray for children and for peace in the world. Help me pray the Rosary with love. Amen.",
            practice: SuggestedPractice(title: "A Rosary for peace", detail: "Pray one decade for peace", category: .prayer),
            reflection: "What small sacrifice could I offer today for someone else?",
            patronage: ["Children", "The sick"], symbol: "sun.max",
            martyrology: MonthDay(month: 2, day: 20)
        ),
        witness(
            "clementHofbauer", "Saint Clement Mary Hofbauer",
            epithet: "Apostle of Vienna", lifespan: "1751–1820", place: "Moravia, Warsaw, and Vienna",
            group: .founders, feasts: [],
            story: [
                "Clement Hofbauer was a baker’s apprentice who became a Redemptorist priest. In Warsaw he ran a church with services all day long, schools, and an orphanage for twenty years until Napoleon’s troops expelled him.",
                "In Vienna he renewed Catholic life through preaching, confession, and friendship with students and artists. He was canonized in 1909."
            ],
            habits: ["Preaching every day", "Caring for orphans", "Friendship with young people"],
            virtues: ["perseverance", "charity", "hope"],
            works: [SaintWork(title: "St. Benno’s Church, Warsaw", note: "His center of mission and charity.")],
            prayer: "Saint Clement, you never gave up when your work was destroyed. Pray for me when I must begin again. Amen.",
            practice: SuggestedPractice(title: "Bake or cook for someone", detail: "Bring food to someone who needs it", category: .charity),
            reflection: "What setback is God asking me to bear with hope?",
            patronage: ["Vienna", "Bakers"], symbol: "birthday.cake",
            martyrology: MonthDay(month: 3, day: 15)
        ),
        witness(
            "rafqa", "Saint Rafqa",
            epithet: "Lebanon’s saint of suffering", lifespan: "1832–1914", place: "Himlaya and Jrebta, Lebanon",
            group: .holyLives, feasts: [],
            story: [
                "Rafqa (Rebecca) was a Maronite Catholic nun in Lebanon. In 1885 she asked to share in Christ’s sufferings, and soon after went blind and was gradually paralyzed.",
                "For nearly thirty years she bore pain with joy and gratitude, praying and spinning wool. She was canonized in 2001."
            ],
            habits: ["Offering pain with Christ", "Gratitude in illness", "Silent prayer"],
            virtues: ["patience", "gratitude", "fortitude"],
            works: [SaintWork(title: "The Lebanese Maronite Order", note: "Her monastery at Jrebta.")],
            prayer: "Saint Rafqa, pray for the sick and for all who suffer for a long time. Teach me to give thanks in every circumstance. Amen.",
            practice: SuggestedPractice(title: "Visit the sick", detail: "Call or visit someone who is ill", category: .charity),
            reflection: "Can I thank God even in what hurts?",
            patronage: ["The sick", "Lebanon"], symbol: "cross",
            martyrology: MonthDay(month: 3, day: 23)
        ),
        witness(
            "julieBilliart", "Saint Julie Billiart",
            epithet: "How good is the good God", lifespan: "1751–1816", place: "Cuvilly, France, and Namur, Belgium",
            group: .founders, feasts: [],
            story: [
                "Julie Billiart was a peasant woman who taught the catechism in her village. After a shock, she was paralyzed for some twenty-two years, yet kept teaching from her bed.",
                "In 1804 she founded the Sisters of Notre Dame de Namur to educate poor girls, and that same year she was healed and walked again. She was canonized in 1969."
            ],
            habits: ["Teaching the catechism", "Joy in illness", "Trust in God’s goodness"],
            virtues: ["hope", "patience", "diligence"],
            works: [SaintWork(title: "The Sisters of Notre Dame de Namur", note: "Founded 1804.")],
            quote: SaintQuote(text: "Ah, how good is the good God!", source: "Her favorite saying"),
            prayer: "Saint Julie, you trusted God’s goodness in sickness and in health. Help me say, “How good is the good God,” whatever comes. Amen.",
            practice: SuggestedPractice(title: "Name God’s goodness", detail: "Write down three gifts from today", category: .prayer),
            reflection: "Where have I seen God’s goodness today?",
            patronage: ["Teachers", "The sick"], symbol: "book",
            martyrology: MonthDay(month: 4, day: 8)
        ),
        witness(
            "rafaelArnaiz", "Saint Rafael Arnáiz Barón",
            epithet: "God alone", lifespan: "1911–1938", place: "Burgos and San Isidro de Dueñas, Spain",
            group: .holyLives, feasts: [],
            story: [
                "Rafael Arnáiz was a gifted architecture student who entered the Trappist monastery of San Isidro de Dueñas. Severe diabetes forced him to leave three times, and each time he returned, even as an oblate without vows.",
                "His notebooks show a young man learning to love God alone. He died at twenty-seven and was canonized in 2009."
            ],
            habits: ["Drawing and painting", "Monastic silence", "Accepting what he could not change"],
            virtues: ["humility", "perseverance", "obedience"],
            works: [SaintWork(title: "His spiritual writings", note: "Published as “God Alone.”")],
            prayer: "Saint Rafael, you kept returning to God when your plans were broken. Pray for young people living with illness. Amen.",
            practice: SuggestedPractice(title: "Pray before an icon", detail: "Spend time with a sacred image", category: .prayer),
            reflection: "What plan do I need to let God change?",
            patronage: ["Diabetics", "Young people"], symbol: "pencil.and.outline",
            martyrology: MonthDay(month: 4, day: 26)
        ),
        witness(
            "dymphna", "Saint Dymphna",
            epithet: "Patron of mental health", lifespan: "7th century", place: "Ireland and Geel, Belgium",
            group: .martyrs, feasts: [],
            story: [
                "Tradition holds that Dymphna was the daughter of an Irish chieftain who lost his mind with grief at his wife’s death. She fled with her confessor, St. Gerebernus, to Geel in Belgium.",
                "Her father found and killed her there. Geel became a place of care for people with mental illness, where families have welcomed them into their homes for centuries."
            ],
            habits: ["Chastity and courage", "Caring for the poor and sick"],
            virtues: ["fortitude", "chastity"],
            works: [SaintWork(title: "The care tradition of Geel", note: "Families taking in people with mental illness.")],
            prayer: "Saint Dymphna, pray for all who live with anxiety, depression, or mental illness, and for those who care for them. Amen.",
            practice: SuggestedPractice(title: "Check on someone", detail: "Reach out to a friend who is struggling", category: .charity),
            reflection: "Who around me might be quietly struggling?",
            patronage: ["Mental health", "Anxiety", "Caregivers"], symbol: "brain.head.profile",
            martyrology: MonthDay(month: 5, day: 15)
        ),
        witness(
            "paschalBaylon", "Saint Paschal Baylón",
            epithet: "Saint of the Eucharist", lifespan: "1540–1592", place: "Aragon and Valencia, Spain",
            group: .holyLives, feasts: [],
            story: [
                "Paschal Baylón was a shepherd boy who taught himself to read so he could pray the Office. He became a Franciscan lay brother, serving as porter and cook.",
                "He spent every free moment before the Blessed Sacrament. Pope Leo XIII named him patron of Eucharistic congresses and associations."
            ],
            habits: ["Adoration of the Eucharist", "Joyful service at the door"],
            virtues: ["piety", "humility", "kindness"],
            works: [SaintWork(title: "His life of adoration", note: "Patron of Eucharistic congresses since 1897.")],
            prayer: "Saint Paschal, you loved Jesus in the Eucharist above all. Draw me to the Blessed Sacrament. Amen.",
            practice: SuggestedPractice(title: "Adoration", detail: "Spend time before the Blessed Sacrament", category: .prayer),
            reflection: "When did I last sit quietly with Jesus in the Eucharist?",
            patronage: ["Eucharistic congresses", "Cooks", "Shepherds"], symbol: "sun.max",
            martyrology: MonthDay(month: 5, day: 17)
        ),
        witness(
            "stanleyRother", "Blessed Stanley Rother",
            epithet: "The shepherd cannot run", lifespan: "1935–1981", place: "Okarche, Oklahoma, and Santiago Atitlán, Guatemala",
            group: .americas, feasts: [],
            story: [
                "Stanley Rother was a farm boy from Oklahoma who struggled with Latin in seminary but was ordained in 1963. He served for thirteen years among the Tz’utujil Mayan people of Santiago Atitlán, Guatemala, learning their language and farming beside them.",
                "When death squads targeted catechists, he refused to abandon his people, writing, “The shepherd cannot run at the first sign of danger.” He was murdered in his rectory on July 28, 1981. He was beatified in 2017, the first U.S.-born martyr."
            ],
            habits: ["Working the fields with his people", "Learning their language", "Staying when it was dangerous"],
            virtues: ["fortitude", "charity", "solidarity"],
            works: [SaintWork(title: "The mission at Santiago Atitlán", note: "Including a radio station, clinic, and Tz’utujil New Testament.")],
            prayer: "Blessed Stanley, faithful shepherd, pray for missionaries and for the people of Guatemala. Give me courage to stay. Amen.",
            practice: SuggestedPractice(title: "Pray for missionaries", detail: "Pray for priests serving far from home", category: .prayer),
            reflection: "Whom am I tempted to abandon when things get hard?",
            patronage: ["Missionaries", "Oklahoma", "Guatemala"], symbol: "leaf",
            martyrology: MonthDay(month: 7, day: 28)
        ),
        witness(
            "solanusCasey", "Blessed Solanus Casey",
            epithet: "Thank God ahead of time", lifespan: "1870–1957", place: "Wisconsin and Detroit, Michigan",
            group: .americas, feasts: [],
            story: [
                "Bernard Casey was one of sixteen children of Irish immigrants in Wisconsin. He struggled in seminary and was ordained a Capuchin priest without permission to preach or hear confessions.",
                "As porter at St. Bonaventure Monastery in Detroit, he listened to thousands of visitors, prayed with them, and helped found the Capuchin Soup Kitchen during the Depression. He was beatified in 2017."
            ],
            habits: ["Greeting every visitor at the door", "Praying for the sick", "Gratitude in advance"],
            virtues: ["humility", "gratitude", "charity"],
            works: [SaintWork(title: "The Capuchin Soup Kitchen", note: "Detroit, founded 1929.")],
            quote: SaintQuote(text: "Thank God ahead of time.", source: "His frequent counsel to visitors"),
            prayer: "Blessed Solanus, humble doorkeeper, pray for the sick and the hungry. Teach me to thank God ahead of time. Amen.",
            practice: SuggestedPractice(title: "Thank God ahead of time", detail: "Thank God now for a prayer not yet answered", category: .prayer),
            reflection: "What am I worried about that I could thank God for in advance?",
            patronage: ["The sick", "Detroit"], symbol: "door.left.hand.open",
            martyrology: MonthDay(month: 7, day: 30)
        ),
        witness(
            "maryMacKillop", "Saint Mary MacKillop",
            epithet: "Australia’s first saint", lifespan: "1842–1909", place: "Melbourne and Sydney, Australia",
            group: .founders, feasts: [],
            story: [
                "Mary MacKillop was the daughter of Scottish immigrants in Australia. In 1866, with Fr. Julian Tenison Woods, she co-founded the Sisters of St. Joseph of the Sacred Heart to educate poor children in the bush.",
                "She was briefly excommunicated in 1871 after a dispute with a bishop, then fully restored. Her sisters spread across Australia and New Zealand, and in 2010 she became Australia’s first canonized saint."
            ],
            habits: ["Schools for the rural poor", "Forgiveness of those who wronged her"],
            virtues: ["perseverance", "meekness", "charity"],
            works: [SaintWork(title: "The Sisters of St. Joseph of the Sacred Heart", note: "The Josephites, founded 1866.")],
            quote: SaintQuote(text: "Never see a need without doing something about it.", source: "Attributed to Mary MacKillop"),
            prayer: "Saint Mary MacKillop, pray for children in poor and remote places, and for all who are treated unjustly in the Church. Amen.",
            practice: SuggestedPractice(title: "See a need, act", detail: "Do something about one need you notice", category: .charity),
            reflection: "What need have I been seeing without acting?",
            patronage: ["Australia", "Teachers"], symbol: "graduationcap",
            martyrology: MonthDay(month: 8, day: 8)
        ),
        witness(
            "michaelMcGivney", "Blessed Michael McGivney",
            epithet: "Founder of the Knights of Columbus", lifespan: "1852–1890", place: "Waterbury and New Haven, Connecticut",
            group: .americas, feasts: [],
            story: [
                "Michael McGivney was the son of Irish immigrants in Connecticut. As a young parish priest in New Haven, he saw families left destitute when fathers died.",
                "In 1882 he founded the Knights of Columbus, a fraternal society to support widows and orphans and strengthen Catholic men in faith. He died at thirty-eight during a pandemic and was beatified in 2020."
            ],
            habits: ["Visiting families in need", "Organizing men for charity", "Prison ministry"],
            virtues: ["charity", "solidarity", "diligence"],
            works: [SaintWork(title: "The Knights of Columbus", note: "Founded in New Haven, 1882.")],
            prayer: "Blessed Michael McGivney, pray for families in hardship and for parish priests. Help me care for widows and orphans. Amen.",
            practice: SuggestedPractice(title: "Help a family", detail: "Support a family going through a loss", category: .charity),
            reflection: "Which family near me could use help right now?",
            patronage: ["Knights of Columbus", "Parish priests"], symbol: "shield",
            martyrology: MonthDay(month: 8, day: 13)
        ),
        witness(
            "rochOfMontpellier", "Saint Roch",
            epithet: "Pilgrim of the plague", lifespan: "c. 1295–1327", place: "Montpellier, France, and Italy",
            group: .holyLives, feasts: [],
            story: [
                "Roch gave away his inheritance and set out as a pilgrim to Rome. In Italy he found towns struck by plague and stayed to nurse the sick.",
                "When he caught the plague himself, tradition says he withdrew to a forest, where a dog brought him bread each day. He is invoked against epidemics."
            ],
            habits: ["Nursing the sick", "Pilgrimage", "Poverty"],
            virtues: ["charity", "fortitude", "humility"],
            works: [SaintWork(title: "His care for plague victims", note: "In Acquapendente, Rome, and Piacenza.")],
            prayer: "Saint Roch, pray for the sick in every epidemic and for all who care for them. Amen.",
            practice: SuggestedPractice(title: "Thank a caregiver", detail: "Thank a nurse, doctor, or caregiver", category: .charity),
            reflection: "Whom could I care for at some cost to myself?",
            patronage: ["Dogs", "The sick", "Against epidemics"], symbol: "pawprint",
            martyrology: MonthDay(month: 8, day: 16)
        ),
        witness(
            "josephOfArimathea", "Saint Joseph of Arimathea",
            epithet: "He gave Jesus his tomb", lifespan: "1st century", place: "Jerusalem",
            group: .apostles, feasts: [],
            story: [
                "Joseph of Arimathea was a respected member of the council in Jerusalem and a secret disciple of Jesus.",
                "After the Crucifixion he went boldly to Pilate, asked for the body of Jesus, wrapped it in linen with Nicodemus, and laid it in his own new tomb."
            ],
            habits: ["Courage at the decisive moment", "Generosity with what he owned"],
            virtues: ["fortitude", "generosity", "piety"],
            works: [SaintWork(title: "The burial of Jesus", note: "Mark 15:42–46; John 19:38–42.")],
            prayer: "Saint Joseph of Arimathea, you gave Jesus what was yours. Pray for funeral workers and for all who care for the dead. Amen.",
            practice: SuggestedPractice(title: "Pray for the dead", detail: "Pray the Eternal Rest for someone who has died", category: .prayer),
            reflection: "What am I keeping for myself that I could give to Christ?",
            patronage: ["Funeral directors", "Pallbearers"], symbol: "leaf",
            martyrology: MonthDay(month: 8, day: 31)
        ),
        witness(
            "josephOfCupertino", "Saint Joseph of Cupertino",
            epithet: "Patron of students", lifespan: "1603–1663", place: "Cupertino and Osimo, Italy",
            group: .holyLives, feasts: [],
            story: [
                "Joseph was a clumsy, slow boy whom several religious houses turned away. The Franciscans finally took him in, first to care for the stable.",
                "Ordained a priest despite great difficulty with his studies, he became known for ecstasies in prayer, during which, witnesses said, he rose into the air. He was canonized in 1767."
            ],
            habits: ["Simple, joyful prayer", "Humble work", "Devotion to Mary"],
            virtues: ["humility", "obedience", "piety"],
            works: [SaintWork(title: "His life of prayer", note: "Spent at Assisi and Osimo.")],
            prayer: "Saint Joseph of Cupertino, pray for students before exams and for all who think they are not clever enough for God. Amen.",
            practice: SuggestedPractice(title: "Pray before studying", detail: "Begin study or work with a short prayer", category: .learning),
            reflection: "Do I think God loves only the gifted?",
            patronage: ["Students", "Test takers", "Air travelers"], symbol: "airplane",
            martyrology: MonthDay(month: 9, day: 18)
        ),
        witness(
            "thomasOfVillanova", "Saint Thomas of Villanova",
            epithet: "Father of the poor", lifespan: "1488–1555", place: "Castile and Valencia, Spain",
            group: .founders, feasts: [],
            story: [
                "Thomas was an Augustinian friar and university professor who became Archbishop of Valencia. He lived simply and gave most of his income to the poor.",
                "He fed hundreds at his door each day, cared for orphans, and sent the first Augustinian friars to Mexico. He was canonized in 1658."
            ],
            habits: ["Almsgiving every day", "Simple living", "Preaching"],
            virtues: ["generosity", "charity", "humility"],
            works: [SaintWork(title: "His charities in Valencia", note: "Daily food for the poor and care for orphans.")],
            prayer: "Saint Thomas of Villanova, father of the poor, help me share what I have with an open hand. Amen.",
            practice: SuggestedPractice(title: "Give to the poor", detail: "Give a meal or alms today", category: .charity),
            reflection: "What could I simplify to give more?",
            patronage: ["The poor", "Valencia"], symbol: "hand.raised",
            martyrology: MonthDay(month: 9, day: 22)
        ),
        witness(
            "nicholasOfTolentino", "Saint Nicholas of Tolentino",
            epithet: "Patron of the holy souls", lifespan: "c. 1245–1305", place: "Tolentino, Italy",
            group: .holyLives, feasts: [],
            story: [
                "Nicholas was an Augustinian friar and preacher who spent thirty years in Tolentino, caring for the poor, the sick, and prisoners.",
                "He prayed constantly for the souls in purgatory, and is invoked for them still. He was canonized in 1446."
            ],
            habits: ["Praying for the dead", "Visiting prisoners", "Preaching in the streets"],
            virtues: ["mercy", "charity", "piety"],
            works: [SaintWork(title: "The Basilica of St. Nicholas", note: "In Tolentino, where he is buried.")],
            prayer: "Saint Nicholas of Tolentino, pray for the souls in purgatory and for my loved ones who have died. Amen.",
            practice: SuggestedPractice(title: "Pray for the departed", detail: "Pray for someone who has died", category: .prayer),
            reflection: "Whom have I forgotten to pray for?",
            patronage: ["Souls in purgatory"], symbol: "flame",
            martyrology: MonthDay(month: 9, day: 10)
        ),
        witness(
            "bartoloLongo", "Saint Bartolo Longo",
            epithet: "Apostle of the Rosary", lifespan: "1841–1926", place: "Latiano and Pompeii, Italy",
            group: .holyLives, feasts: [],
            story: [
                "Bartolo Longo was a lawyer who, as a student in Naples, drifted from the faith into spiritualism. Helped by friends and a Dominican priest, he returned to the Church.",
                "In the poor valley of Pompeii he began teaching people the Rosary and built the Shrine of Our Lady of the Rosary, with orphanages and schools beside it. Pope Leo XIV canonized him in 2025."
            ],
            habits: ["The Rosary", "Works for orphans", "Making amends for his past"],
            virtues: ["hope", "charity", "perseverance"],
            works: [SaintWork(title: "The Shrine of Our Lady of the Rosary of Pompeii", note: "With its orphanages and schools.")],
            prayer: "Saint Bartolo Longo, you came back to God through Mary’s Rosary. Pray for all who have drifted from the faith. Amen.",
            practice: SuggestedPractice(title: "Pray the Rosary", detail: "Pray a decade for someone far from God", category: .prayer),
            reflection: "Whom do I know who is far from God, and how can I pray for them?",
            patronage: ["Converts", "Those who have left the faith"], symbol: "circle.dotted",
            martyrology: MonthDay(month: 10, day: 5)
        ),
        witness(
            "jerzyPopieluszko", "Blessed Jerzy Popiełuszko",
            epithet: "Overcome evil with good", lifespan: "1947–1984", place: "Warsaw, Poland",
            group: .martyrs, feasts: [],
            story: [
                "Jerzy Popiełuszko was a Warsaw priest who became chaplain to the Solidarity labor movement. His monthly Masses for the Homeland drew thousands under communist rule.",
                "He preached nonviolence and truth, quoting St. Paul: “Overcome evil with good.” Secret police agents abducted and killed him in October 1984. He was beatified in 2010."
            ],
            habits: ["Masses for workers", "Preaching nonviolence"],
            virtues: ["fortitude", "truthfulness", "justice"],
            works: [SaintWork(title: "Masses for the Homeland", note: "At St. Stanisław Kostka Church, Warsaw.")],
            quote: SaintQuote(text: "Overcome evil with good.", source: "Romans 12:21, the theme of his preaching"),
            prayer: "Blessed Jerzy, pray for workers and for all who suffer under injustice. Help me overcome evil with good. Amen.",
            practice: SuggestedPractice(title: "Answer harm with good", detail: "Respond to an unkindness with kindness", category: .charity),
            reflection: "How can I answer evil with good today?",
            patronage: ["Workers", "Poland"], symbol: "hammer",
            martyrology: MonthDay(month: 10, day: 19)
        ),
        witness(
            "chiaraBadano", "Blessed Chiara Badano",
            epithet: "Chiara Luce", lifespan: "1971–1990", place: "Sassello, Italy",
            group: .holyLives, feasts: [],
            story: [
                "Chiara Badano was a sporty, popular teenager from northern Italy, active in the Focolare movement. At seventeen she was diagnosed with bone cancer.",
                "She refused morphine so as to stay clear-minded, and offered her pain for others, saying, “If you want it, Jesus, so do I.” She died at eighteen and was beatified in 2010. Focolare’s founder called her “Chiara Luce” — light."
            ],
            habits: ["Tennis and swimming", "Offering her pain", "Joy with friends"],
            virtues: ["fortitude", "hope", "charity"],
            works: [SaintWork(title: "Her witness to young people", note: "Shared by the Focolare movement.")],
            quote: SaintQuote(text: "If you want it, Jesus, so do I.", source: "Her prayer during her illness"),
            prayer: "Blessed Chiara Luce, pray for young people who are sick, and help me say yes to God with joy. Amen.",
            practice: SuggestedPractice(title: "Say yes", detail: "Accept something hard today without complaint", category: .temperance),
            reflection: "What is God asking me to accept with love?",
            patronage: ["Young people", "The sick"], symbol: "light.max",
            martyrology: MonthDay(month: 10, day: 29)
        ),
        witness(
            "alphonsusRodriguez", "Saint Alphonsus Rodríguez",
            epithet: "The holy doorkeeper", lifespan: "1532–1617", place: "Segovia and Majorca, Spain",
            group: .holyLives, feasts: [],
            story: [
                "Alphonsus was a wool merchant in Segovia who lost his business, his wife, and his children. Middle-aged and in grief, he entered the Jesuits as a lay brother.",
                "For forty-six years he was porter at the Jesuit college in Majorca, greeting every visitor as Christ. He encouraged a young Jesuit, St. Peter Claver, to serve in the Americas. He was canonized in 1888."
            ],
            habits: ["Answering the door as for Christ", "Prayer at work", "Counsel to students"],
            virtues: ["humility", "kindness", "obedience"],
            works: [SaintWork(title: "His counsel to Peter Claver", note: "Who became apostle of enslaved Africans in Cartagena.")],
            prayer: "Saint Alphonsus, you welcomed everyone as Christ. Help me treat every interruption as a visit from God. Amen.",
            practice: SuggestedPractice(title: "Welcome interruptions", detail: "Greet each interruption as a visit from Christ", category: .temperance),
            reflection: "Whom do I treat as an interruption?",
            patronage: ["Doorkeepers", "Majorca"], symbol: "door.left.hand.open",
            martyrology: MonthDay(month: 10, day: 31)
        ),
        witness(
            "giuseppeMoscati", "Saint Giuseppe Moscati",
            epithet: "The holy physician of Naples", lifespan: "1880–1927", place: "Naples, Italy",
            group: .holyLives, feasts: [],
            story: [
                "Giuseppe Moscati was a doctor, researcher, and professor at the University of Naples. He treated the poor for free, sometimes leaving money with the prescription.",
                "He went to Mass every morning before work and saw medicine as a mission. He was canonized in 1987."
            ],
            habits: ["Daily Mass before work", "Free care for the poor", "Research and teaching"],
            virtues: ["charity", "studiousness", "diligence"],
            works: [SaintWork(title: "His medical research", note: "Pioneering work on insulin and physiology.")],
            prayer: "Saint Giuseppe Moscati, pray for doctors, nurses, and the sick. Help me do my work as a service to Christ. Amen.",
            practice: SuggestedPractice(title: "Pray for health workers", detail: "Pray for the doctors and nurses you know", category: .prayer),
            reflection: "How can my work today serve someone poor?",
            patronage: ["Physicians", "Medical students"], symbol: "stethoscope",
            martyrology: MonthDay(month: 11, day: 16)
        ),
        witness(
            "beltrameQuattrocchi", "Blesseds Luigi and Maria Beltrame Quattrocchi",
            epithet: "The first couple beatified together", lifespan: "1880–1951 and 1884–1965", place: "Rome, Italy",
            group: .holyLives, feasts: [],
            story: [
                "Luigi was a lawyer and Maria a writer and teacher. They married in Rome in 1905 and raised four children, three of whom became a priest, a monk, and a nun.",
                "They prayed together daily, sheltered refugees during the Second World War, and served the Church in Catholic Action. In 2001 Pope John Paul II beatified them as the first married couple beatified together."
            ],
            habits: ["Daily Mass and Rosary together", "Hospitality in wartime"],
            virtues: ["charity", "faith", "chastity"],
            works: [SaintWork(title: "Their family", note: "A home that raised three religious vocations.")],
            prayer: "Blesseds Luigi and Maria, pray for married couples and families. Help us make our homes holy. Amen.",
            practice: SuggestedPractice(title: "Pray with your family", detail: "Pray together before a meal", category: .prayer),
            reflection: "How do I help those I live with become holy?",
            patronage: ["Married couples", "Families"], symbol: "figure.2",
            martyrology: MonthDay(month: 11, day: 25)
        ),
        witness(
            "catherineLaboure", "Saint Catherine Labouré",
            epithet: "The Miraculous Medal", lifespan: "1806–1876", place: "Burgundy and Paris, France",
            group: .holyLives, feasts: [],
            story: [
                "Catherine Labouré was a farmer’s daughter who joined the Daughters of Charity. In 1830, in the chapel on the Rue du Bac in Paris, the Blessed Virgin appeared to her and asked that a medal be made.",
                "The Miraculous Medal spread around the world, but Catherine kept her secret, spending forty years caring for elderly men in a Paris hospice. She was canonized in 1947."
            ],
            habits: ["Hidden service to the elderly", "The Rosary", "Silence about her visions"],
            virtues: ["humility", "obedience", "piety"],
            works: [SaintWork(title: "The Miraculous Medal", note: "“O Mary, conceived without sin, pray for us who have recourse to thee.”")],
            prayer: "Saint Catherine, pray for me to Our Lady. O Mary, conceived without sin, pray for us who have recourse to thee. Amen.",
            practice: SuggestedPractice(title: "Serve the elderly", detail: "Visit or help an older person", category: .charity),
            reflection: "What good can I do without being noticed?",
            patronage: ["The elderly", "Those who wear the Miraculous Medal"], symbol: "seal",
            martyrology: MonthDay(month: 11, day: 28)
        ),
        witness(
            "fraAngelico", "Blessed Fra Angelico",
            epithet: "Painter of heaven", lifespan: "c. 1395–1455", place: "Fiesole, Florence, and Rome",
            group: .holyLives, feasts: [],
            story: [
                "Guido di Pietro was a Dominican friar and one of the great painters of the Renaissance, known as Fra Angelico — the “angelic brother.”",
                "He painted frescoes in each cell of the convent of San Marco in Florence to help the friars pray, and worked in the Vatican for the Pope. He was beatified in 1982 and is the patron of artists."
            ],
            habits: ["Praying before painting", "Art for contemplation", "Humility about his gift"],
            virtues: ["humility", "piety", "diligence"],
            works: [SaintWork(title: "The frescoes of San Marco", note: "Florence, including the Annunciation.")],
            prayer: "Blessed Fra Angelico, pray for artists. Help me use my gifts to show the beauty of God. Amen.",
            practice: SuggestedPractice(title: "Pray with sacred art", detail: "Pray before a painting of the Annunciation", category: .prayer),
            reflection: "How could I use my gifts to show God’s beauty?",
            patronage: ["Artists"], symbol: "paintpalette",
            martyrology: MonthDay(month: 2, day: 18)
        ),
        witness(
            "vladimirOfKyiv", "Saint Vladimir of Kyiv",
            epithet: "Baptizer of Rus’", lifespan: "c. 958–1015", place: "Kyiv",
            group: .holyLives, feasts: [],
            story: [
                "Vladimir was a pagan grand prince of Kyiv known for violence and many wives. In 988 he was baptized, married the Byzantine princess Anna, and had his people baptized in the Dnieper.",
                "He changed his life, built churches and schools, and cared for the poor. He is honored by Catholics and Orthodox alike."
            ],
            habits: ["Generosity to the poor", "Building churches"],
            virtues: ["mercy", "generosity"],
            works: [SaintWork(title: "The Baptism of Kyivan Rus’", note: "988.")],
            prayer: "Saint Vladimir, pray for Ukraine and for all who are turning their lives around. Amen.",
            practice: SuggestedPractice(title: "Pray for Ukraine", detail: "Pray for peace in Ukraine", category: .prayer),
            reflection: "What in my life still needs to be baptized?",
            patronage: ["Ukraine", "Converts"], symbol: "drop",
            martyrology: MonthDay(month: 7, day: 15)
        )
    ]
}
