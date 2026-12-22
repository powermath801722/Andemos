//
//  StudyNotes.swift
//  Andemos
//
//  Charter Principle 4 — Catholic teaching is reviewed.
//
//  Study notes are a distinct kind of content from `FormationItem`. They are
//  readable study aids drafted from cited primary sources, and they are always
//  shown with their review status. They can never be presented as the Church's
//  own teaching until a qualified reviewer has approved them: the reader is sent
//  to the cited paragraphs for that.
//

import Foundation

/// The review status shared by every bundled study-note library.
nonisolated enum StudyNotes {

    /// Every bundled study note starts here. Changing this to `.published`
    /// requires a named reviewer and a review date (see `reviewer`).
    static let reviewState: ReviewState = .underReview

    /// Who reviewed the notes, once someone has.
    static let reviewer: String? = nil
    static let reviewedAt: Date? = nil

    /// Whether the notes may be attributed to the Church as teaching.
    ///
    /// Belt and braces, mirroring `FormationItem.isPresentable`: the state alone
    /// is not trusted without a reviewer and a date.
    static var mayBePresentedAsTeaching: Bool {
        reviewState.mayBePresentedAsTeaching
            && reviewer?.isEmpty == false
            && reviewedAt != nil
    }

    /// Shown at the top of every study screen.
    /// Still honest about the review status, in one short sentence.
    static let disclosure = """
        A study guide based on the sources below, not yet reviewed. For the \
        Church’s own words, open the sources.
        """

    static let statusTitle = "Study guide"
}

