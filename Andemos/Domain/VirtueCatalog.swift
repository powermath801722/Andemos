//
//  VirtueCatalog.swift
//  Andemos
//
//  The virtues as the Church presents them: the theological virtues, the
//  cardinal virtues, the human virtues that group around them, and the gifts of
//  the Holy Spirit that perfect them (CCC 1803–1845).
//
//  These are study notes (see `StudyNotes`). Every entry carries the Catechism
//  paragraphs and the questions of the Summa Theologiae it was drafted from, so
//  a reviewer can check it line by line and a reader can go to the source.
//

import Foundation

/// How a virtue is classed in the Church's teaching.
nonisolated enum VirtueFamily: String, CaseIterable, Identifiable, Sendable {
    case theological
    case cardinal
    case human
    case gift

    var id: String { rawValue }

    var title: String {
        switch self {
        case .theological: String(localized: "Theological virtues")
        case .cardinal: String(localized: "Cardinal virtues")
        case .human: String(localized: "Human virtues")
        case .gift: String(localized: "Gifts of the Holy Spirit")
        }
    }

    var subtitle: String {
        switch self {
        case .theological: String(localized: "Faith, hope, and charity — given by God, directed to God")
        case .cardinal: String(localized: "The four hinges on which the moral life turns")
        case .human: String(localized: "Virtues of daily life that group around the cardinal four")
        case .gift: String(localized: "Seven dispositions that make us docile to the Spirit")
        }
    }

    var overview: String {
        switch self {
        case .theological:
            """
            The theological virtues relate directly to God. They have the One and \
            Triune God for their origin, motive, and object. They are infused by \
            God into the souls of the faithful to make them capable of acting as \
            his children and of meriting eternal life. They are the foundation of \
            Christian moral activity, and they animate and give life to all the \
            other virtues.
            """
        case .cardinal:
            """
            Four virtues play a pivotal role and are called “cardinal”, from the \
            Latin cardo, a hinge. All the other human virtues are grouped around \
            them. Scripture already names them together: “If anyone loves \
            righteousness, her labors are virtues; for she teaches temperance and \
            prudence, justice and courage.”
            """
        case .human:
            """
            Human virtues are firm attitudes, stable dispositions, and habitual \
            perfections of intellect and will that govern our actions, order our \
            passions, and guide our conduct according to reason and faith. They \
            are acquired by education, by deliberate acts, and by perseverance — \
            and they are purified and elevated by divine grace. Following St. \
            Thomas Aquinas, each is listed here beside the cardinal virtue it \
            belongs to.
            """
        case .gift:
            """
            The moral life of Christians is sustained by the gifts of the Holy \
            Spirit: permanent dispositions which make us docile in following his \
            promptings. They complete and perfect the virtues of those who \
            receive them. The seven are named from the prophecy of Isaiah about \
            the Messiah, on whom “the spirit of the Lord shall rest.”
            """
        }
    }

    var citation: String {
        switch self {
        case .theological: "CCC 1812–1813 · 1 Corinthians 13:13"
        case .cardinal: "CCC 1805 · Wisdom 8:7"
        case .human: "CCC 1804, 1810–1811"
        case .gift: "CCC 1830–1831 · Isaiah 11:1–3"
        }
    }

    var symbolName: String {
        switch self {
        case .theological: "flame"
        case .cardinal: "square.grid.2x2"
        case .human: "leaf"
        case .gift: "wind"
        }
    }
}

/// A practice a reader can add to their own rule of life from a virtue page.
nonisolated struct SuggestedPractice: Hashable, Sendable {
    let title: String
    let detail: String
    let category: PracticeCategory
}

/// One virtue, fully described.
nonisolated struct Virtue: Identifiable, Hashable, Sendable {
    /// Stable identifier. Never reuse or rename.
    let id: String
    let name: String
    let latinName: String
    let family: VirtueFamily
    /// For human virtues, the cardinal virtue it belongs to, e.g. "Part of justice".
    let belongsTo: String?
    /// One sentence, close to the Catechism's own definition where it has one.
    let definition: String
    /// Several paragraphs of explanation.
    let description: [String]
    /// The areas of life this virtue governs.
    let covers: [String]
    /// Concrete, ordinary examples.
    let examples: [String]
    /// The vices opposed to it — by defect, by excess, or simply contrary.
    let opposedBy: [String]
    let scripture: [String]
    /// Catechism and Summa locators this entry was drafted from.
    let citations: [String]
    let practice: SuggestedPractice?

    var citationLine: String { citations.joined(separator: " · ") }
}

/// A capital sin paired with the virtue tradition sets against it.
nonisolated struct CapitalSinRemedy: Identifiable, Hashable, Sendable {
    let sin: String
    let explanation: String
    let virtueID: String

    var id: String { sin }
}

/// A fruit of the Holy Spirit (CCC 1832).
nonisolated struct SpiritFruit: Identifiable, Hashable, Sendable {
    let name: String
    let meaning: String

    var id: String { name }
}

/// A Beatitude (Matthew 5:3–12; CCC 1716–1717).
nonisolated struct Beatitude: Identifiable, Hashable, Sendable {
    let text: String
    let reference: String

    var id: String { reference }
}

