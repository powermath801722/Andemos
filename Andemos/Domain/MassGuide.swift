//
//  MassGuide.swift
//  Andemos
//
//  The Mass, part by part: what is said, in Latin and in English; where the
//  words come from in Scripture; what they mean, in the Church's own teaching;
//  what the Fathers said of them; and the other ways the Church's tradition
//  has read them — each labelled for what it is.
//
//  COPYRIGHT. The official English of the Mass (ICEL, 2010) is copyrighted
//  and is not reproduced. Andemos gives instead:
//  • the Latin of the Order of Mass, the Church's own text, most of it
//    unchanged for well over a thousand years;
//  • a plain translation made for Andemos, to help the reader understand — in
//    the older English of the public-domain hand missals where one exists
//    (the Gloria, the Creed, the Sanctus, the Agnus Dei);
//  • Scripture in the Douay-Rheims (public domain);
//  • the Fathers in the Ante-Nicene and Nicene and Post-Nicene Fathers
//    (public domain, 1885–1900), with a link to each text;
//  • the Catechism and the General Instruction cited by paragraph, with a
//    link to the Vatican's text;
//  • a link to the official English, for following along at Mass.
//

import Foundation

// MARK: - Model

nonisolated enum MassSection: String, CaseIterable, Identifiable, Sendable {
    case introductoryRites, liturgyOfTheWord, liturgyOfTheEucharist, communionRite, concludingRites

    var id: String { rawValue }

    /// 1 to 5, in the order of the Mass.
    var number: Int { (Self.allCases.firstIndex(of: self) ?? 0) + 1 }

    var title: String {
        switch self {
        case .introductoryRites: String(localized: "The Introductory Rites")
        case .liturgyOfTheWord: String(localized: "The Liturgy of the Word")
        case .liturgyOfTheEucharist: String(localized: "The Liturgy of the Eucharist")
        case .communionRite: String(localized: "The Communion Rite")
        case .concludingRites: String(localized: "The Concluding Rites")
        }
    }

    var summary: String {
        switch self {
        case .introductoryRites:
            String(localized: "The people gathered become one assembly, ready to hear God's word and to celebrate the Eucharist worthily (GIRM 46).")
        case .liturgyOfTheWord:
            String(localized: "God speaks to his people, and Christ himself is present in his word; the people make it their own by silence, song, faith, and prayer (GIRM 55).")
        case .liturgyOfTheEucharist:
            String(localized: "Christ's sacrifice on the Cross is made present: bread and wine are brought, the great prayer of thanksgiving is said, and they become his Body and Blood (CCC 1350–1355).")
        case .communionRite:
            String(localized: "The faithful, prepared by the Lord's Prayer, the peace, and the breaking of the Bread, receive the Lord's Body and Blood (GIRM 80).")
        case .concludingRites:
            String(localized: "A blessing, and a sending: the Mass ends so that the mission can begin.")
        }
    }

    var symbolName: String {
        switch self {
        case .introductoryRites: "door.left.hand.open"
        case .liturgyOfTheWord: "book"
        case .liturgyOfTheEucharist: "cup.and.saucer"
        case .communionRite: "hands.and.sparkles"
        case .concludingRites: "figure.walk"
        }
    }
}

/// Who says a line.
nonisolated enum MassSpeaker: String, Sendable {
    case priest, deacon, reader, people, all

    var title: String {
        switch self {
        case .priest: String(localized: "Priest")
        case .deacon: String(localized: "Deacon or priest")
        case .reader: String(localized: "Reader")
        case .people: String(localized: "People")
        case .all: String(localized: "All")
        }
    }
}

/// One line of the Mass, in Latin and in a translation made for Andemos.
nonisolated struct MassLine: Hashable, Sendable {
    let speaker: MassSpeaker
    let latin: String
    let english: String
}

/// A passage of Scripture the words come from, in the Douay-Rheims.
nonisolated struct MassScripture: Hashable, Sendable {
    let reference: String
    let text: String
}

