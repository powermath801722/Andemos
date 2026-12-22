//
//  LiturgicalColorGuide.swift
//  Andemos
//
//  The colors of the liturgical year as the Church names them: the six of the
//  General Instruction of the Roman Missal (GIRM 346), with gold and silver as
//  the festive vestments the U.S. bishops permit on solemn days — not a
//  seventh color. What each signifies, when it is worn, and why a given day
//  wears it.
//
//  Study notes (Charter 4): shown with `StudyNotes.disclosure` until reviewed.
//

import Foundation

/// One of the colors the Roman Missal assigns to the liturgy.
nonisolated struct LiturgicalColorNote: Identifiable, Sendable {
    let color: LiturgicalColor
    /// The name as the Missal gives it, e.g. "Violet or purple".
    let name: String
    /// What the color signifies.
    let signifies: String
    /// When the Church wears it.
    let worn: [String]
    /// Why those days, in a sentence or two.
    let why: String
    /// The tone of the color in a few words, e.g. "Penance and expectation".
    let tone: String
    /// What the Church's own tradition says the color means, quoted word for
    /// word from a public-domain source — never written for the app.
    let tradition: LiturgicalColorQuotation

    var id: LiturgicalColor { color }
}

/// A quotation, exactly as published, with where it comes from.
nonisolated struct LiturgicalColorQuotation: Sendable {
    /// Verbatim, in the source's own spelling. Not translated.
    let text: String
    let citation: String
    /// A vetted page with the full text, where there is one.
    var urlString: String? = nil

    var url: URL? { urlString.flatMap(URL.init(string:)) }

    /// The Catholic Encyclopedia (1910), "Liturgical Colours" (Joseph Braun,
    /// S.J.), section "Symbolism". Public domain.
    static func catholicEncyclopedia(_ text: String) -> LiturgicalColorQuotation {
        LiturgicalColorQuotation(
            text: text,
            citation: "The Catholic Encyclopedia (1910), “Liturgical Colours”",
            urlString: "https://www.newadvent.org/cathen/04134a.htm"
        )
    }
}

