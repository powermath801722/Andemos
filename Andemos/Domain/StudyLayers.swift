//
//  StudyLayers.swift
//  Andemos
//
//  Layers of depth for each Catechism topic, opened by plan:
//
//  • Free — The essentials: the topic itself (`CatechismTopic`).
//  • Andemos Plus — Read with the Church: key terms, the Fathers on the
//    passage, the councils and popes behind the teaching, and what the
//    Church does and doesn't teach.
//  • Andemos Plus — Deep study: the four senses of Scripture
//    (CCC 115–119), St. Thomas's Summa, the Doctors, the history and the
//    liturgy, how the teaching developed, prompts, and a reading list.
//  • Andemos Family — Faith at home: a story and a question for children,
//    a deeper why for teens, and a conversation guide for parents.
//  • Andemos Education — The classroom: objectives, comprehension checks with
//    answer keys, a unit test, and a certificate made on the device.
//  • Parishes, dioceses, and archdioceses — Leading others: facilitator
//    notes, a discussion plan, catechist preparation, and a formation
//    pathway whose progress stays on the device.
//
//  Study depth is not access to grace. Prayer and the guides to the sacraments stay free
//  (`MembershipPolicy.neverGated`), and so does the essentials layer of every
//  topic, whatever it is about.
//
//  Every layer is a study note awaiting review by a priest or theologian
//  (CCC 85; `StudyNotes`). Quotations are word for word from the linked
//  source; everything else is a paraphrase with its citation. A layer that is
//  not yet written says so ("Being prepared"); nothing is filled in to look
//  complete.
//

import Foundation

// MARK: - Layers and plans

/// One layer of depth, and the plan that opens it.
nonisolated enum StudyLayerKind: String, CaseIterable, Identifiable, Sendable {
    case essentials
    case readWithTheChurch
    case deepStudy
    case faithAtHome
    case classroom
    case leadingOthers

    var id: String { rawValue }

    var title: String {
        switch self {
        case .essentials: String(localized: "The essentials")
        case .readWithTheChurch: String(localized: "Read with the Church")
        case .deepStudy: String(localized: "Deep study")
        case .faithAtHome: String(localized: "Faith at home")
        case .classroom: String(localized: "The classroom")
        case .leadingOthers: String(localized: "Leading others")
        }
    }

    /// What the layer holds, in one line.
    var summary: String {
        switch self {
        case .essentials:
            String(localized: "The summary, the Catechism, Scripture, a question, and a practice")
        case .readWithTheChurch:
            String(localized: "Key terms, the Fathers, the councils and popes, and what the Church does and doesn’t teach")
        case .deepStudy:
            String(localized: "The four senses of Scripture, the Summa, the Doctors, history, and how the teaching developed")
        case .faithAtHome:
            String(localized: "A story for children, a deeper why for teens, and a guide for parents")
        case .classroom:
            String(localized: "Objectives, comprehension checks with answers, a unit test, and a certificate")
        case .leadingOthers:
            String(localized: "Facilitator notes, a discussion plan, catechist preparation, and a pathway")
        }
    }

    var symbol: String {
        switch self {
        case .essentials: "book.closed"
        case .readWithTheChurch: "text.book.closed"
        case .deepStudy: "books.vertical"
        case .faithAtHome: "house"
        case .classroom: "studentdesk"
        case .leadingOthers: "person.3"
        }
    }

    /// The first plan that opens the layer, for "Included with …".
    var firstTier: MembershipTier {
        switch self {
        case .essentials: .free
        case .readWithTheChurch: .plus
        case .deepStudy: .plus
        case .faithAtHome: .family
        case .classroom: .education
        case .leadingOthers: .parish
        }
    }

    /// Who the layer is included with, in words.
    var includedWith: String {
        switch self {
        case .essentials: String(localized: "Free for everyone")
        case .readWithTheChurch: String(localized: "Included with Andemos Plus")
        case .deepStudy: String(localized: "Included with Andemos Plus")
        case .faithAtHome: String(localized: "Included with Andemos Family")
        case .classroom: String(localized: "Included with Andemos Education")
        case .leadingOthers: String(localized: "Included with Andemos for Parishes, Dioceses, and Archdioceses")
        }
    }

    /// Whether a plan opens this layer. Follows the libraries the plans
    /// already open (`includesPlus`, `includes(_:)` for courses).
    func isIncluded(in tier: MembershipTier) -> Bool {
        switch self {
        case .essentials: true
        case .readWithTheChurch: tier.includesPlus
        case .deepStudy: tier.includesPlus
        case .faithAtHome: tier.includesFamily
        // As with the classroom units: Education, and a diocese's schools.
        case .classroom: [.education, .diocese, .archdiocese].contains(tier)
        // As with the parish groups: Parishes, and a diocese's parishes.
        case .leadingOthers: [.parish, .diocese, .archdiocese].contains(tier)
        }
    }

    /// The layers above the essentials, which a topic may or may not have yet.
    static let deeper: [StudyLayerKind] = [.readWithTheChurch, .deepStudy, .faithAtHome, .classroom, .leadingOthers]
}