/// A Father or early witness on this part of the Mass.
nonisolated struct MassWitness: Hashable, Sendable {
    let author: String
    let work: String
    let quotation: String
    let urlString: String?

    var url: URL? { urlString.flatMap(URL.init(string:)) }
}

/// One way of reading a part of the Mass, labelled for what it is.
nonisolated struct MassInterpretation: Hashable, Sendable {
    enum Kind: String, Sendable {
        /// What the Church teaches, from the Catechism and the Missal.
        case teaching
        /// How the rite came to be.
        case history
        /// The symbolic readings of the medieval commentators: devout and
        /// ancient, but not doctrine.
        case symbolic
        /// A custom of the faithful.
        case custom

        var title: String {
            switch self {
            case .teaching: String(localized: "The Church teaches")
            case .history: String(localized: "History")
            case .symbolic: String(localized: "A traditional symbolic reading")
            case .custom: String(localized: "A custom")
            }
        }

        var symbolName: String {
            switch self {
            case .teaching: "building.columns"
            case .history: "clock.arrow.circlepath"
            case .symbolic: "sparkles"
            case .custom: "person.2"
            }
        }
    }

    let kind: Kind
    let text: String
    var attribution: String? = nil
}

nonisolated struct MassPart: Identifiable, Hashable, Sendable {
    let id: String
    let section: MassSection
    let title: String
    let latinTitle: String
    /// What happens, in a sentence or two.
    let summary: String
    /// Standing, sitting, kneeling — the usual practice in the United States.
    var posture: String? = nil
    var lines: [MassLine] = []
    var scripture: [MassScripture] = []
    /// What it means, in the Church's teaching, in plain words.
    let meaning: String
    /// e.g. "CCC 1348"
    var catechism: String? = nil
    /// e.g. "GIRM 50"
    var girm: String? = nil
    var witnesses: [MassWitness] = []
    var interpretations: [MassInterpretation] = []
    /// Pages for reading further — the full prayer, or earlier translations.
    var links: [MassStudyLink] = []
    /// Where the Latin isn't the 1570 text: e.g. new in 1970.
    var note: String? = nil
}

// MARK: - The guide

nonisolated enum MassGuide {
    static func parts(in section: MassSection) -> [MassPart] { all.filter { $0.section == section } }

    static func part(id: String) -> MassPart? { all.first { $0.id == id } }

    static func search(_ query: String) -> [MassPart] {
        let needle = SaintIndex.fold(query.trimmingCharacters(in: .whitespacesAndNewlines))
        guard !needle.isEmpty else { return all }
        return all.filter { part in
            SaintIndex.fold(([part.title, part.latinTitle, part.summary, part.meaning]
                             + part.lines.flatMap { [$0.latin, $0.english] }).joined(separator: " ")).contains(needle)
        }
    }

    // Links.
    static let officialEnglish = URL(string: "https://www.usccb.org/prayer-and-worship/the-mass/order-of-mass")
    static let catechism = StudyLayers.catechismURL
    static let girm = PrimarySources.source(id: "found.girm")?.url

    static let translationNote = "The English beside the Latin is a plain translation made for Andemos, to help you understand — not the official English said at Mass. To follow along at Mass, use your parish's missal or the official text from your bishops."

    static let sources = [
        "Latin: the Order of Mass of the Roman Missal (Missale Romanum)",
        "Scripture: \(PrayerLibrary.Edition.douay)",
        "The Fathers: Ante-Nicene Fathers and Nicene and Post-Nicene Fathers (1885–1900), via New Advent",
        "Teaching: the Catechism of the Catholic Church and the General Instruction of the Roman Missal, cited by paragraph",
        "Symbolic readings: summarized by Andemos from William Durandus, Rationale Divinorum Officiorum (1286), and Amalarius of Metz, Liber Officialis (c. 823)"
    ]

    // New Advent, for the Fathers.
    static func fathers(_ page: String) -> String { "https://www.newadvent.org/fathers/\(page).htm" }
    static let justinFirstApology = fathers("0126")
    static let didache = fathers("0714")
    static let ignatiusSmyrnaeans = fathers("0109")
    static let cyrilMystagogy5 = fathers("310123")
    static let cyprianLetter62 = fathers("050662")
    static let ambroseOnTheMysteries = fathers("3405")
}

