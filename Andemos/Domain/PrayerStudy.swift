//
//  PrayerStudy.swift
//  Andemos
//
//  Study notes for Formation 01 (Prayer). See `StudyNotes`.
//
//  The prayer texts themselves, the Rosary, and the guided prayers live in
//  `PrayerLibrary.swift`; this file holds what the Church teaches *about* prayer
//  and the daily rhythm a reader can borrow.
//

import Foundation

/// One moment in a traditional daily rhythm of prayer.
nonisolated struct PrayerRhythm: Identifiable, Hashable, Sendable {
    let time: String
    let title: String
    let detail: String
    let symbolName: String
    /// The hour this moment begins, 0–23, or nil if it has no fixed time.
    let startHour: Int?
    /// The hour it ends (exclusive). May be smaller than `startHour` to wrap midnight.
    let endHour: Int?
    /// A prayer in `PrayerLibrary` to open from this moment.
    let prayerID: String?
    /// A guided prayer to open from this moment.
    let guide: GuidedPrayer?

    var id: String { time }

    /// Whether this moment covers the given hour of the day.
    func isCurrent(hour: Int) -> Bool {
        guard let startHour, let endHour else { return false }
        if startHour <= endHour {
            return (startHour..<endHour).contains(hour)
        }
        // Wraps past midnight, for example 21:00–05:00.
        return hour >= startHour || hour < endHour
    }
}

