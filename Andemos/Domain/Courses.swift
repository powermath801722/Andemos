//
//  Courses.swift
//  Andemos
//
//  The study content of the paid plans: multi-week courses, seasonal
//  retreats, preparation guides, and family tracks.
//
//  Like the reading plans, these assign and arrange; they don't comment.
//  Every session sets a passage of Scripture and the Catechism paragraphs
//  that teach on it — each opened in the source itself — then offers
//  questions for prayer and one practice. No unreviewed teaching is
//  presented as the Church's (Charter 4).
//
//  Which plan includes what:
//  • Everyone, free: Sunday preparation, and every course that teaches how
//    to pray or guides you to the sacraments — The Mass, part by part; The seven sacraments; Learning to
//    pray; and the general confession guide. Every prayer and the guides to
//    the sacraments are never behind a plan (`MembershipPolicy.neverGated`);
//    paid courses that touch the sacraments, like Canon Law for the lay
//    faithful or the Fathers and Doctors on prayer, are deeper study, not the
//    guides themselves.
//  • Andemos Plus and every plan above it: the courses (among them The
//    Creed and Life in Christ, Reading Vatican II, the popes on the Church's
//    social teaching, Canon Law for the lay faithful, and the Fathers and
//    Doctors on prayer), the Advent, Lenten, and generous-life retreats, and
//    the guides for spiritual direction and a rule of life.
//  • Andemos Family and organizations: the tracks for children, teens,
//    godparents, and grandparents, a family rule of life, and a retreat for
//    three generations.
//  • Organizations each have their own: classroom units (Education), small-
//    group guides and a catechist's kit (Parishes), and formation pathways
//    (Dioceses, and a provincial one for Archdioceses). Organizations include
//    every personal course too, and a diocese includes its parishes' and
//    schools' content.
//
//  A session on a Church document also opens that document — the council,
//  the encyclical, the canons, or the Doctor's own writing — beside the
//  passage and the Catechism.
//

import Foundation

/// One session of a course: a passage, the Catechism on it, and prayer.
nonisolated struct CourseSession: Identifiable, Hashable, Sendable {
    let title: String
    /// A Scripture reference, opened in full in the Douay-Rheims.
    let scripture: String
    /// Catechism paragraphs, e.g. "CCC 2558–2565".
    let catechism: String
    let questions: [String]
    let practice: SuggestedPractice
    /// The Church document the session reads, when it reads one.
    var source: PrimarySource? = nil
    /// For whoever leads it with a class or group: the plan, step by step.
    var leaderNotes: [String] = []

    var id: String { title }
}

nonisolated struct FormationCourse: Identifiable, Hashable, Sendable {
    enum Kind: String, CaseIterable, Sendable {
        case course, retreat, guide, track, unit, groupGuide, pathway

        var title: String {
            switch self {
            case .course: String(localized: "Courses")
            case .retreat: String(localized: "Retreats")
            case .guide: String(localized: "Guides")
            case .track: String(localized: "For families")
            case .unit: String(localized: "Classroom units")
            case .groupGuide: String(localized: "Parish groups and catechists")
            case .pathway: String(localized: "Formation pathways")
            }
        }

        /// What one session is called.
        var sessionName: String {
            switch self {
            case .course: String(localized: "Session")
            case .retreat: String(localized: "Week")
            case .guide: String(localized: "Step")
            case .track: String(localized: "Week")
            case .unit: String(localized: "Lesson")
            case .groupGuide: String(localized: "Meeting")
            case .pathway: String(localized: "Stage")
            }
        }

        /// Progress through a course, such as "2 of 8 sessions · Six weeks".
        /// Whole strings per kind so each language can pluralize the noun.
        func progress(finished: Int, total: Int, note: String) -> String {
            switch self {
            case .course:
                String(localized: "\(finished) of \(total) sessions · \(note)", comment: "Course progress. First number: sessions finished; second: total sessions (pluralize the noun by it); %@: a short course note.")
            case .retreat, .track:
                String(localized: "\(finished) of \(total) weeks · \(note)", comment: "Retreat progress. First number: weeks finished; second: total weeks (pluralize the noun by it); %@: a short note.")
            case .guide:
                String(localized: "\(finished) of \(total) steps · \(note)", comment: "Preparation-guide progress. First number: steps finished; second: total steps (pluralize the noun by it); %@: a short note.")
            case .unit:
                String(localized: "\(finished) of \(total) lessons · \(note)", comment: "Classroom-unit progress. First number: lessons finished; second: total lessons (pluralize the noun by it); %@: a short note.")
            case .groupGuide:
                String(localized: "\(finished) of \(total) meetings · \(note)", comment: "Small-group guide progress. First number: meetings finished; second: total meetings (pluralize the noun by it); %@: a short note.")
            case .pathway:
                String(localized: "\(finished) of \(total) stages · \(note)", comment: "Formation-pathway progress. First number: stages finished; second: total stages (pluralize the noun by it); %@: a short note.")
            }
        }

        /// The button that marks one session finished.
        var markFinishedTitle: String {
            switch self {
            case .course: String(localized: "Mark this session finished", comment: "Button at the end of a course session.")
            case .retreat, .track: String(localized: "Mark this week finished", comment: "Button at the end of a retreat or family-track week.")
            case .guide: String(localized: "Mark this step finished", comment: "Button at the end of a preparation-guide step.")
            case .unit: String(localized: "Mark this lesson finished", comment: "Button at the end of a classroom-unit lesson.")
            case .groupGuide: String(localized: "Mark this meeting finished", comment: "Button at the end of a small-group meeting.")
            case .pathway: String(localized: "Mark this stage finished", comment: "Button at the end of a formation-pathway stage.")
            }
        }
    }

    /// The plan whose library first holds a course.
    enum Library: Sendable, CaseIterable {
        case free, plus, family
        case education, parish, diocese, archdiocese
    }

    /// What a course is about. A course whose subject is prayer or a guide to
    /// the sacraments is always in the free library; deeper study that touches
    /// them (canon law, the Fathers on prayer) is `.study`.
    enum Subject: Sendable { case study, prayer, sacraments }

    let id: String
    let kind: Kind
    let library: Library
    let title: String
    let summary: String
    /// Who it is for, or when to begin.
    let note: String
    let symbolName: String
    let sessions: [CourseSession]
    var subject: Subject = .study

    /// The plan that first includes this course.
    var requiredTier: MembershipTier {
        switch library {
        case .free: .free
        case .plus: .plus
        case .family: .family
        case .education: .education
        case .parish: .parish
        case .diocese: .diocese
        case .archdiocese: .archdiocese
        }
    }
}