// MARK: - The pieces of a layer

/// A text a reader can open: a Father, a council, a pope, a Doctor, or a
/// book on a reading list.
nonisolated struct StudyReference: Hashable, Sendable {
    /// Who and what, e.g. "St. Cyril of Jerusalem, Catechetical Lecture 6".
    let title: String
    /// What it says, in Andemos's words.
    let note: String
    /// Words quoted from it, checked word for word against `url`.
    var quotation: String? = nil
    /// A locator `CitationLabel` opens, e.g. "ST I q.2 a.3" or "CCC 36".
    var citation: String? = nil
    /// The text itself.
    var url: URL? = nil
}

/// A word the topic depends on, explained.
nonisolated struct KeyTerm: Hashable, Sendable {
    let term: String
    let meaning: String
    let citation: String
}

/// A common misunderstanding, and what the Church actually teaches.
nonisolated struct Misreading: Hashable, Sendable {
    /// What people sometimes think the Church teaches.
    let claim: String
    /// What she teaches instead.
    let teaching: String
    let citation: String
}

/// The four senses of Scripture (CCC 115–119).
nonisolated enum ScriptureSense: String, CaseIterable, Sendable {
    case literal, allegorical, moral, anagogical

    var title: String {
        switch self {
        case .literal: String(localized: "Literal")
        case .allegorical: String(localized: "Allegorical")
        case .moral: String(localized: "Moral")
        case .anagogical: String(localized: "Anagogical")
        }
    }

    /// What the sense asks of a passage (CCC 116–117).
    var question: String {
        switch self {
        case .literal: String(localized: "What the words say and the events were")
        case .allegorical: String(localized: "How it points to Christ")
        case .moral: String(localized: "How it teaches us to act")
        case .anagogical: String(localized: "How it points to heaven")
        }
    }
}

nonisolated struct SenseReading: Hashable, Sendable {
    let sense: ScriptureSense
    let text: String
    let citation: String
}

/// The stages of a teaching's development.
nonisolated enum DevelopmentStage: String, CaseIterable, Sendable {
    case scripture, fathers, councils, catechism

    var title: String {
        switch self {
        case .scripture: String(localized: "Scripture")
        case .fathers: String(localized: "The Fathers")
        case .councils: String(localized: "Councils and popes")
        case .catechism: String(localized: "The Catechism")
        }
    }
}

nonisolated struct DevelopmentStep: Hashable, Sendable {
    let stage: DevelopmentStage
    let text: String
    /// A locator `CitationLabel` opens, when there is one.
    var citation: String? = nil
    /// The text itself, when the step names a document.
    var url: URL? = nil
}

/// A question with its answer, checkable against the cited paragraphs.
nonisolated struct ComprehensionCheck: Hashable, Sendable {
    let question: String
    let answer: String
    let citation: String
}

/// A multiple-choice question for the unit test.
nonisolated struct TestQuestion: Hashable, Sendable {
    let question: String
    let choices: [String]
    /// The index of the right choice in `choices`.
    let answer: Int
    let citation: String

    var correctChoice: String { choices[answer] }
}

/// One step of a small-group meeting.
nonisolated struct DiscussionStep: Hashable, Sendable {
    let minutes: Int
    let title: String
    let detail: String
}

// MARK: - The layers

nonisolated struct ReadWithTheChurchLayer: Hashable, Sendable {
    let terms: [KeyTerm]
    let fathers: [StudyReference]
    /// The councils, popes, and documents behind the teaching.
    let documents: [StudyReference]
    let misreadings: [Misreading]
}

nonisolated struct DeepStudyLayer: Hashable, Sendable {
    /// The topic's passage, read in the four senses.
    let senses: [SenseReading]
    let summa: [StudyReference]
    let doctors: [StudyReference]
    /// The historical and liturgical setting.
    let context: [String]
    let development: [DevelopmentStep]
    let essayPrompts: [String]
    let journalPrompts: [String]
    let readingList: [StudyReference]
}

nonisolated struct FaithAtHomeLayer: Hashable, Sendable {
    /// The topic's passage retold simply, for children.
    let childStory: [String]
    let childQuestion: String
    let teenWhy: [String]
    let parentGuide: [String]
}

nonisolated struct ClassroomLayer: Hashable, Sendable {
    let objectives: [String]
    let checks: [ComprehensionCheck]
    /// The topic's questions in its unit's test.
    let test: [TestQuestion]
}