// MARK: - Further study

/// A page to read the whole text, or to compare translations.
nonisolated struct MassStudyLink: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    let detail: String
    let urlString: String

    var url: URL? { URL(string: urlString) }
}

nonisolated extension MassGuide {
    static let usccbOrderOfMass = MassStudyLink(
        id: "usccb", title: "Order of Mass — USCCB",
        detail: "The bishops' outline of the Mass, with the official English of each part",
        urlString: "https://www.usccb.org/prayer-and-worship/the-mass/order-of-mass")
    static let universalis = MassStudyLink(
        id: "universalis", title: "Order of Mass — Universalis",
        detail: "Latin and the official English side by side",
        urlString: "https://universalis.com/static/mass/orderofmass.htm")
    static let orderOfMassThird = MassStudyLink(
        id: "rm3", title: "Order of Mass (Roman Missal, 3rd edition, 2011)",
        detail: "Felix Just, S.J. — the current texts, with notes",
        urlString: "https://catholic-resources.org/ChurchDocs/Mass-RM3.htm")
    static let orderOfMassFirst = MassStudyLink(
        id: "rm1", title: "Order of Mass (1973 translation)",
        detail: "The earlier English, to compare how the translation changed",
        urlString: "https://catholic-resources.org/ChurchDocs/Mass-RM1.htm")
    static let eucharisticPrayers = MassStudyLink(
        id: "ep", title: "The Eucharistic Prayers — an overview",
        detail: "Every Eucharistic Prayer of the Roman Rite, and when each is used",
        urlString: "https://catholic-resources.org/ChurchDocs/EP.htm")
    static let eucharisticPrayersOneToFour = MassStudyLink(
        id: "rm3-ep1-4", title: "Eucharistic Prayers I–IV (2011)",
        detail: "The Roman Canon and the three prayers added in 1968",
        urlString: "https://catholic-resources.org/ChurchDocs/RM3-EP1-4.htm")
    static let eucharisticPrayersOneToFourEarlier = MassStudyLink(
        id: "ep1-4", title: "Eucharistic Prayers I–IV (1973 translation)",
        detail: "The earlier English, for comparison",
        urlString: "https://catholic-resources.org/ChurchDocs/EP1-4.htm")
    static let reconciliation = MassStudyLink(
        id: "rm3-epr", title: "Eucharistic Prayers for Reconciliation I–II (2011)",
        detail: "Written for the Holy Year of 1975",
        urlString: "https://catholic-resources.org/ChurchDocs/RM3-EPR1-2.htm")
    static let reconciliationEarlier = MassStudyLink(
        id: "epr", title: "Eucharistic Prayers for Reconciliation I–II (1975)",
        detail: "The first English edition",
        urlString: "https://catholic-resources.org/ChurchDocs/EPR1-2.htm")
    static let variousNeeds = MassStudyLink(
        id: "rm3-epv", title: "Eucharistic Prayers for Various Needs I–IV (2011)",
        detail: "For the Church, for the way to unity, for Jesus our way, for those in need",
        urlString: "https://catholic-resources.org/ChurchDocs/RM3-EPV1-4.htm")
    static let variousNeedsEarlier = MassStudyLink(
        id: "epv", title: "Eucharistic Prayers for Various Needs I–IV (earlier English)",
        detail: "The earlier translation, for comparison",
        urlString: "https://catholic-resources.org/ChurchDocs/EPV1-4.htm")

    static let furtherStudy: [MassStudyLink] = [
        usccbOrderOfMass, universalis, orderOfMassThird, orderOfMassFirst, eucharisticPrayers,
        eucharisticPrayersOneToFour, eucharisticPrayersOneToFourEarlier, reconciliation,
        reconciliationEarlier, variousNeeds, variousNeedsEarlier
    ]

    /// The Eucharistic Prayer pages, shown with each of its parts.
    static let eucharisticPrayerLinks = [eucharisticPrayers, eucharisticPrayersOneToFour, reconciliation, variousNeeds]
}