extension MembershipTier {
    /// The family tracks: Andemos Family and every organization.
    nonisolated var includesFamily: Bool {
        switch self {
        case .family, .education, .parish, .diocese, .archdiocese: true
        case .free, .plus: false
        }
    }

    nonisolated func includes(_ course: FormationCourse) -> Bool {
        switch course.library {
        case .free: true
        case .plus: includesPlus
        case .family: includesFamily
        // A diocese includes Education for its schools and the parish plan
        // for its parishes; an archdiocese includes a diocese's.
        case .education: [.education, .diocese, .archdiocese].contains(self)
        case .parish: [.parish, .diocese, .archdiocese].contains(self)
        case .diocese: [.diocese, .archdiocese].contains(self)
        case .archdiocese: self == .archdiocese
        }
    }

    /// The courses this plan includes.
    nonisolated var courses: [FormationCourse] {
        CourseLibrary.all.filter { includes($0) }
    }

    /// The courses that first appear with this plan — what it adds.
    nonisolated var ownCourses: [FormationCourse] {
        CourseLibrary.all.filter { $0.requiredTier == self }
    }
}

nonisolated enum CourseLibrary {

    static let all: [FormationCourse] = [
        // Free: prayer and the sacraments.
        theMass, sevenSacraments, learningToPray, generalConfession,
        // Plus.
        theCreed, lifeInChrist, interiorLife, readingVaticanII, socialTeaching, advent, lent,
        canonLawForTheLaity, fathersAndDoctorsOnPrayer, generousLifeRetreat, spiritualDirection, ruleOfLife,
        // Families.
        childrenAtHome, childrenCreed, childrenCommandments, childrenTeachersOfTheFaith,
        teensWhoIsJesus, teensCreed, teensCommandments, teensWhereTheChurchSaysIt,
        familyRuleOfLife,
        godparents, grandparents, threeGenerations,
        // Organizations.
        creedUnit, lifeInChristUnit, holinessUnit,
        generousLifeGroups, creedGroups, catechistKit,
        diocesanPathway, provincialPathway
    ]

    static func courses(of kind: FormationCourse.Kind) -> [FormationCourse] {
        all.filter { $0.kind == kind }
    }

    static func course(id: String) -> FormationCourse? {
        all.first { $0.id == id }
    }

    /// One session, written compactly.
    static func session(
        _ title: String, _ scripture: String, _ catechism: String,
        _ questions: [String], practice: String, _ detail: String, _ category: PracticeCategory,
        reading source: PrimarySource? = nil, leader leaderNotes: [String] = []
    ) -> CourseSession {
        CourseSession(
            title: title, scripture: scripture, catechism: catechism, questions: questions,
            practice: SuggestedPractice(title: practice, detail: detail, category: category),
            source: source, leaderNotes: leaderNotes
        )
    }

    static func doc(_ id: String) -> PrimarySource? { PrimarySources.source(id: id) }

    // MARK: Courses

    static let interiorLife = FormationCourse(
        id: "course.interiorLife", kind: .course, library: .plus,
        title: "The Interior Life",
        summary: "Six sessions on prayer, silence, virtue, sacrifice, charity, and perseverance.",
        note: "One session a week, at your own pace.",
        symbolName: "flame",
        sessions: [
            session("Prayer", "Matthew 6:5–13", "CCC 2558–2565",
                    ["When do I pray most naturally?", "Which line of the Our Father do I most need today?"],
                    practice: "Pray the Our Father slowly", "Once a day, one line at a time", .prayer),
            session("Silence", "1 Kings 19:11–13", "CCC 2709–2719",
                    ["Where is there noise in my day that I could quiet?", "What might God say in the stillness?"],
                    practice: "Five minutes of silence", "Before the day begins", .prayer),
            session("Virtue", "Philippians 4:8–9", "CCC 1803–1811",
                    ["Which virtue do I see in someone I admire?", "Which one small habit would grow it in me?"],
                    practice: "Practice one virtue on purpose", "Name it in the morning, look back at night", .temperance),
            session("Sacrifice", "Romans 12:1–2", "CCC 1434–1439",
                    ["What could I give up this week as an offering, not a burden?", "Whom could I offer it for?"],
                    practice: "A small offering", "Give up one comfort for someone else", .temperance),
            session("Charity", "1 Corinthians 13:1–13", "CCC 1822–1829",
                    ["Which line of 1 Corinthians 13 is hardest for me?", "Whom am I being asked to love patiently?"],
                    practice: "A hidden act of love", "Do one kind thing no one will see", .charity),
            session("Perseverance", "Luke 18:1–8", "CCC 2742–2745",
                    ["What have I stopped praying for?", "What helps me keep going when prayer feels dry?"],
                    practice: "Keep a prayer time", "The same time, every day this week", .prayer)
        ]
    )

    static let theMass = FormationCourse(
        id: "course.theMass", kind: .course, library: .free,
        title: "The Mass, part by part",
        summary: "Five sessions walking through the Mass, from the opening rites to the sending forth.",
        note: "Good before First Communion or when returning to Mass.",
        symbolName: "building.columns",
        sessions: [
            session("We gather", "Isaiah 6:1–8", "CCC 1348",
                    ["How do I arrive at Mass — rushed or ready?", "What do I ask mercy for in the Penitential Act?"],
                    practice: "Arrive five minutes early", "Use the time to quiet your heart", .prayer),
            session("We listen", "Luke 24:13–27", "CCC 1349, 1154",
                    ["Which reading last Sunday stayed with me?", "How can I prepare for the readings beforehand?"],
                    practice: "Read Sunday’s readings ahead", "From Home › Today’s Mass readings", .scripture),
            session("We offer", "Luke 22:14–20", "CCC 1350–1355",
                    ["What could I place on the altar with the bread and wine?", "What does “Do this in memory of me” ask of me?"],
                    practice: "Bring an intention to the offertory", "Name it silently as the gifts are brought", .prayer),
            session("We receive", "John 6:51–58", "CCC 1384–1390",
                    ["How do I prepare to receive Communion?", "What do I say to Jesus after receiving?"],
                    practice: "A thanksgiving after Communion", "Two minutes of silence before leaving", .prayer),
            session("We are sent", "Matthew 28:16–20", "CCC 1332",
                    ["Where am I sent this week?", "Whom could I bring Christ to?"],
                    practice: "Carry one line home", "Take one line from Mass into the week", .service)
        ],
        subject: .sacraments
    )

    static let readingVaticanII = FormationCourse(
        id: "course.vaticanII", kind: .course, library: .plus,
        title: "Reading Vatican II",
        summary: "Six sessions with the Council’s own words, beginning with its four constitutions.",
        note: "One document a week. Read a chapter, not the whole.",
        symbolName: "building.columns.fill",
        sessions: [
            session("The Church, light of the nations", "1 Peter 2:4–10", "CCC 748–750",
                    ["What does it mean that the Church is a sign of Christ, not its own light?", "Where have I seen the Church at its best?"],
                    practice: "Read Lumen Gentium, chapter 1", "Slowly, a few paragraphs a day", .learning,
                    reading: doc("vat2.lumen-gentium")),
            session("The call to holiness", "Matthew 5:43–48", "CCC 2012–2016",
                    ["Do I believe holiness is meant for me, not only for saints?", "What would holiness look like in my ordinary day?"],
                    practice: "Read Lumen Gentium, chapter 5", "The universal call to holiness", .learning,
                    reading: doc("vat2.lumen-gentium")),
            session("God speaks", "Hebrews 1:1–2", "CCC 50–53",
                    ["How has God spoken to me?", "How do Scripture and Tradition go together?"],
                    practice: "Read Dei Verbum, chapter 1", "On revelation itself", .scripture,
                    reading: doc("vat2.dei-verbum")),
            session("The liturgy", "Acts 2:42–47", "CCC 1066–1070",
                    ["What helps me take part in the Mass fully and consciously?", "Which part of the Mass do I most need to rediscover?"],
                    practice: "Read Sacrosanctum Concilium, chapter 1", "The nature of the liturgy", .prayer,
                    reading: doc("vat2.sacrosanctum-concilium")),
            session("Joy and hope", "Colossians 1:15–20", "CCC 1701–1709",
                    ["How does Christ show me who I am?", "Where do I see “the joys and the hopes, the griefs and the anxieties” of people near me?"],
                    practice: "Read Gaudium et Spes 1–22", "The dignity of the human person", .learning,
                    reading: doc("vat2.gaudium-et-spes")),
            session("The laity, sent", "Matthew 5:13–16", "CCC 897–900",
                    ["Where is my place in the Church’s mission?", "What could I do at work, school, or home?"],
                    practice: "Read Apostolicam Actuositatem, chapter 1", "The vocation of the laity", .service,
                    reading: doc("vat2.apostolicam-actuositatem"))
        ]
    )

    static let socialTeaching = FormationCourse(
        id: "course.socialTeaching", kind: .course, library: .plus,
        title: "The popes on the Church’s social teaching",
        summary: "Seven sessions from Rerum Novarum to Dilexit Nos: work, the common good, peace, life, creation, and the heart of Christ.",
        note: "One encyclical a week. Read an opening section, not the whole.",
        symbolName: "person.3",
        sessions: [
            session("The dignity of work", "James 5:1–6", "CCC 2427–2436",
                    ["How do I treat the people whose work serves me?", "Is my own work done for God?"],
                    practice: "Thank someone for their work", "Someone you usually overlook", .charity,
                    reading: doc("enc.rerum-novarum")),
            session("Subsidiarity", "Exodus 18:13–26", "CCC 1883–1885",
                    ["What can I do myself, close to home, before asking someone bigger to?", "Which small community — family, parish, neighbors — needs me?"],
                    practice: "Serve close to home", "One need in your own street or parish", .service,
                    reading: doc("enc.quadragesimo-anno")),
            session("Peace on earth", "Isaiah 2:2–5", "CCC 2304–2306",
                    ["Where is there no peace in my life?", "What would it take to make peace with one person?"],
                    practice: "Make peace", "Reach out to someone you are at odds with", .charity,
                    reading: doc("enc.pacem-in-terris")),
            session("Solidarity", "Luke 16:19–31", "CCC 1939–1942",
                    ["Who is the Lazarus at my gate?", "What do I have that others need?"],
                    practice: "Give to the poor", "Through your parish or a Catholic charity", .charity,
                    reading: doc("enc.populorum-progressio")),
            session("The gospel of life", "Deuteronomy 30:15–20", "CCC 2258–2262",
                    ["Where is human life least protected around me?", "How can I choose life this week?"],
                    practice: "Serve life", "Help a mother, a sick person, or someone near death", .service,
                    reading: doc("enc.evangelium-vitae")),
            session("Our common home", "Genesis 2:15", "CCC 2415–2418",
                    ["How do I care for what God made?", "What one habit could I change?"],
                    practice: "Care for creation", "One change, kept all week", .temperance,
                    reading: doc("enc.laudato-si")),
            session("The heart of Christ", "John 19:31–37", "CCC 478",
                    ["Why does the Church’s care for the world begin in the heart of Jesus?", "What does his heart ask of mine?"],
                    practice: "Pray to the Sacred Heart", "From Practice › All prayers", .prayer,
                    reading: doc("enc.dilexit-nos"))
        ]
    )

    // MARK: Seasonal retreats

    static let advent = FormationCourse(
        id: "retreat.advent", kind: .retreat, library: .plus,
        title: "Advent: Come, Lord Jesus",
        summary: "Four weeks of waiting with the prophets, John the Baptist, and Mary.",
        note: "Begin on the First Sunday of Advent.",
        symbolName: "sparkles",
        sessions: [
            session("Watch", "Mark 13:33–37", "CCC 524",
                    ["What am I waiting for this Advent?", "How can I stay awake to Christ’s coming?"],
                    practice: "Light the first candle", "Pray at an Advent wreath this week", .prayer),
            session("Prepare the way", "Luke 3:1–6", "CCC 523",
                    ["What in me needs to be made straight?", "Is there a confession I have been putting off?"],
                    practice: "Go to Confession", "Find a time at your parish this week", .prayer),
            session("Rejoice", "Philippians 4:4–7", "CCC 30",
                    ["Where has God given me joy this year?", "Whom could I share that joy with?"],
                    practice: "Rejoice with someone", "Visit or call someone who is alone", .charity),
            session("Behold the handmaid", "Luke 1:26–38", "CCC 484–494",
                    ["What is God asking me to say yes to?", "What makes yes hard for me?"],
                    practice: "Pray the Angelus", "At noon, every day this week", .prayer)
        ]
    )

    static let lent = FormationCourse(
        id: "retreat.lent", kind: .retreat, library: .plus,
        title: "Lent: Return to Me",
        summary: "Six weeks with the great Gospels of Lent, from the desert to the Passion.",
        note: "Begin on Ash Wednesday.",
        symbolName: "leaf",
        sessions: [
            session("Into the desert", "Matthew 4:1–11", "CCC 538–540",
                    ["Which temptation do I know best?", "What will I fast from, pray for, and give this Lent?"],
                    practice: "Choose a Lenten fast", "One thing, kept all forty days", .temperance),
            session("On the mountain", "Matthew 17:1–9", "CCC 554–556",
                    ["Where have I glimpsed God’s glory?", "What does “Listen to him” ask of me?"],
                    practice: "Listen to the Gospel", "Read the day’s Gospel every morning", .scripture),
            session("Living water", "John 4:5–42", "CCC 2560–2561",
                    ["What am I really thirsty for?", "What would I want Jesus to know about me?"],
                    practice: "Ten minutes with Jesus", "Talk to him as the Samaritan woman did", .prayer),
            session("Now I see", "John 9:1–41", "CCC 1216",
                    ["Where am I blind?", "What has my Baptism given me?"],
                    practice: "Renew your baptismal promises", "Pray the Creed slowly", .prayer),
            session("Come out", "John 11:1–45", "CCC 994",
                    ["What in me needs to be raised to new life?", "Whom am I grieving?"],
                    practice: "Pray for the dead", "Name those you have lost", .prayer),
            session("The Passion", "Matthew 26:14–27:66", "CCC 599–618",
                    ["Where would I have stood at the Cross?", "What will I bring to Good Friday?"],
                    practice: "Pray the Stations of the Cross", "At your parish on a Friday", .prayer)
        ]
    )

    // MARK: More Plus courses

    static let canonLawForTheLaity = FormationCourse(
        id: "course.canonLaw", kind: .course, library: .plus,
        title: "Canon Law for the lay faithful",
        summary: "Seven sessions on the Church’s own law: your rights and duties, the sacraments, marriage, Sundays, and days of penance.",
        note: "Read the canons themselves; ask your pastor about your own case.",
        symbolName: "text.book.closed.fill",
        sessions: [
            session("Rights and duties of every Catholic", "1 Corinthians 12:12–27", "CCC 871–873",
                    ["Which of these duties do I keep well?", "Which right did I not know I had?"],
                    practice: "Read canons 208–223", "The obligations and rights of all the faithful", .learning,
                    reading: PrimarySources.canonLaw("lib2-cann208-329", title: "The Christian faithful", detail: "Canons 208–329")),
            session("The lay faithful", "1 Peter 2:9", "CCC 898–900",
                    ["Where does the law say lay people are sent?", "What is mine to do in the world that no priest can do for me?"],
                    practice: "Read canons 224–231", "The obligations and rights of the lay faithful", .learning,
                    reading: PrimarySources.canonLaw("lib2-cann208-329", title: "The Christian faithful", detail: "Canons 208–329")),
            session("Baptism", "Acts 8:26–39", "CCC 1213, 1246–1255",
                    ["What did my godparents promise for me?", "Whom could I be a godparent or sponsor to in faith?"],
                    practice: "Read canons 849–878", "Baptism, its ministers, and godparents", .learning,
                    reading: PrimarySources.canonLaw("lib4-cann834-878", title: "Baptism", detail: "Canons 834–878")),
            session("The Eucharist", "1 Corinthians 11:23–29", "CCC 1385–1389",
                    ["How do I prepare to receive — the fast, the state of grace, the heart?", "What does the law ask of me once a year, and why?"],
                    practice: "Read canons 897–923", "The Eucharist and its reception", .learning,
                    reading: PrimarySources.canonLaw("lib4-cann879-958", title: "Confirmation and the Eucharist", detail: "Canons 879–958")),
            session("Penance", "John 20:19–23", "CCC 1456–1458, 1467",
                    ["When did I last go to confession?", "What does the seal of confession promise me?"],
                    practice: "Read canons 959–991", "The sacrament of penance", .learning,
                    reading: PrimarySources.canonLaw("lib4-cann959-997", title: "Penance", detail: "Canons 959–997")),
            session("Marriage", "Mark 10:6–9", "CCC 1601–1605",
                    ["What makes a marriage a covenant, not only a contract?", "How can I pray for married couples I know?"],
                    practice: "Read canons 1055–1062", "The opening canons on marriage", .learning,
                    reading: PrimarySources.canonLaw("lib4-cann998-1165", title: "Anointing of the sick, orders, and marriage", detail: "Canons 998–1165")),
            session("Sundays and days of penance", "Joel 2:12–13", "CCC 2042–2043, 2180–2183",
                    ["How do I keep Sunday holy, beyond going to Mass?", "What does Friday penance look like for me?"],
                    practice: "Read canons 1246–1253", "Feast days and days of penance", .temperance,
                    reading: PrimarySources.canonLaw("lib4-cann1244-1253", title: "Sacred times", detail: "Canons 1244–1253"))
        ]
    )

    static let fathersAndDoctorsOnPrayer = FormationCourse(
        id: "course.doctorsOnPrayer", kind: .course, library: .plus,
        title: "The Fathers and Doctors on prayer",
        summary: "Seven sessions with the saints the Catechism quotes on prayer, from Augustine to Thérèse.",
        note: "Read the source, then pray the way it teaches.",
        symbolName: "scroll.fill",
        sessions: [
            session("A restless heart", "Psalm 63:1–8", "CCC 27–30",
                    ["What is my heart restless for?", "Where have I looked for rest that only God can give?"],
                    practice: "Read Confessions, Book I", "Saint Augustine", .learning,
                    reading: PrimarySource(id: "doctor.augustine.confessions1", title: "Confessions, Book I", detail: "Saint Augustine",
                                           url: URL(string: "https://www.newadvent.org/fathers/110101.htm"))),
            session("Our Father", "Matthew 6:9–13", "CCC 2759–2765",
                    ["Which petition do I pray without thinking?", "What does it mean to call God Father?"],
                    practice: "Read Catechetical Lecture 23", "Saint Cyril of Jerusalem, on the Mass and the Our Father", .learning,
                    reading: PrimarySource(id: "doctor.cyril.lecture23", title: "Catechetical Lecture 23", detail: "Saint Cyril of Jerusalem",
                                           url: URL(string: "https://www.newadvent.org/fathers/310123.htm"))),
            session("Lifting the mind and heart", "Psalm 25:1–5", "CCC 2559",
                    ["Do I pray from the heights of my pride or the depths of a humble heart?", "What would it mean to lift my mind to God right now?"],
                    practice: "Read the Exposition, Book III", "Saint John Damascene on prayer", .learning,
                    reading: PrimarySource(id: "doctor.damascene.book3", title: "An Exposition of the Orthodox Faith, Book III", detail: "Saint John Damascene",
                                           url: URL(string: "https://www.newadvent.org/fathers/33043.htm"))),
            session("Prayer as friendship", "John 15:12–15", "CCC 2709–2711",
                    ["Do I speak to God as to a friend?", "What keeps me from being alone with him?"],
                    practice: "Ten minutes as with a friend", "Saint Teresa of Ávila", .prayer,
                    reading: DoctorsOfTheChurch.source("teresa-of-avila")),
            session("A surge of the heart", "Matthew 11:25–27", "CCC 2558",
                    ["What small, simple prayer could I make all day?", "Do I come to God as a child?"],
                    practice: "A glance toward heaven", "Saint Thérèse’s little way, all day", .prayer,
                    reading: DoctorsOfTheChurch.source("therese")),
            session("Meditation", "Luke 10:38–42", "CCC 2705–2708",
                    ["Am I more Martha or Mary?", "What helps me meditate — a book, an image, a passage?"],
                    practice: "Meditate on one passage", "Saint Francis de Sales’s way, fifteen minutes", .prayer,
                    reading: DoctorsOfTheChurch.source("francis-de-sales")),
            session("Whoever prays is saved", "Luke 18:1–8", "CCC 2742–2745",
                    ["When did I stop praying for something?", "What helps me pray when I don’t feel like it?"],
                    practice: "Keep a time of prayer", "The same time, every day this week", .prayer,
                    reading: DoctorsOfTheChurch.source("alphonsus"))
        ]
    )

    // MARK: Preparation guides

    static let spiritualDirection = FormationCourse(
        id: "guide.spiritualDirection", kind: .guide, library: .plus,
        title: "Preparing for spiritual direction",
        summary: "What spiritual direction is, how to find a director, and how to bring your prayer to it.",
        note: "Five steps, before a first meeting.",
        symbolName: "figure.2",
        sessions: [
            session("What direction is", "Luke 24:13–35", "CCC 2690",
                    ["Who has walked with me in faith so far?", "What do I hope direction will help me see?"],
                    practice: "Write down why you want direction", "Three honest sentences", .learning),
            session("Finding a director", "1 Samuel 3:1–10", "CCC 2690",
                    ["Whom could I ask — a priest, a sister, a trained lay director?", "What would I want in a guide?"],
                    practice: "Ask your parish", "Ask a priest whom he would recommend", .service),
            session("Keeping a prayer journal", "Psalm 139:1–14", "CCC 2709–2711",
                    ["What did I notice in prayer this week?", "Where did I feel close to God, or far?"],
                    practice: "Journal after prayer", "A few lines in Practice › Journal", .prayer),
            session("The first meeting", "John 1:35–39", "CCC 2695",
                    ["What do I most want to talk about?", "What am I afraid to say?"],
                    practice: "Bring your journal", "Share one moment from your prayer", .prayer),
            session("Going on", "Philippians 1:6", "CCC 2742–2745",
                    ["How often should we meet?", "What will I keep doing between meetings?"],
                    practice: "Set a rhythm", "Choose a monthly time for direction", .prayer)
        ]
    )

    static let generalConfession = FormationCourse(
        id: "guide.generalConfession", kind: .guide, library: .free,
        title: "Preparing for a general confession",
        summary: "A slow, honest review of your life before the sacrament of Reconciliation.",
        note: "Four steps, over a week or two.",
        symbolName: "arrow.uturn.backward.circle",
        sessions: [
            session("Mercy first", "Luke 15:11–32", "CCC 1439",
                    ["What do I believe about how the Father receives me?", "What keeps me from going home?"],
                    practice: "Read the prodigal son", "Slowly, as if for the first time", .scripture),
            session("A review of life", "Psalm 51", "CCC 1450–1454",
                    ["Walking through the Commandments, where have I turned away?", "What do I most need forgiven?"],
                    practice: "Write an examination", "Then keep it private until confession", .prayer),
            session("Contrition", "Psalm 51:1–12", "CCC 1451–1453",
                    ["Am I sorry because I love God, or only because I fear?", "What will I change?"],
                    practice: "Pray the Act of Contrition", "From Practice › All prayers", .prayer),
            session("Going to confession", "James 5:16", "CCC 1455–1460",
                    ["When will I go?", "What penance and new start am I ready for?"],
                    practice: "Make an appointment", "Ask a priest for time for a general confession", .prayer)
        ],
        subject: .sacraments
    )

    // MARK: Family tracks

    static let childrenAtHome = FormationCourse(
        id: "track.children", kind: .track, library: .family,
        title: "Faith at home: Bible stories for children",
        summary: "Eight weeks of Bible stories, each with a question, a prayer, and something to do together.",
        note: "For children about 4 to 10, with a parent.",
        symbolName: "figure.and.child.holdinghands",
        sessions: [
            session("God makes everything good", "Genesis 1:1–31", "CCC 299",
                    ["What is your favorite thing God made?", "How can we take care of it?"],
                    practice: "A creation walk", "Go outside and thank God for five things", .prayer),
            session("Noah trusts God", "Genesis 6:9–22", "CCC 56–58",
                    ["When is it hard to trust?", "What promise does the rainbow remind us of?"],
                    practice: "Draw a rainbow", "Write a thank-you prayer on it", .prayer),
            session("Samuel hears God", "1 Samuel 3:1–10", "CCC 2578",
                    ["How can we listen to God?", "What would you say if God called your name?"],
                    practice: "Quiet listening", "Two minutes of quiet together at bedtime", .prayer),
            session("Jesus is born", "Luke 2:1–20", "CCC 525–526",
                    ["Who came to see baby Jesus?", "What gift could you give Jesus?"],
                    practice: "Set up a nativity", "Tell the story with the figures", .prayer),
            session("Jesus loves children", "Mark 10:13–16", "CCC 1244",
                    ["How does Jesus treat children?", "How can we welcome others?"],
                    practice: "A family blessing", "Parents bless children with a cross on the forehead", .prayer),
            session("The good Samaritan", "Luke 10:25–37", "CCC 1825",
                    ["Who needed help in the story?", "Whom can we help this week?"],
                    practice: "Help a neighbor", "Do one kind thing as a family", .charity),
            session("The lost sheep", "Luke 15:3–7", "CCC 1846",
                    ["How did the shepherd feel when he found the sheep?", "Is there someone we should say sorry to?"],
                    practice: "Say sorry and forgive", "Practice saying “I’m sorry” and “I forgive you”", .charity),
            session("Jesus is risen", "John 20:1–18", "CCC 638–641",
                    ["How did Mary Magdalene feel?", "How can we share good news?"],
                    practice: "Sunday as a feast", "Make Sunday special with a family treat", .prayer)
        ]
    )

    static let childrenTeachersOfTheFaith = FormationCourse(
        id: "track.childrenDoctors", kind: .track, library: .family,
        title: "Saints who taught the Church",
        summary: "Four weeks with four Doctors of the Church, each with a story, a question, and something to do together.",
        note: "For children about 6 to 10, with a parent.",
        symbolName: "star.circle",
        sessions: [
            session("Thérèse and the little way", "Matthew 18:1–4", "CCC 526",
                    ["What small thing can you do with love today?", "Why does Jesus love the little ones?"],
                    practice: "A secret kindness", "One small, hidden act of love each day", .charity,
                    reading: DoctorsOfTheChurch.source("therese")),
            session("Augustine looks for God", "Psalm 27:4–8", "CCC 30",
                    ["Where do you feel close to God?", "What do you want to tell God today?"],
                    practice: "Talk to God at bedtime", "Tell him one thing from your day", .prayer,
                    reading: DoctorsOfTheChurch.source("augustine")),
            session("Catherine speaks up", "Ephesians 4:25–32", "CCC 2468",
                    ["Is it hard to tell the truth sometimes?", "How can we say true things kindly?"],
                    practice: "Truth with kindness", "Practice one kind, honest word", .charity,
                    reading: DoctorsOfTheChurch.source("catherine-of-siena")),
            session("Thomas asks about God", "Proverbs 2:1–6", "CCC 158",
                    ["What question would you like to ask about God?", "Who could help you find the answer?"],
                    practice: "Ask a question", "Ask a parent or priest one question about God", .learning,
                    reading: DoctorsOfTheChurch.source("thomas-aquinas"))
        ]
    )

    static let teensWhereTheChurchSaysIt = FormationCourse(
        id: "track.teensSources", kind: .track, library: .family,
        title: "For teens: Where does the Church say that?",
        summary: "Five weeks reading the Church’s own sources — a council, a pope, Canon Law, a Doctor, and the Compendium.",
        note: "For teens about 14 to 18.",
        symbolName: "magnifyingglass",
        sessions: [
            session("The Creed, from a council", "John 1:1–14", "CCC 465",
                    ["Why did the Church need to say clearly who Jesus is?", "Which line of the Creed means most to you?"],
                    practice: "Pray the Creed slowly", "At Mass on Sunday, line by line", .prayer,
                    reading: PrimarySource(id: "council.nicaea", title: "First Council of Nicaea", detail: "325",
                                           url: URL(string: "https://www.newadvent.org/fathers/3801.htm"))),
            session("Holiness is for you", "Matthew 5:43–48", "CCC 2013",
                    ["Do you think you could become a saint?", "What is one step toward it this week?"],
                    practice: "One step toward holiness", "Pick one and keep it all week", .prayer,
                    reading: PrimarySources.source(id: "vat2.lumen-gentium")),
            session("A pope on work", "Colossians 3:23–24", "CCC 2427",
                    ["How could your schoolwork or job be done for God?", "Who works hard for you?"],
                    practice: "Work as an offering", "Offer your homework or shift to God", .service,
                    reading: PrimarySources.source(id: "enc.rerum-novarum")),
            session("Why Sunday?", "Exodus 20:8–11", "CCC 2180–2183",
                    ["What makes Sunday different for you?", "What would help you keep it holy?"],
                    practice: "Keep Sunday", "Mass, rest, and time with family", .prayer,
                    reading: PrimarySources.canonLaw("lib4-cann1244-1253", title: "Sacred times", detail: "Canons 1244–1253")),
            session("A Doctor on friendship with God", "John 15:12–15", "CCC 2709",
                    ["What would it be like to talk to God as a friend?", "When could you find ten quiet minutes?"],
                    practice: "Ten minutes of prayer", "No phone, just you and God", .prayer,
                    reading: DoctorsOfTheChurch.source("teresa-of-avila"))
        ]
    )

    static let teensWhoIsJesus = FormationCourse(
        id: "track.teens", kind: .track, library: .family,
        title: "For teens: Who do you say I am?",
        summary: "Six weeks meeting Jesus in the Gospels, with honest questions and one challenge a week.",
        note: "For teens about 13 to 18.",
        symbolName: "person.fill.questionmark",
        sessions: [
            session("Who do you say I am?", "Mark 8:27–30", "CCC 440",
                    ["Who do people at school say Jesus is?", "Who do you say he is?"],
                    practice: "Ask someone", "Ask a parent or friend who Jesus is to them", .learning),
            session("Come and see", "John 1:35–39", "CCC 2709",
                    ["What are you looking for?", "Where could you “come and see”?"],
                    practice: "Ten minutes of prayer", "No phone, just you and God", .prayer),
            session("The Beatitudes", "Matthew 5:1–12", "CCC 1716–1717",
                    ["Which Beatitude surprises you?", "Which one is hardest to live?"],
                    practice: "Live one Beatitude", "Pick one and live it this week", .charity),
            session("Friends of Jesus", "John 15:12–17", "CCC 1823",
                    ["What makes a true friend?", "How is Jesus your friend?"],
                    practice: "Be a friend", "Reach out to someone who is left out", .charity),
            session("The Holy Spirit", "Acts 2:1–13", "CCC 731–732",
                    ["Where do you need courage?", "What gifts has God given you?"],
                    practice: "Pray to the Holy Spirit", "Pray “Come, Holy Spirit” each morning", .prayer),
            session("Sent", "Matthew 28:16–20", "CCC 849",
                    ["What would it look like to live your faith openly?", "Who could you invite?"],
                    practice: "Invite someone", "Invite a friend to Mass or youth group", .service)
        ]
    )
}