/// A primary source a reader can open.
///
/// Only stable index pages and documents whose addresses are long established
/// are linked. A citation without a reliable address carries no URL rather than
/// a guessed one.
nonisolated struct StudySource: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let detail: String
    let url: URL?

    static let dailyReadings = StudySource(
        id: "source.readings",
        title: "Daily Mass readings",
        detail: "Today’s readings, published each day by the USCCB.",
        url: URL(string: "https://bible.usccb.org/daily-bible-reading")
    )

    static let catechism = StudySource(
        id: "source.ccc",
        title: "Catechism of the Catholic Church",
        detail: "Second edition. Paragraph numbers are cited as “CCC”.",
        url: URL(string: "https://www.vatican.va/archive/ENG0015/_INDEX.HTM")
    )

    static let canonLaw = StudySource(
        id: "source.cic",
        title: "Code of Canon Law (1983)",
        detail: "Canons are cited as “CIC c.”.",
        url: URL(string: "https://www.vatican.va/archive/cod-iuris-canonici/cic_index_en.html")
    )

    static let bible = StudySource(
        id: "source.bible",
        title: "New American Bible, Revised Edition",
        detail: "Scripture as published by the USCCB.",
        url: URL(string: "https://bible.usccb.org/bible")
    )

    static let summa = StudySource(
        id: "source.summa",
        title: "Summa Theologiae — St. Thomas Aquinas",
        detail: "Cited by part and question, for example “ST II-II q.47”.",
        url: URL(string: "https://www.newadvent.org/summa/")
    )

    static let socialCompendium = StudySource(
        id: "source.compendium",
        title: "Compendium of the Social Doctrine of the Church",
        detail: "Pontifical Council for Justice and Peace, 2004.",
        url: URL(string: "https://www.vatican.va/roman_curia/pontifical_councils/justpeace/documents/rc_pc_justpeace_doc_20060526_compendio-dott-soc_en.html")
    )

    static let deusCaritasEst = StudySource(
        id: "source.dce",
        title: "Deus Caritas Est — Benedict XVI",
        detail: "Encyclical on Christian love, 2005.",
        url: URL(string: "https://www.vatican.va/content/benedict-xvi/en/encyclicals/documents/hf_ben-xvi_enc_20051225_deus-caritas-est.html")
    )

    static let caritasInVeritate = StudySource(
        id: "source.civ",
        title: "Caritas in Veritate — Benedict XVI",
        detail: "Encyclical on integral human development, 2009.",
        url: URL(string: "https://www.vatican.va/content/benedict-xvi/en/encyclicals/documents/hf_ben-xvi_enc_20090629_caritas-in-veritate.html")
    )

    static let laudatoSi = StudySource(
        id: "source.ls",
        title: "Laudato Si’ — Francis",
        detail: "Encyclical on care for our common home, 2015.",
        url: URL(string: "https://www.vatican.va/content/francesco/en/encyclicals/documents/papa-francesco_20150524_enciclica-laudato-si.html")
    )

    static let fratelliTutti = StudySource(
        id: "source.ft",
        title: "Fratelli Tutti — Francis",
        detail: "Encyclical on fraternity and social friendship, 2020.",
        url: URL(string: "https://www.vatican.va/content/francesco/en/encyclicals/documents/papa-francesco_20201003_enciclica-fratelli-tutti.html")
    )

    static let adGentes = StudySource(
        id: "source.ag",
        title: "Ad Gentes — Second Vatican Council",
        detail: "Decree on the mission activity of the Church, 1965.",
        url: URL(string: "https://www.vatican.va/archive/hist_councils/ii_vatican_council/documents/vat-ii_decree_19651207_ad-gentes_en.html")
    )

    static let evangeliiNuntiandi = StudySource(
        id: "source.en",
        title: "Evangelii Nuntiandi — Paul VI",
        detail: "Apostolic exhortation on evangelization in the modern world, 1975.",
        url: URL(string: "https://www.vatican.va/content/paul-vi/en/apost_exhortations/documents/hf_p-vi_exh_19751208_evangelii-nuntiandi.html")
    )

    static let redemptorisMissio = StudySource(
        id: "source.rm",
        title: "Redemptoris Missio — John Paul II",
        detail: "Encyclical on the permanent validity of the missionary mandate, 1990.",
        url: URL(string: "https://www.vatican.va/content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_07121990_redemptoris-missio.html")
    )

    static let evangeliiGaudium = StudySource(
        id: "source.eg",
        title: "Evangelii Gaudium — Francis",
        detail: "Apostolic exhortation on the proclamation of the Gospel today, 2013.",
        url: URL(string: "https://www.vatican.va/content/francesco/en/apost_exhortations/documents/papa-francesco_esortazione-ap_20131124_evangelii-gaudium.html")
    )

    static let deiVerbum = StudySource(
        id: "source.dv",
        title: "Dei Verbum — Second Vatican Council",
        detail: "Dogmatic constitution on divine revelation, 1965.",
        url: URL(string: "https://www.vatican.va/archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19651118_dei-verbum_en.html")
    )

    static let sacrosanctumConcilium = StudySource(
        id: "source.sc",
        title: "Sacrosanctum Concilium — Second Vatican Council",
        detail: "Constitution on the sacred liturgy, 1963.",
        url: URL(string: "https://www.vatican.va/archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19631204_sacrosanctum-concilium_en.html")
    )

    static let rosariumVirginisMariae = StudySource(
        id: "source.rvm",
        title: "Rosarium Virginis Mariae — John Paul II",
        detail: "Apostolic letter on the Rosary, 2002.",
        url: URL(string: "https://www.vatican.va/content/john-paul-ii/en/apost_letters/2002/documents/hf_jp-ii_apl_20021016_rosarium-virginis-mariae.html")
    )
}

/// A question-and-answer card for self-review.
///
/// Nothing is scored or stored. The card exists so a reader can test their own
/// understanding, which is a study habit, not a measure of faith.
nonisolated struct StudyCard: Identifiable, Hashable, Sendable {
    let question: String
    let answer: String
    let citation: String

    var id: String { question }
}

/// A passage of Scripture with a one-line orientation.
nonisolated struct ScripturePassage: Identifiable, Hashable, Sendable {
    let reference: String
    let title: String
    let note: String

    var id: String { reference }
}

/// A short, sourced paragraph block used across the study screens.
nonisolated struct StudySection: Identifiable, Hashable, Sendable {
    let title: String
    let paragraphs: [String]
    var bullets: [String] = []
    var citation: String?

    var id: String { title }
}
