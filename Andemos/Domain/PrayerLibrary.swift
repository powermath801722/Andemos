//
//  PrayerLibrary.swift
//  Andemos
//
//  Traditional prayers, the Rosary, the daily Examen, and Lectio Divina.
//
//  Texts are the traditional English versions in long common use, which are not
//  subject to liturgical copyright. Liturgical translations (for example the
//  Roman Missal's Nicene Creed) are deliberately not reproduced here; Andemos links
//  to their publishers instead.
//

import Foundation

nonisolated enum PrayerCategory: String, CaseIterable, Identifiable, Sendable {
    case essentials
    case marian
    case eucharist
    case daily
    case canticles
    case litanies
    case saints
    case seasons
    case penitential
    case forOthers

    var id: String { rawValue }

    var title: String {
        switch self {
        case .essentials: String(localized: "Essential prayers")
        case .marian: String(localized: "Marian prayers")
        case .eucharist: String(localized: "Before the Blessed Sacrament")
        case .daily: String(localized: "Through the day")
        case .canticles: String(localized: "Canticles and hymns")
        case .litanies: String(localized: "Litanies")
        case .saints: String(localized: "Prayers of the saints")
        case .seasons: String(localized: "Through the year")
        case .penitential: String(localized: "Contrition and mercy")
        case .forOthers: String(localized: "For others")
        }
    }

    var symbolName: String {
        switch self {
        case .essentials: "book.closed"
        case .marian: "star"
        case .eucharist: "sun.max.circle"
        case .daily: "sun.horizon"
        case .canticles: "music.note"
        case .litanies: "list.bullet"
        case .saints: "person.crop.circle.badge.checkmark"
        case .seasons: "leaf"
        case .penitential: "arrow.uturn.backward"
        case .forOthers: "person.2"
        }
    }
}

nonisolated struct Prayer: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let category: PrayerCategory
    let text: String
    /// A short note on where the prayer comes from or when it is prayed.
    let note: String?
    /// The edition the words are copied from, for prayers whose wording
    /// belongs to one translation.
    var source: String? = nil
}

