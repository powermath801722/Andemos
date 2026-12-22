//
//  AdorationGuide.swift
//  Andemos
//
//  Time before the Blessed Sacrament: how to spend it, for a few minutes or an
//  hour or as long as one likes; what to pray for each reason one has come;
//  and the prayers of the season.
//
//  Every prayer is one already in the library — the Church's own, or public
//  domain. Every word of Scripture is the Douay-Rheims, and every word about
//  Adoration is the Church's own, quoted exactly with its source:
//  - the Catechism of the Catholic Church, 1378 and 1418 (vatican.va);
//  - St. John Paul II, Dominicae Cenae 3 (1980, vatican.va).
//  The steps say only what to do and when; why is left to those sources.
//

import Foundation

/// Words quoted exactly from a source, with where they come from.
nonisolated struct SourcedQuotation: Hashable, Sendable {
    let text: String
    let citation: String
    var urlString: String? = nil

    var url: URL? { urlString.flatMap(URL.init(string:)) }

    /// A verse of the Douay-Rheims Bible (public domain).
    static func douayRheims(_ text: String, _ reference: String) -> SourcedQuotation {
        SourcedQuotation(text: text, citation: "\(reference) (Douay-Rheims)")
    }
}

nonisolated enum AdorationGuide {

    // MARK: Why

    /// What the Church says of Adoration, in her own words.
    static let why: [SourcedQuotation] = [
        SourcedQuotation(
            text: "Because Christ himself is present in the sacrament of the altar, he is to be honored with the worship of adoration. \"To visit the Blessed Sacrament is . . . a proof of gratitude, an expression of love, and a duty of adoration toward Christ our Lord\" (Paul VI, MF 66).",
            citation: "Catechism of the Catholic Church, 1418",
            urlString: "https://www.vatican.va/archive/ENG0015/__P44.HTM"
        ),
        SourcedQuotation(
            text: "The Catholic Church has always offered and still offers to the sacrament of the Eucharist the cult of adoration, not only during Mass, but also outside of it, reserving the consecrated hosts with the utmost care, exposing them to the solemn veneration of the faithful, and carrying them in procession.",
            citation: "Catechism of the Catholic Church, 1378",
            urlString: "https://www.vatican.va/archive/ENG0015/__P41.HTM"
        ),
        SourcedQuotation(
            text: "The Church and the world have a great need of eucharistic worship. Jesus waits for us in this sacrament of love. Let us be generous with our time in going to meet Him in adoration and in contemplation that is full of faith.",
            citation: "St. John Paul II, Dominicae Cenae, 3 (1980)",
            urlString: "https://www.vatican.va/content/john-paul-ii/en/letters/1980/documents/hf_jp-ii_let_19800224_dominicae-cenae.html"
        )
    ]

    // MARK: Scripture

    enum Verse {
        static let beStill = SourcedQuotation.douayRheims("Be still and see that I am God; I will be exalted among the nations, and I will be exalted in the earth.", "Psalm 45:11")
        static let breadOfLife = SourcedQuotation.douayRheims("And Jesus said to them: I am the bread of life: he that cometh to me shall not hunger: and he that believeth in me shall never thirst.", "John 6:35")
        static let livingBread = SourcedQuotation.douayRheims("If any man eat of this bread, he shall live for ever; and the bread that I will give, is my flesh, for the life of the world.", "John 6:52")
        static let abideth = SourcedQuotation.douayRheims("He that eateth my flesh, and drinketh my blood, abideth in me, and I in him.", "John 6:57")
        static let oneHour = SourcedQuotation.douayRheims("And he cometh to his disciples, and findeth them asleep, and he saith to Peter: What? Could you not watch one hour with me?", "Matthew 26:40")
        static let watchAndPray = SourcedQuotation.douayRheims("Watch ye, and pray that ye enter not into temptation. The spirit indeed is willing, but the flesh weak.", "Matthew 26:41")
        static let stayWithUs = SourcedQuotation.douayRheims("But they constrained him; saying: Stay with us, because it is towards evening, and the day is now far spent. And he went in with them.", "Luke 24:29")
        static let comeToMe = SourcedQuotation.douayRheims("Come to me, all you that labour, and are burdened, and I will refresh you.", "Matthew 11:28")
        static let speakLord = SourcedQuotation.douayRheims("Speak, Lord, for thy servant heareth.", "1 Kings 3:10 (1 Samuel 3:10)")
        static let forThemAlso = SourcedQuotation.douayRheims("And not for them only do I pray, but for them also who through their word shall believe in me;", "John 17:20")
        static let abideInMe = SourcedQuotation.douayRheims("Abide in me, and I in you. As the branch cannot bear fruit of itself, unless it abide in the vine, so neither can you, unless you abide in me.", "John 15:4")
    }

    // MARK: Reasons

    /// Why one has come. Each reason has a verse to begin with and prayers.
    enum Reason: String, CaseIterable, Identifiable, Sendable {
        case adore, thank, sorrow, ask, discern, grieve, forOthers, simplyBe

        var id: String { rawValue }

        var title: String {
            switch self {
            case .adore: String(localized: "To adore and praise")
            case .thank: String(localized: "To give thanks")
            case .sorrow: String(localized: "To say I’m sorry")
            case .ask: String(localized: "To ask for something")
            case .discern: String(localized: "To listen for a decision")
            case .grieve: String(localized: "In grief or weariness")
            case .forOthers: String(localized: "For someone else")
            case .simplyBe: String(localized: "Simply to be with him")
            }
        }

        var verse: SourcedQuotation {
            switch self {
            case .adore: Verse.beStill
            case .thank: Verse.breadOfLife
            case .sorrow: Verse.watchAndPray
            case .ask: Verse.stayWithUs
            case .discern: Verse.speakLord
            case .grieve: Verse.comeToMe
            case .forOthers: Verse.forThemAlso
            case .simplyBe: Verse.abideInMe
            }
        }

        /// Prayers from the library, in the order to pray them.
        var prayerIDs: [String] {
            switch self {
            case .adore: ["prayer.divine-praises", "prayer.o-salutaris", "prayer.te-deum"]
            case .thank: ["prayer.te-deum", "prayer.aquinas-after-communion", "prayer.magnificat"]
            case .sorrow: ["prayer.act-of-contrition", "prayer.miserere", "prayer.anima-christi"]
            case .ask: ["prayer.our-father", "prayer.memorare", "prayer.come-holy-spirit"]
            case .discern: ["prayer.veni-creator", "prayer.suscipe", "prayer.newman-mission"]
            case .grieve: ["prayer.de-profundis", "prayer.eternal-rest", "prayer.before-a-crucifix"]
            case .forOthers: ["prayer.memorare", "prayer.st-michael", "prayer.holy-souls"]
            case .simplyBe: ["prayer.spiritual-communion", "prayer.anima-christi", "prayer.augustine-restless"]
            }
        }

        var prayers: [Prayer] { prayerIDs.compactMap(PrayerLibrary.prayer(id:)) }
    }

    // MARK: Lengths

    /// How long one means to stay. Open-ended has no clock to keep.
    enum Length: String, CaseIterable, Identifiable, Sendable {
        case visit, halfHour, holyHour, openEnded

        var id: String { rawValue }

        var title: String {
            switch self {
            case .visit: String(localized: "A short visit")
            case .halfHour: String(localized: "Half an hour")
            case .holyHour: String(localized: "A Holy Hour")
            case .openEnded: String(localized: "As long as I like")
            }
        }

        var detail: String {
            switch self {
            case .visit: String(localized: "About ten minutes, on the way to or from somewhere")
            case .halfHour: String(localized: "Thirty minutes, unhurried")
            case .holyHour: String(localized: "Sixty minutes, the hour Christ asked of his disciples")
            case .openEnded: String(localized: "No clock: the guide keeps offering ways to stay")
            }
        }

        /// The verse that goes with this length, if one does.
        var verse: SourcedQuotation? {
            switch self {
            case .holyHour: Verse.oneHour
            case .openEnded: Verse.stayWithUs
            default: nil
            }
        }

        /// The steps, in order. Minutes are a suggestion, never a timer that
        /// interrupts; open-ended steps have none.
        var steps: [AdorationStep] {
            switch self {
            case .visit:
                [.arrive(2), .adoreInSilence(3), .yourReason(3), .spiritualCommunion(2)]
            case .halfHour:
                [.arrive(3), .praise(5), .scripture(7), .adoreInSilence(5), .yourReason(7), .spiritualCommunion(1), .depart(2)]
            case .holyHour:
                [.arrive(5), .praise(8), .scripture(10), .contrition(8), .thanksgiving(7), .yourReason(10),
                 .rosaryOrLitany(7), .spiritualCommunion(2), .depart(3)]
            case .openEnded:
                [.arrive(nil), .praise(nil), .scripture(nil), .adoreInSilence(nil), .contrition(nil), .thanksgiving(nil),
                 .yourReason(nil), .rosaryOrLitany(nil), .spiritualCommunion(nil), .depart(nil)]
            }
        }

        /// The total of the suggested minutes, where there is one.
        var suggestedMinutes: Int? {
            let minutes = steps.compactMap(\.minutes)
            return minutes.count == steps.count ? minutes.reduce(0, +) : nil
        }
    }

    // MARK: The season

    /// The library's prayers that belong to the season, for Adoration in it.
    static func seasonalPrayerIDs(_ season: LiturgicalSeason) -> [String] {
        switch season {
        case .advent: ["prayer.alma-redemptoris", "prayer.o-antiphons", "prayer.advent-collects"]
        case .christmas: ["prayer.adeste-fideles", "prayer.nunc-dimittis", "prayer.alma-redemptoris"]
        case .ordinaryTime: ["prayer.aquinas-before-communion", "prayer.angelus", "prayer.te-deum"]
        case .lent: ["prayer.miserere", "prayer.before-a-crucifix", "prayer.stabat-mater", "prayer.ave-regina-caelorum"]
        // At the altar of repose on Holy Thursday night: the hymn of the procession.
        case .paschalTriduum: ["prayer.pange-lingua", "prayer.good-friday-cross", "prayer.tantum-ergo"]
        case .easter: ["prayer.regina-caeli", "prayer.victimae-paschali", "prayer.te-deum"]
        }
    }

    static func seasonalPrayers(_ season: LiturgicalSeason) -> [Prayer] {
        seasonalPrayerIDs(season).compactMap(PrayerLibrary.prayer(id:))
    }
}