nonisolated enum LiturgicalColorGuide {

    /// The six colors of GIRM 346, in the order the year meets them.
    static let colors: [LiturgicalColorNote] = [
        LiturgicalColorNote(
            color: .violet,
            name: String(localized: "Violet or purple"),
            signifies: String(localized: "The weeks of getting ready — Advent before Christmas, Lent before Easter."),
            worn: [
                String(localized: "Advent"),
                String(localized: "Lent, from Ash Wednesday"),
                String(localized: "Holy Saturday’s Liturgy of the Hours, before the Easter Vigil"),
                String(localized: "May be worn at Masses for the dead")
            ],
            why: String(localized: "Violet is the color of a people waiting — for Christ’s coming at Christmas and at the end of time in Advent, and for the Resurrection in Lent. It asks for conversion without despair."),
            tone: String(localized: "Penance and expectation"),
            tradition: .catholicEncyclopedia("violet, the gloomy cast of the mortified, denotes affliction and melancholy")
        ),
        LiturgicalColorNote(
            color: .rose,
            name: String(localized: "Rose"),
            signifies: String(localized: "Two Sundays of joy halfway through Advent and Lent."),
            worn: [
                String(localized: "Gaudete Sunday, the Third Sunday of Advent"),
                String(localized: "Laetare Sunday, the Fourth Sunday of Lent")
            ],
            why: String(localized: "Both Sundays take their names from the first word of the Entrance Antiphon — “Rejoice!” Violet lightens toward white: the feast is close enough to glimpse. Where rose vestments aren’t customary, violet is worn."),
            tone: String(localized: "Restrained joy"),
            tradition: LiturgicalColorQuotation(text: "Rejoice in the Lord always; again, I say, rejoice.", citation: "Philippians 4:4 (Douay-Rheims) — the Entrance Antiphon of Gaudete Sunday")
        ),
        LiturgicalColorNote(
            color: .white,
            name: String(localized: "White"),
            signifies: String(localized: "Christmas, Easter, and the feasts of Our Lord, Our Lady, and most saints."),
            worn: [
                String(localized: "Christmas Time and Easter Time"),
                String(localized: "Feasts of the Lord other than those of his Passion"),
                String(localized: "The Blessed Virgin Mary, the angels, and saints who were not martyrs"),
                String(localized: "All Saints; the Nativity of Saint John the Baptist; Saint John the Evangelist; the Chair of Saint Peter; the Conversion of Saint Paul"),
                String(localized: "Holy Thursday’s Mass of the Lord’s Supper, and the Easter Vigil")
            ],
            why: String(localized: "White is the color of the Transfiguration and the empty tomb, of the baptismal garment, and of “a great multitude dressed in white robes” (Revelation 7:9). It marks days that celebrate Christ’s glory and the holiness it gives to his friends."),
            tone: String(localized: "Light, purity, and glory"),
            tradition: .catholicEncyclopedia("white, the symbol of light, typifies innocence and purity, joy and glory")
        ),
        LiturgicalColorNote(
            color: .red,
            name: String(localized: "Red"),
            signifies: String(localized: "Palm Sunday, Good Friday, Pentecost, and the days of the martyrs."),
            worn: [
                String(localized: "Palm Sunday and Good Friday"),
                String(localized: "Pentecost"),
                String(localized: "The Exaltation of the Holy Cross"),
                String(localized: "The Apostles and Evangelists — except Saint John — and the martyrs"),
                String(localized: "Masses of the Holy Spirit and for Confirmation")
            ],
            why: String(localized: "Red holds two mysteries at once: the blood Christ shed and that his witnesses shed after him, and the tongues of fire at Pentecost. A martyr’s feast is red because the Church honors the life given; the Apostles are red because all but John died for the faith."),
            tone: String(localized: "Fire and blood"),
            tradition: .catholicEncyclopedia("red, the language of fire and blood, indicates burning charity and the martyrs' generous sacrifice")
        ),
        LiturgicalColorNote(
            color: .green,
            name: String(localized: "Green"),
            signifies: String(localized: "The ordinary Sundays and weekdays of the year."),
            worn: [
                String(localized: "Ordinary Time — the weeks after the Baptism of the Lord, and after Pentecost")
            ],
            why: String(localized: "“Ordinary” comes from the ordinal numbers by which these weeks are counted, not from “plain.” Green is the color of growing things: the long season in which the Church follows Christ’s public life week by week and grows in him."),
            tone: String(localized: "Hope and growth"),
            tradition: .catholicEncyclopedia("green, the hue of plants and trees, bespeaks the hope of life eternal")
        ),
        LiturgicalColorNote(
            color: .black,
            name: String(localized: "Black"),
            signifies: String(localized: "Funerals and Masses for the dead, in some places."),
            worn: [
                String(localized: "May be worn at Masses for the dead"),
                String(localized: "All Souls, November 2 — in the United States, violet, white, or black")
            ],
            why: String(localized: "Black honors grief; it is never the last word. The Church prays for the dead in the hope of the Resurrection, which is why white and violet are also permitted at funerals and on All Souls."),
            tone: String(localized: "Mourning, in hope"),
            tradition: .catholicEncyclopedia("black, the universal emblem of mourning, signifies the sorrow of death and the sombreness of the tomb")
        )
    ]

    /// Gold and silver are vestments, not colors of their own.
    static let festiveVestments = String(localized: """
        On more solemn days, the Missal allows festive, more precious vestments even \
        when they are not the color of the day. In the United States, gold or silver \
        may be worn on solemn occasions — in place of white, red, or green, but never \
        in place of violet or black.
        """)

    /// The question everyone asks.
    static let aboutBlue = String(localized: """
        Blue is not a liturgical color of the Roman Rite. Feasts of the Blessed Virgin \
        Mary are kept in white. A historical privilege allows a sky-blue vestment for the \
        Immaculate Conception in Spain and some places once under the Spanish crown, but \
        nowhere else.
        """)

    /// How a saint's day gets its color.
    static let saintsRules: [String] = [
        String(localized: "Martyrs are celebrated in red, the color of the life they gave."),
        String(localized: "Saints who were not martyrs — virgins, pastors, doctors, religious, holy men and women — are celebrated in white."),
        String(localized: "The Apostles and Evangelists are red, except Saint John, who did not die a martyr and is kept in white."),
        String(localized: "A memorial yields to its season’s weekday on days of greater rank: in Lent, a saint’s memorial is only commemorated, and the color stays violet."),
        String(localized: "When no celebration is kept, the day takes the color of its season.")
    ]

    static func note(for color: LiturgicalColor) -> LiturgicalColorNote? {
        // Gold is a festive vestment that stands in for white.
        colors.first { $0.color == (color == .gold ? .white : color) }
    }

    /// The Missal's name for a color, e.g. "Violet or purple".
    static func name(of color: LiturgicalColor) -> String {
        color == .gold ? String(localized: "Gold — a festive vestment in place of white") : (note(for: color)?.name ?? color.title)
    }

    /// Why a day wears its color, in one or two sentences.
    static func reason(for day: LiturgicalDay) -> String {
        let celebration = day.primaryCelebration
        let title = celebration?.title ?? day.title
        if let celebration, celebration.color == day.color, day.color != seasonColor(day.season) {
            switch day.color {
            case .red:
                return String(localized: "\(title) is kept in red — the color the Church gives to martyrs, the Apostles, the Holy Spirit, and the Lord’s Passion.")
            case .white, .gold:
                return String(localized: "\(title) is kept in white — the color of feasts of the Lord, of the Blessed Virgin Mary, the angels, and saints who were not martyrs.")
            case .black:
                return String(localized: "\(title) is kept in mourning and in hope. Black is permitted; violet or white may also be worn.")
            case .violet:
                return String(localized: "\(title) is kept in violet, the color of penance and preparation.")
            case .rose:
                return String(localized: "\(title) is kept in rose: the penitential season pauses to rejoice.")
            case .green:
                return String(localized: "\(title) is kept in green.")
            }
        }
        switch day.season {
        case .advent where day.color == .rose, .lent where day.color == .rose:
            return String(localized: "Rose today: the Church rejoices midway through the season, with the feast in sight.")
        case .advent:
            return String(localized: "Violet, for Advent: waiting and preparing for the Lord’s coming.")
        case .christmas:
            return String(localized: "White, for Christmas Time: the light of the Word made flesh.")
        case .ordinaryTime:
            return String(localized: "Green, for Ordinary Time: hope and growth through the counted weeks of the year.")
        case .lent:
            return String(localized: "Violet, for Lent: penance, prayer, and almsgiving on the way to Easter.")
        case .paschalTriduum:
            return String(localized: "\(title): each day of the Triduum has its own color — white for the Lord’s Supper, red for the Passion, and white again at the Vigil.")
        case .easter:
            return String(localized: "White, for Easter Time: the fifty days of the Resurrection.")
        }
    }

    private static func seasonColor(_ season: LiturgicalSeason) -> LiturgicalColor {
        switch season {
        case .advent, .lent: .violet
        case .christmas, .easter, .paschalTriduum: .white
        case .ordinaryTime: .green
        }
    }

    static let sources: [StudySource] = [.generalInstruction, .sacrosanctumConcilium]
}

extension StudySource {
    /// The General Instruction of the Roman Missal; the colors are at 346.
    nonisolated static let generalInstruction = StudySource(
        id: "source.girm",
        title: "General Instruction of the Roman Missal",
        detail: "Paragraph 346, on the colors of sacred vestments",
        url: URL(string: "https://www.vatican.va/roman_curia/congregations/ccdds/documents/rc_con_ccdds_doc_20030317_ordinamento-messale_en.html")
    )
}
