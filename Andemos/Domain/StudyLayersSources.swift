//
//  StudyLayersSources.swift
//  Andemos
//
//  The addresses the study layers link to, and the small builders the
//  content files use. Only long-established hosts: the Holy See
//  (vatican.va), New Advent's Fathers and Summa, and the Catena Aurea of
//  St. Thomas as published by ecatholic2000.com (the Oxford translation
//  edited by John Henry Newman). Each address was opened and checked.
//

import Foundation

nonisolated extension StudyLayers {

    // MARK: Addresses

    /// A text of the Fathers at New Advent, e.g. "310106" for Cyril's
    /// sixth Catechetical Lecture.
    static func fathers(_ page: String) -> URL? {
        URL(string: "https://www.newadvent.org/fathers/\(page).htm")
    }

    /// A question of the Summa at New Advent, e.g. "1002" for I q.2.
    static func summa(_ page: String) -> URL? {
        URL(string: "https://www.newadvent.org/summa/\(page).htm")
    }

    /// A chapter of St. Thomas's Catena Aurea on the Gospels.
    static func catena(_ page: Int) -> URL? {
        URL(string: "https://www.ecatholic2000.com/catena/untitled-\(page).shtml")
    }

    /// A page on the Holy See's site, from the path after vatican.va.
    static func vatican(_ path: String) -> URL? {
        URL(string: "https://www.vatican.va/\(path)")
    }

    /// St. Cyril of Jerusalem's Catechetical Lectures, which take the Creed
    /// article by article (c. 350).
    static func cyril(_ lecture: Int) -> URL? { fathers("3101\(String(format: "%02d", lecture))") }

    /// The Catena Aurea's chapter pages.
    enum Catena {
        static let matthew28 = 35
        static let mark15 = 55
        static let luke1 = 62
        static let luke2 = 63
        static let luke24 = 85
        static let john19 = 107
        static let john20 = 108
    }

    // MARK: Documents used more than once

    static let nicaea = fathers("3801")
    static let constantinople = fathers("3808")
    static let ephesus = fathers("3810")
    static let chalcedon = fathers("3811")
    static let lateranIV = URL(string: "https://www.newadvent.org/cathen/09018a.htm")
    static let trent = URL(string: "https://www.newadvent.org/cathen/15030c.htm")
    static let vaticanI = vatican("archive/hist_councils/i-vatican-council/index.htm")
    static let deiVerbum = vatican("archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19651118_dei-verbum_en.html")
    static let lumenGentium = vatican("archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19641121_lumen-gentium_en.html")
    static let gaudiumEtSpes = vatican("archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19651207_gaudium-et-spes_en.html")
    static let nostraAetate = vatican("archive/hist_councils/ii_vatican_council/documents/vat-ii_decl_19651028_nostra-aetate_en.html")
    static let credoOfThePeopleOfGod = vatican("content/paul-vi/en/motu_proprio/documents/hf_p-vi_motu-proprio_19680630_credo.html")
    static let catechismURL = vatican("archive/ENG0015/_INDEX.HTM")

    // MARK: Builders

    static func ref(_ title: String, _ note: String, quote: String? = nil, cite: String? = nil, _ url: URL? = nil) -> StudyReference {
        StudyReference(title: title, note: note, quotation: quote, citation: cite, url: url)
    }

    static func term(_ term: String, _ meaning: String, _ citation: String) -> KeyTerm {
        KeyTerm(term: term, meaning: meaning, citation: citation)
    }

    static func misreading(_ claim: String, _ teaching: String, _ citation: String) -> Misreading {
        Misreading(claim: claim, teaching: teaching, citation: citation)
    }

    static func senses(
        literal: (String, String), allegorical: (String, String),
        moral: (String, String), anagogical: (String, String)
    ) -> [SenseReading] {
        [
            SenseReading(sense: .literal, text: literal.0, citation: literal.1),
            SenseReading(sense: .allegorical, text: allegorical.0, citation: allegorical.1),
            SenseReading(sense: .moral, text: moral.0, citation: moral.1),
            SenseReading(sense: .anagogical, text: anagogical.0, citation: anagogical.1)
        ]
    }

    static func step(_ stage: DevelopmentStage, _ text: String, cite: String? = nil, _ url: URL? = nil) -> DevelopmentStep {
        DevelopmentStep(stage: stage, text: text, citation: cite, url: url)
    }

    static func check(_ question: String, _ answer: String, _ citation: String) -> ComprehensionCheck {
        ComprehensionCheck(question: question, answer: answer, citation: citation)
    }

    /// A test question: the right choice is placed at `position` among the
    /// wrong ones, so the answer isn't always in the same place.
    static func test(_ question: String, right: String, wrong: [String], at position: Int, _ citation: String) -> TestQuestion {
        var choices = wrong
        let index = min(max(position, 0), choices.count)
        choices.insert(right, at: index)
        return TestQuestion(question: question, choices: choices, answer: index, citation: citation)
    }
}