/// One part of a time of Adoration: what to do, and the prayers for it.
nonisolated enum AdorationStep: Hashable, Sendable, Identifiable {
    case arrive(Int?)
    case praise(Int?)
    case scripture(Int?)
    case adoreInSilence(Int?)
    case contrition(Int?)
    case thanksgiving(Int?)
    case yourReason(Int?)
    case rosaryOrLitany(Int?)
    case spiritualCommunion(Int?)
    case depart(Int?)

    var id: String { title }

    var minutes: Int? {
        switch self {
        case .arrive(let m), .praise(let m), .scripture(let m), .adoreInSilence(let m), .contrition(let m),
             .thanksgiving(let m), .yourReason(let m), .rosaryOrLitany(let m), .spiritualCommunion(let m), .depart(let m):
            m
        }
    }

    var title: String {
        switch self {
        case .arrive: String(localized: "Arrive")
        case .praise: String(localized: "Praise")
        case .scripture: String(localized: "Read slowly")
        case .adoreInSilence: String(localized: "Be still")
        case .contrition: String(localized: "Sorrow")
        case .thanksgiving: String(localized: "Thanksgiving")
        case .yourReason: String(localized: "Why you came")
        case .rosaryOrLitany: String(localized: "A Rosary or a litany")
        case .spiritualCommunion: String(localized: "Spiritual Communion")
        case .depart: String(localized: "Before you leave")
        }
    }

    /// What to do — the practice, in plain words.
    var guidance: String {
        switch self {
        case .arrive:
            String(localized: "Genuflect on your right knee, whether the Blessed Sacrament is in the tabernacle or exposed. Make the Sign of the Cross, and tell him plainly that you are here.")
        case .praise:
            String(localized: "Begin with praise rather than requests. Pray the Divine Praises or the O Salutaris slowly, a line at a time.")
        case .scripture:
            String(localized: "Read a few verses of John 6 slowly, then read them again. Stay with the word or phrase that holds you.")
        case .adoreInSilence:
            String(localized: "Say nothing for a while. Look at the Host, or close your eyes. When your mind wanders, return by saying his name.")
        case .contrition:
            String(localized: "Recall the ways you have failed to love since your last confession, without dwelling on them. Pray an Act of Contrition, or the Miserere.")
        case .thanksgiving:
            String(localized: "Name three gifts of this week, by name. Pray the Te Deum, or a thanksgiving of your own.")
        case .yourReason:
            String(localized: "Bring him the reason you came and the people you carry, one at a time. Pray the prayers for your reason, then say the rest in your own words.")
        case .rosaryOrLitany:
            String(localized: "Pray a decade or the whole Rosary, or a litany, with the Lord before you.")
        case .spiritualCommunion:
            String(localized: "Pray an Act of Spiritual Communion, asking him to come into your heart as truly as in the Sacrament.")
        case .depart:
            String(localized: "Thank him for the time. Pray the Tantum Ergo or the Anima Christi, genuflect, and go in peace.")
        }
    }

    var prayerIDs: [String] {
        switch self {
        case .arrive: ["prayer.sign-of-the-cross", "prayer.o-salutaris"]
        case .praise: ["prayer.divine-praises", "prayer.o-salutaris"]
        case .scripture: []
        case .adoreInSilence: []
        case .contrition: ["prayer.act-of-contrition", "prayer.miserere"]
        case .thanksgiving: ["prayer.te-deum"]
        case .yourReason: []
        case .rosaryOrLitany: ["prayer.litany-loreto", "prayer.litany-humility"]
        case .spiritualCommunion: ["prayer.spiritual-communion"]
        case .depart: ["prayer.tantum-ergo", "prayer.anima-christi"]
        }
    }

    var prayers: [Prayer] { prayerIDs.compactMap(PrayerLibrary.prayer(id:)) }

    /// The Scripture to read in this step, if it has one.
    var verses: [SourcedQuotation] {
        switch self {
        case .scripture: [AdorationGuide.Verse.breadOfLife, AdorationGuide.Verse.livingBread, AdorationGuide.Verse.abideth]
        case .adoreInSilence: [AdorationGuide.Verse.beStill]
        default: []
        }
    }
}
