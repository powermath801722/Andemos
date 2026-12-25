//
//  CoursesForEveryPlan.swift
//  Andemos
//
//  The courses that give each plan its own content, built on the
//  Catechism's four parts and on The generous life (see `CatechismStudy`):
//
//  • Free: The seven sacraments and Learning to pray — prayer and the
//    guides to the sacraments are never gated.
//  • Plus: The Creed, and Life in Christ.
//  • Plus: The generous life retreat and Writing a rule of life.
//  • Andemos Family: the Creed and the commandments, for children and for teens.
//  • Family: A family rule of life.
//  • Family: tracks for godparents and for grandparents.
//  • Family: a retreat for three generations.
//  • Andemos Education: classroom units with lesson plans.
//  • Andemos for Parishes: small-group guides and a catechist's kit.
//  • Andemos for Dioceses: a formation pathway from welcome to mission.
//  • Andemos for Archdioceses: the Creed through the Church's year, for a
//    province.
//
//  Like every course, these assign and arrange: each session sets a passage
//  and the Catechism's paragraphs, opened in the sources themselves, with
//  questions and one practice. Leader notes say how to run a session; they
//  never add teaching of their own (Charter 4).
//

import Foundation

nonisolated extension CourseLibrary {

    // MARK: Leader notes

    /// A classroom lesson: an aim, then the same shape around one activity.
    static func lessonPlan(aim: String, activity: String, close: String) -> [String] {
        [
            "Aim: \(aim)",
            "Open (5 minutes): pray together, then read the passage aloud twice.",
            "Teach (15 minutes): read the Catechism paragraphs together, or put them in your own words.",
            "Activity (15 minutes): \(activity)",
            "Discuss (10 minutes): the questions below, in pairs or small groups.",
            "Close (5 minutes): \(close)"
        ]
    }

    /// A parish small-group meeting of about ninety minutes.
    static func groupMeeting(choose: String) -> [String] {
        [
            "Welcome and opening prayer (10 minutes).",
            "Read the passage aloud twice, with a minute of silence between (10 minutes).",
            "Read the Catechism paragraphs aloud, taking turns (10 minutes).",
            "Share (40 minutes): the questions below. Listen more than you speak; no one has to answer.",
            "Choose (10 minutes): \(choose)",
            "Close with intercessions and the Our Father (10 minutes)."
        ]
    }

    // MARK: - Free: prayer and the sacraments

    static let sevenSacraments = FormationCourse(
        id: "course.sevenSacraments", kind: .course, library: .free,
        title: "The seven sacraments",
        summary: "Seven sessions on Part Two of the Catechism: how Christ meets us in each sacrament.",
        note: "Free for everyone, always.",
        symbolName: "drop",
        sessions: [
            session("Baptism", "Romans 6:3–11", "CCC 1213–1284",
                    ["What do I know about the day I was baptized?", "How do I live as a child of God?"],
                    practice: "Learn your baptism day", "Ask family, or find your certificate", .learning),
            session("Confirmation", "Acts 2:1–11", "CCC 1285–1321",
                    ["Which gift of the Spirit do I most need?", "Where am I called to bear witness?"],
                    practice: "Pray Come, Holy Spirit", "Each morning this week", .prayer),
            session("The Eucharist", "John 6:51–58", "CCC 1322–1419",
                    ["What do I believe happens at the consecration?", "How could I prepare better for Communion?"],
                    practice: "Make a visit", "Five minutes before the tabernacle", .prayer),
            session("Penance and Reconciliation", "Luke 15:11–32", "CCC 1422–1498",
                    ["What do I fear about confession?", "What does the father’s embrace tell me about God?"],
                    practice: "Find confession times", "Look up your parish’s times this week", .prayer),
            session("Anointing of the Sick", "James 5:14–16", "CCC 1499–1532",
                    ["Who do I know who is seriously ill?", "How does Christ meet us in suffering?"],
                    practice: "Visit someone who is sick", "Or call, and offer to pray with them", .charity),
            session("Holy Orders", "John 13:1–15", "CCC 1536–1600",
                    ["Which priest or deacon has helped me most?", "How can I support vocations in my parish?"],
                    practice: "Thank a priest", "A note, or a word after Mass", .charity),
            session("Matrimony", "John 2:1–11", "CCC 1601–1666",
                    ["How is a marriage a sign of Christ’s love for the Church?", "Which couple could I pray for?"],
                    practice: "Pray for married couples", "Name the marriages in your family", .prayer)
        ],
        subject: .sacraments
    )

    static let learningToPray = FormationCourse(
        id: "course.learningToPray", kind: .course, library: .free,
        title: "Learning to pray with the Catechism",
        summary: "Six sessions on Part Four: what prayer is, its forms, its struggles, and the Our Father.",
        note: "Free for everyone, always.",
        symbolName: "hands.and.sparkles",
        sessions: [
            session("What prayer is", "Luke 18:9–14", "CCC 2558–2565",
                    ["Do I pray from humility or from pride?", "When did I last simply ask God for something?"],
                    practice: "Set a time of prayer", "Ten minutes, the same time each day", .prayer),
            session("The forms of prayer", "Psalm 103:1–5", "CCC 2626–2643",
                    ["Which form of prayer comes most naturally to me?", "Which do I leave out?"],
                    practice: "Pray all five forms", "One line of each, once today", .prayer),
            session("Vocal prayer and meditation", "Luke 2:15–19", "CCC 2700–2708",
                    ["Which prayer do I say without thinking?", "Like Mary, what could I ponder in my heart?"],
                    practice: "Meditate on a Gospel scene", "Fifteen minutes, once this week", .prayer),
            session("Contemplation", "Psalm 131:1–3", "CCC 2709–2719",
                    ["Can I be with God without words?", "What would it mean to let him look at me?"],
                    practice: "Sit before the tabernacle", "Ten minutes, without words", .prayer),
            session("The battle of prayer", "Luke 18:1–8", "CCC 2725–2745",
                    ["What distracts me most?", "What do I do when prayer feels dry?"],
                    practice: "Keep your time when it is dry", "Stay the full time this week", .prayer),
            session("The Our Father", "Matthew 6:9–13", "CCC 2759–2865",
                    ["Which petition is hardest for me to mean?", "Who is included when I say “our”?"],
                    practice: "Pray the Our Father slowly", "Once a day, one line at a time", .prayer)
        ],
        subject: .prayer
    )

    // MARK: - Plus: the Catechism's first and third parts

    static let theCreed = FormationCourse(
        id: "course.theCreed", kind: .course, library: .plus,
        title: "The Creed, article by article",
        summary: "Eight sessions on Part One of the Catechism, from “I believe” to “life everlasting.”",
        note: "One session a week. Pray the Creed slowly before each one.",
        symbolName: "text.book.closed",
        sessions: [
            session("I believe", "Hebrews 11:1–6", "CCC 142–184",
                    ["What does it mean to me to say “I believe”?", "Who handed the faith on to me?"],
                    practice: "Pray the Act of Faith", "Morning and evening this week", .prayer),
            session("God the Father almighty, Creator", "Genesis 1:1–31", "CCC 198–421",
                    ["Where do I see God’s care in the world he made?", "What does it mean that I am made in his image?"],
                    practice: "Notice creation", "Ten minutes outside, without your phone", .prayer),
            session("Jesus Christ, his only Son, our Lord", "John 1:1–18", "CCC 422–570",
                    ["Which of Jesus’ names means most to me?", "Which moment of his life do I return to?"],
                    practice: "Pray the Jesus Prayer", "Through the day, whenever you remember", .prayer),
            session("He suffered, died, and rose again", "1 Corinthians 15:1–8", "CCC 571–658",
                    ["What does the Cross tell me about God’s love?", "How does the Resurrection change my week?"],
                    practice: "Pray the Stations of the Cross", "On a Friday, at church or at home", .prayer),
            session("He will come again", "Matthew 25:31–46", "CCC 659–682",
                    ["If Christ came today, what would I want him to find?", "Whom do I meet in “the least of these”?"],
                    practice: "One work of mercy", "For someone who cannot repay you", .charity),
            session("I believe in the Holy Spirit", "John 14:15–26", "CCC 683–747",
                    ["Where have I felt the Spirit at work?", "Which gift of the Spirit do I most need?"],
                    practice: "Pray Come, Holy Spirit", "Before work, study, or a hard conversation", .prayer),
            session("The Church and the communion of saints", "Ephesians 2:19–22", "CCC 748–975",
                    ["What do I bring to the Church, and what do I receive?", "Which saint feels like a friend?"],
                    practice: "Pray for your parish", "For your pastor and your parish, by name", .prayer,
                    reading: doc("vat2.lumen-gentium")),
            session("Forgiveness, resurrection, and life everlasting", "Revelation 21:1–7", "CCC 976–1065",
                    ["Do I believe I am forgiven?", "Does my hope of heaven shape my days?"],
                    practice: "Pray the Creed, meaning each line", "Once a day this week", .prayer)
        ]
    )

    static let lifeInChrist = FormationCourse(
        id: "course.lifeInChrist", kind: .course, library: .plus,
        title: "Life in Christ",
        summary: "Eight sessions on Part Three: happiness, freedom, conscience, virtue, grace, and the Ten Commandments.",
        note: "One session a week. Examine your conscience after each one.",
        symbolName: "leaf",
        sessions: [
            session("Made for happiness", "Matthew 5:1–12", "CCC 1716–1729",
                    ["Where do I look for happiness?", "Which Beatitude surprises me?"],
                    practice: "Live one Beatitude", "Choose one and keep it all week", .charity),
            session("Freedom and conscience", "Romans 2:14–16", "CCC 1730–1802",
                    ["Where am I less free than I look?", "What forms my conscience?"],
                    practice: "Read before you decide", "Before a hard choice, read what the Church teaches on it", .learning),
            session("Virtue", "Philippians 4:8–9", "CCC 1803–1845",
                    ["Which virtue do I most need?", "Which small habit would grow it?"],
                    practice: "Practice one virtue on purpose", "Name it in the morning, look back at night", .temperance),
            session("Sin and mercy", "Luke 15:1–10", "CCC 1846–1876",
                    ["Which sin do I keep returning to?", "Do I believe God goes looking for me?"],
                    practice: "Examine your conscience", "Five minutes each night", .prayer),
            session("Law and grace", "Romans 8:1–4", "CCC 1949–2029",
                    ["Do I see God’s law as a fence or as a path?", "Am I trying to earn his love, or answer it?"],
                    practice: "Ask for grace first", "Before a good work, ask God to do it with you", .prayer),
            session("Loving God: the first three commandments", "Deuteronomy 6:4–9", "CCC 2083–2195",
                    ["What competes with God for first place in my life?", "How do I keep Sunday holy?"],
                    practice: "Begin the day with God", "A short prayer before you look at your phone", .prayer),
            session("Loving neighbor: the fourth to seventh commandments", "Romans 13:8–10", "CCC 2196–2463",
                    ["Whom in my family could I honor more?", "Is there anything I owe, or need to repair?"],
                    practice: "Make peace with someone", "Take one step toward reconciliation", .charity),
            session("Truth and a pure heart: the last three commandments", "Psalm 51:10–12", "CCC 2464–2557",
                    ["Do I speak of others as I would want them to speak of me?", "What do I want that would not make me happier?"],
                    practice: "Speak well of others", "A day without gossip", .temperance)
        ]
    )

    // MARK: - Plus: beyond the minimum

    static let generousLifeRetreat = FormationCourse(
        id: "retreat.generousLife", kind: .retreat, library: .plus,
        title: "The generous life: a six-week retreat",
        summary: "Six weeks on going beyond what is required — freely, for love, with grace first.",
        note: "Any time of year. Lent and Advent suit it well.",
        symbolName: "gift",
        sessions: [
            session("Called to be holy", "Matthew 5:43–48", "CCC 2012–2016",
                    ["Do I believe holiness is meant for me?", "Where in my ordinary day is God asking for more love?"],
                    practice: "One small act of love, offered", "Each day, and tell no one", .charity,
                    reading: doc("vat2.lumen-gentium")),
            session("The minimum, and the more", "Luke 17:7–10", "CCC 2041–2043",
                    ["Which precept do I keep only barely?", "What one step past the minimum could I take?"],
                    practice: "One step past the minimum", "Choose one, and keep it for a month", .prayer),
            session("What do I still lack?", "Matthew 19:16–22", "CCC 2052–2055",
                    ["What am I holding on to?", "Do I hear Jesus’ invitation as love or as loss?"],
                    practice: "Give something away", "Something you would rather keep", .charity,
                    reading: PrimarySource(id: "summa.1-2.108", title: "Summa Theologiae I-II q.108",
                                           detail: "St. Thomas Aquinas, on the counsels (article 4)",
                                           url: URL(string: "https://www.newadvent.org/summa/2108.htm"))),
            session("The spirit of the counsels", "Philippians 2:5–8", "CCC 1973–1974",
                    ["Which counsel — poverty, chastity, or obedience — fits my life now?", "What would it look like this week?"],
                    practice: "Live one counsel this week", "In one small, concrete way", .temperance),
            session("Fasting, prayer, and almsgiving", "Matthew 6:1–18", "CCC 1434–1439",
                    ["What could I give up, freely, for someone else?", "Do I give from what is left, or first?"],
                    practice: "A freely chosen fast", "One day this week, within the limits of your health", .temperance),
            session("Small things with great love", "Matthew 18:1–4", "CCC 2011",
                    ["Which small thing could I do with great love today?", "Can I come to God with empty hands?"],
                    practice: "A hidden kindness", "One small act of love each day that no one sees", .charity,
                    reading: DoctorsOfTheChurch.source("therese"))
        ]
    )

    static let ruleOfLife = FormationCourse(
        id: "guide.ruleOfLife", kind: .guide, library: .plus,
        title: "Writing a rule of life",
        summary: "Five steps to a short, realistic plan of prayer, sacraments, study, service, and rest.",
        note: "Five steps, over a week or two.",
        symbolName: "list.bullet.rectangle",
        sessions: [
            session("Begin with grace", "Ephesians 2:8–10", "CCC 2001",
                    ["What has God already given me?", "What do I hope a rule will help with?"],
                    practice: "Write down why", "Three honest sentences", .learning),
            session("The daily rhythm of prayer", "Psalm 5:1–3", "CCC 2697–2699",
                    ["When in my day could I pray, even on a hard day?", "Morning, evening, or both?"],
                    practice: "Choose a morning and an evening prayer", "Short enough to keep every day", .prayer),
            session("Mass and confession", "Acts 2:42–47", "CCC 1389, 1458",
                    ["Could I add a weekday Mass?", "How often would confession help me grow?"],
                    practice: "Set a confession rhythm", "Monthly is a good start", .prayer),
            session("Study, service, and rest", "Mark 6:30–32", "CCC 2184–2185",
                    ["What will I read, whom will I serve, and when will I rest?", "What must I drop to make room?"],
                    practice: "Choose one of each", "One book, one service, one rest", .service),
            session("Keep it, and review it", "Philippians 3:12–14", "CCC 2742–2745",
                    ["What will I do when I miss a day?", "Who could help me review my rule?"],
                    practice: "Review your rule monthly", "With a director, if you have one", .prayer)
        ]
    )

    // MARK: - Andemos Family: the Creed and the commandments

    static let childrenCreed = FormationCourse(
        id: "track.childrenCreed", kind: .track, library: .family,
        title: "What we believe: the Creed for children",
        summary: "Eight weeks through the Creed, each with a story, a question, and something to do together.",
        note: "For children about 6 to 10, with a parent.",
        symbolName: "sun.max",
        sessions: [
            session("God is our Father", "Matthew 6:25–34", "CCC 239",
                    ["How does a good father care for his children?", "What do you want to thank God for?"],
                    practice: "Pray the Our Father together", "At bedtime", .prayer),
            session("One God, three Persons", "Matthew 3:13–17", "CCC 232–237",
                    ["Who did people see and hear when Jesus was baptized?", "When do we say the names of the Father, Son, and Holy Spirit?"],
                    practice: "The Sign of the Cross", "Make it slowly together before meals", .prayer),
            session("Jesus is God’s Son", "John 3:16–17", "CCC 458",
                    ["Why did Jesus come?", "How can we show God’s love to someone?"],
                    practice: "Show God’s love", "One kind thing for someone in the family", .charity),
            session("Jesus died and rose for us", "Luke 24:1–12", "CCC 638–640",
                    ["How did the women feel at the empty tomb?", "Why is Easter the happiest day?"],
                    practice: "Make a cross", "Draw or build one and hang it up", .prayer),
            session("The Holy Spirit helps us", "Acts 2:1–4", "CCC 733–736",
                    ["When do you need help to be brave or kind?", "How can we ask the Holy Spirit for help?"],
                    practice: "Pray Come, Holy Spirit", "Before school each day", .prayer),
            session("The Church is God’s family", "Acts 2:42–47", "CCC 781–782",
                    ["Who is in our Church family?", "How can we welcome someone at Mass?"],
                    practice: "Say hello at Mass", "Greet someone new after Mass", .charity),
            session("The saints are our friends", "Hebrews 12:1–2", "CCC 956",
                    ["Which saint would you like to know?", "What could we ask a saint to pray for?"],
                    practice: "Learn your patron saint", "Read their story together", .learning),
            session("Forever with God", "John 14:1–3", "CCC 1023–1029",
                    ["What do you think heaven is like?", "Whom do we want to pray for who has died?"],
                    practice: "Say the Creed together", "Take turns, one line each", .prayer)
        ]
    )

    static let childrenCommandments = FormationCourse(
        id: "track.childrenCommandments", kind: .track, library: .family,
        title: "Ten ways to love: the commandments for children",
        summary: "Six weeks on the commandments as ways to love God and each other.",
        note: "For children about 6 to 10, with a parent.",
        symbolName: "heart.circle",
        sessions: [
            session("Love God first", "Mark 12:28–31", "CCC 2083",
                    ["What does it mean to love God with all your heart?", "How can we put God first today?"],
                    practice: "A morning prayer", "Say good morning to God together", .prayer),
            session("God’s holy name", "Psalm 8:1–2", "CCC 2142–2145",
                    ["Why is God’s name special?", "How can we say it with love?"],
                    practice: "Say God’s name with love", "Only in prayer and praise this week", .temperance),
            session("Sunday is special", "Exodus 20:8–11", "CCC 2174–2176",
                    ["What makes Sunday different?", "What could our family do together on Sunday?"],
                    practice: "A family Sunday", "Mass, then something fun together", .other),
            session("Honor your father and mother", "Luke 2:51–52", "CCC 2214–2220",
                    ["How did Jesus help Mary and Joseph?", "How can you help at home?"],
                    practice: "A helping hand", "Do one chore without being asked", .service),
            session("Be kind and make peace", "Matthew 5:21–24", "CCC 2302–2306",
                    ["What can you do when you feel angry?", "Is there someone you need to make up with?"],
                    practice: "Say sorry and make up", "Practice “I’m sorry” and “I forgive you”", .charity),
            session("Share and tell the truth", "Luke 19:1–10", "CCC 2401, 2468",
                    ["How did Zacchaeus change after he met Jesus?", "Why is telling the truth brave?"],
                    practice: "Share something", "Give one of your things to someone who needs it", .charity)
        ]
    )

    static let teensCreed = FormationCourse(
        id: "track.teensCreed", kind: .track, library: .family,
        title: "For teens: Why I believe",
        summary: "Six weeks with honest questions about God, Jesus, the Church, suffering, and death.",
        note: "For teens about 13 to 18.",
        symbolName: "questionmark.bubble",
        sessions: [
            session("Can I know God?", "Romans 1:19–20", "CCC 31–38",
                    ["What makes you think God exists — or doubt it?", "Where have you noticed something bigger than you?"],
                    practice: "Write your questions", "Three questions about God, kept for later", .learning),
            session("Can I trust the Bible?", "2 Timothy 3:14–17", "CCC 105–108",
                    ["What do you find hard to believe in the Bible?", "Which passage has stayed with you?"],
                    practice: "Read one Gospel chapter a day", "Start with Mark", .scripture),
            session("Who is Jesus, really?", "John 20:24–29", "CCC 430–451",
                    ["What would it take for you to say what Thomas said?", "Who do you say Jesus is?"],
                    practice: "Pray with Thomas", "Say “My Lord and my God” at the consecration", .prayer),
            session("Why the Church?", "Matthew 16:13–19", "CCC 811–870",
                    ["What do you find hard about the Church?", "What do you love about it?"],
                    practice: "Ask a priest a hard question", "Bring one of your three questions", .learning),
            session("What about suffering?", "Romans 8:18–28", "CCC 309–314",
                    ["Where have you seen good come from something hard?", "Whom do you know who is suffering now?"],
                    practice: "Offer something up", "Offer one hard thing this week for someone", .prayer),
            session("What happens when we die?", "John 11:17–27", "CCC 1005–1014",
                    ["What do you hope happens after death?", "What does Jesus promise Martha?"],
                    practice: "Pray for someone who has died", "By name, every night this week", .prayer)
        ]
    )

    static let teensCommandments = FormationCourse(
        id: "track.teensCommandments", kind: .track, library: .family,
        title: "For teens: The commandments, a way to freedom",
        summary: "Six weeks on freedom, worship, Sunday, the body, friendship, and honesty online and off.",
        note: "For teens about 13 to 18.",
        symbolName: "figure.walk.motion",
        sessions: [
            session("Rules or freedom?", "Galatians 5:1–14", "CCC 1730–1733",
                    ["When do you feel most free?", "What controls more of your time than you want?"],
                    practice: "Notice what controls you", "Write down your screen time each night", .temperance),
            session("Who or what is my god?", "Exodus 20:1–6", "CCC 2110–2114",
                    ["What do people your age put first?", "What would it look like to put God first?"],
                    practice: "A phone-free first hour", "Pray before you scroll", .temperance),
            session("Sunday and the week", "Mark 2:23–28", "CCC 2174–2188",
                    ["What makes Sunday different for you?", "What would help you keep it holy?"],
                    practice: "Keep Sunday", "Mass, rest, and time with family", .prayer),
            session("Respect for life and for my body", "1 Corinthians 6:19–20", "CCC 2288–2291",
                    ["How do you take care of yourself?", "What pressures do you feel about your body?"],
                    practice: "Take care of yourself", "Sleep, food, and rest, as gifts", .temperance),
            session("Love, purity, and real friendship", "1 Thessalonians 4:3–8", "CCC 2337–2347",
                    ["What makes a friendship real?", "What helps you see others as persons, never as objects?"],
                    practice: "Guard your eyes", "Choose what you watch with care", .temperance),
            session("Honest online and off", "Ephesians 4:25–32", "CCC 2475–2487",
                    ["Have you ever said something online you would not say in person?", "How can you defend someone’s good name?"],
                    practice: "A day without gossip", "Online and off", .temperance)
        ]
    )

    // MARK: - Family: a family rule

    static let familyRuleOfLife = FormationCourse(
        id: "guide.familyRule", kind: .guide, library: .family,
        title: "A family rule of life",
        summary: "Five steps to a simple rhythm of prayer, Sunday, and service for your household — and one way to go further together.",
        note: "Five steps. Talk each one over at a family meal.",
        symbolName: "house",
        sessions: [
            session("Your home, a domestic church", "Acts 16:25–34", "CCC 1655–1658",
                    ["What makes our home a place where God is welcome?", "Which saint could be our family’s patron?"],
                    practice: "Choose a family patron", "Put their picture where everyone sees it", .prayer),
            session("Praying together", "Matthew 18:19–20", "CCC 2685",
                    ["When could we pray together, even briefly?", "Who will lead it, and when?"],
                    practice: "A short family prayer", "At one meal a day", .prayer),
            session("Sunday at home", "Luke 24:28–35", "CCC 2184–2186",
                    ["What could make Sunday a day of rest for everyone?", "What one Sunday tradition could we start?"],
                    practice: "A Sunday family meal", "Phones away, everyone at the table", .other),
            session("Serving together", "Matthew 25:31–46", "CCC 2447",
                    ["Whom could our family serve this month?", "Which work of mercy suits our children’s ages?"],
                    practice: "A family work of mercy", "One a month, together", .charity),
            session("Going further, together", "Joshua 24:14–15", "CCC 2204–2206",
                    ["What could we offer God together, freely, this season?", "How will we keep it without pressure?"],
                    practice: "Choose a family offering", "A shared fast, a visit, or a gift", .temperance)
        ]
    )

    // MARK: - Family: godparents and grandparents

    static let godparents = FormationCourse(
        id: "track.godparents", kind: .track, library: .family,
        title: "For godparents: Walking with a godchild",
        summary: "Six sessions to come back to through the year, from one baptism day to the next.",
        note: "For godparents and sponsors. Begin near the baptism day.",
        symbolName: "figure.2.and.child.holdinghands",
        sessions: [
            session("What you promised", "Mark 10:13–16", "CCC 1255",
                    ["What did I promise at the font?", "How is my godchild’s faith growing?"],
                    practice: "Pray for your godchild", "By name, every day this week", .prayer),
            session("Remember the baptism day", "Romans 6:3–4", "CCC 1262–1270",
                    ["When is my godchild’s baptism day?", "How could we mark it each year?"],
                    practice: "Mark the baptism day", "A card, a call, or a candle each year", .charity),
            session("Teach a prayer", "Luke 11:1–4", "CCC 2685",
                    ["Which prayer could I teach my godchild?", "How did I learn to pray?"],
                    practice: "Teach one prayer", "The Sign of the Cross, the Our Father, or the Hail Mary", .prayer),
            session("A patron saint", "Hebrews 12:1–2", "CCC 2156",
                    ["Whose name does my godchild carry?", "Which saint’s story would they love?"],
                    practice: "Give a saint’s story", "A book, a medal, or a holy card", .learning),
            session("Advent and Lent together", "Luke 1:39–45", "CCC 524, 540",
                    ["How could we wait for Christmas together?", "What could we offer together in Lent?"],
                    practice: "Share a season", "An Advent wreath or a Lenten promise", .prayer),
            session("Toward Confirmation", "Acts 8:14–17", "CCC 1311",
                    ["Will I be there for my godchild’s First Communion and Confirmation?", "What would I want them to know about the Holy Spirit?"],
                    practice: "Offer to be there", "For First Communion and Confirmation", .service)
        ]
    )

    static let grandparents = FormationCourse(
        id: "track.grandparents", kind: .track, library: .family,
        title: "For grandparents: Handing on the faith",
        summary: "Six weeks on prayer, presence, and passing on the faith with love, not pressure.",
        note: "For grandparents and older relatives.",
        symbolName: "person.2.wave.2",
        sessions: [
            session("Your faith, your story", "2 Timothy 1:3–5", "CCC 2220",
                    ["Who handed the faith on to me?", "Which story of faith could I tell my grandchildren?"],
                    practice: "Tell one story of faith", "At a meal or a visit", .charity),
            session("Praying for each grandchild", "Job 1:4–5", "CCC 2634–2636",
                    ["What does each grandchild need from God now?", "Do they know I pray for them?"],
                    practice: "Pray for each grandchild", "By name, every day", .prayer),
            session("Old age, a time to bear fruit", "Psalm 92:13–16", "CCC 2208",
                    ["What can I give now that I could not give before?", "Which skill or habit could I pass on?"],
                    practice: "Share a skill", "Teach something you love", .service),
            session("When children do not practice", "Luke 15:11–32", "CCC 2232–2233",
                    ["Can I love without pressure?", "What do I hand over to God about my family?"],
                    practice: "Love, and keep the door open", "Pray, and say nothing critical this week", .prayer),
            session("Feasts together", "Luke 2:41–42", "CCC 1656–1657",
                    ["Which feasts could we keep as a family?", "What traditions did I grow up with?"],
                    practice: "Host a feast day", "A meal on a saint’s day or a solemnity", .other),
            session("Preparing for the end with hope", "2 Timothy 4:6–8", "CCC 1010–1014",
                    ["What do I hope for at the end of my life?", "Have I told my family what my faith means to me?"],
                    practice: "Talk about your hope", "With someone you love", .charity)
        ]
    )

    // MARK: - Family: three generations

    static let threeGenerations = FormationCourse(
        id: "retreat.generations", kind: .retreat, library: .family,
        title: "Three generations: the generous life together",
        summary: "Four weeks for grandparents, parents, godparents, and children to go further together.",
        note: "Meet in person or by video, once a week.",
        symbolName: "person.3.sequence",
        sessions: [
            session("Holiness at every age", "Luke 2:22–38", "CCC 529",
                    ["What do Simeon and Anna teach the youngest?", "What does the Child teach the oldest?"],
                    practice: "Bless one another", "Each person blesses the next with the Sign of the Cross", .prayer),
            session("Giving more, together", "2 Corinthians 9:6–8", "CCC 2447",
                    ["What could our whole family give together?", "Who chooses where it goes?"],
                    practice: "A shared gift", "Pool something, and give it together", .charity),
            session("A shared fast", "Matthew 6:16–18", "CCC 1438",
                    ["What could each of us give up, at our own age?", "Whom will we offer it for?"],
                    practice: "Fast together, gently", "One small thing each, for one week", .temperance),
            session("Mary, mother of the family", "John 2:1–11", "CCC 2617–2619",
                    ["What do we need to bring to Mary, as at Cana?", "How can we pray together across the miles?"],
                    practice: "A family Rosary", "One decade each, in person or by video", .prayer)
        ]
    )

    // MARK: - Andemos Education: classroom units

    static let creedUnit = FormationCourse(
        id: "unit.creed", kind: .unit, library: .education,
        title: "Unit: The Creed",
        summary: "Four lessons on Part One of the Catechism, each with a lesson plan, an activity, and discussion questions.",
        note: "For grades 6 to 12. About 50 minutes a lesson.",
        symbolName: "text.book.closed",
        sessions: [
            session("Why we believe", "Hebrews 11:1–6", "CCC 142–175",
                    ["What is the difference between believing someone and believing something?", "Can faith and reason disagree?", "Who handed the faith on to you?"],
                    practice: "Interview a believer", "Ask someone older why they believe", .learning,
                    leader: lessonPlan(aim: "Students can explain faith as both trust in God and assent to what he reveals.",
                                       activity: "In pairs, list things we believe on someone’s word. Then compare them with faith in God.",
                                       close: "Pray the Act of Faith together.")),
            session("God, Father and Creator", "Genesis 1:1–31", "CCC 198–421",
                    ["What does Genesis 1 say about why the world exists?", "What does being made in God’s image mean for how we treat people?", "Where does evil come from?"],
                    practice: "Notice creation", "Ten minutes outside, without a phone", .prayer,
                    leader: lessonPlan(aim: "Students can explain creation, the dignity of the person, and the fall.",
                                       activity: "Read Genesis 1–3 in groups and note what each chapter says about God, people, and sin.",
                                       close: "Pray Psalm 8 aloud together.")),
            session("Jesus Christ, true God and true man", "John 1:1–18", "CCC 422–682",
                    ["Why does it matter that Jesus is both God and man?", "Which event of his life do you find most moving?", "What does the Resurrection change?"],
                    practice: "Read one Gospel", "Mark, over two weeks", .scripture,
                    leader: lessonPlan(aim: "Students can name the Creed’s articles about Christ and say why each matters.",
                                       activity: "Assign each group one article on Christ; each finds a Gospel passage that shows it.",
                                       close: "Pray the Apostles’ Creed slowly, pausing on the articles about Christ.")),
            session("The Spirit and the Church", "Acts 2:1–47", "CCC 683–1065",
                    ["What did the Holy Spirit change at Pentecost?", "What makes the Church one, holy, catholic, and apostolic?", "What do we hope for after death?"],
                    practice: "Pray Come, Holy Spirit", "Before every class this week", .prayer,
                    leader: lessonPlan(aim: "Students can explain the Holy Spirit’s work, the four marks of the Church, and the last things.",
                                       activity: "Make a poster of the four marks with one example of each from Acts 2.",
                                       close: "Pray the Come, Holy Spirit together."))
        ]
    )

    static let lifeInChristUnit = FormationCourse(
        id: "unit.lifeInChrist", kind: .unit, library: .education,
        title: "Unit: Life in Christ",
        summary: "Four lessons on Part Three: happiness, conscience, virtue and sin, and the commandments.",
        note: "For grades 6 to 12. About 50 minutes a lesson.",
        symbolName: "leaf",
        sessions: [
            session("Created for happiness", "Matthew 5:1–12", "CCC 1700–1729",
                    ["What does the world say will make you happy?", "Which Beatitude seems the most upside-down?", "What did Jesus promise those who live them?"],
                    practice: "Live one Beatitude", "Choose one and keep it all week", .charity,
                    leader: lessonPlan(aim: "Students can explain the Beatitudes as the way to true happiness.",
                                       activity: "Match each Beatitude to a modern situation, then to a saint who lived it.",
                                       close: "Read Matthew 5:1–12 aloud together.")),
            session("Conscience and choices", "Romans 2:14–16", "CCC 1749–1802",
                    ["What makes an action good or bad?", "How is conscience formed?", "What should you do when you are unsure?"],
                    practice: "Pause before you decide", "A short prayer before a hard choice", .prayer,
                    leader: lessonPlan(aim: "Students can name the three sources of morality and how conscience is formed.",
                                       activity: "Work through three short cases, naming the object, intention, and circumstances.",
                                       close: "Pray for wisdom in the choices of the week ahead.")),
            session("Virtue and sin", "Galatians 5:16–26", "CCC 1803–1876",
                    ["What is a virtue, and how is it built?", "What is the difference between mortal and venial sin?", "Why is God’s mercy greater than any sin?"],
                    practice: "Practice one virtue on purpose", "Name it in the morning, look back at night", .temperance,
                    leader: lessonPlan(aim: "Students can define virtue and sin, and name the cardinal and theological virtues.",
                                       activity: "Sort the fruits of the Spirit and the works of the flesh from Galatians 5 into two columns.",
                                       close: "Pray the Act of Contrition together.")),
            session("The commandments as love", "Matthew 22:34–40", "CCC 2052–2082",
                    ["How do the Ten Commandments fit into two?", "Which commandment is hardest for people your age?", "How are the commandments a path to freedom?"],
                    practice: "Learn the commandments by heart", "One a day, for ten days", .learning,
                    leader: lessonPlan(aim: "Students can list the Ten Commandments and relate each to love of God or neighbor.",
                                       activity: "In groups, write one positive way to live each commandment this week.",
                                       close: "Pray the Our Father together."))
        ]
    )

    static let holinessUnit = FormationCourse(
        id: "unit.holiness", kind: .unit, library: .education,
        title: "Unit: Called to holiness",
        summary: "Four lessons on the universal call to holiness, the counsels, the saints, and the works of mercy.",
        note: "For grades 8 to 12. About 50 minutes a lesson.",
        symbolName: "sparkles",
        sessions: [
            session("Everyone is called", "Matthew 5:43–48", "CCC 2012–2016",
                    ["Do you think you could become a saint?", "What would holiness look like at your school?", "Why is charity the heart of holiness?"],
                    practice: "One hidden act of love", "Each day this week, and tell no one", .charity,
                    reading: doc("vat2.lumen-gentium"),
                    leader: lessonPlan(aim: "Students can explain that every baptized person is called to holiness.",
                                       activity: "Read Lumen Gentium 40 together and rewrite it in students’ own words.",
                                       close: "Pray for one person each student finds hard to love.")),
            session("Commandments and counsels", "Matthew 19:16–22", "CCC 1973–1974",
                    ["What did the rich young man still lack?", "What is the difference between a commandment and a counsel?", "How can someone live poverty, chastity, and obedience without vows?"],
                    practice: "Give something away", "Something you would rather keep", .charity,
                    leader: lessonPlan(aim: "Students can distinguish commandments, which oblige, from counsels, which are freely offered.",
                                       activity: "List ways a student could live the spirit of each counsel at home and school.",
                                       close: "Pray for the grace to be generous.")),
            session("The saints show the way", "Hebrews 12:1–2", "CCC 828",
                    ["What does the Church mean by heroic virtue?", "Which saint is most like you?", "What ordinary virtue made that saint holy?"],
                    practice: "Read a saint’s life", "A chapter a week", .learning,
                    leader: lessonPlan(aim: "Students can explain canonization and heroic virtue.",
                                       activity: "Each student researches one saint in Andemos’s saints and presents one virtue they lived.",
                                       close: "Ask the saints presented today to pray for the class.")),
            session("The works of mercy", "Matthew 25:31–46", "CCC 2447",
                    ["Which works of mercy does our school already do?", "Which one is missing?", "Why does Jesus say we do these things to him?"],
                    practice: "One work of mercy", "Plan one as a class", .service,
                    leader: lessonPlan(aim: "Students can name the corporal and spiritual works of mercy and plan one.",
                                       activity: "Plan one class work of mercy for the month, with roles for everyone.",
                                       close: "Pray for the people the class will serve."))
        ]
    )

    // MARK: - Andemos for Parishes

    static let generousLifeGroups = FormationCourse(
        id: "group.generousLife", kind: .groupGuide, library: .parish,
        title: "Small groups: The generous life",
        summary: "Six meetings for parish small groups on holiness, the counsels, penance, mercy, and the little way.",
        note: "About ninety minutes a meeting, with a leader.",
        symbolName: "person.3",
        sessions: [
            session("Called to be holy", "Matthew 5:43–48", "CCC 2012–2016",
                    ["Do I believe holiness is meant for me?", "Who has shown me what holiness looks like?", "Where in my ordinary day is God asking for more love?"],
                    practice: "One small act of love, offered", "Each day, and tell no one", .charity,
                    leader: groupMeeting(choose: "each person names one small act of love to offer daily.")),
            session("The minimum, and the more", "Luke 17:7–10", "CCC 2041–2043",
                    ["Which precept of the Church do I keep only barely?", "What would going one step further look like?", "How do I keep generosity from becoming pride?"],
                    practice: "One step past the minimum", "Choose one, and keep it for a month", .prayer,
                    leader: groupMeeting(choose: "each person picks one step past the minimum for the month.")),
            session("What do I still lack?", "Matthew 19:16–22", "CCC 2052–2055",
                    ["What am I holding on to?", "Which counsel is Jesus offering me?", "What makes his invitation hard to hear?"],
                    practice: "Give something away", "Something you would rather keep", .charity,
                    leader: groupMeeting(choose: "each person names one thing to give away before the next meeting.")),
            session("Fasting, prayer, and almsgiving", "Matthew 6:1–18", "CCC 1434–1439",
                    ["Which of the three is hardest for me?", "How can we practice them in secret?", "What could our group do together?"],
                    practice: "A freely chosen fast", "One day this week, within the limits of your health", .temperance,
                    leader: groupMeeting(choose: "each person chooses one of the three to practice this week, quietly.")),
            session("The works of mercy", "Matthew 25:31–46", "CCC 2443–2449",
                    ["Which work of mercy have I never done?", "Who in our parish is hungry, sick, or alone?", "What could we do together?"],
                    practice: "A group work of mercy", "Plan one together this month", .service,
                    leader: groupMeeting(choose: "the group plans one work of mercy to do together.")),
            session("Small things with great love", "Matthew 18:1–4", "CCC 826, 2011",
                    ["What does St. Thérèse’s little way look like in my life?", "Can I come to God with empty hands?", "What will I keep from these six weeks?"],
                    practice: "A hidden kindness", "One small act of love each day that no one sees", .charity,
                    leader: groupMeeting(choose: "each person writes one commitment to keep, and the group prays for each one."))
        ]
    )

    static let creedGroups = FormationCourse(
        id: "group.creed", kind: .groupGuide, library: .parish,
        title: "Small groups: The Creed",
        summary: "Four meetings on what we profess every Sunday, for parish groups and returning Catholics.",
        note: "About ninety minutes a meeting, with a leader.",
        symbolName: "text.bubble",
        sessions: [
            session("I believe, we believe", "Hebrews 11:1–6", "CCC 142–197",
                    ["Who handed the faith on to me?", "When is it hard to say “I believe”?", "Why do we say the Creed together at Mass?"],
                    practice: "Pray the Creed slowly", "Once a day this week", .prayer,
                    leader: groupMeeting(choose: "each person picks one line of the Creed to pray with this week.")),
            session("The Father and the Son", "John 1:1–18", "CCC 198–682",
                    ["What does it mean to call God Father?", "Who is Jesus to me?", "Which article about Christ means most to me?"],
                    practice: "Pray the Jesus Prayer", "Through the day, whenever you remember", .prayer,
                    leader: groupMeeting(choose: "each person names one article about Christ to learn more about.")),
            session("The Holy Spirit and the Church", "Acts 2:1–47", "CCC 683–975",
                    ["Where have I seen the Spirit at work in our parish?", "What do I bring to the Church?", "Which saint feels like a friend?"],
                    practice: "Pray for the parish", "For your pastor and the people beside you at Mass", .prayer,
                    leader: groupMeeting(choose: "each person chooses one way to serve the parish this month.")),
            session("Forgiveness and life everlasting", "Revelation 21:1–7", "CCC 976–1065",
                    ["Do I believe I am forgiven?", "What do I hope heaven will be like?", "How does that hope shape my days?"],
                    practice: "Go to confession", "Before the next Sunday, if you can", .prayer,
                    leader: groupMeeting(choose: "the group shares one thing each will carry from these four meetings."))
        ]
    )

    static let catechistKit = FormationCourse(
        id: "guide.catechistKit", kind: .groupGuide, library: .parish,
        title: "The catechist’s kit",
        summary: "Seven steps for parish catechists: the calling, Christ at the center, using the Catechism, leading prayer, and working with families.",
        note: "For new and returning catechists, before the year begins.",
        symbolName: "briefcase",
        sessions: [
            session("Your calling as a catechist", "Matthew 28:16–20", "CCC 4–10",
                    ["Who taught me the faith, and how?", "Why have I said yes to this?"],
                    practice: "Pray for your learners", "By name, every week", .prayer,
                    reading: PrimarySource(id: "doc.antiquum-ministerium", title: "Antiquum Ministerium",
                                           detail: "Francis · 2021 · The ministry of catechist",
                                           url: URL(string: "https://www.vatican.va/content/francesco/en/motu_proprio/documents/papa-francesco-motu-proprio-20210510_antiquum-ministerium.html"))),
            session("Christ at the center", "John 14:6", "CCC 426–429",
                    ["Do my lessons lead people to a Person, or only to facts?", "How do I speak about my own friendship with Christ?"],
                    practice: "Begin every class with Christ", "A Gospel line and a short prayer", .prayer,
                    reading: PrimarySource(id: "doc.catechesi-tradendae", title: "Catechesi Tradendae",
                                           detail: "John Paul II · 1979 · Catechesis in our time",
                                           url: URL(string: "https://www.vatican.va/content/john-paul-ii/en/apost_exhortations/documents/hf_jp-ii_exh_16101979_catechesi-tradendae.html"))),
            session("Using the Catechism", "2 Timothy 1:13–14", "CCC 11–25",
                    ["How will I prepare from the Catechism itself?", "How will I adapt it for the age I teach?"],
                    practice: "Read the In Brief first", "The summary paragraphs at the end of each article", .learning),
            session("Teaching the four pillars", "Acts 2:42", "CCC 13–17",
                    ["How will my year cover the Creed, the sacraments, the moral life, and prayer?", "Which part do I find hardest to teach?"],
                    practice: "Map your year", "Assign each month to one of the four parts", .learning),
            session("Leading prayer with a group", "Luke 11:1–4", "CCC 2688",
                    ["How do I teach prayer, not only talk about it?", "Which ways of prayer suit the age I teach?"],
                    practice: "Teach one way of prayer", "Lectio, the Examen, or a decade of the Rosary", .prayer),
            session("Families first", "Deuteronomy 6:4–9", "CCC 2223–2226",
                    ["How do I support parents as the first teachers of the faith?", "What could go home each week?"],
                    practice: "Send one thing home", "A question or a prayer for families each week", .service),
            session("Safe and welcoming", "Mark 9:36–42", "CCC 2284–2287",
                    ["How do I make every learner safe and welcome?", "Do I know my diocese’s safe environment policy?"],
                    practice: "Follow your diocese’s safe environment policy", "Finish its training before you teach", .learning)
        ]
    )

    // MARK: - Andemos for Dioceses

    static let diocesanPathway = FormationCourse(
        id: "pathway.diocese", kind: .pathway, library: .diocese,
        title: "From welcome to mission: a diocesan formation pathway",
        summary: "Six stages a diocese can offer in every parish, each pointing to the Andemos courses, groups, and units that serve it.",
        note: "For diocesan and parish formation leaders. Plan a stage a season.",
        symbolName: "point.topleft.down.to.point.bottomright.curvepath",
        sessions: [
            session("Welcome: the first proclamation", "1 Corinthians 15:1–8", "CCC 425–429",
                    ["How does a newcomer first hear the Gospel in our parishes?", "Who is missing from our pews, and why?"],
                    practice: "Hold a welcome evening", "One in each parish this season", .service,
                    leader: [
                        "Who: newcomers, returning Catholics, and seekers.",
                        "In Andemos: Learn › The Catechism, Part One; Sunday preparation, free for everyone.",
                        "In parishes: one welcome evening each season, with a testimony and a meal.",
                        "Sign of readiness: a person asks to go deeper."
                    ]),
            session("Grounding: the Creed and the sacraments", "Acts 2:42–47", "CCC 13–17",
                    ["Do our adults know what they profess each Sunday?", "How do we prepare people for the sacraments as a beginning, not an end?"],
                    practice: "Offer the Creed in small groups", "Small groups: The Creed, in every parish", .learning,
                    leader: [
                        "Who: everyone who has been welcomed, and parents preparing children for sacraments.",
                        "In Andemos: The Creed, article by article; The seven sacraments (free); Small groups: The Creed.",
                        "In parishes: a four-week Creed group each fall.",
                        "Sign of readiness: a person can say what the Creed means to them."
                    ]),
            session("Growing: life in Christ and prayer", "Colossians 3:12–17", "CCC 1691–1698",
                    ["Where do our people learn to pray, beyond Mass?", "How do we teach the moral life as a path to happiness?"],
                    practice: "Teach one way of prayer", "In every parish group this season", .prayer,
                    leader: [
                        "Who: people in parish groups, catechists, and parents.",
                        "In Andemos: Life in Christ; Learning to pray with the Catechism (free).",
                        "In parishes: an evening of prayer each month, and confession times that are easy to find.",
                        "Sign of readiness: a daily habit of prayer."
                    ]),
            session("Going further: the generous life", "Matthew 19:16–22", "CCC 2012–2016",
                    ["Do our people know they are called to holiness?", "What would help them go beyond the minimum, freely?"],
                    practice: "Offer The generous life", "Small groups: The generous life, in Lent or Advent", .learning,
                    leader: [
                        "Who: anyone ready for more, especially parish leaders.",
                        "In Andemos: Small groups: The generous life; The generous life retreat; Writing a rule of life.",
                        "In parishes: a six-week group in Lent or Advent, and a day of recollection.",
                        "Sign of readiness: a person keeps a rule of life, freely chosen."
                    ]),
            session("Sent: mission and service", "Matthew 28:16–20", "CCC 849–856",
                    ["Where are our parishes sent beyond their walls?", "Which works of mercy are missing in our communities?"],
                    practice: "A work of mercy in every parish", "One shared work each season", .service,
                    leader: [
                        "Who: every parish, as a community.",
                        "In Andemos: Learn › Charity and Mission; the works of mercy; the organizations directory.",
                        "In parishes: one shared work of mercy each season, chosen locally.",
                        "Sign of readiness: people inviting others to the first stage."
                    ]),
            session("Forming those who form", "2 Timothy 2:1–2", "CCC 4–10",
                    ["Who forms our catechists and group leaders?", "How do we support them through the year?"],
                    practice: "Gather your catechists", "An evening of prayer and training before the year begins", .learning,
                    leader: [
                        "Who: catechists, group leaders, and school teachers.",
                        "In Andemos: The catechist’s kit; Andemos Education’s classroom units.",
                        "In the diocese: one gathering a year for every catechist, with the bishop if possible.",
                        "Sign of readiness: a new leader for each stage, in each parish."
                    ])
        ]
    )

    // MARK: - Andemos for Archdioceses

    static let provincialPathway = FormationCourse(
        id: "pathway.province", kind: .pathway, library: .archdiocese,
        title: "The Creed through the Church’s year: a pathway for a province",
        summary: "Six stages that let every diocese in a province walk through the Creed together, season by season.",
        note: "For the archdiocese and its suffragan dioceses. Begin on the First Sunday of Advent.",
        symbolName: "map",
        sessions: [
            session("Advent: he will come again", "Isaiah 2:1–5", "CCC 522–524",
                    ["How do our parishes wait for Christ together?", "What does the Second Coming mean for our people’s hope?"],
                    practice: "Pray the Advent wreath", "In every parish, school, and home", .prayer,
                    leader: [
                        "Across the province: every diocese begins together on the First Sunday of Advent.",
                        "In parishes: Advent: Come, Lord Jesus, and Learn’s topic on Christ’s return.",
                        "In schools: Unit: The Creed, lesson 3.",
                        "Together: one evening of prayer for the province."
                    ]),
            session("Christmas: the Word made flesh", "John 1:1–14", "CCC 456–463",
                    ["Why did God become man?", "How do we welcome the stranger at Christmas Masses?"],
                    practice: "Pray the Angelus", "At noon, through the Christmas season", .prayer,
                    leader: [
                        "Across the province: one shared focus, the Incarnation.",
                        "In parishes: Learn’s topic on the Incarnation, and a welcome for Christmas visitors.",
                        "In schools: a nativity reflection from Luke 2.",
                        "Together: a shared Christmas letter to every parish."
                    ]),
            session("Lent: he suffered and died for us", "Isaiah 53:1–12", "CCC 599–618",
                    ["How do we help our people enter the Passion?", "Where is reconciliation needed in our communities?"],
                    practice: "Stations of the Cross", "On Fridays, in every parish", .prayer,
                    leader: [
                        "Across the province: shared confession times in Holy Week, published early.",
                        "In parishes: Lent: Return to Me, and Small groups: The generous life.",
                        "In schools: Unit: Called to holiness.",
                        "Together: one provincial penitential service."
                    ]),
            session("Easter: he rose again", "John 20:1–18", "CCC 638–658",
                    ["How do we keep fifty days of Easter joy?", "How do we welcome the newly baptized?"],
                    practice: "Keep Sunday as a little Easter", "One joyful thing each Sunday", .other,
                    leader: [
                        "Across the province: welcome the newly baptized and received.",
                        "In parishes: Learn’s topic on the Resurrection, and a welcome evening.",
                        "In schools: Unit: The Creed, lesson 3 again, from the empty tomb.",
                        "Together: share the stories of the newly baptized."
                    ]),
            session("Pentecost: the Spirit and the Church", "Acts 2:1–11", "CCC 731–741",
                    ["Where is the Spirit renewing our parishes?", "Which gifts are lying unused?"],
                    practice: "Pray Come, Holy Spirit", "Each day from Ascension to Pentecost", .prayer,
                    leader: [
                        "Across the province: a novena to the Holy Spirit before Pentecost.",
                        "In parishes: Small groups: The Creed, meeting three.",
                        "In schools: Unit: The Creed, lesson 4.",
                        "Together: confirmations celebrated as one Church."
                    ]),
            session("Ordinary Time: the saints and life everlasting", "Revelation 7:9–17", "CCC 946–1065",
                    ["How do we keep the saints and the dead before our people?", "What do we hope for, as a province?"],
                    practice: "Pray for the dead", "In November, by name, in every parish", .prayer,
                    leader: [
                        "Across the province: the saints of the province’s dioceses, remembered on their days.",
                        "In parishes: Learn’s topics on the communion of saints and life everlasting.",
                        "In schools: Unit: Called to holiness, lesson 3.",
                        "Together: a Mass for the dead of the province in November."
                    ])
        ]
    )
}
