//
//  SeasonsInDepth.swift
//  Andemos
//
//  Learn › Seasons in depth: every season of the Church's year, and the older
//  times kept within it — Septuagesima and Shrovetide, the Ember and Rogation
//  Days, the octaves, and the days and weeks inside each season (Gaudete, the
//  O Antiphons, Candlemas, Holy Week, Tenebrae, Whitsuntide…) — each told in
//  two voices, both quoted exactly:
//  - how the Church keeps it today, from the Universal Norms on the Liturgical
//    Year and the Calendar (1969; English translation on liturgyoffice.org.uk);
//  - its history, from the Catholic Encyclopedia (1907–1912, public domain, on
//    newadvent.org).
//  Generated from excerpts checked word for word against the downloaded
//  sources. The app's calendar itself stays on the current USCCB calendar.
//

import Foundation

nonisolated struct SeasonInDepth: Identifiable, Hashable, Sendable {
    enum Kind: Hashable, Sendable {
        /// A season of today's calendar.
        case season
        /// A time kept in the tradition, outside or within the seasons.
        case tradition
        /// A day or week kept within one of today's seasons.
        case within
    }

    let id: String
    let title: String
    let kind: Kind
    /// The season of today's calendar this is, if it is one.
    let season: LiturgicalSeason?
    let symbol: String
    /// Where this stands in today's calendar, for times it no longer lists.
    let calendarNote: String?
    /// How the Church keeps it now.
    let today: [SourcedQuotation]
    /// Its history, from the Catholic Encyclopedia.
    let history: [SourcedQuotation]
    /// For a time within a season, the season it belongs to.
    var within: LiturgicalSeason? = nil
}

nonisolated extension SourcedQuotation {
    /// The Universal Norms on the Liturgical Year and the Calendar.
    static func norms(_ text: String, _ paragraph: Int) -> SourcedQuotation {
        SourcedQuotation(
            text: text,
            citation: "Universal Norms on the Liturgical Year and the Calendar, \(paragraph)",
            urlString: "https://www.liturgyoffice.org.uk/Calendar/Info/GNLY.pdf"
        )
    }

    /// An article of the Catholic Encyclopedia (1907–1912), public domain.
    static func encyclopedia(_ text: String, article: String, page: String) -> SourcedQuotation {
        SourcedQuotation(
            text: text,
            citation: "The Catholic Encyclopedia (1907–1912), “\(article)”",
            urlString: "https://www.newadvent.org/cathen/\(page).htm"
        )
    }
}