nonisolated enum VirtueCatalog {

    static func virtues(in family: VirtueFamily) -> [Virtue] {
        all.filter { $0.family == family }
    }

    static func virtue(id: String) -> Virtue? {
        all.first { $0.id == id }
    }

    /// Case- and diacritic-insensitive search across names, definitions, and what
    /// each virtue covers.
    static func search(_ query: String) -> [Virtue] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else { return all }
        return all.filter { virtue in
            let haystack = ([virtue.name, virtue.latinName, virtue.definition, virtue.belongsTo ?? ""]
                + virtue.covers + virtue.opposedBy).joined(separator: " ")
            return haystack.range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }

    /// A virtue to consider today. Deterministic from the calendar day, so the
    /// same day shows the same virtue across launches and devices.
    static func virtue(for date: Date, in calendar: Calendar = .current) -> Virtue? {
        guard !all.isEmpty else { return nil }
        let dayKey = PracticeDay.key(for: date, in: calendar)
        return all[abs(dayKey) % all.count]
    }

    static let sources: [StudySource] = [.catechism, .summa, .bible]

    // MARK: - Definitions

    static let definitionOfVirtue = """
        “A virtue is an habitual and firm disposition to do the good. It allows \
        the person not only to perform good acts, but to give the best of himself. \
        The virtuous person tends toward the good with all his sensory and \
        spiritual powers; he pursues the good and chooses it in concrete actions.”
        """

    static let definitionCitation = "CCC 1803 · Philippians 4:8"

    /// The seven capital sins and their contrary virtues.
    ///
    /// The capital sins are listed in CCC 1866. Pairing each with a contrary virtue
    /// is a long tradition of Christian moral teaching rather than a list the
    /// Catechism itself sets out, and is presented as such.
    static let capitalSinRemedies: [CapitalSinRemedy] = [
        CapitalSinRemedy(
            sin: "Pride",
            explanation: "An inordinate love of one’s own excellence. Humility sees oneself truthfully before God.",
            virtueID: "virtue.humility"
        ),
        CapitalSinRemedy(
            sin: "Avarice",
            explanation: "An inordinate love of possessions. Generosity holds goods with an open hand.",
            virtueID: "virtue.generosity"
        ),
        CapitalSinRemedy(
            sin: "Envy",
            explanation: "Sadness at another’s good. Kindness rejoices in it and works for it.",
            virtueID: "virtue.kindness"
        ),
        CapitalSinRemedy(
            sin: "Wrath",
            explanation: "A desire for revenge or disordered anger. Meekness governs anger by reason and charity.",
            virtueID: "virtue.meekness"
        ),
        CapitalSinRemedy(
            sin: "Lust",
            explanation: "A disordered desire for sexual pleasure. Chastity integrates sexuality within the person.",
            virtueID: "virtue.chastity"
        ),
        CapitalSinRemedy(
            sin: "Gluttony",
            explanation: "Excess in food and drink. Temperance moderates the attraction of pleasures.",
            virtueID: "virtue.temperance"
        ),
        CapitalSinRemedy(
            sin: "Sloth (acedia)",
            explanation: "A spiritual sluggishness that refuses the joy that comes from God. Diligence answers with love that acts.",
            virtueID: "virtue.diligence"
        )
    ]

    static let capitalSinCitation = "CCC 1866, 2094, 2539 · ST II-II q.35"

    /// The twelve fruits of the Spirit as the tradition of the Church lists them.
    static let fruits: [SpiritFruit] = [
        SpiritFruit(name: "Charity", meaning: "Love of God and neighbor poured into our hearts."),
        SpiritFruit(name: "Joy", meaning: "Gladness that rests in God, even in hardship."),
        SpiritFruit(name: "Peace", meaning: "The tranquillity of order — a heart at rest in God’s will."),
        SpiritFruit(name: "Patience", meaning: "Bearing trials and delays without bitterness."),
        SpiritFruit(name: "Kindness", meaning: "A readiness to do good to others."),
        SpiritFruit(name: "Goodness", meaning: "Integrity of life that others can rely on."),
        SpiritFruit(name: "Generosity", meaning: "Giving freely of time, attention, and goods."),
        SpiritFruit(name: "Gentleness", meaning: "Strength held with tenderness rather than force."),
        SpiritFruit(name: "Faithfulness", meaning: "Constancy in one’s word and commitments."),
        SpiritFruit(name: "Modesty", meaning: "Reticence and decency in dress, speech, and conduct."),
        SpiritFruit(name: "Self-control", meaning: "Mastery of one’s desires for the sake of love."),
        SpiritFruit(name: "Chastity", meaning: "Purity of heart and body according to one’s state of life.")
    ]

    static let fruitsCitation = "CCC 1832 · Galatians 5:22–23"

    static let beatitudes: [Beatitude] = [
        Beatitude(text: "Blessed are the poor in spirit, for theirs is the kingdom of heaven.", reference: "Matthew 5:3"),
        Beatitude(text: "Blessed are they who mourn, for they will be comforted.", reference: "Matthew 5:4"),
        Beatitude(text: "Blessed are the meek, for they will inherit the land.", reference: "Matthew 5:5"),
        Beatitude(text: "Blessed are they who hunger and thirst for righteousness, for they will be satisfied.", reference: "Matthew 5:6"),
        Beatitude(text: "Blessed are the merciful, for they will be shown mercy.", reference: "Matthew 5:7"),
        Beatitude(text: "Blessed are the clean of heart, for they will see God.", reference: "Matthew 5:8"),
        Beatitude(text: "Blessed are the peacemakers, for they will be called children of God.", reference: "Matthew 5:9"),
        Beatitude(text: "Blessed are they who are persecuted for the sake of righteousness, for theirs is the kingdom of heaven.", reference: "Matthew 5:10")
    ]

    static let beatitudesNote = """
        The Beatitudes are at the heart of Jesus’ preaching. They depict the \
        countenance of Jesus Christ and portray his charity, and they shed light \
        on the actions and attitudes characteristic of the Christian life.
        """

    static let beatitudesCitation = "CCC 1716–1717"

    static let reviewCards: [StudyCard] = [
        StudyCard(
            question: "What is a virtue?",
            answer: "An habitual and firm disposition to do the good.",
            citation: "CCC 1803"
        ),
        StudyCard(
            question: "Why are the theological virtues called “theological”?",
            answer: "Because they relate directly to God: he is their origin, motive, and object.",
            citation: "CCC 1812"
        ),
        StudyCard(
            question: "What does “cardinal” mean?",
            answer: "From the Latin cardo, a hinge — the other human virtues turn on these four.",
            citation: "CCC 1805"
        ),
        StudyCard(
            question: "Which virtue is called the “charioteer of the virtues”?",
            answer: "Prudence, because it guides the other virtues by setting rule and measure.",
            citation: "CCC 1806"
        ),
        StudyCard(
            question: "What is justice toward God called?",
            answer: "The virtue of religion.",
            citation: "CCC 1807"
        ),
        StudyCard(
            question: "Which is the greatest of the theological virtues?",
            answer: "Charity. “So faith, hope, love remain, these three; but the greatest of these is love.”",
            citation: "CCC 1826 · 1 Corinthians 13:13"
        ),
        StudyCard(
            question: "How are human virtues acquired?",
            answer: "By education, by deliberately repeated good acts, and by perseverance in struggle — purified and elevated by grace.",
            citation: "CCC 1810"
        ),
        StudyCard(
            question: "Name the two sins against hope.",
            answer: "Despair and presumption.",
            citation: "CCC 2091–2092"
        ),
        StudyCard(
            question: "Where are the seven gifts of the Holy Spirit named in Scripture?",
            answer: "In Isaiah 11:1–3, the prophecy of the Spirit resting on the Messiah.",
            citation: "CCC 1831"
        ),
        StudyCard(
            question: "Which fruits of the Spirit does the Church’s tradition list?",
            answer: "Twelve: charity, joy, peace, patience, kindness, goodness, generosity, gentleness, faithfulness, modesty, self-control, chastity.",
            citation: "CCC 1832"
        )
    ]

    // MARK: - The catalog

    static let all: [Virtue] = theological + cardinal + human + gifts

    // MARK: Theological

    private static let theological: [Virtue] = [
        Virtue(
            id: "virtue.faith",
            name: "Faith",
            latinName: "Fides",
            family: .theological,
            belongsTo: nil,
            definition: "The theological virtue by which we believe in God and believe all that he has said and revealed to us, and that the Church proposes for our belief, because he is truth itself.",
            description: [
                "By faith “man freely commits his entire self to God.” Faith is at once a gift — a supernatural virtue infused by God — and a genuinely human act: the intellect assents to the truth God reveals, moved by the will and assisted by grace. It is not a feeling and it is not a guess. It rests on the authority of God who can neither deceive nor be deceived.",
                "Faith is personal and ecclesial. “I believe” is the faith of each believer; “we believe” is the faith of the Church, received from the Apostles and handed on. No one can believe alone, just as no one can live alone: we received faith from others and we hand it on.",
                "Faith seeks understanding. It is not threatened by honest questions, and the Church holds that there can never be a real conflict between faith and reason, since the same God reveals mysteries and gives the light of reason. But faith must be nourished — by the Word of God, prayer, the sacraments, and study — or it can be lost.",
                "The disciple of Christ must not only keep the faith and live on it, but also profess it, bear witness to it confidently, and spread it. “Faith apart from works is dead”: living faith “works through charity.”"
            ],
            covers: [
                "Assent to what God has revealed in Scripture and Tradition",
                "Trust in God’s word when it outruns what we can see",
                "Professing the faith publicly and in ordinary conversation",
                "Studying the faith so that it matures with the rest of life",
                "Guarding faith against voluntary doubt and indifference"
            ],
            examples: [
                "Praying the Creed slowly at Mass and noticing one line you want to understand better.",
                "Answering a coworker’s honest question about why you go to church, without either hiding or preaching.",
                "Keeping to prayer during a stretch when God feels absent, because he has promised to be present.",
                "Reading one paragraph of the Catechism on a doubt instead of letting it sit unexamined."
            ],
            opposedBy: [
                "Voluntary doubt — disregarding or refusing to hold as true what God has revealed",
                "Incredulity — the neglect of revealed truth or the willful refusal to assent to it",
                "Heresy, apostasy, and schism",
                "Indifference that lets faith quietly starve"
            ],
            scripture: ["Hebrews 11:1", "Romans 1:17", "Galatians 5:6", "James 2:26", "Mark 9:24"],
            citations: ["CCC 1814–1816", "CCC 142–184", "CCC 2087–2089", "ST II-II qq.1–16"],
            practice: SuggestedPractice(
                title: "Pray the Apostles’ Creed",
                detail: "Slowly, pausing on one article",
                category: .prayer
            )
        ),
        Virtue(
            id: "virtue.hope",
            name: "Hope",
            latinName: "Spes",
            family: .theological,
            belongsTo: nil,
            definition: "The theological virtue by which we desire the kingdom of heaven and eternal life as our happiness, placing our trust in Christ’s promises and relying not on our own strength but on the help of the grace of the Holy Spirit.",
            description: [
                "Hope responds to the aspiration to happiness that God has placed in every human heart. It takes up the hopes that inspire our activities and purifies them, ordering them to the kingdom of heaven. It keeps us from discouragement, sustains us in times of abandonment, and opens up our hearts in expectation of eternal beatitude.",
                "Christian hope is not optimism. Optimism is a forecast that things will turn out well; hope is trust in a Person who has promised, even when things do not turn out well. Abraham is its great model: “hoping against hope, he believed.” Hope is “the sure and steadfast anchor of the soul.”",
                "Hope is expressed and nourished in prayer, especially in the Our Father, which sums up everything hope leads us to desire. It is lived in perseverance — working and suffering in the expectation that God’s grace is enough.",
                "Hope also has a social face. Because the Christian expects “new heavens and a new earth,” he is not indifferent to this one: hope frees us to work for justice without being crushed when progress is slow."
            ],
            covers: [
                "Desire for heaven and for union with God",
                "Trust in God’s mercy and help in present difficulties",
                "Perseverance when prayer seems unanswered",
                "Freedom from discouragement and from despair",
                "Patient work for the good when results are not visible"
            ],
            examples: [
                "Continuing to pray for a family member’s return to faith over years without visible change.",
                "Going to confession again for the same sin, trusting mercy rather than concluding change is impossible.",
                "Sitting with a friend who has received a hard diagnosis, and neither minimizing it nor giving up.",
                "Ending the day by handing unfinished worries to God instead of rehearsing them."
            ],
            opposedBy: [
                "Despair — ceasing to hope for one’s salvation or for the means to attain it",
                "Presumption — counting on one’s own powers, or on God’s mercy without conversion"
            ],
            scripture: ["Hebrews 10:23", "Hebrews 6:19", "Romans 5:5", "Romans 8:24–25", "Romans 4:18", "Titus 3:6–7"],
            citations: ["CCC 1817–1821", "CCC 2090–2092", "ST II-II qq.17–22"],
            practice: SuggestedPractice(
                title: "Hand over one worry",
                detail: "Name it to God before sleep",
                category: .prayer
            )
        ),
        Virtue(
            id: "virtue.charity",
            name: "Charity",
            latinName: "Caritas",
            family: .theological,
            belongsTo: nil,
            definition: "The theological virtue by which we love God above all things for his own sake, and our neighbor as ourselves for the love of God.",
            description: [
                "Jesus makes charity the new commandment: “As the Father has loved me, so have I loved you; abide in my love.” By loving his own “to the end,” he shows the Father’s love which he receives. By loving one another, disciples imitate the love of Jesus which they themselves receive.",
                "Charity is the greatest of the virtues. Without it, St. Paul says, “I am nothing” — whatever my gifts, my knowledge, or even my sacrifices. Charity is “the form of the virtues”: it animates and inspires all the others, binding them together “in perfect harmony.”",
                "Charity is not mere sentiment. It wills the good of the other and acts on it. Its fruits are joy, peace, and mercy; it demands beneficence and fraternal correction; it is benevolence; it fosters reciprocity and remains disinterested and generous. It is friendship with God extended, for his sake, to everyone he loves.",
                "Charity has a concrete order: God first; then those closest to us whom we have particular duties to serve; and no one excluded, including enemies. It reaches the poor in a special way, because Christ identifies himself with “the least of these.”"
            ],
            covers: [
                "Love of God above all things",
                "Love of neighbor — family, friends, strangers, and enemies",
                "The works of mercy, corporal and spiritual",
                "Forgiveness and reconciliation",
                "Fraternal correction offered with gentleness",
                "The motive that gives every other virtue its worth"
            ],
            examples: [
                "Choosing to speak well of someone who is not in the room.",
                "Calling a lonely relative when it is inconvenient.",
                "Praying by name for someone who has hurt you.",
                "Giving your full attention to a child who is telling a long story.",
                "Letting someone else have the credit for a shared piece of work."
            ],
            opposedBy: [
                "Indifference to God’s love and to others’ needs",
                "Ingratitude",
                "Lukewarmness — hesitation or negligence in responding to divine love",
                "Acedia — spiritual sloth that refuses the joy that comes from God",
                "Hatred of God and of neighbor"
            ],
            scripture: ["1 Corinthians 13:1–13", "John 15:9–12", "John 13:34", "Colossians 3:14", "1 John 4:7–21", "Matthew 25:31–46"],
            citations: ["CCC 1822–1829", "CCC 2093–2094", "ST II-II qq.23–46"],
            practice: SuggestedPractice(
                title: "One hidden act of love",
                detail: "Something no one will thank you for",
                category: .charity
            )
        )
    ]

    // MARK: Cardinal

    private static let cardinal: [Virtue] = [
        Virtue(
            id: "virtue.prudence",
            name: "Prudence",
            latinName: "Prudentia",
            family: .cardinal,
            belongsTo: nil,
            definition: "The virtue that disposes practical reason to discern our true good in every circumstance and to choose the right means of achieving it.",
            description: [
                "Prudence is “right reason in action,” as St. Thomas puts it after Aristotle. It is not timidity or fear, nor duplicity or dissimulation. It is called the auriga virtutum — the charioteer of the virtues — because it guides the other virtues by setting rule and measure. It immediately guides the judgment of conscience.",
                "The prudent person applies moral principles to particular cases without error and overcomes doubts about the good to achieve and the evil to avoid. “The prudent man looks where he is going.”",
                "St. Thomas describes prudence as having several parts that work together: memory of what experience has taught; docility, the willingness to learn from others; shrewdness in grasping a situation quickly; reasoning well from principles to the case; foresight about consequences; circumspection about circumstances; and caution against what could go wrong.",
                "Prudence acts in three steps: taking counsel, judging, and then — the step most often skipped — commanding, that is, actually doing what one has judged best."
            ],
            covers: [
                "Everyday decisions of work, money, and time",
                "Forming and following conscience",
                "Seeking advice and actually acting on a good decision",
                "Discernment of vocation and major life choices",
                "Choosing the right moment and manner for hard conversations"
            ],
            examples: [
                "Sleeping on an angry email before sending it.",
                "Asking a trusted, wise friend before a major purchase or job change.",
                "Recognizing that a good thing — a new commitment — would overload a family already stretched thin.",
                "Deciding, after honest reflection, and then following through instead of reopening the question endlessly."
            ],
            opposedBy: [
                "Imprudence — precipitation, thoughtlessness, inconstancy, and negligence",
                "False prudence — cunning, guile, and craftiness that pursue bad ends cleverly",
                "Excessive anxiety about temporal things"
            ],
            scripture: ["Proverbs 14:15", "1 Peter 4:7", "Matthew 10:16", "Proverbs 3:5–7"],
            citations: ["CCC 1806", "CCC 1788", "ST II-II qq.47–56"],
            practice: SuggestedPractice(
                title: "Pause before a decision",
                detail: "Pray, ask, decide, then act",
                category: .temperance
            )
        ),
        Virtue(
            id: "virtue.justice",
            name: "Justice",
            latinName: "Iustitia",
            family: .cardinal,
            belongsTo: nil,
            definition: "The moral virtue that consists in the constant and firm will to give their due to God and neighbor.",
            description: [
                "Justice toward God is called the virtue of religion. Justice toward men disposes one to respect the rights of each and to establish in human relationships the harmony that promotes equity with regard to persons and to the common good.",
                "The just person, often mentioned in Scripture, is distinguished by habitual right thinking and the uprightness of his conduct toward his neighbor. “You shall not be partial to the poor or defer to the great, but in righteousness shall you judge your neighbor.”",
                "The tradition distinguishes kinds of justice. Commutative justice governs exchanges between persons — paying what is owed, keeping contracts. Legal justice concerns what the citizen owes to the community. Distributive justice governs what the community owes its members in proportion to their contributions and needs. Social justice concerns the conditions that allow groups and individuals to obtain what is their due.",
                "St. Thomas groups many virtues under justice because each gives another what is due: religion toward God, piety toward parents and country, obedience toward legitimate authority, gratitude toward benefactors, and truthfulness toward everyone."
            ],
            covers: [
                "Honesty in work, business, and contracts",
                "Paying debts, wages, and taxes that are justly owed",
                "Respecting others’ rights, reputation, and property",
                "Making restitution for harm done",
                "Fairness in judgment — no favoritism to the rich or the poor",
                "Duties toward God in worship"
            ],
            examples: [
                "Correcting a cashier who gave you too much change.",
                "Paying a contractor promptly and in full.",
                "Giving an honest day’s work when no one is watching.",
                "Hearing both sides of a family dispute before taking a position.",
                "Returning a borrowed book — this month, not someday."
            ],
            opposedBy: [
                "Injustice in its many forms: theft, fraud, unjust wages, breaking contracts",
                "Partiality and favoritism",
                "Detraction and calumny, which steal another’s good name"
            ],
            scripture: ["Leviticus 19:15", "Colossians 4:1", "Micah 6:8", "Amos 5:24", "Matthew 6:33"],
            citations: ["CCC 1807", "CCC 2401–2449", "CCC 1928–1942", "ST II-II qq.57–122"],
            practice: SuggestedPractice(
                title: "Settle what is owed",
                detail: "A debt, a reply, or an apology",
                category: .charity
            )
        ),
        Virtue(
            id: "virtue.fortitude",
            name: "Fortitude",
            latinName: "Fortitudo",
            family: .cardinal,
            belongsTo: nil,
            definition: "The moral virtue that ensures firmness in difficulties and constancy in the pursuit of the good.",
            description: [
                "Fortitude strengthens the resolve to resist temptations and to overcome obstacles in the moral life. It enables one to conquer fear, even fear of death, and to face trials and persecutions. It disposes one even to renounce and sacrifice his life in defense of a just cause.",
                "St. Thomas names two acts of fortitude: to attack — to undertake something hard and good — and to endure. Of the two he considers endurance the greater, because it means holding firm while the difficulty is present and pressing.",
                "Fortitude is not the absence of fear. The courageous person feels fear and acts rightly anyway. Nor is it recklessness, which runs toward danger without reason. The martyrs are fortitude’s supreme witnesses, but most fortitude is quiet: the parent who keeps going through a long illness in the family, the employee who refuses to falsify a report.",
                "“The Lord is my strength and my song.” “In the world you have tribulation; but be of good cheer, I have overcome the world.”"
            ],
            covers: [
                "Resisting temptation and peer pressure",
                "Speaking truth when it costs something",
                "Enduring illness, grief, and long hardship",
                "Persevering in good commitments",
                "Defending the vulnerable"
            ],
            examples: [
                "Saying no when a group laughs at someone who is not present.",
                "Keeping a promise to visit an aging parent through months of decline.",
                "Admitting a mistake to your manager before it is discovered.",
                "Getting up the morning after a defeat and doing the next right thing."
            ],
            opposedBy: [
                "Cowardice or timidity — yielding to fear what reason says to face",
                "Recklessness — fearlessness without reason",
                "Softness — giving up at the first difficulty"
            ],
            scripture: ["Psalm 118:14", "John 16:33", "Joshua 1:9", "2 Timothy 1:7", "Philippians 4:13"],
            citations: ["CCC 1808", "ST II-II qq.123–140"],
            practice: SuggestedPractice(
                title: "Do the hard thing first",
                detail: "The task you have been avoiding",
                category: .service
            )
        ),
        Virtue(
            id: "virtue.temperance",
            name: "Temperance",
            latinName: "Temperantia",
            family: .cardinal,
            belongsTo: nil,
            definition: "The moral virtue that moderates the attraction of pleasures and provides balance in the use of created goods.",
            description: [
                "Temperance ensures the will’s mastery over instincts and keeps desires within the limits of what is honorable. The temperate person directs the sensitive appetites toward what is good, maintains a healthy discretion, and does not follow base desires.",
                "Temperance is not hostility to pleasure. Pleasures of food, drink, rest, and the body are good gifts of the Creator. Temperance puts them in their place, so that we enjoy them freely rather than being ruled by them. The Catechism applies it to “every kind of excess: the abuse of food, alcohol, tobacco, or medicine.”",
                "Its parts, according to St. Thomas, include abstinence and sobriety (food and drink), chastity, and — by extension — meekness, humility, modesty, and studiousness, all of which moderate some strong inclination.",
                "In the New Testament temperance is called “moderation” or “sobriety.” We ought “to live sober, upright, and godly lives in this world.” Fasting and abstinence, prescribed or voluntary, are the Church’s traditional school of temperance."
            ],
            covers: [
                "Food and drink",
                "Alcohol, tobacco, and medicines",
                "Screens, games, and entertainment",
                "Spending and shopping",
                "Sexual desire, through chastity",
                "Anger and ambition, through meekness and humility"
            ],
            examples: [
                "Stopping at one drink when you would like a third.",
                "Putting the phone in another room for the first hour of the morning.",
                "Keeping the Church’s Friday penance in a form you choose.",
                "Leaving the shopping cart unpurchased overnight."
            ],
            opposedBy: [
                "Intemperance — gluttony, drunkenness, lust",
                "Insensibility — a rigid refusal of legitimate pleasure that despises good things"
            ],
            scripture: ["Sirach 18:30", "Sirach 5:2", "Titus 2:12", "1 Corinthians 9:25–27", "Galatians 5:23"],
            citations: ["CCC 1809", "CCC 2290", "ST II-II qq.141–170"],
            practice: SuggestedPractice(
                title: "A small fast",
                detail: "Give up one comfort today, freely",
                category: .temperance
            )
        )
    ]

    // MARK: Human virtues

    private static let human: [Virtue] = [
        // — Under justice —
        Virtue(
            id: "virtue.religion",
            name: "Religion",
            latinName: "Religio",
            family: .human,
            belongsTo: "Part of justice",
            definition: "The virtue by which we give God the worship and honor that are due to him as Creator and Lord.",
            description: [
                "Justice gives to each what is due. What is due to God is adoration, prayer, sacrifice, and fidelity to promises and vows. The virtue of religion is the highest of the moral virtues, St. Thomas says, because it is most directly ordered to God.",
                "Adoration is the first act of religion: acknowledging God as God, Creator and Savior, and ourselves as creatures. It frees us from turning in on ourselves, from the slavery of sin, and from the idolatry of the world. “You shall worship the Lord your God, and him only shall you serve.”",
                "Religion is lived interiorly and outwardly: in personal prayer, in the liturgy of the Church, in keeping holy the Lord’s Day, and in respect for sacred persons, places, and things."
            ],
            covers: [
                "Adoration and prayer",
                "Sunday and the liturgy",
                "Keeping vows and promises made to God",
                "Reverence for God’s name and for sacred things"
            ],
            examples: [
                "Arriving at Mass a few minutes early to pray before it begins.",
                "Making the Sign of the Cross before meals in a restaurant.",
                "Treating a church as a place of prayer rather than of conversation.",
                "Keeping a promise you made to God in a hard time."
            ],
            opposedBy: [
                "Irreligion — tempting God, sacrilege, simony",
                "Superstition — attributing power to practices apart from the interior dispositions they demand",
                "Idolatry — divinizing what is not God: money, power, pleasure, the self"
            ],
            scripture: ["Matthew 4:10", "Deuteronomy 6:4–5", "John 4:23–24", "Psalm 95:6"],
            citations: ["CCC 1807", "CCC 2095–2097", "CCC 2110–2128", "ST II-II q.81"],
            practice: SuggestedPractice(
                title: "Five minutes of adoration",
                detail: "In a church or at home, simply present",
                category: .prayer
            )
        ),
        Virtue(
            id: "virtue.piety",
            name: "Filial piety",
            latinName: "Pietas",
            family: .human,
            belongsTo: "Part of justice",
            definition: "The virtue that gives honor, gratitude, and service to parents, family, and country, from whom we have received life and much else.",
            description: [
                "After God, we owe the most to our parents and to our homeland. The Fourth Commandment asks us to honor father and mother, and the Catechism explains that respect for parents — filial piety — derives from gratitude toward those who, by the gift of life, their love, and their work, have brought their children into the world and enabled them to grow.",
                "Filial piety changes form with age. For children it includes obedience; for adult children it means respect, gratitude, and, as far as they can, material and moral support for parents in old age, sickness, loneliness, or distress.",
                "The same virtue extends to the wider family, to those who taught and formed us, and to one’s country — a love of homeland that is not nationalism, and that includes the duties of citizens."
            ],
            covers: [
                "Honor and gratitude toward parents",
                "Care for parents and elders in old age or illness",
                "Harmony among siblings and in the wider family",
                "Love of country and civic duty"
            ],
            examples: [
                "Calling your parents not only when you need something.",
                "Taking a turn caring for a grandparent so a sibling can rest.",
                "Speaking respectfully about your parents to your own children, even where there is old hurt.",
                "Voting and serving on a jury as duties rather than inconveniences."
            ],
            opposedBy: [
                "Neglect of one’s parents or family",
                "Contempt or ingratitude toward those who formed us"
            ],
            scripture: ["Exodus 20:12", "Sirach 3:2–6", "Ephesians 6:1–3", "1 Timothy 5:4"],
            citations: ["CCC 2197–2200", "CCC 2214–2220", "CCC 2239", "ST II-II q.101"],
            practice: SuggestedPractice(
                title: "Honor a parent",
                detail: "A call, a visit, or a prayer for them",
                category: .charity
            )
        ),
        Virtue(
            id: "virtue.obedience",
            name: "Obedience",
            latinName: "Oboedientia",
            family: .human,
            belongsTo: "Part of justice",
            definition: "The virtue by which we freely carry out the just commands of legitimate authority, ultimately for love of God.",
            description: [
                "Christ “humbled himself, becoming obedient to death, even death on a cross.” Christian obedience follows him. It is not servility or the surrender of conscience; it is the free and reasoned acceptance that legitimate authority — in the family, the Church, and civil society — serves the common good.",
                "Obedience has limits set by the moral law. The citizen is obliged in conscience not to follow directives of civil authorities when they are contrary to the demands of the moral order. “We must obey God rather than men.”",
                "Obedience gives order and peace to communities, and it is a school of humility: it trains us not to make our own preferences the measure of everything."
            ],
            covers: [
                "Children toward parents",
                "Members of the Church toward legitimate pastors",
                "Employees toward just direction at work",
                "Citizens toward just laws"
            ],
            examples: [
                "Following a workplace policy you would not have chosen, without undermining it.",
                "A teenager coming home at the agreed time.",
                "Keeping the Church’s Eucharistic fast before Communion.",
                "Refusing an instruction to falsify records — obedience to God before men."
            ],
            opposedBy: [
                "Disobedience — contempt for legitimate authority",
                "Servility — obeying what is morally wrong"
            ],
            scripture: ["Philippians 2:8", "Hebrews 13:17", "Acts 5:29", "Romans 13:1–7"],
            citations: ["CCC 2216–2217", "CCC 2238–2242", "ST II-II q.104"],
            practice: nil
        ),
        Virtue(
            id: "virtue.gratitude",
            name: "Gratitude",
            latinName: "Gratia",
            family: .human,
            belongsTo: "Part of justice",
            definition: "The virtue by which we recognize the gifts we have received and return thanks to God and to our benefactors.",
            description: [
                "Every good we have is received. Gratitude is justice toward benefactors: we cannot always repay, but we can recognize, thank, and return goodness as we are able. St. Thomas notes that gratitude first acknowledges, then gives thanks, then repays at a fitting time.",
                "Thanksgiving is one of the great forms of Christian prayer. The Eucharist itself — eucharistia — means thanksgiving. “Every event and need can become an offering of thanksgiving.” “In all circumstances give thanks.”",
                "Of the ten lepers healed, only one returned to give thanks. Gratitude is often what distinguishes a gift merely received from a gift that changes the person who receives it."
            ],
            covers: [
                "Thanksgiving to God in prayer",
                "Thanks to family, teachers, and benefactors",
                "Contentment with what one has",
                "Remembering and recording blessings"
            ],
            examples: [
                "Naming three gifts from yesterday that you did not arrange yourself.",
                "Writing a note to a teacher who shaped you.",
                "Thanking the person who cleans your office by name.",
                "Saying grace before meals and meaning it."
            ],
            opposedBy: [
                "Ingratitude — failing to recognize, thank, or repay",
                "Entitlement — treating gifts as debts owed to us"
            ],
            scripture: ["1 Thessalonians 5:18", "Luke 17:11–19", "Psalm 136", "Colossians 3:15–17"],
            citations: ["CCC 2215", "CCC 2637–2638", "CCC 2094", "ST II-II q.106"],
            practice: SuggestedPractice(
                title: "Three thanksgivings",
                detail: "Name three gifts from today",
                category: .prayer
            )
        ),
        Virtue(
            id: "virtue.truthfulness",
            name: "Truthfulness",
            latinName: "Veritas",
            family: .human,
            belongsTo: "Part of justice",
            definition: "The virtue that consists in showing oneself true in deeds and truthful in words, guarding against duplicity, dissimulation, and hypocrisy.",
            description: [
                "Truth as uprightness in human action and speech is called truthfulness, sincerity, or candor. People could not live with one another if there were not mutual confidence that they were being truthful. Truthfulness is a matter of justice: we owe it to one another.",
                "Truthfulness keeps to the just mean between what ought to be expressed and what ought to be kept secret: it entails honesty and discretion. The right to the communication of the truth is not unconditional. Charity and respect for truth should dictate the response to every request for information — some things should not be disclosed, and confidences and professional secrets must be kept.",
                "Offenses against truth include lying, false witness, rash judgment, detraction (disclosing another’s faults without a valid reason), calumny, flattery, boasting, and irony meant to belittle. Each wounds both the person harmed and the trust a community depends on."
            ],
            covers: [
                "Honest speech in ordinary life",
                "Integrity — being the same person in private and public",
                "Keeping confidences and professional secrets",
                "Guarding others’ reputations",
                "Honesty online and in what one shares"
            ],
            examples: [
                "Saying “I don’t know” instead of bluffing in a meeting.",
                "Refusing to forward a rumor, even a likely one.",
                "Giving an honest reference, neither inflated nor unkind.",
                "Not exaggerating a story to make yourself look better."
            ],
            opposedBy: [
                "Lying, duplicity, and hypocrisy",
                "Rash judgment, detraction, and calumny",
                "Flattery and boasting"
            ],
            scripture: ["Ephesians 4:25", "John 8:32", "Matthew 5:37", "Proverbs 12:22"],
            citations: ["CCC 2468–2470", "CCC 2475–2487", "CCC 2488–2492", "ST II-II q.109"],
            practice: SuggestedPractice(
                title: "Guard your speech",
                detail: "No gossip, no exaggeration today",
                category: .temperance
            )
        ),
        Virtue(
            id: "virtue.generosity",
            name: "Generosity",
            latinName: "Liberalitas",
            family: .human,
            belongsTo: "Part of justice",
            definition: "The virtue by which we use material goods well, giving freely and cheerfully to others rather than clinging to what we have.",
            description: [
                "St. Thomas calls this virtue liberality: the right use of money and possessions. The generous person is not careless with goods but free with them — able to give because his heart is not bound to them. “God loves a cheerful giver.”",
                "The Church teaches the universal destination of goods: the goods of creation are destined for the whole human race. Private property is legitimate, but the owner is a steward who should make goods fruitful and share their benefits with others, first of all with his family.",
                "Generosity reaches beyond money: to time, attention, hospitality, and talents. Its contrary vice is avarice, one of the capital sins; its excess is prodigality, the wasteful squandering of goods.",
                "Andemos records no points for giving and keeps every gift private. Generosity is measured by love, not by amount: the widow’s two small coins were worth more than all the rest."
            ],
            covers: [
                "Giving to the poor and to the Church",
                "Hospitality and sharing time",
                "Responsible stewardship of possessions",
                "Detachment from wealth"
            ],
            examples: [
                "Setting aside a fixed portion of each paycheck for the poor before anything else.",
                "Inviting a newcomer at the parish to Sunday lunch.",
                "Lending a tool without keeping track of who owes you.",
                "Giving your best hour of the day to someone who needs it."
            ],
            opposedBy: [
                "Avarice — the inordinate love of riches",
                "Prodigality — squandering goods without reason"
            ],
            scripture: ["2 Corinthians 9:6–7", "Acts 20:35", "Mark 12:41–44", "1 Timothy 6:17–19"],
            citations: ["CCC 2402–2406", "CCC 2443–2449", "CCC 2544–2547", "ST II-II q.117"],
            practice: SuggestedPractice(
                title: "Give something away",
                detail: "Something you would rather keep",
                category: .charity
            )
        ),
        Virtue(
            id: "virtue.kindness",
            name: "Kindness",
            latinName: "Affabilitas · Benignitas",
            family: .human,
            belongsTo: "Part of justice",
            definition: "The virtue of being gracious, warm, and good to others in ordinary dealings, wishing and doing them good.",
            description: [
                "St. Thomas treats a virtue he calls affability or friendliness: we owe it to one another to behave agreeably in daily life, as reason and charity require. Kindness also appears among the fruits of the Spirit, as benignitas — the readiness to do good.",
                "Tradition sets kindness against envy, which is sadness at another’s good and the desire to have it for oneself, even unjustly. Envy can lead to the worst crimes; kindness answers it by rejoicing in the other’s good and serving it. The baptized person should struggle against envy by exercising good will.",
                "Kindness does not mean flattery or the avoidance of every hard truth. It speaks the truth in love, and sometimes corrects — but always as one who wants the good of the other."
            ],
            covers: [
                "Courtesy and warmth in daily encounters",
                "Rejoicing in others’ successes",
                "Gentle speech, online and in person",
                "Welcome of strangers and the overlooked"
            ],
            examples: [
                "Congratulating a colleague sincerely on the promotion you wanted.",
                "Learning the name of the person at the front desk.",
                "Writing a comment that builds up rather than scores a point.",
                "Making room in the pew."
            ],
            opposedBy: [
                "Envy — sadness at another’s good",
                "Quarrelsomeness and contempt",
                "Flattery — kindness counterfeited for advantage"
            ],
            scripture: ["Ephesians 4:32", "Colossians 3:12", "Galatians 5:22", "Romans 12:15"],
            citations: ["CCC 2538–2540", "CCC 1832", "CCC 2480", "ST II-II q.114"],
            practice: SuggestedPractice(
                title: "Rejoice in another’s good",
                detail: "Congratulate someone sincerely",
                category: .charity
            )
        ),
        Virtue(
            id: "virtue.mercy",
            name: "Mercy",
            latinName: "Misericordia",
            family: .human,
            belongsTo: "An effect of charity",
            definition: "The virtue by which we are moved by another’s misery and come to their aid, as God has come to ours.",
            description: [
                "St. Thomas calls mercy the greatest of the virtues that concern our neighbor, and he describes it as compassion for another’s distress that moves us to help if we can. It is an effect of charity, and the Catechism names it, with joy and peace, among the fruits of charity.",
                "The works of mercy are charitable actions by which we come to the aid of our neighbor in his spiritual and bodily necessities. The corporal works: feeding the hungry, giving drink to the thirsty, clothing the naked, sheltering the homeless, visiting the sick, visiting the imprisoned, and burying the dead. The spiritual works: instructing, advising, consoling, comforting, forgiving, and bearing wrongs patiently — and praying for the living and the dead.",
                "Mercy also forgives. “Forgive us our trespasses, as we forgive those who trespass against us” is a petition with a condition attached. Mercy does not deny wrong; it refuses to let wrong have the last word."
            ],
            covers: [
                "The corporal and spiritual works of mercy",
                "Forgiveness of offenses",
                "Compassion for the suffering",
                "Patience with others’ weaknesses"
            ],
            examples: [
                "Visiting a parishioner in a nursing home.",
                "Forgiving a debt that will never be repaid.",
                "Bringing a meal to a family after a funeral.",
                "Answering a sharp remark with patience instead of a better one."
            ],
            opposedBy: [
                "Hardness of heart",
                "Cruelty",
                "Indifference to suffering"
            ],
            scripture: ["Luke 6:36", "Matthew 5:7", "Matthew 25:31–46", "Luke 10:25–37", "Matthew 6:12–15"],
            citations: ["CCC 2447", "CCC 1829", "CCC 2838–2845", "ST II-II q.30"],
            practice: SuggestedPractice(
                title: "One work of mercy",
                detail: "Choose one of the fourteen",
                category: .charity
            )
        ),
        Virtue(
            id: "virtue.solidarity",
            name: "Solidarity",
            latinName: "Solidarietas",
            family: .human,
            belongsTo: "A social virtue, related to justice and charity",
            definition: "A firm and persevering determination to commit oneself to the common good — to the good of all and of each — because we are all really responsible for all.",
            description: [
                "The principle of solidarity, also articulated as “friendship” or “social charity,” is a direct demand of human and Christian brotherhood. St. John Paul II described it not as a vague feeling of compassion at the misfortunes of others, but as a firm and persevering determination to commit oneself to the common good.",
                "Solidarity is expressed in the distribution of goods and remuneration for work, in efforts for a more just social order, and among nations and peoples. It is also a Christian virtue in its own right, seeking to go beyond itself to total gratuitousness, forgiveness, and reconciliation.",
                "Solidarity is the antidote to indifference: the habit of treating distant suffering as someone else’s problem."
            ],
            covers: [
                "Concern for the common good",
                "Fair work and fair pay",
                "International aid and peace",
                "Responsibility for the vulnerable, near and far"
            ],
            examples: [
                "Buying from businesses that pay fair wages, where you can.",
                "Praying for a country in the news by name.",
                "Staying informed about the needs of your neighborhood.",
                "Supporting a refugee family your parish has welcomed."
            ],
            opposedBy: [
                "Individualism",
                "Indifference to the suffering of others"
            ],
            scripture: ["Galatians 6:2", "1 Corinthians 12:26", "Acts 4:32–35"],
            citations: ["CCC 1939–1942", "Compendium of the Social Doctrine 192–196", "Sollicitudo Rei Socialis 38"],
            practice: SuggestedPractice(
                title: "Pray for the world",
                detail: "One place in the news, by name",
                category: .prayer
            )
        ),

        // — Under fortitude —
        Virtue(
            id: "virtue.magnanimity",
            name: "Magnanimity",
            latinName: "Magnanimitas",
            family: .human,
            belongsTo: "Part of fortitude",
            definition: "Greatness of soul: the virtue that stretches toward great things that are truly worthy, trusting in the gifts God has given.",
            description: [
                "St. Thomas treats magnanimity as a part of fortitude: it strengthens the soul to attempt great deeds of virtue. The magnanimous person does not shrink from a high calling because it is hard, nor does he pursue greatness for his own glory.",
                "Magnanimity and humility do not conflict. Humility recognizes that every gift comes from God; magnanimity dares to use those gifts fully. Together they produce saints who attempt great things with no illusions about themselves.",
                "Its contrary vices are, by excess, presumption, ambition, and vainglory; by defect, pusillanimity — the small-souled refusal to attempt what one is capable of and called to."
            ],
            covers: [
                "Answering a vocation that asks much",
                "Using one’s talents fully for God and neighbor",
                "Hoping and planning big for the good",
                "Refusing small-mindedness and pettiness"
            ],
            examples: [
                "Saying yes to leading a parish ministry you feel underqualified for.",
                "Beginning a long project for the common good that will outlast you.",
                "Letting go of a petty grievance because it is beneath the work you are called to."
            ],
            opposedBy: [
                "Presumption, ambition, and vainglory (excess)",
                "Pusillanimity — smallness of soul (defect)"
            ],
            scripture: ["Matthew 25:14–30", "Philippians 4:13", "Luke 1:49"],
            citations: ["ST II-II qq.129–133", "CCC 1808"],
            practice: nil
        ),
        Virtue(
            id: "virtue.patience",
            name: "Patience",
            latinName: "Patientia",
            family: .human,
            belongsTo: "Part of fortitude",
            definition: "The virtue by which we bear present evils and sorrows calmly, without being broken by them or abandoning the good.",
            description: [
                "Patience, says St. Thomas, keeps us from being broken by sorrow and from abandoning the good because of it. It belongs to fortitude because it is a form of endurance. It is a fruit of the Spirit, and “bearing wrongs patiently” is one of the spiritual works of mercy.",
                "Patience is practiced in three directions: with God, whose timing is not ours; with others, whose faults we bear as they bear ours; and with ourselves, whose growth is slow.",
                "Patience is not passivity. The patient person may work hard to change a bad situation, but does so without bitterness or despair."
            ],
            covers: [
                "Waiting on God in prayer",
                "Bearing with others’ faults",
                "Enduring illness, delay, and frustration",
                "Gentleness with one’s own slow progress"
            ],
            examples: [
                "Waiting in a long line without taking it out on the clerk.",
                "Explaining something to an elderly parent for the third time, kindly.",
                "Accepting that a bad habit will take months to change, and continuing anyway."
            ],
            opposedBy: [
                "Impatience and irritability",
                "Bitterness and resentment"
            ],
            scripture: ["James 5:7–8", "Romans 12:12", "Colossians 3:12–13", "Psalm 37:7"],
            citations: ["ST II-II q.136", "CCC 1832", "CCC 2447"],
            practice: SuggestedPractice(
                title: "Bear one wrong patiently",
                detail: "Let one irritation pass without reply",
                category: .temperance
            )
        ),
        Virtue(
            id: "virtue.perseverance",
            name: "Perseverance",
            latinName: "Perseverantia",
            family: .human,
            belongsTo: "Part of fortitude",
            definition: "The virtue by which we persist in the good to the end, despite the length of the struggle and the weariness it brings.",
            description: [
                "St. Thomas distinguishes perseverance from patience: patience bears the evils that come, perseverance holds out against the sheer length of doing good. Many begin well; perseverance finishes.",
                "Final perseverance — remaining in God’s grace until death — is a gift for which we pray. The Catechism notes that we can hope for the grace of final perseverance. In the life of faith, perseverance is nourished by the Word of God and by prayer, which must be “without ceasing.”",
                "Its contrary vices are softness, which gives up at the first discomfort, and stubbornness, which persists in one’s own will beyond reason."
            ],
            covers: [
                "Daily prayer through dry seasons",
                "Faithfulness in marriage, vows, and promises",
                "Finishing what one began for good reasons",
                "Recovery and conversion that take years"
            ],
            examples: [
                "Praying your morning prayer on the hundredth day as on the first.",
                "Returning to a dropped practice tomorrow without self-reproach.",
                "Staying in a hard but good commitment through its dull middle."
            ],
            opposedBy: [
                "Softness — giving up at the first difficulty",
                "Obstinacy — persisting beyond reason"
            ],
            scripture: ["Matthew 24:13", "Hebrews 12:1–2", "Galatians 6:9", "Luke 18:1"],
            citations: ["ST II-II q.137", "CCC 162", "CCC 2016", "CCC 2742–2745"],
            practice: SuggestedPractice(
                title: "Begin again",
                detail: "Return to one dropped practice",
                category: .prayer
            )
        ),

        // — Under temperance —
        Virtue(
            id: "virtue.humility",
            name: "Humility",
            latinName: "Humilitas",
            family: .human,
            belongsTo: "Part of temperance",
            definition: "The virtue by which we see ourselves truthfully before God — creatures, sinners, and beloved — and do not exalt ourselves above our place.",
            description: [
                "St. Thomas places humility under temperance because it moderates the appetite for one’s own excellence. Humility is not self-hatred or pretending to have no gifts. It is truth: everything good in me is received, and I stand before God as one who needs his mercy.",
                "“Humility is the foundation of prayer.” Only when we humbly acknowledge that “we do not know how to pray as we ought” are we ready to receive freely the gift of prayer. The tax collector who prayed “O God, be merciful to me a sinner” went home justified.",
                "Tradition sets humility against pride, the first of the capital sins. Pride makes the self the center; humility makes room for God and for others. Christ, who “emptied himself,” is its pattern."
            ],
            covers: [
                "Truthful self-knowledge before God",
                "Receiving correction",
                "Preferring others’ good to one’s own recognition",
                "Admitting mistakes and asking forgiveness"
            ],
            examples: [
                "Thanking someone who corrected you, even if it stung.",
                "Letting a conversation move on without telling your better story.",
                "Asking for help when you need it.",
                "Apologizing first after an argument."
            ],
            opposedBy: [
                "Pride — inordinate love of one’s own excellence",
                "False humility — denying real gifts in order to escape responsibility"
            ],
            scripture: ["Philippians 2:5–8", "Luke 18:9–14", "Micah 6:8", "James 4:6", "Matthew 11:29"],
            citations: ["CCC 2559", "CCC 1866", "CCC 2546", "ST II-II q.161"],
            practice: SuggestedPractice(
                title: "Accept a correction",
                detail: "And thank the person who gave it",
                category: .temperance
            )
        ),
        Virtue(
            id: "virtue.meekness",
            name: "Meekness",
            latinName: "Mansuetudo",
            family: .human,
            belongsTo: "Part of temperance",
            definition: "The virtue that moderates anger, so that we are angry only when, as much as, and in the way that reason and charity require.",
            description: [
                "Meekness is not weakness. St. Thomas places it under temperance because it moderates a powerful passion. Anger in itself is not a sin: there is a just anger at real wrong. “Be angry but do not sin.” Meekness keeps anger in the service of justice and charity, rather than of wounded pride or revenge.",
                "The Catechism teaches that anger becomes gravely wrong when it becomes a desire for revenge. Deliberate hatred of a neighbor, wishing him grave harm, is a grave sin against charity.",
                "“Learn from me, for I am meek and humble of heart.” “Blessed are the meek, for they will inherit the land.” Meekness belongs to Christ’s own portrait in the Beatitudes."
            ],
            covers: [
                "Anger at home, at work, and on the road",
                "Responding to criticism and insult",
                "Disagreement without contempt",
                "Correction given calmly"
            ],
            examples: [
                "Waiting until you are calm to address a child’s misbehavior.",
                "Letting another driver merge without a gesture.",
                "Disagreeing online without mocking.",
                "Lowering your voice when the other person raises theirs."
            ],
            opposedBy: [
                "Wrath — the desire for revenge, rage, and resentment",
                "An unreasonable lack of anger in the face of real injustice"
            ],
            scripture: ["Matthew 11:29", "Matthew 5:5", "Ephesians 4:26", "James 1:19–20", "Proverbs 15:1"],
            citations: ["CCC 1716", "CCC 2302–2303", "ST II-II qq.157–158"],
            practice: SuggestedPractice(
                title: "A gentle answer",
                detail: "Respond softly when provoked",
                category: .temperance
            )
        ),
        Virtue(
            id: "virtue.chastity",
            name: "Chastity",
            latinName: "Castitas",
            family: .human,
            belongsTo: "Part of temperance",
            definition: "The successful integration of sexuality within the person, and thus the inner unity of the person in bodily and spiritual being.",
            description: [
                "Chastity means that sexuality, in which man’s belonging to the bodily and biological world is expressed, becomes personal and truly human when it is integrated into the relationship of one person to another, in the complete and lifelong mutual gift of a man and a woman.",
                "Chastity includes an apprenticeship in self-mastery, which is a training in human freedom. The alternative is clear: either man governs his passions and finds peace, or he lets himself be dominated by them and becomes unhappy. It is a long and exacting work, never acquired once and for all, and it presupposes respect for the dignity of others.",
                "All the baptized are called to chastity, according to their state of life: married people to conjugal chastity, others in continence. It is a fruit of the Spirit and a school of friendship, because it frees love from using the other person."
            ],
            covers: [
                "Thoughts, desires, and imagination",
                "What one watches and reads",
                "Dating, engagement, and marriage",
                "Friendship and the dignity of the body"
            ],
            examples: [
                "Turning off a show when it becomes something you would not choose to watch with Christ.",
                "Using filters and accountability on devices.",
                "Going to confession promptly after a fall, rather than spiraling.",
                "Speaking of others’ bodies with respect."
            ],
            opposedBy: [
                "Lust — disordered desire for or enjoyment of sexual pleasure",
                "Pornography and the reduction of persons to objects"
            ],
            scripture: ["Matthew 5:8", "1 Corinthians 6:19–20", "1 Thessalonians 4:3–5", "Galatians 5:23"],
            citations: ["CCC 2337–2350", "CCC 2351–2356", "CCC 2520", "ST II-II q.151"],
            practice: SuggestedPractice(
                title: "Guard the eyes",
                detail: "Choose what you watch, deliberately",
                category: .temperance
            )
        ),
        Virtue(
            id: "virtue.modesty",
            name: "Modesty",
            latinName: "Modestia",
            family: .human,
            belongsTo: "Part of temperance",
            definition: "The virtue that protects the intimate center of the person, guiding how we look at others and behave toward them in conformity with their dignity.",
            description: [
                "Purity requires modesty, an integral part of temperance. Modesty refuses to unveil what should remain hidden. It is ordered to chastity, to whose sensitivity it bears witness. It guides glances and gestures in conformity with the dignity of persons and their solidarity.",
                "Modesty is decency. It inspires one’s choice of clothing. It keeps silence or reserve where there is evident risk of unhealthy curiosity. It is discreet. The forms it takes vary from one culture to another, but everywhere it exists as an intuition of the spiritual dignity proper to man.",
                "St. Thomas extends modesty to outward conduct generally: moderation in speech, dress, and behavior, so that one neither draws attention to oneself nor neglects decorum."
            ],
            covers: [
                "Dress and presentation",
                "Speech and humor",
                "What one shares about oneself and others online",
                "Reverence for others’ privacy"
            ],
            examples: [
                "Choosing not to post a photo of a friend without asking.",
                "Dressing for Mass as for a meeting with someone you respect.",
                "Not drawing attention to yourself in a group."
            ],
            opposedBy: [
                "Immodesty and exhibitionism",
                "Vanity in appearance"
            ],
            scripture: ["1 Peter 3:3–4", "1 Timothy 2:9–10", "Colossians 3:12"],
            citations: ["CCC 2521–2524", "CCC 1832", "ST II-II q.160"],
            practice: nil
        ),
        Virtue(
            id: "virtue.sobriety",
            name: "Sobriety",
            latinName: "Sobrietas",
            family: .human,
            belongsTo: "Part of temperance",
            definition: "The virtue that moderates the use of drink — and, by extension, of anything that clouds reason — so that we remain masters of ourselves.",
            description: [
                "St. Thomas treats abstinence (moderation in food) and sobriety (moderation in drink) as parts of temperance. The Catechism applies temperance to every kind of excess: the abuse of food, alcohol, tobacco, or medicine. Those who endanger their own and others’ safety by drunkenness or excessive speed incur grave guilt.",
                "Sobriety is also a spiritual image throughout the New Testament: “Let us stay alert and sober.” The sober mind is awake to God and to others.",
                "Sobriety is not the same as total abstinence, which some choose for good reasons — health, recovery, or solidarity with someone struggling. Both are ways of keeping freedom."
            ],
            covers: [
                "Alcohol and drugs",
                "Caffeine, energy drinks, and medicines",
                "Driving and safety",
                "Alertness in prayer"
            ],
            examples: [
                "Deciding before a party how much you will drink.",
                "Arranging a ride rather than driving after drinking.",
                "Abstaining for a season in solidarity with a friend in recovery."
            ],
            opposedBy: [
                "Drunkenness and substance abuse"
            ],
            scripture: ["1 Thessalonians 5:6–8", "1 Peter 5:8", "Ephesians 5:18", "Titus 2:12"],
            citations: ["CCC 2290–2291", "ST II-II qq.146–150"],
            practice: nil
        ),
        Virtue(
            id: "virtue.studiousness",
            name: "Studiousness",
            latinName: "Studiositas",
            family: .human,
            belongsTo: "Part of temperance",
            definition: "The virtue that moderates the desire to know, directing attention to what is worth knowing and away from idle or harmful curiosity.",
            description: [
                "St. Thomas sets studiousness against curiosity. The desire to know is good, but it can be disordered — pursuing knowledge for vanity, wasting attention on trivia, or seeking out what harms us or others. Studiousness gives attention to what deserves it, with application and perseverance.",
                "This virtue has an obvious modern face. The Catechism asks users of the media to practice moderation and discipline in their approach to them, and to form an enlightened and correct conscience in order to resist less wholesome influences.",
                "Studiousness also includes the duty of adults to keep learning their faith, so that it matures with the rest of their understanding."
            ],
            covers: [
                "Screens, feeds, and news",
                "Reading and study habits",
                "Learning the faith as an adult",
                "Attention and concentration"
            ],
            examples: [
                "Reading one good book chapter instead of an hour of feeds.",
                "Turning off notifications during work and prayer.",
                "Taking a parish course on Scripture.",
                "Not searching out details of someone else’s private life."
            ],
            opposedBy: [
                "Curiosity — disordered, scattered, or harmful seeking of information",
                "Negligence in learning what one ought to know"
            ],
            scripture: ["Proverbs 4:7", "Philippians 4:8", "2 Timothy 2:15"],
            citations: ["ST II-II qq.166–167", "CCC 2496", "CCC 1784"],
            practice: SuggestedPractice(
                title: "An hour without feeds",
                detail: "Read, study, or simply rest",
                category: .learning
            )
        ),
        Virtue(
            id: "virtue.diligence",
            name: "Diligence",
            latinName: "Diligentia · Sollicitudo",
            family: .human,
            belongsTo: "Related to prudence and charity",
            definition: "Careful, loving promptness in doing what we ought, especially in the service of God — the remedy tradition sets against sloth.",
            description: [
                "Sloth, or acedia, is one of the capital sins. The Catechism describes it as going so far as to refuse the joy that comes from God and to be repelled by divine goodness. Spiritual writers name acedia as a characteristic temptation in prayer: a form of depression due to lax ascetical practice, decreasing vigilance, and carelessness of heart.",
                "Diligence — from diligere, to love — is the loving care that acts. St. Thomas treats solicitude (diligent care) as part of prudence, opposed to negligence. It is not frantic busyness; activism can itself be a way of avoiding God. Diligence does the next thing well and on time.",
                "“Whatever you do, do from the heart, as for the Lord and not for others.”"
            ],
            covers: [
                "Work done well and on time",
                "Faithfulness to prayer when it feels dry",
                "Household duties and responsibilities",
                "Resisting distraction and procrastination"
            ],
            examples: [
                "Starting the day’s hardest task before checking messages.",
                "Praying evening prayer when tired, even if briefly.",
                "Finishing a household chore completely rather than halfway."
            ],
            opposedBy: [
                "Sloth (acedia) — spiritual sluggishness that refuses God’s joy",
                "Negligence and procrastination",
                "Activism — busyness that crowds out God"
            ],
            scripture: ["Colossians 3:23", "Romans 12:11", "Proverbs 6:6–11", "Ecclesiastes 9:10"],
            citations: ["CCC 1866", "CCC 2094", "CCC 2733", "ST II-II q.35", "ST II-II q.47 a.9"],
            practice: SuggestedPractice(
                title: "Do the next thing well",
                detail: "One duty, start to finish",
                category: .service
            )
        )
    ]

    // MARK: Gifts of the Holy Spirit

    private static let gifts: [Virtue] = [
        Virtue(
            id: "gift.wisdom",
            name: "Wisdom",
            latinName: "Sapientia",
            family: .gift,
            belongsTo: "Perfects charity",
            definition: "The gift by which we judge and order all things in the light of God, and come to savor the things of God.",
            description: [
                "St. Thomas associates wisdom with charity. Wisdom is not cleverness; it is a kind of connaturality with divine things, the way someone who loves knows the beloved. It sees everything — success, failure, suffering, joy — in relation to God.",
                "The wise person is often recognized by peace: having seen what matters most, he is not thrown by what matters less."
            ],
            covers: ["Seeing life in God’s light", "Ordering priorities", "Peace in trial"],
            examples: [
                "Recognizing in a disappointment an invitation rather than only a loss.",
                "Choosing family time over a minor career advantage without regret."
            ],
            opposedBy: ["Folly — the stupidity of heart that judges by the world alone"],
            scripture: ["Isaiah 11:2", "Wisdom 7:7–14", "James 3:17", "1 Corinthians 2:6–16"],
            citations: ["CCC 1831", "ST I-II q.68", "ST II-II q.45"],
            practice: nil
        ),
        Virtue(
            id: "gift.understanding",
            name: "Understanding",
            latinName: "Intellectus",
            family: .gift,
            belongsTo: "Perfects faith",
            definition: "The gift by which the mind penetrates the truths of faith more deeply, grasping their meaning from within.",
            description: [
                "Understanding helps us see into what we believe — not proving the mysteries, but perceiving their sense and coherence. It is the gift that lets a familiar passage of Scripture suddenly open.",
                "It perfects faith: belief becomes not only assent but insight."
            ],
            covers: ["Reading Scripture", "Grasping the mysteries of faith", "Prayerful study"],
            examples: [
                "Hearing a Gospel you have heard all your life and seeing something new in it.",
                "Grasping why the Eucharist is called the source and summit of Christian life."
            ],
            opposedBy: ["Dullness of mind and blindness of heart"],
            scripture: ["Isaiah 11:2", "Luke 24:45", "Psalm 119:34"],
            citations: ["CCC 1831", "ST II-II q.8"],
            practice: nil
        ),
        Virtue(
            id: "gift.counsel",
            name: "Counsel",
            latinName: "Consilium",
            family: .gift,
            belongsTo: "Perfects prudence",
            definition: "The gift by which we are guided by the Holy Spirit in what to do, especially in difficult or uncertain situations.",
            description: [
                "Counsel perfects prudence. Where prudence reasons its way to a judgment, counsel is the Spirit’s prompting that helps us choose rightly, especially when reasoning alone runs out.",
                "It is also the gift by which we give good advice to others."
            ],
            covers: ["Hard decisions", "Discernment of vocation", "Advising others"],
            examples: [
                "A sudden clarity, after prayer, about which of two good options to choose.",
                "Knowing what to say — and what not to say — to a grieving friend."
            ],
            opposedBy: ["Precipitation and rashness"],
            scripture: ["Isaiah 11:2", "Proverbs 19:20–21", "Psalm 32:8"],
            citations: ["CCC 1831", "ST II-II q.52"],
            practice: nil
        ),
        Virtue(
            id: "gift.fortitude",
            name: "Fortitude",
            latinName: "Fortitudo",
            family: .gift,
            belongsTo: "Perfects the virtue of fortitude",
            definition: "The gift by which the Holy Spirit strengthens us to do good and to endure evil with a confidence beyond our own strength.",
            description: [
                "The virtue of fortitude is acquired and grows by practice; the gift gives a strength that is clearly not our own, the confidence that God will bring the good to completion.",
                "It is the gift of the martyrs, and of everyone who has done something they could not have done alone."
            ],
            covers: ["Persecution and pressure", "Long suffering", "Courage to witness"],
            examples: [
                "Peace that surprises you while facing surgery.",
                "Speaking up for the faith in a hostile room, without fear and without aggression."
            ],
            opposedBy: ["Fear that paralyzes"],
            scripture: ["Isaiah 11:2", "Acts 4:29–31", "2 Corinthians 12:9–10"],
            citations: ["CCC 1831", "ST II-II q.139"],
            practice: nil
        ),
        Virtue(
            id: "gift.knowledge",
            name: "Knowledge",
            latinName: "Scientia",
            family: .gift,
            belongsTo: "Perfects faith",
            definition: "The gift by which we judge created things rightly in relation to God — seeing their true worth and their limits.",
            description: [
                "Knowledge, as a gift, is not academic learning. It is the Spirit-given ability to see creatures as creatures: good, beautiful, and not God. It shows both the goodness of creation and the emptiness of making any created thing our final end.",
                "St. Thomas links this gift to the Beatitude of those who mourn, because it reveals how often we have sought happiness where it is not."
            ],
            covers: ["Right use of created goods", "Seeing God in creation", "Detachment"],
            examples: [
                "Enjoying a beautiful evening and being drawn to thank its Maker.",
                "Recognizing that a longed-for possession would not bring the peace you expect."
            ],
            opposedBy: ["Ignorance and idolatry of created things"],
            scripture: ["Isaiah 11:2", "Wisdom 13:1–5", "Romans 1:20"],
            citations: ["CCC 1831", "ST II-II q.9"],
            practice: nil
        ),
        Virtue(
            id: "gift.piety",
            name: "Piety",
            latinName: "Pietas",
            family: .gift,
            belongsTo: "Perfects religion, a part of justice",
            definition: "The gift by which we relate to God with the trust and tenderness of children toward a Father, and to others as brothers and sisters.",
            description: [
                "The Spirit cries in our hearts “Abba, Father.” Piety, as a gift, gives warmth to the virtue of religion: worship becomes not only duty but love.",
                "It also extends to everyone who belongs to God — the saints, the Church, and every neighbor."
            ],
            covers: ["Prayer as a child of God", "Love for the Church", "Reverence"],
            examples: [
                "Praying the Our Father as words actually addressed to your Father.",
                "Affection for the saints as members of the same family."
            ],
            opposedBy: ["Coldness of heart toward God"],
            scripture: ["Isaiah 11:2", "Romans 8:15", "Galatians 4:6"],
            citations: ["CCC 1831", "ST II-II q.121"],
            practice: nil
        ),
        Virtue(
            id: "gift.fear-of-the-lord",
            name: "Fear of the Lord",
            latinName: "Timor Domini",
            family: .gift,
            belongsTo: "Perfects hope and temperance",
            definition: "The gift of reverent awe before God, and a filial fear of offending the One we love.",
            description: [
                "This is not servile fear — the fear of punishment — but filial fear, the fear of a child who does not want to hurt a loving parent. “The fear of the Lord is the beginning of wisdom.”",
                "St. Thomas links it to the first Beatitude, poverty of spirit: the person in awe of God does not make himself great."
            ],
            covers: ["Reverence and awe", "Sorrow for sin", "Humility before God"],
            examples: [
                "Being moved to silence entering a quiet church.",
                "Wanting to go to confession because you love God, not only because you fear consequences."
            ],
            opposedBy: ["Pride and presumption"],
            scripture: ["Isaiah 11:2–3", "Proverbs 9:10", "Psalm 111:10"],
            citations: ["CCC 1831", "ST II-II q.19"],
            practice: nil
        )
    ]
}