/// Sunday preparation: the coming Sunday's readings, prayed ahead.
nonisolated enum SundayPreparation {
    /// The next Sunday on or after a date.
    static func nextSunday(after date: Date, calendar: Calendar = Calendar(identifier: .gregorian)) -> Date {
        let start = calendar.startOfDay(for: date)
        let weekday = calendar.component(.weekday, from: start)
        let days = (8 - weekday) % 7
        return calendar.date(byAdding: .day, value: days, to: start) ?? start
    }

    /// The USCCB's page for a day's readings, e.g. …/readings/112226.cfm.
    static func readingsURL(for date: Date) -> URL? {
        let parts = Calendar(identifier: .gregorian).dateComponents([.month, .day, .year], from: date)
        guard let month = parts.month, let day = parts.day, let year = parts.year else { return nil }
        let stamp = String(format: "%02d%02d%02d", month, day, year % 100)
        return URL(string: "https://bible.usccb.org/bible/readings/\(stamp).cfm")
    }

    static let steps: [String] = [
        String(localized: "Read the Gospel once, slowly. Notice one word or line."),
        String(localized: "Read the first reading. How does it point to the Gospel?"),
        String(localized: "Pray the psalm as your own prayer."),
        String(localized: "Bring one line to Mass on Sunday, and listen for it in the homily.")
    ]
}