nonisolated enum SeasonsInDepth {
    static let all: [SeasonInDepth] = [
        SeasonInDepth(
            id: "advent",
            title: String(localized: "Advent"),
            kind: .season,
            season: .advent,
            symbol: "star",
            calendarNote: nil,
            today: [
                .norms("Advent has a twofold character, for it is a time of preparation for the Solemnities of Christmas, in which the First Coming of the Son of God to humanity is remembered, and likewise a time when, by remembrance of this, minds and hearts are led to look forward to Christ’s Second Coming at the end of time. For these two reasons, Advent is a period of devout and expectant delight.", 39)
            ],
            history: [
                .encyclopedia("According to present [1907] usage, Advent is a period beginning with the Sunday nearest to the feast of St. Andrew the Apostle (30 November) and embracing four Sundays.", article: "Advent", page: "01165a"),
                .encyclopedia("With Advent the ecclesiastical year begins in the Western churches.", article: "Advent", page: "01165a"),
                .encyclopedia("The Church in her Liturgy takes us in spirit back to the time before the incarnation of the Son of God, as though it were really yet to take place.", article: "Advent", page: "01165a")
            ]
        ),
        SeasonInDepth(
            id: "christmas",
            title: String(localized: "Christmas Time"),
            kind: .season,
            season: .christmas,
            symbol: "sparkles",
            calendarNote: nil,
            today: [
                .norms("After the annual celebration of the Paschal Mystery, the Church has no more ancient custom than celebrating the memorial of the Nativity of the Lord and of his first manifestations, and this takes place in Christmas Time.", 32)
            ],
            history: [
                .encyclopedia("The word for Christmas in late Old English is Cristes Maesse, the Mass of Christ, first found in 1038, and Cristes-messe, in 1131.", article: "Christmas", page: "03724b"),
                .encyclopedia("Christmas was not among the earliest festivals of the Church.", article: "Christmas", page: "03724b"),
                .encyclopedia("As its name suggests, the Epiphany had its origin in the Eastern Church.", article: "Epiphany", page: "05504c"),
                .encyclopedia("Owing no doubt to the vagueness of the name Epiphany, very different manifestations of Christ's glory and Divinity were celebrated in this feast quite early in its history, especially the Baptism, the miracle at Cana, the Nativity, and the visit of the Magi.", article: "Epiphany", page: "05504c")
            ]
        ),
        SeasonInDepth(
            id: "preLent",
            title: String(localized: "Septuagesima and Shrovetide"),
            kind: .tradition,
            season: nil,
            symbol: "leaf.arrow.circlepath",
            calendarNote: String(localized: "Not in today’s Roman calendar, which goes from Ordinary Time straight into Lent on Ash Wednesday. These three Sundays before Lent are still kept in the 1962 Missal and in the Personal Ordinariates’ Divine Worship."),
            today: [
                
            ],
            history: [
                .encyclopedia("Septuagesima is the ninth Sunday before Easter, the third before Lent known among the Greeks as \"Sunday of the Prodigal\" from the Gospel, Luke 15, which they read on this day, called also Dominica Circumdederunt by the Latins, from the first word of the Introit of the Mass.", article: "Septuagesima", page: "13721b"),
                .encyclopedia("Septuagesima is today inaugurated in the Roman Martyrology by the words: \"Septuagesima Sunday, on which the canticle of the Lord, Alleluja, ceases to be said\".", article: "Septuagesima", page: "13721b"),
                .encyclopedia("The English term \"shrovetide\" (from \"to shrive\", or hear confessions) is sufficiently explained by a sentence in the Anglo-Saxon \"Ecclesiastical Institutes\" translated from Theodulphus by Abbot Aelfric about A.D. 1000: \"In the week immediately before Lent everyone shall go to his confessor and confess his deeds and the confessor shall so shrive him as he then may hear by his deeds what he is to do [in the way of penance]\".", article: "Shrovetide", page: "13763a"),
                .encyclopedia("The period of fifty days before Easter.", article: "Quinquagesima", page: "12614a"),
                .encyclopedia("In many places this Sunday after and the next two days were used to prepare for Lent by a good confession; hence in England we find the names Shrove Sunday and Shrovetide.", article: "Quinquagesima", page: "12614a"),
                .encyclopedia("The Gospel (Luke 8) relates the falling of the seed on good and on bad ground, while the Lessons of the first Nocturn continue the history of man's iniquity, and speak of Noah and of the Deluge.", article: "Sexagesima", page: "13747a")
            ]
        ),
        SeasonInDepth(
            id: "lent",
            title: String(localized: "Lent"),
            kind: .season,
            season: .lent,
            symbol: "drop",
            calendarNote: nil,
            today: [
                .norms("Lent is ordered to preparing for the celebration of Easter, since the Lenten liturgy prepares for celebration of the Paschal Mystery both catechumens, by the various stages of Christian Initiation, and the faithful, who recall their own Baptism and do penance.", 27)
            ],
            history: [
                .encyclopedia("The Teutonic word Lent, which we employ to denote the forty days' fast preceding Easter, originally meant no more than the spring season.", article: "Lent", page: "09152a"),
                .encyclopedia("The name dies cinerum (day of ashes) which it bears in the Roman Missal is found in the earliest existing copies of the Gregorian Sacramentary and probably dates from at least the eighth century.", article: "Ash Wednesday", page: "01775b")
            ]
        ),
        SeasonInDepth(
            id: "triduum",
            title: String(localized: "The Paschal Triduum"),
            kind: .season,
            season: .paschalTriduum,
            symbol: "cross",
            calendarNote: nil,
            today: [
                .norms("The Paschal Triduum of the Passion and Resurrection of the Lord begins with the evening Mass of the Lord’s Supper, has its centre in the Easter Vigil, and closes with Vespers (Evening Prayer) of the Sunday of the Resurrection.", 19)
            ],
            history: [
                .encyclopedia("Holy Week is the week which precedes the great festival of the Resurrection on Easter Sunday, and which consequently is used to commemorate the Passion of Christ, and the event which immediately led up to it.", article: "Holy Week", page: "07435a")
            ]
        ),
        SeasonInDepth(
            id: "easter",
            title: String(localized: "Easter Time and Pentecost"),
            kind: .season,
            season: .easter,
            symbol: "sunrise",
            calendarNote: nil,
            today: [
                .norms("The fifty days from the Sunday of the Resurrection to Pentecost Sunday are celebrated in joy and exultation as one feast day, indeed as one ‘great Sunday’.", 22)
            ],
            history: [
                .encyclopedia("Easter is the principal feast of the ecclesiastical year. Leo I (Sermo xlvii in Exodum) calls it the greatest feast (festum festorum), and says that Christmas is celebrated only in preparation for Easter.", article: "Easter", page: "05224d"),
                .encyclopedia("Paschal Tide is a season of joy.", article: "Paschal Tide", page: "11516a"),
                .encyclopedia("Instead of the \"Angelus\" the \"Regina Caeli\" is recited.", article: "Paschal Tide", page: "11516a"),
                .encyclopedia("A feast of the universal Church which commemorates the Descent of the Holy Ghost upon the Apostles, fifty days after the Resurrection of Christ, on the ancient Jewish festival called the \"feast of weeks\" or Pentecost (Exodus 34:22; Deuteronomy 16:10).", article: "Pentecost", page: "15614b"),
                .encyclopedia("Whitsunday is so called from the white garments which were worn by those who were baptised during the vigil; Pentecost (\"Pfingsten\" in German), is the Greek for \"the fiftieth\" (day after Easter).", article: "Pentecost", page: "15614b")
            ]
        ),
        SeasonInDepth(
            id: "ordinaryTime",
            title: String(localized: "Ordinary Time"),
            kind: .season,
            season: .ordinaryTime,
            symbol: "leaf",
            calendarNote: nil,
            today: [
                .norms("Besides the times of year that have their own distinctive character, there remain in the yearly cycle thirty-three or thirty-four weeks in which no particular aspect of the mystery of Christ is celebrated, but rather the mystery of Christ itself is honoured in its fullness, especially on Sundays. This period is known as Ordinary Time.", 43)
            ],
            history: [
                .encyclopedia("These and similar indications show that during the first three centuries practice and tradition had consecrated the Sunday to the public worship of God by the hearing of the Mass and the resting from work.", article: "Sunday", page: "14335a")
            ]
        ),
        SeasonInDepth(
            id: "rogation",
            title: String(localized: "Rogation Days"),
            kind: .tradition,
            season: nil,
            symbol: "figure.walk",
            calendarNote: String(localized: "Today each bishops’ conference sets when and how they are kept (Universal Norms 46). Andemos’s calendar follows the USCCB’s, which does not list them; a parish or family may still keep them."),
            today: [
                .norms("On Rogation and Ember Days the Church is accustomed to entreat the Lord for the various needs of humanity, especially for the fruits of the earth and for human labour, and to give thanks to him publicly.", 45),
                .norms("In order that the Rogation Days and Ember Days may be adapted to the different regions and different needs of the faithful, the Conferences of Bishops should arrange the time and manner in which they are held.", 46)
            ],
            history: [
                .encyclopedia("Days of prayer, and formerly also of fasting, instituted by the Church to appease God's anger at man's transgressions, to ask protection in calamities, and to obtain a good and bountiful harvest, known in England as \"Gang Days\" and \"Cross Week\", and in Germany as Bittage, Bittwoche, Kreuzwoche.", article: "Rogation Days", page: "13110b"),
                .encyclopedia("The Rogation Days are the 25th of April, called Major, and the three days before the feast of the Ascension, called Minor.", article: "Rogation Days", page: "13110b")
            ]
        ),
        SeasonInDepth(
            id: "ember",
            title: String(localized: "Ember Days"),
            kind: .tradition,
            season: nil,
            symbol: "calendar.badge.clock",
            calendarNote: String(localized: "Today each bishops’ conference sets when and how they are kept (Universal Norms 46). Andemos’s calendar follows the USCCB’s, which does not list them; a parish or family may still keep them."),
            today: [
                .norms("On Rogation and Ember Days the Church is accustomed to entreat the Lord for the various needs of humanity, especially for the fruits of the earth and for human labour, and to give thanks to him publicly.", 45)
            ],
            history: [
                .encyclopedia("Ember days (corruption from Lat. Quatuor Tempora, four times) are the days at the beginning of the seasons ordered by the Church as days of fast and abstinence.", article: "Ember Days", page: "05399b"),
                .encyclopedia("They were definitely arranged and prescribed for the entire Church by Pope Gregory VII (1073-1085) for the Wednesday, Friday, and Saturday after 13 December (S. Lucia), after Ash Wednesday, after Whitsunday, and after 14 September (Exaltation of the Cross).", article: "Ember Days", page: "05399b"),
                .encyclopedia("The purpose of their introduction, besides the general one intended by all prayer and fasting, was to thank God for the gifts of nature, to teach men to make use of them in moderation, and to assist the needy.", article: "Ember Days", page: "05399b")
            ]
        ),
        SeasonInDepth(
            id: "octaves",
            title: String(localized: "Octaves"),
            kind: .tradition,
            season: nil,
            symbol: "8.circle",
            calendarNote: String(localized: "Today the Roman calendar keeps two octaves: Christmas and Easter."),
            today: [
                .norms("The first eight days of Easter Time constitute the Octave of Easter and are celebrated as Solemnities of the Lord.", 24),
                .norms("The Nativity of the Lord has its own Octave", 35)
            ],
            history: [
                .encyclopedia("In the fourth century, when the primitive idea of the fifty days' feast of the paschal time began to grow dim, Easter and Pentecost were given octaves.", article: "Octave", page: "11204a"),
                .encyclopedia("After Easter, Pentecost, and Christmas had received octaves, the tendency was to have an octave for all the solemn feasts.", article: "Octave", page: "11204a")
            ]
        )
    ] + withinTheSeasons

    static var seasons: [SeasonInDepth] { all.filter { $0.kind == .season } }
    static var traditions: [SeasonInDepth] { all.filter { $0.kind == .tradition } }
    /// The days and weeks kept within a season, in the order they come.
    static func timesWithin(_ season: LiturgicalSeason) -> [SeasonInDepth] {
        all.filter { $0.kind == .within && $0.within == season }
    }

    /// The smaller times inside the seasons, in the order of the year.
    private static let withinTheSeasons: [SeasonInDepth] = [
        // Advent
        SeasonInDepth(
            id: "gaudete",
            title: String(localized: "Gaudete Sunday"),
            kind: .within,
            season: nil,
            symbol: "sun.horizon",
            calendarNote: nil,
            today: [],
            history: [
                .encyclopedia("The third Sunday of Advent, so called from the first word of the Introit at Mass (Gaudete, i.e. Rejoice).", article: "Gaudete Sunday", page: "06394b"),
                .encyclopedia("Gaudete Sunday, therefore, makes a breaker like Laetare Sunday, about midway through a season which is otherwise of a penitential character, and signifies the nearness of the Lord's coming.", article: "Gaudete Sunday", page: "06394b"),
                .encyclopedia("The season of Advent originated as a fast of forty days in preparation for Christmas, commencing on the day after the feast of St. Martin (12 November), whence it was often called \"St. Martin's Lent\"-- a name by which it was known as early as the fifth century.", article: "Gaudete Sunday", page: "06394b")
            ],
            within: .advent
        ),
        SeasonInDepth(
            id: "lastDaysOfAdvent",
            title: String(localized: "The last days of Advent and the O Antiphons"),
            kind: .within,
            season: nil,
            symbol: "o.circle",
            calendarNote: nil,
            today: [
                .norms("The weekdays from 17 December up to and including 24 December are ordered in a more direct way to preparing for the Nativity of the Lord.", 42)
            ],
            history: [
                .encyclopedia("The seven antiphons to the Magnificat in the ferial Office of the seven days preceeding the vigil of Christmas; so called because all begin with the interjection \"O\".", article: "O Antiphons", page: "11173b"),
                .encyclopedia("Their opening words are: (1) \"O Sapientia\", (2) \"O Adonai\", (3) \"O Radix Jesse\", (4) \"O Clavis David\", (5) \"O Oriens\", (6) \"O Rex Gentium\", (7) \"O Emmanuel\".", article: "O Antiphons", page: "11173b"),
                .encyclopedia("Couched in a poetic and Scriptural phraseology they constitute a notable feature of the Advent Offices.", article: "O Antiphons", page: "11173b"),
                .encyclopedia("The text is used frequently both at Mass and in the Divine Office during Advent, as it gives exquisite poetical expression to the longings of Patriarchs and Prophets, and symbolically of the Church, for the coming of the Messias.", article: "Rorate Coeli", page: "13183b")
            ],
            within: .advent
        ),
        // Christmas
        SeasonInDepth(
            id: "christmasOctave",
            title: String(localized: "The Octave and the Twelve Days of Christmas"),
            kind: .within,
            season: nil,
            symbol: "8.circle",
            calendarNote: nil,
            today: [
                .norms("Christmas Time runs from First Vespers (Evening Prayer I) of the Nativity of the Lord up to and including the Sunday after Epiphany or after 6 January.", 33),
                .norms("The Nativity of the Lord has its own Octave", 35)
            ],
            history: [
                .encyclopedia("The Second Council of Tours (can. xi, xvii) proclaims, in 566 or 567, the sanctity of the \"twelve days\" from Christmas to Epiphany, and the duty of Advent fast; that of Agde (506), in canons 63-64, orders a universal communion, and that of Braga (563) forbids fasting on Christmas Day.", article: "Christmas", page: "03724b")
            ],
            within: .christmas
        ),
        SeasonInDepth(
            id: "epiphany",
            title: String(localized: "Epiphany to the Baptism of the Lord"),
            kind: .within,
            season: nil,
            symbol: "star.circle",
            calendarNote: nil,
            today: [
                .norms("The Epiphany of the Lord is celebrated on 6 January, unless, where it is not observed as a Holyday of Obligation, it has been assigned to the Sunday occurring between 2 and 8 January (cf. no. 7).", 37),
                .norms("The Sunday falling after 6 January is the Feast of the Baptism of the Lord.", 38)
            ],
            history: [
                .encyclopedia("The feast was called among the Syrians denho (up-going), a name to be connected with the notion of rising light expressed in Luke.", article: "Epiphany", page: "05504c"),
                .encyclopedia("On the other hand, the Epiphany feast on 6 January, which also in the beginning seems to have commemorated the birth of Jesus Christ, is referred to as of partial observance in that character by Clement of Alexandria (Stromata I.21), though a recently discovered discourse of Hippolytus for this day (eis ta hagia theophaneia) is entirely devoted to the theme of Christ's baptism.", article: "Christian Calendar", page: "03158a")
            ],
            within: .christmas
        ),
        SeasonInDepth(
            id: "candlemas",
            title: String(localized: "Candlemas: the fortieth day"),
            kind: .within,
            season: nil,
            symbol: "flame",
            calendarNote: String(localized: "Today’s calendar ends Christmas Time with the Baptism of the Lord; 2 February, forty days after Christmas, is kept in Ordinary Time as the Feast of the Presentation of the Lord."),
            today: [],
            history: [
                .encyclopedia("But the feast then had no proper name; it was simply called the fortieth day after Epiphany.", article: "Candlemas", page: "03245b"),
                .encyclopedia("From Jerusalem the feast of the fortieth day spread over the entire Church and later on was kept on the 2nd of February, since within the last twenty-five years of the fourth century the Roman feast of Christ's nativity (25 December) was introduced.", article: "Candlemas", page: "03245b"),
                .encyclopedia("The blessing of the candles did not enter into common use before the eleventh century; it has nothing in common with the procession of the Lupercalia.", article: "Candlemas", page: "03245b"),
                .encyclopedia("Then he distributes them to the clergy and laity, whilst the choir sings the canticle of Simeon, \"Nunc dimittis\".", article: "Candlemas", page: "03245b")
            ],
            within: .christmas
        ),
        // Lent
        SeasonInDepth(
            id: "ashWednesday",
            title: String(localized: "Ash Wednesday"),
            kind: .within,
            season: nil,
            symbol: "smoke",
            calendarNote: nil,
            today: [
                .norms("On Ash Wednesday, the beginning of Lent, which is observed everywhere as a fast day, ashes are distributed.", 29)
            ],
            history: [
                .encyclopedia("The Wednesday after Quinquagesima Sunday, which is the first day of the Lenten fast.", article: "Ash Wednesday", page: "01775b"),
                .encyclopedia("There can be no doubt that the custom of distributing the ashes to all the faithful arose from a devotional imitation of the practice observed in the case of public penitents.", article: "Ash Wednesday", page: "01775b"),
                .encyclopedia("Now let us do this little at the beginning of our Lent that we strew ashes upon our heads to signify that we ought to repent of our sins during the Lenten fast.", article: "Ash Wednesday", page: "01775b")
            ],
            within: .lent
        ),
        SeasonInDepth(
            id: "laetare",
            title: String(localized: "Laetare Sunday"),
            kind: .within,
            season: nil,
            symbol: "sun.max",
            calendarNote: nil,
            today: [],
            history: [
                .encyclopedia("The fourth, or middle, Sunday of Lent, so called from the first words of the Introit at Mass, \"Laetare Jerusalem\" — \"Rejoice, O Jerusalem\".", article: "Laetare Sunday", page: "08737c"),
                .encyclopedia("Strictly speaking, the Thursday before Laetare Sunday is the middle day of Lent, and it was at one time observed as such, but afterwards the special signs of joy permitted on this day, intended to encourage the faithful in their course through the season of penance, were transferred to the Sunday following.", article: "Laetare Sunday", page: "08737c")
            ],
            within: .lent
        ),
        SeasonInDepth(
            id: "holyWeek",
            title: String(localized: "Holy Week"),
            kind: .within,
            season: nil,
            symbol: "leaf",
            calendarNote: nil,
            today: [
                .norms("The Sixth Sunday, on which Holy Week begins, is called, ‘Palm Sunday of the Passion of the Lord’.", 30),
                .norms("Holy Week is ordered to the commemoration of Christ’s Passion, beginning with his Messianic entrance into Jerusalem.", 31)
            ],
            history: [
                .encyclopedia("In Latin is it called hebdomada major, or, less commonly, hebdomada sancta, styling it he hagia kai megale ebdomas.", article: "Holy Week", page: "07435a"),
                .encyclopedia("The Latin liturgical books call it Dominica in Palmis, Dominica or Dies Palmarum.", article: "Palm Sunday", page: "11432b"),
                .encyclopedia("From the cry of the people during the procession the day has received the name Dominica Hosanna or simply Hosanna (Ozanna).", article: "Palm Sunday", page: "11432b")
            ],
            within: .lent
        ),
        SeasonInDepth(
            id: "tenebrae",
            title: String(localized: "Tenebrae"),
            kind: .within,
            season: nil,
            symbol: "light.min",
            calendarNote: String(localized: "Not a rite of its own in today’s calendar; some cathedrals, parishes, and communities still sing it in the last days of Holy Week."),
            today: [],
            history: [
                .encyclopedia("On account of the gradual darkening, the service, since the ninth century or earlier, has been known as \"Tenebrae\" (darkness).", article: "Holy Week", page: "07435a"),
                .encyclopedia("During the service, these candles are gradually extinguished, one at the end of each psalm, alternately on either side of the candlestick, beginning with the lowest.", article: "Tenebrae Hearse", page: "07162c"),
                .encyclopedia("The triangular candlestick for the Tenebræ dates back at least as far as the seventh century, being mentioned in an ordo of that period published by Mabillon.", article: "Tenebrae Hearse", page: "07162c")
            ],
            within: .lent
        ),
        // The Paschal Triduum
        SeasonInDepth(
            id: "holyThursday",
            title: String(localized: "Holy Thursday"),
            kind: .within,
            season: nil,
            symbol: "wineglass",
            calendarNote: nil,
            today: [
                .norms("On Thursday of Holy Week, in the morning, the Bishop concelebrates Mass with his presbyterate and blesses the holy oils and consecrates the chrism.", 31),
                .norms("The Paschal Triduum of the Passion and Resurrection of the Lord begins with the evening Mass of the Lord’s Supper, has its centre in the Easter Vigil, and closes with Vespers (Evening Prayer) of the Sunday of the Resurrection.", 19)
            ],
            history: [
                .encyclopedia("The feast of Maundy (or Holy) Thursday solemnly commemorates the institution of the Eucharist and is the oldest of the observances peculiar to Holy Week.", article: "Maundy Thursday", page: "10068a"),
                .encyclopedia("Maundy Thursday, which derives its English name from Mandatum, the first word of the Office of the washing of the feet, is known in the Western liturgies by the heading \"In Coena Domini\" (upon the Lord's supper).", article: "Holy Week", page: "07435a")
            ],
            within: .paschalTriduum
        ),
        SeasonInDepth(
            id: "goodFriday",
            title: String(localized: "Good Friday"),
            kind: .within,
            season: nil,
            symbol: "cross",
            calendarNote: nil,
            today: [
                .norms("On Friday of the Passion of the Lord and, if appropriate, also on Holy Saturday until the Easter Vigil, the sacred Paschal Fast is everywhere observed.", 20)
            ],
            history: [
                .encyclopedia("The two Paschs are the oldest feasts in the calendar.", article: "Good Friday", page: "06643a"),
                .encyclopedia("From the earliest times the Christians kept every Friday as a feast day; and the obvious reasons for those usages explain why Easter is the Sunday par excellence, and why the Friday which marks the anniversary of Christ's death came to be called the Great or the Holy or the Good Friday.", article: "Good Friday", page: "06643a"),
                .encyclopedia("The origin of the term Good is not clear.", article: "Good Friday", page: "06643a")
            ],
            within: .paschalTriduum
        ),
        SeasonInDepth(
            id: "holySaturday",
            title: String(localized: "Holy Saturday and the Easter Vigil"),
            kind: .within,
            season: nil,
            symbol: "moon.stars",
            calendarNote: nil,
            today: [
                .norms("The Easter Vigil, in the holy night when the Lord rose again, is considered the ‘mother of all holy Vigils’, in which the Church, keeping watch, awaits the Resurrection of Christ and celebrates it in the Sacraments.", 21)
            ],
            history: [
                .encyclopedia("In the primitive Church Holy Saturday was known as Great, or Grand, Saturday, Holy Saturday, the Angelic Night, the Vigil of Easter, etc.", article: "Holy Saturday", page: "07424a"),
                .encyclopedia("It is no longer, like Maundy Thursday, a day of joy, but one of joy and sadness intermingled; it is the close of the season of Lent and penance, and the beginning of paschal time, which is one of rejoicing.", article: "Holy Saturday", page: "07424a"),
                .encyclopedia("During the first six or seven centuries, ceremonies were in progress throughout the entire night, so that the Alleluia coincided with the day and moment of the Resurrection.", article: "Holy Saturday", page: "07424a")
            ],
            within: .paschalTriduum
        ),
        // Easter
        SeasonInDepth(
            id: "easterOctave",
            title: String(localized: "The Octave of Easter and Low Sunday"),
            kind: .within,
            season: nil,
            symbol: "8.circle",
            calendarNote: nil,
            today: [
                .norms("The first eight days of Easter Time constitute the Octave of Easter and are celebrated as Solemnities of the Lord.", 24)
            ],
            history: [
                .encyclopedia("Its liturgical name is Dominica in albis depositis, derived from the fact that on it the neophytes, who had been baptized on Easter Eve, then for the first time laid aside their white baptismal robes.", article: "Low Sunday", page: "09400a")
            ],
            within: .easter
        ),
        SeasonInDepth(
            id: "ascensionToPentecost",
            title: String(localized: "From the Ascension to Pentecost"),
            kind: .within,
            season: nil,
            symbol: "cloud.sun",
            calendarNote: nil,
            today: [
                .norms("On the fortieth day after Easter the Ascension of the Lord is celebrated, except where, not being observed as a Holyday of Obligation, it has been assigned to the Seventh Sunday of Easter (cf. no. 7).", 25),
                .norms("The weekdays from the Ascension up to and including the Saturday before Pentecost prepare for the coming of the Holy Spirit, the Paraclete.", 26)
            ],
            history: [
                .encyclopedia("The fortieth day after Easter Sunday, commemorating the Ascension of Christ into heaven, according to Mark 16:19, Luke 24:51, and Acts 1:2.", article: "Feast of the Ascension", page: "01767b"),
                .encyclopedia("It is one of the Ecumenical feasts ranking with the feasts of the Passion, of Easter and of Pentecost among the most solemn in the calendar, has a vigil and, since the fifteenth century, an octave which is set apart for a novena of preparation for Pentecost, in accordance with the directions of Leo XIII.", article: "Feast of the Ascension", page: "01767b")
            ],
            within: .easter
        ),
        SeasonInDepth(
            id: "whitsuntide",
            title: String(localized: "Whitsuntide: the week of Pentecost"),
            kind: .within,
            season: nil,
            symbol: "flame",
            calendarNote: String(localized: "Today Easter Time closes on Pentecost Sunday; the octave of Pentecost is no longer kept in the Roman calendar, and Ordinary Time resumes the next day."),
            today: [
                .norms("This sacred period of fifty days concludes with Pentecost Sunday.", 23)
            ],
            history: [
                .encyclopedia("The Apostolic Constitutions (Book V, Part 20) say that Pentecost lasts one week, but in the West it was not kept with an octave until at quite a late date.", article: "Pentecost", page: "15614b"),
                .encyclopedia("It appears from Berno of Reichenau (d. 1048) that it was a debatable point in his time whether Whitsunday ought to have an octave.", article: "Pentecost", page: "15614b"),
                .encyclopedia("Formerly the law courts did not sit during the entire week, and servile work was forbidden.", article: "Pentecost", page: "15614b")
            ],
            within: .easter
        ),
        // Ordinary Time
        SeasonInDepth(
            id: "ordinaryTimeTwoParts",
            title: String(localized: "Ordinary Time’s two parts"),
            kind: .within,
            season: nil,
            symbol: "arrow.left.and.right",
            calendarNote: String(localized: "Before 1969 these weeks were counted as the Sundays after Epiphany and the Sundays after Pentecost."),
            today: [
                .norms("Ordinary Time begins on the Monday which follows the Sunday occurring after 6 January and extends up to and including the Tuesday before the beginning of Lent; it begins again on the Monday after Pentecost Sunday and ends before First Vespers (Evening Prayer I) of the First Sunday of Advent.", 44)
            ],
            history: [
                .encyclopedia("We may say that much the same influence was at work when Alcuin took in hand the task of supplying the lacunæ in the \"Gregorian Sacramentary\", more particularly when he provided a complete set of different masses for the Sundays after Pentecost.", article: "Christian Calendar", page: "03158a"),
                .encyclopedia("The first Sunday after Pentecost, instituted to honour the Most Holy Trinity.", article: "Trinity Sunday", page: "15058a"),
                .encyclopedia("John XXII (1316-1334) ordered the feast for the entire Church on the first Sunday after Pentecost.", article: "Trinity Sunday", page: "15058a")
            ],
            within: .ordinaryTime
        )
    ]
}