nonisolated struct LeadingOthersLayer: Hashable, Sendable {
    let facilitatorNotes: [String]
    /// The questions for the discussion; the plan around them is
    /// `StudyLayers.discussionPlan(for:)`.
    let discussionQuestions: [String]
    let catechistPreparation: [String]
}

/// Every layer a topic has. A nil layer is being prepared.
nonisolated struct TopicStudyLayers: Hashable, Sendable {
    let topicID: String
    var readWithTheChurch: ReadWithTheChurchLayer? = nil
    var deepStudy: DeepStudyLayer? = nil
    var faithAtHome: FaithAtHomeLayer? = nil
    var classroom: ClassroomLayer? = nil
    var leadingOthers: LeadingOthersLayer? = nil

    func has(_ kind: StudyLayerKind) -> Bool {
        switch kind {
        case .essentials: true
        case .readWithTheChurch: readWithTheChurch != nil
        case .deepStudy: deepStudy != nil
        case .faithAtHome: faithAtHome != nil
        case .classroom: classroom != nil
        case .leadingOthers: leadingOthers != nil
        }
    }
}

// MARK: - Index

nonisolated enum StudyLayers {

    /// Every topic with layers written so far: The Profession of Faith.
    static let all: [TopicStudyLayers] = creedPartOne + creedPartTwo

    static func layers(for topicID: String) -> TopicStudyLayers {
        all.first { $0.topicID == topicID } ?? TopicStudyLayers(topicID: topicID)
    }

    static func has(_ kind: StudyLayerKind, for topic: CatechismTopic) -> Bool {
        layers(for: topic.id).has(kind)
    }

    /// The parts whose topics have every layer written.
    static var completeParts: [CatechismPart] {
        CatechismPart.allCases.filter { part in
            CatechismStudy.topics(in: part).allSatisfy { topic in
                StudyLayerKind.deeper.allSatisfy { has($0, for: topic) }
            }
        }
    }

    /// The unit test for a part: each topic's questions, in order.
    static func unitTest(for part: CatechismPart) -> [(topic: CatechismTopic, question: TestQuestion)] {
        CatechismStudy.topics(in: part).flatMap { topic in
            (layers(for: topic.id).classroom?.test ?? []).map { (topic, $0) }
        }
    }

    /// Topics with written layers whose Catechism paragraphs overlap a
    /// range such as "CCC 422–682", so a course session can go deeper.
    static func topicsWithLayers(overlapping catechism: String) -> [CatechismTopic] {
        let wanted = paragraphRanges(in: catechism)
        guard !wanted.isEmpty else { return [] }
        return CatechismStudy.all.filter { topic in
            let layers = layers(for: topic.id)
            guard StudyLayerKind.deeper.contains(where: layers.has) else { return false }
            return paragraphRanges(in: topic.catechism).contains { range in
                wanted.contains { $0.overlaps(range) }
            }
        }
    }

    /// The ranges in a citation like "CCC 2012–2016, 825".
    static func paragraphRanges(in citation: String) -> [ClosedRange<Int>] {
        guard citation.hasPrefix("CCC ") else { return [] }
        return citation.dropFirst(4).split(separator: ",").compactMap { piece in
            let ends = piece.split(whereSeparator: { $0 == "–" || $0 == "-" })
                .compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
            guard let first = ends.first else { return nil }
            let last = ends.count > 1 ? ends[1] : first
            return first <= last ? first...last : nil
        }
    }

    /// A small-group meeting of about an hour, built around a topic's
    /// questions: open in prayer, read, discuss, and close with the practice.
    static func discussionPlan(for topic: CatechismTopic) -> [DiscussionStep] {
        [
            DiscussionStep(minutes: 5, title: String(localized: "Open in prayer"),
                           detail: String(localized: "Begin with the Sign of the Cross. Read \(topic.scripture) aloud, slowly, and keep a minute of silence.")),
            DiscussionStep(minutes: 15, title: String(localized: "Read the Catechism together"),
                           detail: String(localized: "Read \(topic.catechism) aloud, a paragraph each. Ask what stood out, without discussing yet.")),
            DiscussionStep(minutes: 30, title: String(localized: "Discuss"),
                           detail: String(localized: "Take the questions below in order. Let everyone speak once before anyone speaks twice.")),
            DiscussionStep(minutes: 10, title: String(localized: "Close with the practice"),
                           detail: String(localized: "Name this week’s practice — \(topic.practice.title.lowercased()) — and end with the Our Father."))
        ]
    }

    /// How a layer is labeled while no one has reviewed it.
    static let reviewNote = """
        A study note awaiting review by a priest or theologian. The Church’s \
        own texts, linked on each line, have the last word (CCC 85).
        """
}