nonisolated enum PrayerStudy {

    static let introduction = [
        "“For me, prayer is a surge of the heart; it is a simple look turned toward heaven, it is a cry of recognition and of love, embracing both trial and joy.” So St. Thérèse of Lisieux, whom the Catechism quotes to open its treatment of prayer. St. John Damascene’s classic definition is shorter: prayer is the raising of one’s mind and heart to God, or the requesting of good things from God.",
        "Prayer begins not with us but with God. “If you knew the gift of God!” Jesus said to the woman at the well. The wonder of prayer is revealed beside the well where we come seeking water: there, Christ comes to meet every human being. He thirsts that we may thirst for him.",
        "Prayer is a covenant relationship and a communion. It is the life of the new heart, and it ought to animate us at every moment — yet we forget him who is our life and our all. That is why the Church proposes rhythms of prayer: morning and evening, grace at meals, the Liturgy of the Hours, and Sunday, centered on the Eucharist."
    ]

    static let introductionCitation = "CCC 2558–2565, 2697–2699"

    static let forms: [StudySection] = [
        StudySection(title: "Blessing and adoration", paragraphs: ["Blessing is the response of the heart to God’s gifts: because God blesses, we bless him in return. Adoration is the first attitude of the creature before the Creator — the humble acknowledgment that he is God."], citation: "CCC 2626–2628"),
        StudySection(title: "Petition", paragraphs: ["By asking, we express our relationship with God: we are creatures, sinners, and children. The first movement of petition is asking forgiveness; then we ask for the coming of the Kingdom and for what we need to welcome it."], citation: "CCC 2629–2633"),
        StudySection(title: "Intercession", paragraphs: ["Intercession is a prayer of petition that leads us to pray as Jesus did — for others, including enemies. It is characteristic of a heart attuned to God’s mercy."], citation: "CCC 2634–2636"),
        StudySection(title: "Thanksgiving", paragraphs: ["Thanksgiving characterizes the prayer of the Church which, in celebrating the Eucharist, reveals and becomes more fully what she is. Every event and need can become an offering of thanksgiving."], citation: "CCC 2637–2638"),
        StudySection(title: "Praise", paragraphs: ["Praise is the form of prayer which recognizes most immediately that God is God. It lauds God for his own sake and gives him glory, quite beyond what he does, simply because he is."], citation: "CCC 2639–2643")
    ]

    static let expressions: [StudySection] = [
        StudySection(title: "Vocal prayer", paragraphs: ["Words, spoken or interior, which give body to the prayer of the heart. The Our Father is the model. Even vocal prayer becomes interior when we are aware of the One to whom we speak."], citation: "CCC 2700–2704"),
        StudySection(title: "Meditation", paragraphs: ["A quest of the mind seeking to understand the why and how of the Christian life. Scripture, the liturgical texts, the writings of the spiritual fathers, and the great book of creation all help. Meditation engages thought, imagination, emotion, and desire."], citation: "CCC 2705–2708"),
        StudySection(title: "Contemplative prayer", paragraphs: ["“A close sharing between friends; taking time frequently to be alone with him who we know loves us,” in St. Teresa of Avila’s words. Contemplation is a gaze of faith fixed on Jesus, a silent love."], citation: "CCC 2709–2719")
    ]

    static let battle: StudySection = StudySection(
        title: "The battle of prayer",
        paragraphs: [
            "Prayer is both a gift of grace and a determined response on our part. It always presupposes effort. The common difficulties are distraction and dryness. Distraction reveals what we are attached to; the remedy is to turn back to God humbly, again and again. Dryness belongs to contemplative prayer when the heart is separated from God and has no taste for thoughts, memories, and feelings — it is the moment of sheer faith.",
            "The greatest temptation is lack of faith, and then acedia — a form of depression due to lax ascetical practice. The answer is humble, trusting perseverance."
        ],
        citation: "CCC 2725–2745"
    )

    /// A traditional shape for a day of prayer. A suggestion, not a rule.
    static let rhythm: [PrayerRhythm] = [
        PrayerRhythm(
            time: "On waking",
            title: "Morning Offering",
            detail: "Give the whole day to God before it begins.",
            symbolName: "sunrise",
            startHour: 5, endHour: 11,
            prayerID: "prayer.morning-offering", guide: nil
        ),
        PrayerRhythm(
            time: "Midway through your day",
            title: "The Angelus",
            detail: "Pause in the middle of work to recall the Incarnation.",
            symbolName: "sun.max",
            startHour: 11, endHour: 14,
            prayerID: "prayer.angelus", guide: nil
        ),
        PrayerRhythm(
            time: "At meals",
            title: "Grace before meals",
            detail: "Receive food as a gift, even in a busy place.",
            symbolName: "fork.knife",
            startHour: nil, endHour: nil,
            prayerID: "prayer.grace-before-meals", guide: nil
        ),
        PrayerRhythm(
            time: "Later in the day",
            title: "Lectio Divina",
            detail: "Fifteen minutes with a short passage of Scripture.",
            symbolName: "text.book.closed",
            startHour: 14, endHour: 18,
            prayerID: nil, guide: .lectio
        ),
        PrayerRhythm(
            time: "As your day winds down",
            title: "The Daily Examen",
            detail: "Review the day with gratitude and honesty.",
            symbolName: "moon.stars",
            startHour: 18, endHour: 22,
            prayerID: nil, guide: .examen
        ),
        PrayerRhythm(
            time: "Before sleep",
            title: "Act of Contrition",
            detail: "Hand the day back to God and rest in his mercy.",
            symbolName: "bed.double",
            startHour: 22, endHour: 5,
            prayerID: "prayer.act-of-contrition", guide: nil
        )
    ]

    static let rhythmNote = """
        The Liturgy of the Hours is the Church’s own daily rhythm, sanctifying \
        the whole course of day and night. This simpler pattern borrows its shape.
        """

    static let rhythmCitation = "CCC 1174–1178, 2698"

    static let practices: [SuggestedPractice] = [
        SuggestedPractice(title: "Morning Offering", detail: "Before checking your phone", category: .prayer),
        SuggestedPractice(title: "Evening Examen", detail: "Ten minutes reviewing the day with God", category: .prayer),
        SuggestedPractice(title: "A decade of the Rosary", detail: "One mystery, prayed slowly", category: .prayer),
        SuggestedPractice(title: "The Angelus at noon", detail: "A pause in the middle of work", category: .prayer)
    ]

    static let cards: [StudyCard] = [
        StudyCard(question: "What is St. John Damascene’s definition of prayer?", answer: "The raising of one’s mind and heart to God, or the requesting of good things from God.", citation: "CCC 2559"),
        StudyCard(question: "Name the five forms of prayer.", answer: "Blessing and adoration, petition, intercession, thanksgiving, and praise.", citation: "CCC 2626–2643"),
        StudyCard(question: "Name the three expressions of prayer.", answer: "Vocal prayer, meditation, and contemplative prayer.", citation: "CCC 2700–2719"),
        StudyCard(question: "What are the two common difficulties in prayer?", answer: "Distraction and dryness.", citation: "CCC 2729–2731"),
        StudyCard(question: "Who called the Lord’s Prayer “the summary of the whole Gospel”?", answer: "Tertullian, whom the Catechism quotes.", citation: "CCC 2761"),
        StudyCard(question: "How does St. Teresa of Avila describe contemplative prayer?", answer: "“A close sharing between friends; taking time frequently to be alone with him who we know loves us.”", citation: "CCC 2709"),
        StudyCard(question: "What is the Liturgy of the Hours?", answer: "The public prayer of the Church, by which the whole course of day and night is made holy.", citation: "CCC 1174")
    ]

    static let sources: [StudySource] = [.catechism, .bible, .sacrosanctumConcilium, .rosariumVirginisMariae]
}