nonisolated enum PrayerLibrary {

    static func prayers(in category: PrayerCategory) -> [Prayer] {
        all.filter { $0.category == category }
    }

    static func prayer(id: String) -> Prayer? {
        all.first { $0.id == id }
    }

    static func search(_ query: String) -> [Prayer] {
        let needle = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !needle.isEmpty else { return all }
        return all.filter {
            ($0.title + " " + $0.text).range(of: needle, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }

    /// Every prayer: the essentials first, then the wider treasury
    /// (`PrayerLibrary+Traditional.swift`).
    static let all: [Prayer] = essentials + traditional

    private static let essentials: [Prayer] = [
        Prayer(
            id: "prayer.sign-of-the-cross",
            title: "Sign of the Cross",
            category: .essentials,
            text: "In the name of the Father, and of the Son, and of the Holy Spirit. Amen.",
            note: "Begins and ends Catholic prayer, tracing the cross on the body."
        ),
        Prayer(
            id: "prayer.our-father",
            title: "Our Father",
            category: .essentials,
            text: """
                Our Father, who art in heaven, hallowed be thy name; thy kingdom come, \
                thy will be done on earth as it is in heaven.

                Give us this day our daily bread, and forgive us our trespasses, as we \
                forgive those who trespass against us; and lead us not into \
                temptation, but deliver us from evil. Amen.
                """,
            note: "The prayer Jesus taught his disciples (Matthew 6:9–13; Luke 11:2–4). The Catechism calls it “the summary of the whole Gospel” (CCC 2761)."
        ),
        Prayer(
            id: "prayer.hail-mary",
            title: "Hail Mary",
            category: .essentials,
            text: """
                Hail Mary, full of grace, the Lord is with thee. Blessed art thou \
                among women, and blessed is the fruit of thy womb, Jesus.

                Holy Mary, Mother of God, pray for us sinners, now and at the hour of \
                our death. Amen.
                """,
            note: "Its first half is drawn from the greetings of the angel Gabriel and of Elizabeth (Luke 1:28, 42)."
        ),
        Prayer(
            id: "prayer.glory-be",
            title: "Glory Be",
            category: .essentials,
            text: """
                Glory be to the Father, and to the Son, and to the Holy Spirit, as it \
                was in the beginning, is now, and ever shall be, world without end. \
                Amen.
                """,
            note: "A doxology — a short hymn of praise to the Trinity."
        ),
        Prayer(
            id: "prayer.apostles-creed",
            title: "Apostles’ Creed",
            category: .essentials,
            text: """
                I believe in God, the Father almighty, Creator of heaven and earth; \
                and in Jesus Christ, his only Son, our Lord; who was conceived by the \
                Holy Spirit, born of the Virgin Mary, suffered under Pontius Pilate, \
                was crucified, died, and was buried. He descended into hell; on the \
                third day he rose again from the dead; he ascended into heaven, and \
                sits at the right hand of God the Father almighty; from thence he \
                shall come to judge the living and the dead.

                I believe in the Holy Spirit, the holy Catholic Church, the communion \
                of saints, the forgiveness of sins, the resurrection of the body, and \
                life everlasting. Amen.
                """,
            note: "The ancient baptismal symbol of the Church of Rome (CCC 194). It opens the Rosary."
        ),
        Prayer(
            id: "prayer.come-holy-spirit",
            title: "Come, Holy Spirit",
            category: .essentials,
            text: """
                Come, Holy Spirit, fill the hearts of your faithful and kindle in them \
                the fire of your love.

                V. Send forth your Spirit, and they shall be created.
                R. And you shall renew the face of the earth.

                Let us pray. O God, who by the light of the Holy Spirit did instruct \
                the hearts of the faithful, grant that by the same Holy Spirit we may \
                be truly wise and ever enjoy his consolations. Through Christ our \
                Lord. Amen.
                """,
            note: "A traditional prayer before study, decisions, and any work."
        ),
        Prayer(
            id: "prayer.memorare",
            title: "Memorare",
            category: .marian,
            text: """
                Remember, O most gracious Virgin Mary, that never was it known that \
                anyone who fled to thy protection, implored thy help, or sought thine \
                intercession was left unaided.

                Inspired by this confidence, I fly unto thee, O Virgin of virgins, my \
                Mother; to thee do I come, before thee I stand, sinful and sorrowful. \
                O Mother of the Word Incarnate, despise not my petitions, but in thy \
                mercy hear and answer me. Amen.
                """,
            note: "Long associated with St. Bernard of Clairvaux and popularized in the seventeenth century."
        ),
        Prayer(
            id: "prayer.hail-holy-queen",
            title: "Hail, Holy Queen",
            category: .marian,
            text: """
                Hail, holy Queen, Mother of mercy, our life, our sweetness, and our \
                hope. To thee do we cry, poor banished children of Eve; to thee do we \
                send up our sighs, mourning and weeping in this valley of tears.

                Turn then, most gracious advocate, thine eyes of mercy toward us; and \
                after this our exile, show unto us the blessed fruit of thy womb, \
                Jesus. O clement, O loving, O sweet Virgin Mary.

                V. Pray for us, O holy Mother of God.
                R. That we may be made worthy of the promises of Christ.
                """,
            note: "The Salve Regina, prayed at the end of the Rosary and at Night Prayer."
        ),
        Prayer(
            id: "prayer.angelus",
            title: "The Angelus",
            category: .marian,
            text: """
                V. The Angel of the Lord declared unto Mary.
                R. And she conceived of the Holy Spirit.
                Hail Mary, full of grace, the Lord is with thee. Blessed art thou \
                among women, and blessed is the fruit of thy womb, Jesus. Holy Mary, \
                Mother of God, pray for us sinners, now and at the hour of our \
                death. Amen.

                V. Behold the handmaid of the Lord.
                R. Be it done unto me according to thy word.
                Hail Mary, full of grace, the Lord is with thee. Blessed art thou \
                among women, and blessed is the fruit of thy womb, Jesus. Holy Mary, \
                Mother of God, pray for us sinners, now and at the hour of our \
                death. Amen.

                V. And the Word was made flesh.
                R. And dwelt among us.
                Hail Mary, full of grace, the Lord is with thee. Blessed art thou \
                among women, and blessed is the fruit of thy womb, Jesus. Holy Mary, \
                Mother of God, pray for us sinners, now and at the hour of our \
                death. Amen.

                V. Pray for us, O holy Mother of God.
                R. That we may be made worthy of the promises of Christ.

                Let us pray. Pour forth, we beseech thee, O Lord, thy grace into our \
                hearts; that we, to whom the Incarnation of Christ, thy Son, was made \
                known by the message of an angel, may by his Passion and Cross be \
                brought to the glory of his Resurrection. Through the same Christ our \
                Lord. Amen.
                """,
            note: "Traditionally prayed at 6 a.m., noon, and 6 p.m. Replaced by the Regina Caeli during the Easter season."
        ),
        Prayer(
            id: "prayer.regina-caeli",
            title: "Regina Caeli",
            category: .marian,
            text: """
                Queen of Heaven, rejoice, alleluia.
                For he whom you did merit to bear, alleluia,
                has risen, as he said, alleluia.
                Pray for us to God, alleluia.

                V. Rejoice and be glad, O Virgin Mary, alleluia.
                R. For the Lord has truly risen, alleluia.

                Let us pray. O God, who gave joy to the world through the resurrection \
                of your Son, our Lord Jesus Christ, grant, we beseech you, that \
                through the intercession of the Virgin Mary, his Mother, we may obtain \
                the joys of everlasting life. Through the same Christ our Lord. Amen.
                """,
            note: "Prayed in place of the Angelus from Easter Sunday through Pentecost."
        ),
        Prayer(
            id: "prayer.fatima",
            title: "Fatima Prayer",
            category: .marian,
            text: """
                O my Jesus, forgive us our sins, save us from the fires of hell; lead \
                all souls to heaven, especially those most in need of thy mercy. Amen.
                """,
            note: "Often added after the Glory Be at the end of each decade of the Rosary."
        ),
        Prayer(
            id: "prayer.morning-offering",
            title: "Morning Offering",
            category: .daily,
            text: """
                O Jesus, through the Immaculate Heart of Mary, I offer you my prayers, \
                works, joys, and sufferings of this day for all the intentions of your \
                Sacred Heart, in union with the Holy Sacrifice of the Mass throughout \
                the world, in reparation for my sins, for the intentions of all my \
                relatives and friends, and in particular for the intentions of the \
                Holy Father. Amen.
                """,
            note: "The traditional prayer of the Apostleship of Prayer, now the Pope’s Worldwide Prayer Network."
        ),
        Prayer(
            id: "prayer.guardian-angel",
            title: "Prayer to One’s Guardian Angel",
            category: .daily,
            text: """
                Angel of God, my guardian dear, to whom God’s love commits me here, \
                ever this day be at my side, to light and guard, to rule and guide. \
                Amen.
                """,
            note: "“Beside each believer stands an angel as protector and shepherd leading him to life” (CCC 336)."
        ),
        Prayer(
            id: "prayer.grace-before-meals",
            title: "Grace Before Meals",
            category: .daily,
            text: """
                Bless us, O Lord, and these thy gifts, which we are about to receive \
                from thy bounty, through Christ our Lord. Amen.
                """,
            note: nil
        ),
        Prayer(
            id: "prayer.grace-after-meals",
            title: "Grace After Meals",
            category: .daily,
            text: """
                We give thee thanks, almighty God, for all thy benefits, who livest \
                and reignest for ever and ever. Amen.
                """,
            note: nil
        ),
        Prayer(
            id: "prayer.anima-christi",
            title: "Anima Christi",
            category: .daily,
            text: """
                Soul of Christ, sanctify me.
                Body of Christ, save me.
                Blood of Christ, inebriate me.
                Water from the side of Christ, wash me.
                Passion of Christ, strengthen me.
                O good Jesus, hear me.
                Within thy wounds hide me.
                Permit me not to be separated from thee.
                From the wicked foe defend me.
                At the hour of my death call me,
                and bid me come to thee,
                that with thy saints I may praise thee
                for ever and ever. Amen.
                """,
            note: "A fourteenth-century prayer, often prayed after Communion. St. Ignatius placed it at the start of the Spiritual Exercises."
        ),
        Prayer(
            id: "prayer.st-michael",
            title: "Prayer to St. Michael",
            category: .daily,
            text: """
                St. Michael the Archangel, defend us in battle. Be our protection \
                against the wickedness and snares of the devil. May God rebuke him, we \
                humbly pray; and do thou, O Prince of the heavenly host, by the power \
                of God, cast into hell Satan and all the evil spirits who prowl about \
                the world seeking the ruin of souls. Amen.
                """,
            note: "Composed by Pope Leo XIII in the late nineteenth century."
        ),
        Prayer(
            id: "prayer.act-of-contrition",
            title: "Act of Contrition",
            category: .penitential,
            text: """
                O my God, I am heartily sorry for having offended thee, and I detest \
                all my sins because of thy just punishments, but most of all because \
                they offend thee, my God, who art all good and deserving of all my \
                love. I firmly resolve, with the help of thy grace, to sin no more and \
                to avoid the near occasion of sin. Amen.
                """,
            note: "Prayed in confession and at the end of the day. Any sincere words of sorrow are fitting."
        ),
        Prayer(
            id: "prayer.jesus-prayer",
            title: "The Jesus Prayer",
            category: .penitential,
            text: "Lord Jesus Christ, Son of God, have mercy on me, a sinner.",
            note: "An ancient prayer of the Eastern tradition, prayed slowly and repeatedly (CCC 2667–2668)."
        ),
        Prayer(
            id: "prayer.act-of-faith",
            title: "Act of Faith",
            category: .penitential,
            text: """
                O my God, I firmly believe that thou art one God in three divine \
                Persons, Father, Son, and Holy Spirit. I believe that thy divine Son \
                became man and died for our sins, and that he will come to judge the \
                living and the dead. I believe these and all the truths which the holy \
                Catholic Church teaches, because thou hast revealed them, who canst \
                neither deceive nor be deceived. Amen.
                """,
            note: nil
        ),
        Prayer(
            id: "prayer.act-of-hope",
            title: "Act of Hope",
            category: .penitential,
            text: """
                O my God, relying on thy infinite goodness and promises, I hope to \
                obtain pardon of my sins, the help of thy grace, and life everlasting, \
                through the merits of Jesus Christ, my Lord and Redeemer. Amen.
                """,
            note: nil
        ),
        Prayer(
            id: "prayer.act-of-love",
            title: "Act of Love",
            category: .penitential,
            text: """
                O my God, I love thee above all things, with my whole heart and soul, \
                because thou art all good and worthy of all love. I love my neighbor \
                as myself for the love of thee. I forgive all who have injured me, and \
                ask pardon of all whom I have injured. Amen.
                """,
            note: nil
        ),
        Prayer(
            id: "prayer.eternal-rest",
            title: "Eternal Rest",
            category: .forOthers,
            text: """
                Eternal rest grant unto them, O Lord, and let perpetual light shine \
                upon them. May they rest in peace. Amen.

                May their souls and the souls of all the faithful departed, through \
                the mercy of God, rest in peace. Amen.
                """,
            note: "For the faithful departed. November is traditionally the month of prayer for the dead."
        ),
        Prayer(
            id: "prayer.peace",
            title: "Prayer for Peace",
            category: .forOthers,
            text: """
                Lord, make me an instrument of your peace: where there is hatred, let \
                me sow love; where there is injury, pardon; where there is doubt, \
                faith; where there is despair, hope; where there is darkness, light; \
                where there is sadness, joy.

                O divine Master, grant that I may not so much seek to be consoled as \
                to console, to be understood as to understand, to be loved as to \
                love. For it is in giving that we receive, it is in pardoning that we \
                are pardoned, and it is in dying that we are born to eternal life. \
                Amen.
                """,
            note: "Traditionally attributed to St. Francis of Assisi, though first published in the early twentieth century."
        ),
        Prayer(
            id: "prayer.for-vocations",
            title: "For Priests and Vocations",
            category: .forOthers,
            text: """
                Lord Jesus, you told us that the harvest is abundant but the laborers \
                are few. Send laborers into your harvest. Bless the priests, deacons, \
                and religious who serve your Church, and give generous hearts to those \
                you are calling. Amen.
                """,
            note: "Based on Matthew 9:37–38."
        )
    ]

    /// Where to find liturgical texts Andemos does not reproduce.
    static let liturgicalTextsNote = """
        The Nicene Creed, the Liturgy of the Hours, and the texts of the Mass are \
        published by the bishops’ conferences in approved translations. Andemos links \
        to them rather than reproducing them.
        """
}

// MARK: - Rosary

nonisolated enum RosaryMysterySet: String, CaseIterable, Identifiable, Sendable {
    case joyful
    case luminous
    case sorrowful
    case glorious

    var id: String { rawValue }

    var title: String {
        switch self {
        case .joyful: String(localized: "Joyful Mysteries")
        case .luminous: String(localized: "Luminous Mysteries")
        case .sorrowful: String(localized: "Sorrowful Mysteries")
        case .glorious: String(localized: "Glorious Mysteries")
        }
    }

    /// The set's name alone, for the set picker chips.
    var shortTitle: String {
        switch self {
        case .joyful: String(localized: "Joyful", comment: "Rosary set picker chip: short name of the Joyful Mysteries.")
        case .luminous: String(localized: "Luminous", comment: "Rosary set picker chip: short name of the Luminous Mysteries.")
        case .sorrowful: String(localized: "Sorrowful", comment: "Rosary set picker chip: short name of the Sorrowful Mysteries.")
        case .glorious: String(localized: "Glorious", comment: "Rosary set picker chip: short name of the Glorious Mysteries.")
        }
    }

    /// The eyebrow above a decade's mystery, such as "The First Joyful Mystery".
    /// One whole string per set and decade so each language can order and
    /// agree the ordinal and adjective itself.
    func decadeTitle(_ decade: Int) -> String {
        switch (self, max(1, min(decade, 5))) {
        case (.joyful, 1): return String(localized: "The First Joyful Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.joyful, 2): return String(localized: "The Second Joyful Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.joyful, 3): return String(localized: "The Third Joyful Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.joyful, 4): return String(localized: "The Fourth Joyful Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.joyful, _): return String(localized: "The Fifth Joyful Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.luminous, 1): return String(localized: "The First Luminous Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.luminous, 2): return String(localized: "The Second Luminous Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.luminous, 3): return String(localized: "The Third Luminous Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.luminous, 4): return String(localized: "The Fourth Luminous Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.luminous, _): return String(localized: "The Fifth Luminous Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.sorrowful, 1): return String(localized: "The First Sorrowful Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.sorrowful, 2): return String(localized: "The Second Sorrowful Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.sorrowful, 3): return String(localized: "The Third Sorrowful Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.sorrowful, 4): return String(localized: "The Fourth Sorrowful Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.sorrowful, _): return String(localized: "The Fifth Sorrowful Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.glorious, 1): return String(localized: "The First Glorious Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.glorious, 2): return String(localized: "The Second Glorious Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.glorious, 3): return String(localized: "The Third Glorious Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.glorious, 4): return String(localized: "The Fourth Glorious Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        case (.glorious, _): return String(localized: "The Fifth Glorious Mystery", comment: "Rosary: eyebrow above the mystery announced before a decade.")
        }
    }

    /// The days John Paul II proposed in Rosarium Virginis Mariae 38.
    var traditionalDays: String {
        switch self {
        case .joyful: String(localized: "Monday and Saturday")
        case .luminous: String(localized: "Thursday")
        case .sorrowful: String(localized: "Tuesday and Friday")
        case .glorious: String(localized: "Wednesday and Sunday")
        }
    }

    var symbolName: String {
        switch self {
        case .joyful: "sun.max"
        case .luminous: "light.max"
        case .sorrowful: "cross"
        case .glorious: "crown"
        }
    }

    /// The set suggested for a weekday (1 = Sunday … 7 = Saturday).
    static func suggested(forWeekday weekday: Int) -> RosaryMysterySet {
        switch weekday {
        case 2, 7: .joyful
        case 5: .luminous
        case 3, 6: .sorrowful
        default: .glorious
        }
    }

    static func suggested(for date: Date, calendar: Calendar = .current) -> RosaryMysterySet {
        suggested(forWeekday: calendar.component(.weekday, from: date))
    }

    var mysteries: [RosaryMystery] {
        switch self {
        case .joyful:
            [
                RosaryMystery(title: "The Annunciation", scripture: "Luke 1:26–38", fruit: "Humility"),
                RosaryMystery(title: "The Visitation", scripture: "Luke 1:39–56", fruit: "Love of neighbor"),
                RosaryMystery(title: "The Nativity", scripture: "Luke 2:1–20", fruit: "Poverty of spirit"),
                RosaryMystery(title: "The Presentation in the Temple", scripture: "Luke 2:22–38", fruit: "Obedience"),
                RosaryMystery(title: "The Finding in the Temple", scripture: "Luke 2:41–52", fruit: "Joy in finding Jesus")
            ]
        case .luminous:
            [
                RosaryMystery(title: "The Baptism of the Lord", scripture: "Matthew 3:13–17", fruit: "Openness to the Holy Spirit"),
                RosaryMystery(title: "The Wedding at Cana", scripture: "John 2:1–11", fruit: "To Jesus through Mary"),
                RosaryMystery(title: "The Proclamation of the Kingdom", scripture: "Mark 1:14–15", fruit: "Repentance and trust in God"),
                RosaryMystery(title: "The Transfiguration", scripture: "Matthew 17:1–8", fruit: "Desire for holiness"),
                RosaryMystery(title: "The Institution of the Eucharist", scripture: "Luke 22:14–20", fruit: "Adoration")
            ]
        case .sorrowful:
            [
                RosaryMystery(title: "The Agony in the Garden", scripture: "Matthew 26:36–46", fruit: "Conformity to God’s will"),
                RosaryMystery(title: "The Scourging at the Pillar", scripture: "John 19:1", fruit: "Purity"),
                RosaryMystery(title: "The Crowning with Thorns", scripture: "Matthew 27:27–31", fruit: "Courage"),
                RosaryMystery(title: "The Carrying of the Cross", scripture: "Luke 23:26–32", fruit: "Patience"),
                RosaryMystery(title: "The Crucifixion", scripture: "Luke 23:33–46", fruit: "Perseverance")
            ]
        case .glorious:
            [
                RosaryMystery(title: "The Resurrection", scripture: "Luke 24:1–12", fruit: "Faith"),
                RosaryMystery(title: "The Ascension", scripture: "Acts 1:6–11", fruit: "Hope"),
                RosaryMystery(title: "The Descent of the Holy Spirit", scripture: "Acts 2:1–13", fruit: "Love of God"),
                RosaryMystery(title: "The Assumption of Mary", scripture: "Revelation 12:1", fruit: "Grace of a happy death"),
                RosaryMystery(title: "The Coronation of Mary", scripture: "Revelation 12:1", fruit: "Trust in Mary’s intercession")
            ]
        }
    }
}

nonisolated struct RosaryMystery: Identifiable, Hashable, Sendable {
    let title: String
    let scripture: String
    /// The fruit tradition associates with this mystery. Traditional, not doctrinal.
    let fruit: String

    var id: String { title }
}

/// One step of a prayed Rosary, for the guided bead counter.
nonisolated struct RosaryStep: Identifiable, Hashable, Sendable {
    enum Kind: String, Sendable {
        case creed, ourFather, hailMary, gloryBe, fatima, mystery, hailHolyQueen, signOfTheCross
    }

    let index: Int
    let kind: Kind
    /// Which decade this belongs to, 1–5, or nil for the opening and closing.
    let decade: Int?
    /// Position of a Hail Mary within its group, 1-based.
    let beadNumber: Int?
    let title: String
    let prayerID: String?

    var id: Int { index }
}

nonisolated enum RosaryGuide {

    /// The full sequence for one set of mysteries.
    ///
    /// Opening: Sign of the Cross, Creed, Our Father, three Hail Marys (for faith,
    /// hope, and charity), Glory Be. Then five decades: announce the mystery, Our
    /// Father, ten Hail Marys, Glory Be, Fatima Prayer. Closing: Hail, Holy Queen,
    /// Sign of the Cross.
    static func steps(for set: RosaryMysterySet) -> [RosaryStep] {
        var steps: [RosaryStep] = []

        func add(_ kind: RosaryStep.Kind, _ title: String, decade: Int? = nil, bead: Int? = nil, prayer: String?) {
            steps.append(RosaryStep(index: steps.count, kind: kind, decade: decade, beadNumber: bead, title: title, prayerID: prayer))
        }

        // The names of the prayers only, in the reader's language; the
        // prayers' texts come from `PrayerLibrary` and are never changed here.
        let signOfTheCross = String(localized: "Sign of the Cross", comment: "Rosary step: the name of the prayer.")
        let ourFather = String(localized: "Our Father", comment: "Rosary step: the name of the prayer.")
        let hailMary = String(localized: "Hail Mary", comment: "Rosary step: the name of the prayer.")
        let gloryBe = String(localized: "Glory Be", comment: "Rosary step: the name of the prayer (the doxology).")

        add(.signOfTheCross, signOfTheCross, prayer: "prayer.sign-of-the-cross")
        add(.creed, String(localized: "Apostles’ Creed", comment: "Rosary step: the name of the prayer."), prayer: "prayer.apostles-creed")
        add(.ourFather, ourFather, prayer: "prayer.our-father")
        let openingHailMarys = [
            String(localized: "Hail Mary — for an increase of faith", comment: "Rosary step: the first of the three opening Hail Marys and its intention."),
            String(localized: "Hail Mary — for an increase of hope", comment: "Rosary step: the second of the three opening Hail Marys and its intention."),
            String(localized: "Hail Mary — for an increase of charity", comment: "Rosary step: the third of the three opening Hail Marys and its intention.")
        ]
        for (bead, title) in openingHailMarys.enumerated() {
            add(.hailMary, title, bead: bead + 1, prayer: "prayer.hail-mary")
        }
        add(.gloryBe, gloryBe, prayer: "prayer.glory-be")

        for (offset, mystery) in set.mysteries.enumerated() {
            let decade = offset + 1
            add(.mystery, mystery.title, decade: decade, prayer: nil)
            add(.ourFather, ourFather, decade: decade, prayer: "prayer.our-father")
            for bead in 1...10 {
                add(.hailMary, hailMary, decade: decade, bead: bead, prayer: "prayer.hail-mary")
            }
            add(.gloryBe, gloryBe, decade: decade, prayer: "prayer.glory-be")
            add(.fatima, String(localized: "Fatima Prayer", comment: "Rosary step: the name of the prayer said after each decade (“O my Jesus”)."), decade: decade, prayer: "prayer.fatima")
        }

        add(.hailHolyQueen, String(localized: "Hail, Holy Queen", comment: "Rosary step: the name of the prayer (Salve Regina)."), prayer: "prayer.hail-holy-queen")
        add(.signOfTheCross, signOfTheCross, prayer: "prayer.sign-of-the-cross")
        return steps
    }

    static let introduction = """
        The Rosary is a Gospel prayer: through it the Christian people sit at the \
        school of Mary and are led to contemplate the beauty of the face of Christ. \
        It is prayed slowly, letting each mystery shape the decade that follows.
        """

    static let introductionCitation = "Rosarium Virginis Mariae 1, 18–20 · CCC 971, 2708"
}

// MARK: - Examen and Lectio Divina

nonisolated enum GuidedPrayer: String, CaseIterable, Identifiable, Sendable {
    case examen
    case lectio
    case sacredHeartNovena

    var id: String { rawValue }

    var title: String {
        switch self {
        case .examen: String(localized: "The Daily Examen")
        case .lectio: String(localized: "Lectio Divina")
        case .sacredHeartNovena: String(localized: "Novena to the Sacred Heart")
        }
    }

    var subtitle: String {
        switch self {
        case .examen: String(localized: "Five movements for reviewing the day with God")
        case .lectio: String(localized: "Four movements for praying with Scripture")
        case .sacredHeartNovena: String(localized: "Nine days of trusting prayer for one intention")
        }
    }

    var introduction: String {
        switch self {
        case .examen:
            """
            St. Ignatius of Loyola taught a brief prayer of review at the end of \
            each day, so that we notice where God has been at work and where we \
            have turned away. It takes ten or fifteen minutes and needs nothing \
            but attention.
            """
        case .lectio:
            """
            “Ignorance of the Scriptures is ignorance of Christ.” Lectio divina is \
            the Church’s ancient way of reading Scripture prayerfully, so that the \
            Word read becomes the Word prayed. Today’s passage is below.
            """
        case .sacredHeartNovena:
            """
            A novena is a prayer made on nine days in a row, as the Apostles and \
            Mary prayed for nine days before Pentecost. This one was prayed every \
            day by St. Padre Pio for everyone who asked his prayers. Bring one \
            intention to it each day.
            """
        }
    }

    var citation: String {
        switch self {
        case .examen: "Spiritual Exercises 43 · CCC 1454"
        case .lectio: "Dei Verbum 25 · CCC 1177, 2708"
        case .sacredHeartNovena: "Matthew 7:7 · John 16:23 · Matthew 24:35 · CCC 2669"
        }
    }

    var symbolName: String {
        switch self {
        case .examen: "moon.stars"
        case .lectio: "text.book.closed"
        case .sacredHeartNovena: "heart"
        }
    }

    /// Steps of Lectio Divina where the passage is shown with the step, so
    /// it can be read and re-read without leaving the prayer.
    var passageStepIndices: Set<Int> {
        self == .lectio ? [1, 2] : []
    }

    /// The full text of a prayer from the library, so every step can be
    /// prayed aloud without looking anything up.
    private static func text(_ id: String) -> String {
        PrayerLibrary.prayer(id: id)?.text ?? ""
    }

    /// One petition of the novena, with its three prayers written out.
    private static func novenaPetition(_ number: String, words: String, request: String) -> StudySection {
        StudySection(title: "\(number) petition", paragraphs: [
            "O my Jesus, you have said: “\(words)” \(request) (Name your intention.)",
            "Our Father",
            text("prayer.our-father"),
            "Hail Mary",
            text("prayer.hail-mary"),
            "Glory Be",
            text("prayer.glory-be"),
            "Sacred Heart of Jesus, I place all my trust in you."
        ])
    }

    var steps: [StudySection] {
        switch self {
        case .examen:
            // St. Ignatius's five points, in his order (Spiritual Exercises
            // 43): thanksgiving, light, review, sorrow, and resolve.
            [
                StudySection(title: "Give thanks", paragraphs: [
                    "Make the Sign of the Cross. You are in God’s presence, and he is glad you came.",
                    "Thank him for the gifts of this day — people, moments, small mercies — one by one."
                ]),
                StudySection(title: "Ask for light", paragraphs: [
                    "Ask the Holy Spirit to help you see the day as God sees it, truthfully and without fear:",
                    Self.text("prayer.come-holy-spirit")
                ]),
                StudySection(title: "Review the day", paragraphs: [
                    "Walk through the day from waking until now, hour by hour: your thoughts, then your words, then what you did and left undone.",
                    "Where was God at work? Where did you turn toward him, and where away? Notice, without judging yourself harshly."
                ]),
                StudySection(title: "Ask forgiveness", paragraphs: [
                    "Tell God simply what you are sorry for. He is a Father who runs to meet his child (Luke 15:20). You may pray:",
                    Self.text("prayer.act-of-contrition")
                ]),
                StudySection(title: "Resolve with his grace", paragraphs: [
                    "Choose one small thing to do differently tomorrow, and ask for the grace to do it. End with the Our Father:",
                    Self.text("prayer.our-father")
                ])
            ]
        case .lectio:
            [
                StudySection(title: "Prepare", paragraphs: [
                    "Find a quiet place. Make the Sign of the Cross and ask the Holy Spirit to open your heart to the Word:",
                    Self.text("prayer.come-holy-spirit")
                ]),
                StudySection(title: "Lectio — read", paragraphs: ["Read the passage slowly, perhaps aloud, twice. Notice a word or phrase that catches your attention."]),
                StudySection(title: "Meditatio — reflect", paragraphs: ["Read it once more. Turn that word over. Why did it stand out? What is it touching in your life today?"]),
                StudySection(title: "Oratio — respond", paragraphs: ["Speak to God about what you have noticed: thanksgiving, contrition, a request, or simply honesty."]),
                StudySection(title: "Contemplatio — rest", paragraphs: [
                    "Let words fall away. Rest in God’s presence, as one rests beside a friend. When you are ready, close with the Glory Be:",
                    Self.text("prayer.glory-be")
                ])
            ]
        case .sacredHeartNovena:
            [
                StudySection(title: "Begin", paragraphs: [
                    "Make the Sign of the Cross:",
                    Self.text("prayer.sign-of-the-cross"),
                    "Hold your intention in your heart. Pray the novena once a day for nine days."
                ]),
                Self.novenaPetition("First", words: "Truly I say to you, ask and it will be given you, seek and you will find, knock and it will be opened to you.", request: "Behold, I knock, I seek, and I ask for the grace of…"),
                Self.novenaPetition("Second", words: "Truly I say to you, if you ask anything of the Father in my name, he will give it to you.", request: "Behold, in your name, I ask the Father for the grace of…"),
                Self.novenaPetition("Third", words: "Truly I say to you, heaven and earth will pass away, but my words will not pass away.", request: "Encouraged by your infallible words, I now ask for the grace of…"),
                StudySection(title: "Closing prayer", paragraphs: [
                    "O Sacred Heart of Jesus, for whom it is impossible not to have compassion on the afflicted, have pity on us miserable sinners, and grant us the grace which we ask of you, through the Sorrowful and Immaculate Heart of Mary, your tender Mother and ours.",
                    "Hail, Holy Queen",
                    Self.text("prayer.hail-holy-queen"),
                    "St. Joseph, foster father of Jesus, pray for us."
                ])
            ]
        }
    }
}
