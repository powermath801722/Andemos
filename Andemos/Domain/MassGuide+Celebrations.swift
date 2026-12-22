//
//  MassGuide+Celebrations.swift
//  Andemos
//
//  Beyond the ordinary Sunday Mass: the other forms the Mass takes (in Latin,
//  in the 1962 Missal, sung or read, in the Ordinariate, in the Eastern and
//  other Latin rites), the great days whose liturgy is unlike any other
//  (Christmas, Ash Wednesday, Holy Week, the Easter Vigil, Pentecost), the
//  Masses of a life (funerals, weddings, Confirmation, ordination), and the
//  choices the Missal itself offers within every Mass.
//
//  Same rules as the rest of the guide: Latin with a translation made for
//  Andemos, or public-domain English (the Book of Common Prayer, J. M. Neale);
//  Scripture in the Douay-Rheims; every link checked (December 2026).
//

import Foundation

nonisolated struct MassCelebration: Identifiable, Hashable, Sendable {
    enum Kind: String, CaseIterable, Sendable {
        case form, greatDay, occasion, options

        var title: String {
            switch self {
            case .form: String(localized: "Forms and rites of the Mass")
            case .greatDay: String(localized: "The great days of the year")
            case .occasion: String(localized: "The Masses of a life")
            case .options: String(localized: "Choices within the Mass")
            }
        }
    }

    let id: String
    let kind: Kind
    let title: String
    let latinTitle: String
    /// When or where it is celebrated.
    let when: String
    let summary: String
    /// How it differs from an ordinary Sunday Mass, in order.
    let differences: [String]
    var lines: [MassLine] = []
    var scripture: [MassScripture] = []
    let meaning: String
    /// e.g. "Paschale Solemnitatis 77–96"
    var citation: String? = nil
    var interpretations: [MassInterpretation] = []
    var links: [MassStudyLink] = []
    /// The season it belongs to, to show it with that season's prayers.
    var season: LiturgicalSeason? = nil
}

nonisolated extension MassGuide {

    static func celebrations(of kind: MassCelebration.Kind) -> [MassCelebration] { celebrations.filter { $0.kind == kind } }
    static func celebrations(in season: LiturgicalSeason) -> [MassCelebration] { celebrations.filter { $0.season == season } }
    static func celebration(id: String) -> MassCelebration? { celebrations.first { $0.id == id } }

    static func searchCelebrations(_ query: String) -> [MassCelebration] {
        let needle = SaintIndex.fold(query.trimmingCharacters(in: .whitespacesAndNewlines))
        guard !needle.isEmpty else { return [] }
        return celebrations.filter { celebration in
            SaintIndex.fold(([celebration.title, celebration.latinTitle, celebration.summary, celebration.meaning]
                             + celebration.differences + celebration.lines.flatMap { [$0.latin, $0.english] })
                .joined(separator: " ")).contains(needle)
        }
    }

    // MARK: Builders

    private static func see(_ id: String, _ title: String, _ detail: String, _ url: String) -> MassStudyLink {
        MassStudyLink(id: id, title: title, detail: detail, urlString: url)
    }

    private static func ce(_ page: String, _ title: String, _ detail: String) -> MassStudyLink {
        see("ce.\(page)", "\(title) — Catholic Encyclopedia", detail, "https://www.newadvent.org/cathen/\(page).htm")
    }

    private static let paschaleSolemnitatis = see("paschalis-sollemnitatis", "Paschalis Sollemnitatis (1988)", "The Holy See's norms for Holy Week and Easter",
                                                  "https://adoremus.org/2007/12/paschalis-sollemnitatis/")
    private static let deMusicaSacra = see("de-musica-sacra", "De musica sacra (1958)", "The official definitions of the read Mass, the sung Mass, and the Solemn Mass",
                                           "https://adoremus.org/1958/09/instruction-on-sacred-music/")
    private static let fortescueCeremonies = see("fortescue-ceremonies", "Fortescue, The Ceremonies of the Roman Rite (1917)", "Step-by-step ceremonial for every form of the older Mass — Internet Archive",
                                                 "https://archive.org/details/in.ernet.dli.2015.56750")

    private static func line(_ speaker: MassSpeaker, _ latin: String, _ english: String) -> MassLine {
        MassLine(speaker: speaker, latin: latin, english: english)
    }

    // MARK: - The celebrations

    static let celebrations: [MassCelebration] = forms + greatDays + occasions + [choices]

    // MARK: Forms and rites

    private static let forms: [MassCelebration] = [
        MassCelebration(
            id: "form.ordinary-latin", kind: .form,
            title: "The Mass in Latin today", latinTitle: "Missa in lingua Latina",
            when: "Any parish, at the priest's choice",
            summary: "The Mass of the current Missal may be celebrated entirely in Latin, or with the people's parts in Latin, sung in Gregorian chant.",
            differences: [
                "The words are the same as at every Mass — the Latin is the original, of which every vernacular Missal is a translation.",
                "The Ordinary — Kyrie, Gloria, Credo, Sanctus, Agnus Dei — is often sung in Gregorian chant.",
                "The readings and homily are usually in the language of the people.",
                "The priest may face the people or face east with them; both are permitted."
            ],
            meaning: "The Second Vatican Council allowed the vernacular, but it also said that Latin is to be preserved and that the faithful should be able to say or sing their parts of the Mass in Latin, giving Gregorian chant “pride of place.” A Latin Mass is not necessarily the older Mass: most Latin Masses in the world today are the Mass of the current Missal.",
            citation: "Sacrosanctum Concilium 36, 54, 116; GIRM 41",
            interpretations: [
                MassInterpretation(kind: .teaching, text: "“Since the faithful from different countries come together ever more frequently, it is fitting that they know how to sing together at least some parts of the Ordinary of the Mass in Latin” (GIRM 41).")
            ],
            links: [
                see("sacrosanctum-concilium", "Sacrosanctum Concilium §§36, 54, 116", "The Council keeps Latin and gives chant pride of place",
                    "https://www.vatican.va/archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19631204_sacrosanctum-concilium_en.html"),
                see("adoremus.vatican-ii-mass", "The Mass of Vatican II — Adoremus", "The 1970 Mass in Latin, with chant", "https://adoremus.org/1998/12/the-mass-of-vatican-ii/"),
                see("adoremus.latinity", "The State of Latinity in the Roman Liturgy — Adoremus", "Latin in today's Mass",
                    "https://adoremus.org/2023/09/special-report-the-state-of-latinity-in-the-roman-liturgy-liturgical-and-latin-experts-see-small-but-growing-interest-in-reintegrating-latin-in-the-mass/")
            ]
        ),
        MassCelebration(
            id: "form.extraordinary", kind: .form,
            title: "The Traditional Latin Mass (1962 Missal)", latinTitle: "Missale Romanum 1962",
            when: "Where the diocesan bishop permits it",
            summary: "The Roman Mass as it was celebrated before the reform of 1970, in the last edition of the Missal of St. Pius V (1570), published under St. John XXIII in 1962.",
            differences: [
                "Prayers at the foot of the altar: Psalm 42 (Judica me) and the Confiteor, said by priest and server before he goes up to the altar.",
                "The priest faces east, with the people, for most of the Mass.",
                "A one-year cycle of readings: an Epistle and a Gospel, with the Gradual and Alleluia (or Tract) between them.",
                "The Kyrie is said nine times.",
                "The older Offertory prayers, which speak of the sacrifice to come (Suscipe, sancte Pater).",
                "The Roman Canon is the only Eucharistic Prayer, said quietly.",
                "The priest alone says the Our Father; the people answer the last line.",
                "“Lord, I am not worthy” is said three times; Communion is received kneeling, on the tongue.",
                "The Last Gospel — John 1:1–14 — is read at the end."
            ],
            lines: [
                line(.priest, "Introibo ad altare Dei.", "I will go in unto the altar of God."),
                line(.people, "Ad Deum qui laetificat juventutem meam.", "To God, who giveth joy to my youth."),
                line(.priest, "In principio erat Verbum, et Verbum erat apud Deum, et Deus erat Verbum.", "In the beginning was the Word, and the Word was with God, and the Word was God.")
            ],
            scripture: [
                MassScripture(reference: "Psalm 42:4", text: "And I will go in to the altar of God: to God who giveth joy to my youth."),
                MassScripture(reference: "John 1:14", text: "And the Word was made flesh, and dwelt among us, (and we saw his glory, the glory as it were of the only begotten of the Father,) full of grace and truth.")
            ],
            meaning: "It is the same Mass — the same sacrifice, the same Real Presence, the same Roman Rite — in the form it took for four centuries. In 2007 Benedict XVI allowed any priest to celebrate it, calling it the “extraordinary form” of the one Roman Rite. In 2021 Pope Francis, in Traditionis Custodes, declared the books of the reformed liturgy the unique expression of the Roman Rite's law of prayer and placed the older Missal under the authority of the diocesan bishop, who decides where and by whom it may be celebrated.",
            citation: "Summorum Pontificum (2007); Traditionis Custodes (2021)",
            interpretations: [
                MassInterpretation(kind: .history, text: "St. Pius V published the Missal in 1570 after the Council of Trent, codifying the Mass of the city of Rome; earlier uses more than two hundred years old were allowed to continue."),
                MassInterpretation(kind: .custom, text: "Hand missals with the Latin and the English side by side have been the custom of the people at this Mass since the late nineteenth century.")
            ],
            links: [
                see("summorum-pontificum", "Summorum Pontificum — Benedict XVI (2007)", "The motu proprio on the 1962 Missal",
                    "https://www.vatican.va/content/benedict-xvi/en/motu_proprio/documents/hf_ben-xvi_motu-proprio_20070707_summorum-pontificum.html"),
                see("benedict-letter-2007", "Benedict XVI's letter to the bishops (2007)", "Why he called it one rite in two forms",
                    "https://www.vatican.va/content/benedict-xvi/en/letters/2007/documents/hf_ben-xvi_let_20070707_lettera-vescovi.html"),
                see("traditionis-custodes", "Traditionis Custodes — Pope Francis (2021)", "The 1962 Missal under the bishop's authority",
                    "https://www.vatican.va/content/francesco/en/motu_proprio/documents/20210716-motu-proprio-traditionis-custodes.html"),
                see("francis-letter-2021", "Pope Francis's letter to the bishops (2021)", "His reasons for Traditionis Custodes",
                    "https://www.vatican.va/content/francesco/en/letters/2021/documents/20210716-lettera-vescovi-liturgia.html"),
                see("adoremus.tridentine", "The Shape of the “Tridentine Mass” — Adoremus", "A history of the Missal from 1570 to 1962",
                    "https://adoremus.org/2022/05/the-shape-of-the-tridentine-mass-a-short-history-of-the-roman-rite-of-mass-part-xvi/")
            ]
        ),
        MassCelebration(
            id: "form.low-mass", kind: .form,
            title: "Low Mass", latinTitle: "Missa lecta",
            when: "In the 1962 Missal: the everyday Mass",
            summary: "The read Mass: a priest with one server, nothing sung, the priest saying every part himself in a low voice.",
            differences: [
                "No choir and no incense; usually two candles.",
                "The server makes the people's responses; the people kneel for most of the Mass, in silent prayer or following in a missal.",
                "Afterwards, the Leonine Prayers: three Hail Marys, the Hail, Holy Queen, a prayer for the Church, and the Prayer to St. Michael — added by Leo XIII in 1884–86 and no longer required since 1964."
            ],
            meaning: "The Low Mass grew from the medieval practice of priests offering Mass daily, often without a congregation. Its silence became, for many Catholics, the school of interior prayer at Mass.",
            citation: "De musica sacra 3 (1958)",
            interpretations: [
                MassInterpretation(kind: .custom, text: "Many prayed the Rosary or their own devotions during a Low Mass; St. Pius X urged the faithful instead to “pray the Mass” with the priest.")
            ],
            links: [deMusicaSacra, fortescueCeremonies, ce("09790b", "Liturgy of the Mass", "How the private and low Mass developed")]
        ),
        MassCelebration(
            id: "form.high-mass", kind: .form,
            title: "High Mass and Solemn High Mass", latinTitle: "Missa cantata; Missa solemnis",
            when: "In the 1962 Missal: Sundays and feasts",
            summary: "The sung Mass. In a Missa cantata the priest sings his parts and a choir sings the rest; in a Solemn High Mass he is assisted by a deacon and subdeacon. A Pontifical Mass is a bishop's Solemn Mass.",
            differences: [
                "The Propers — Introit, Gradual, Alleluia, Offertory, and Communion chants — are sung in Gregorian chant.",
                "Incense is used at the Introit, the Gospel, the Offertory, and the Consecration.",
                "At a Solemn Mass the subdeacon sings the Epistle and the deacon sings the Gospel; each has his own part at the altar.",
                "The Sanctus and Benedictus may be sung on either side of the Consecration."
            ],
            meaning: "The Solemn Mass is the full form from which the others are shortened: every order of ministers does its own part, as in the Church's ancient liturgy. The Church has always held sung liturgy to be the more solemn and noble form.",
            citation: "De musica sacra 3 (1958); Sacrosanctum Concilium 113",
            interpretations: [
                MassInterpretation(kind: .symbolic, text: "The three sacred ministers standing one behind another at the altar were read as an image of the Church's hierarchy, and of the Trinity.", attribution: "Medieval commentators")
            ],
            links: [deMusicaSacra, fortescueCeremonies, ce("04190a", "Concelebration", "The solemn and pontifical forms in history")]
        ),
        MassCelebration(
            id: "form.ordinariate", kind: .form,
            title: "The Ordinariate Mass", latinTitle: "Divine Worship: The Missal",
            when: "Personal Ordinariates in the United States, Canada, Britain, and Australia",
            summary: "The Mass of former Anglicans received into full communion, keeping the Anglican patrimony in Catholic worship, in the stately English of the Book of Common Prayer.",
            differences: [
                "Prayers in traditional English — “thee” and “thou” — from the Anglican tradition.",
                "The Collect for Purity at the start, and often the Summary of the Law or the Ten Commandments.",
                "The Prayer of Humble Access before Communion.",
                "Often celebrated facing east, with the Roman Canon, and with Anglican hymnody."
            ],
            lines: [
                line(.priest, "Deus, cui omne cor patet, et omnis voluntas loquitur, et quem nullum latet secretum… (Sarum Missal)", "Almighty God, unto whom all hearts be open, all desires known, and from whom no secrets are hid: cleanse the thoughts of our hearts by the inspiration of thy Holy Spirit, that we may perfectly love thee, and worthily magnify thy holy Name; through Christ our Lord. Amen."),
                line(.all, "", "We do not presume to come to this thy Table, O merciful Lord, trusting in our own righteousness, but in thy manifold and great mercies. We are not worthy so much as to gather up the crumbs under thy Table. But thou art the same Lord, whose property is always to have mercy.")
            ],
            meaning: "In 2009 Benedict XVI created Personal Ordinariates so that groups of Anglicans could become Catholic together and keep what is good in their tradition. Their Missal, Divine Worship (2015), is a form of the Roman Rite.",
            citation: "Anglicanorum Coetibus (2009)",
            interpretations: [
                MassInterpretation(kind: .history, text: "The Collect for Purity is older than the Prayer Book: Thomas Cranmer translated it in 1549 from a Latin prayer of the medieval English Sarum Missal.")
            ],
            links: [
                see("anglicanorum-coetibus", "Anglicanorum Coetibus — Benedict XVI (2009)", "The constitution establishing the Ordinariates",
                    "https://www.vatican.va/content/benedict-xvi/en/apost_constitutions/documents/hf_ben-xvi_apc_20091104_anglicanorum-coetibus.html"),
                see("ordinariate.uk", "Personal Ordinariate of Our Lady of Walsingham", "The Ordinariate in England and Wales", "https://www.ordinariate.org.uk"),
                see("adoremus.ordinariate", "First Ordinariate Liturgical Texts — Adoremus", "How the Ordinariate's liturgy began",
                    "https://adoremus.org/2012/09/first-liturgical-texts-for-ordinariates-approved-151-for-weddings-and-funerals/")
            ]
        ),
        MassCelebration(
            id: "form.eastern", kind: .form,
            title: "The Divine Liturgy (Byzantine Catholic)", latinTitle: "Liturgy of St. John Chrysostom",
            when: "Byzantine Catholic parishes — Ruthenian, Ukrainian, Melkite, and others",
            summary: "The Eucharist of the Eastern Catholic Churches of the Byzantine tradition, fully Catholic and in communion with the Pope, celebrated as the Orthodox celebrate it.",
            differences: [
                "Almost all of it is sung, by priest, deacon, and people.",
                "It begins with the Great Litany and antiphons; the Gospel book is carried in the Little Entrance, and the gifts in the Great Entrance, while the Cherubic Hymn is sung.",
                "An icon screen (iconostasis) stands between the nave and the altar.",
                "The epiclesis, calling the Holy Spirit on the gifts, is prominent.",
                "Communion is given in both kinds together, from a spoon — and to infants, who receive Baptism, Chrismation, and Communion together."
            ],
            lines: [
                line(.deacon, "Εὐλογημένη ἡ βασιλεία… (Evlogimeni i Vasileia)", "Blessed is the kingdom of the Father, and of the Son, and of the Holy Spirit, now and ever, and unto ages of ages."),
                line(.all, "Ἅγιος ὁ Θεός, Ἅγιος ἰσχυρός, Ἅγιος ἀθάνατος, ἐλέησον ἡμᾶς.", "Holy God, Holy and Mighty, Holy and Immortal, have mercy on us.")
            ],
            meaning: "The Church breathes with two lungs, East and West. A Catholic of the Roman Rite may attend the Divine Liturgy of any Catholic Church and receive Communion there; it fulfils the Sunday obligation.",
            citation: "Orientalium Ecclesiarum (1964); CCC 1200–1203; Canon 1248",
            interpretations: [
                MassInterpretation(kind: .history, text: "The liturgy bears the name of St. John Chrysostom, archbishop of Constantinople (d. 407), whose anaphora is at its heart.")
            ],
            links: [
                see("orientalium-ecclesiarum", "Orientalium Ecclesiarum — Vatican II", "The Council on the Eastern Catholic Churches",
                    "https://www.vatican.va/archive/hist_councils/ii_vatican_council/documents/vat-ii_decree_19641121_orientalium-ecclesiarum_en.html"),
                see("orientale-lumen", "Orientale Lumen — St. John Paul II", "On the light of the Christian East",
                    "https://www.vatican.va/content/john-paul-ii/en/apost_letters/1995/documents/hf_jp-ii_apl_19950502_orientale-lumen.html"),
                see("archpitt.liturgy", "The Divine Liturgy explained — Byzantine Catholic Metropolia", "A catechesis on the Liturgy",
                    "https://mci.archpitt.org/liturgy/Divine_Liturgy_Chrysostom.html"),
                see("ukrcatholic.liturgy", "The Divine Liturgy — Ukrainian Catholic Archeparchy", "The Ukrainian Catholic overview",
                    "https://ukrcatholic.org/our-faith/our-spirituality/liturgy-and-prayer/the-divine-liturgy-of-st-john-chrysostom"),
                ce("04312d", "The Rite of Constantinople", "The history of the Byzantine Rite")
            ]
        ),
        MassCelebration(
            id: "form.ambrosian-mozarabic", kind: .form,
            title: "The Ambrosian and Mozarabic Rites", latinTitle: "Ritus Ambrosianus; Ritus Hispanicus",
            when: "Milan, and Toledo in Spain",
            summary: "Two ancient Latin rites besides the Roman that are still celebrated: the Ambrosian, of Milan, and the Hispanic or Mozarabic, of Spain.",
            differences: [
                "Ambrosian: Advent has six weeks, Lent begins on a Sunday (there is no Ash Wednesday), the sign of peace comes before the offering, and the Creed after it.",
                "Mozarabic: the Host is broken into nine pieces, each named for a mystery of Christ's life — Incarnation, Nativity, Circumcision, Epiphany, Passion, Death, Resurrection, Glory, and Kingdom — and arranged in the form of a cross."
            ],
            meaning: "The Church has always kept a legitimate variety of rites, which show her catholicity: one faith, prayed in many traditions.",
            citation: "CCC 1200–1206",
            links: [
                see("adoremus.other-voices", "The Latin Church's Other Voices — Adoremus", "A survey of the non-Roman Latin rites",
                    "https://adoremus.org/2025/11/the-latin-churchs-other-voices-a-survey-of-her-non-roman-rites/"),
                ce("01394a", "Ambrosian Liturgy and Rite", "The Milanese rite in detail"),
                ce("10611a", "Mozarabic Rite", "The Hispanic rite and its survival in Toledo"),
                see("ccc.p3c", "Catechism 1200–1206", "Liturgical traditions and the catholicity of the Church", "https://www.vatican.va/archive/ENG0015/__P3C.HTM")
            ]
        )
    ]

    // MARK: The great days

    private static let greatDays: [MassCelebration] = [
        MassCelebration(
            id: "day.christmas", kind: .greatDay,
            title: "The Masses of Christmas", latinTitle: "In Nativitate Domini",
            when: "December 24 evening to December 25",
            summary: "Christmas alone has four Masses, each with its own prayers and readings: the Vigil, the Mass during the Night, at Dawn, and during the Day. A priest may celebrate three of them.",
            differences: [
                "Vigil Mass (evening of the 24th): the genealogy of Jesus and Joseph's dream (Matthew 1).",
                "Mass during the Night — “Midnight Mass”: the birth at Bethlehem and the angels' song (Luke 2:1–14). The Christmas Proclamation from the Martyrology may be sung before it.",
                "Mass at Dawn: the shepherds come to the manger (Luke 2:15–20).",
                "Mass during the Day: “In the beginning was the Word” (John 1:1–18).",
                "At “and was incarnate” in the Creed, all kneel."
            ],
            lines: [
                line(.all, "Dominus dixit ad me: Filius meus es tu, ego hodie genui te.", "The Lord hath said to me: Thou art my Son, this day have I begotten thee. (Entrance antiphon, Mass during the Night)")
            ],
            scripture: [
                MassScripture(reference: "Luke 2:10–11", text: "Fear not; for, behold, I bring you good tidings of great joy, that shall be to all the people: For, this day, is born to you a Saviour, who is Christ the Lord, in the city of David.")
            ],
            meaning: "The Church keeps vigil and celebrates through the night and into the day because the Light has come into the world's darkness.",
            citation: "CCC 525–526",
            interpretations: [
                MassInterpretation(kind: .symbolic, text: "The three Masses honour Christ's threefold birth: eternally from the Father, in time from the Virgin Mary, and by grace in the souls of the faithful.", attribution: "St. Thomas Aquinas, Summa Theologiae III, q. 83, a. 2"),
                MassInterpretation(kind: .history, text: "The Pope celebrated three Masses in Rome by the sixth century — at night at St. Mary Major, at dawn at St. Anastasia, and by day at St. Peter's — and the custom spread to the whole Church.")
            ],
            links: [
                ce("03724b", "Christmas", "The origin of the feast and its three Masses"),
                see("adoremus.midnight", "Midnight Mass Is Making a Comeback — Adoremus", "The three-Mass custom and the readings of the night",
                    "https://adoremus.org/2026/12/in-some-places-midnight-mass-for-christmas-is-making-a-comeback/"),
                see("popular-piety", "Directory on Popular Piety §§106–123", "Christmas, its vigil, and the crib",
                    "https://www.vatican.va/roman_curia/congregations/ccdds/documents/rc_con_ccdds_doc_20020513_vers-direttorio_en.html")
            ],
            season: .christmas
        ),
        MassCelebration(
            id: "day.ash-wednesday", kind: .greatDay,
            title: "Ash Wednesday", latinTitle: "Feria IV Cinerum",
            when: "The first day of Lent",
            summary: "After the homily, ashes made from last year's palms are blessed and placed on the forehead of each person in the form of a cross.",
            differences: [
                "No Penitential Act — the giving of ashes takes its place.",
                "The ashes are blessed and given after the Gospel and homily.",
                "No Gloria and no Alleluia; violet vestments.",
                "It is a day of fasting and abstinence, though not a holy day of obligation. Anyone may receive ashes."
            ],
            lines: [
                line(.priest, "Memento, homo, quia pulvis es, et in pulverem reverteris.", "Remember, man, that dust thou art, and unto dust thou shalt return."),
                line(.priest, "Paenitemini, et credite Evangelio.", "Repent, and believe the Gospel.")
            ],
            scripture: [
                MassScripture(reference: "Genesis 3:19", text: "In the sweat of thy face shalt thou eat bread till thou return to the earth, out of which thou wast taken: for dust thou art, and into dust thou shalt return."),
                MassScripture(reference: "Joel 2:12–13", text: "Now therefore saith the Lord: Be converted to me with all your heart, in fasting, and in weeping, and in mourning. And rend your hearts, and not your garments.")
            ],
            meaning: "Ashes are a sacramental, not a sacrament: an outward sign of the inward conversion Lent asks for. They remind us that we are mortal, and that life is short enough to turn back to God now.",
            citation: "Paschale Solemnitatis 21–22",
            links: [
                ce("01775b", "Ash Wednesday", "The history of the day"),
                ce("01776c", "Ashes", "The symbolism of ashes and their blessing"),
                see("paschale-pdf", "Paschale Solemnitatis — Liturgy Office of England & Wales (PDF)", "The 1988 norms, including Ash Wednesday",
                    "https://www.liturgyoffice.org.uk/Calendar/Seasons/Documents/Paschale-Solemnitatis.pdf")
            ],
            season: .lent
        ),
        MassCelebration(
            id: "day.palm-sunday", kind: .greatDay,
            title: "Palm Sunday of the Passion of the Lord", latinTitle: "Dominica in Palmis de Passione Domini",
            when: "The Sunday before Easter",
            summary: "The Mass begins outside with palms and the Gospel of Christ's entry into Jerusalem, then a procession into the church, and reaches its height in the reading of the Passion.",
            differences: [
                "Palms are blessed, the Gospel of the entry into Jerusalem is read, and all process in singing “Hosanna” — or a simpler entrance is made.",
                "The Passion is read by several voices — a narrator, Christ (usually the priest), and the crowd, often the people — without candles or incense.",
                "At the death of the Lord, all kneel in silence.",
                "Red vestments, for the Passion and for the King."
            ],
            lines: [
                line(.all, "Hosanna filio David: benedictus qui venit in nomine Domini. Rex Israel: Hosanna in excelsis.", "Hosanna to the Son of David: blessed is he that cometh in the name of the Lord. O King of Israel: Hosanna in the highest."),
                line(.all, "Gloria, laus et honor tibi sit, Rex Christe, Redemptor…", "All glory, laud, and honour, to thee, Redeemer, King, to whom the lips of children made sweet Hosannas ring. (J. M. Neale, 1851)")
            ],
            scripture: [
                MassScripture(reference: "Matthew 21:8–9", text: "And a very great multitude spread their garments in the way: and others cut boughs from the trees, and strewed them in the way: And the multitudes that went before and that followed, cried, saying: Hosanna to the son of David: Blessed is he that cometh in the name of the Lord: Hosanna in the highest.")
            ],
            meaning: "The same crowd that cried “Hosanna” would cry “Crucify him.” The day holds Christ's kingship and his Passion together, and opens Holy Week.",
            citation: "Paschale Solemnitatis 28–33",
            interpretations: [
                MassInterpretation(kind: .history, text: "The procession began in Jerusalem itself; the pilgrim Egeria described it around 384."),
                MassInterpretation(kind: .custom, text: "Blessed palms are kept at home behind a crucifix, and burned the next year for the ashes of Ash Wednesday.")
            ],
            links: [ce("11432b", "Palm Sunday", "The history of the procession and the Passion"), paschaleSolemnitatis, ce("07435a", "Holy Week", "An overview of the week's rites")],
            season: .lent
        ),
        MassCelebration(
            id: "day.holy-thursday", kind: .greatDay,
            title: "Holy Thursday", latinTitle: "Missa Chrismatis; Missa in Cena Domini",
            when: "Holy Thursday: the Chrism Mass in the morning, the Lord's Supper in the evening",
            summary: "In the morning the bishop blesses the holy oils with his priests. In the evening, the Mass of the Lord's Supper opens the Triduum: the institution of the Eucharist and of the priesthood, and the commandment of love.",
            differences: [
                "Chrism Mass: the bishop blesses the oil of the sick and the oil of catechumens and consecrates the chrism; the priests renew their promises.",
                "At the evening Mass the bells ring during the Gloria, then fall silent until the Easter Vigil.",
                "After the homily the priest may wash the feet of chosen members of the people, as Christ washed the Apostles' feet.",
                "There is no dismissal: the Blessed Sacrament is carried in procession to an altar of repose while the Pange Lingua is sung, and the main altar is stripped bare.",
                "The faithful keep watch before the Lord until midnight."
            ],
            lines: [
                line(.all, "Ubi caritas et amor, Deus ibi est.", "Where charity and love are, there is God."),
                line(.all, "Pange, lingua, gloriosi Corporis mysterium…", "Sing, my tongue, the Saviour's glory, of his Flesh the mystery sing. (Caswall, 1849)")
            ],
            scripture: [
                MassScripture(reference: "John 13:14–15", text: "If then I being your Lord and Master, have washed your feet; you also ought to wash one another's feet. For I have given you an example, that as I have done to you, so you do also."),
                MassScripture(reference: "1 John 4:16", text: "God is charity: and he that abideth in charity, abideth in God, and God in him.")
            ],
            meaning: "The night before he died, Christ gave the Church the Eucharist, made the Apostles priests of the New Covenant, and showed in washing their feet what the Eucharist asks of those who receive it.",
            citation: "Paschale Solemnitatis 35–57; CCC 1337",
            interpretations: [
                MassInterpretation(kind: .history, text: "In 2016 Pope Francis changed the rubric so that those whose feet are washed may be chosen from all the People of God, women as well as men."),
                MassInterpretation(kind: .custom, text: "In the Philippines, Latin America, and elsewhere, the faithful visit seven churches that night — the Visita Iglesia.")
            ],
            links: [
                ce("10068a", "Maundy Thursday", "The chrism, the Lord's Supper, and the stripping of the altars"),
                ce("15557b", "Washing of Feet and Hands", "The history of the Mandatum"),
                see("francis.chrism-2024", "Chrism Mass homily — Pope Francis (2024)", "The meaning of the Chrism Mass",
                    "https://www.vatican.va/content/francesco/en/homilies/2024/documents/20240328-omelia-crisma.html"),
                see("adoremus.feet", "Feet — Adoremus", "The foot-washing rubric and its 2016 change", "https://adoremus.org/2016/03/feet/")
            ],
            season: .paschalTriduum
        ),
        MassCelebration(
            id: "day.good-friday", kind: .greatDay,
            title: "Good Friday", latinTitle: "Celebratio Passionis Domini",
            when: "Good Friday afternoon, around three o'clock",
            summary: "The one day of the year on which no Mass is celebrated anywhere in the world. Instead, the Celebration of the Lord's Passion: the word, the prayers, the Cross, and Communion.",
            differences: [
                "The priest enters in silence and lies prostrate before the bare altar.",
                "The Passion according to St. John is read.",
                "The Solemn Intercessions: ten great prayers, for the Church, the Pope, all the faithful, catechumens, Christian unity, the Jewish people, those who do not believe in Christ, those who do not believe in God, those in public office, and all in tribulation.",
                "The Adoration of the Cross: the Cross is shown — “Behold the wood of the Cross” — and each person comes forward to venerate it while the Reproaches are sung.",
                "Communion, with the Hosts consecrated the night before; all leave in silence.",
                "A day of fasting and abstinence."
            ],
            lines: [
                line(.deacon, "Ecce lignum Crucis, in quo salus mundi pependit.", "Behold the wood of the Cross, on which hung the salvation of the world."),
                line(.people, "Venite, adoremus.", "Come, let us adore."),
                line(.all, "Crux fidelis, inter omnes arbor una nobilis…", "Faithful Cross! above all other, one and only noble Tree! (J. M. Neale, 1851)")
            ],
            scripture: [
                MassScripture(reference: "Isaias 53:5", text: "But he was wounded for our iniquities, he was bruised for our sins: the chastisement of our peace was upon him, and by his bruises we are healed."),
                MassScripture(reference: "John 19:30", text: "Jesus therefore, when he had taken the vinegar, said: It is consummated. And bowing his head, he gave up the ghost.")
            ],
            meaning: "On the day Christ offered himself on the Cross, the Church does not repeat the sacramental offering; she stands at the foot of the Cross, prays for the whole world, and adores the wood on which salvation hung.",
            citation: "Paschale Solemnitatis 58–72",
            interpretations: [
                MassInterpretation(kind: .history, text: "Its older name was the Mass of the Presanctified, because Communion is given from Hosts consecrated (“sanctified”) the day before."),
                MassInterpretation(kind: .custom, text: "Many keep the hours from noon to three in silence, and pray the Stations of the Cross.")
            ],
            links: [
                ce("06643a", "Good Friday", "The Presanctified, the Reproaches, the adoration of the Cross"),
                paschaleSolemnitatis,
                see("adoremus.cross", "Cross or Crucifix on Good Friday? — Adoremus", "The adoration of the Cross",
                    "https://adoremus.org/2022/04/whether-a-cross-or-crucifix-is-to-be-used-for-veneration-on-good-friday/")
            ],
            season: .paschalTriduum
        ),
        MassCelebration(
            id: "day.easter-vigil", kind: .greatDay,
            title: "The Easter Vigil", latinTitle: "Vigilia Paschalis",
            when: "Holy Saturday, after nightfall",
            summary: "The greatest liturgy of the year, in four parts: the service of light, the Liturgy of the Word, Baptism, and the Eucharist.",
            differences: [
                "The Lucernarium: a new fire is blessed outside in the dark; the Paschal candle is marked with the cross, Alpha and Omega, and the year, and carried into the dark church — “Lumen Christi!” — as the light passes to every candle.",
                "The Exsultet, the Easter Proclamation, is sung by the light of the candles.",
                "Up to seven readings from the Old Testament tell the history of salvation; then the Gloria returns with the bells, and the Alleluia is sung again for the first time since Lent.",
                "The Litany of the Saints, the blessing of the baptismal water, and the Baptism and Confirmation of new Christians; all renew their baptismal promises and are sprinkled.",
                "The first Mass of Easter."
            ],
            lines: [
                line(.deacon, "Lumen Christi.", "The light of Christ."),
                line(.people, "Deo gratias.", "Thanks be to God."),
                line(.deacon, "Exsultet iam angelica turba caelorum: exsultent divina mysteria: et pro tanti Regis victoria tuba insonet salutaris.", "Now let the angelic host of heaven exult; let the divine mysteries exult; and for the victory of so great a King let the trumpet of salvation sound."),
                line(.deacon, "O felix culpa, quae talem ac tantum meruit habere Redemptorem!", "O happy fault, that merited so great, so glorious a Redeemer!")
            ],
            scripture: [
                MassScripture(reference: "Romans 6:4", text: "For we are buried together with him by baptism into death; that as Christ is risen from the dead by the glory of the Father, so we also may walk in newness of life."),
                MassScripture(reference: "Exodus 14:29", text: "But the children of Israel marched through the midst of the sea upon dry land, and the waters were to them as a wall on the right hand and on the left.")
            ],
            meaning: "St. Augustine called it “the mother of all holy vigils.” In one night the Church passes with Christ from death to life — through the Red Sea of Baptism — and welcomes new children born of water and the Spirit.",
            citation: "Paschale Solemnitatis 77–96; CCC 1217–1222",
            interpretations: [
                MassInterpretation(kind: .teaching, text: "The whole Vigil must take place at night: it begins after nightfall and ends before daybreak (Paschale Solemnitatis 78)."),
                MassInterpretation(kind: .symbolic, text: "The five grains of incense set in the Paschal candle are Christ's five wounds, now glorious.")
            ],
            links: [
                ce("05730b", "Exultet", "The history of the Easter Proclamation"),
                ce("07424a", "Holy Saturday", "The fire, the candle, the prophecies, and Baptism"),
                ce("11515b", "Paschal Candle", "What the candle signifies"),
                see("adoremus.resurrecting", "Resurrecting Easter — Adoremus", "Why the Vigil needs real darkness", "https://adoremus.org/2022/03/resurrecting-easter/"),
                paschaleSolemnitatis
            ],
            season: .paschalTriduum
        ),
        MassCelebration(
            id: "day.pentecost", kind: .greatDay,
            title: "Pentecost", latinTitle: "Dominica Pentecostes",
            when: "Fifty days after Easter",
            summary: "The close of Easter Time. A Vigil Mass the evening before, and on the day itself the Golden Sequence, sung before the Gospel.",
            differences: [
                "The Vigil may be celebrated in an extended form, with four Old Testament readings, like a small Easter Vigil.",
                "The Sequence, Veni Sancte Spiritus, is sung before the Gospel Acclamation.",
                "Red vestments, for the fire of the Spirit.",
                "The dismissal has its double Alleluia for the last time; afterwards the Paschal candle is moved to the baptistery."
            ],
            lines: [
                line(.all, "Veni, Sancte Spiritus, et emitte caelitus lucis tuae radium.", "Come, Holy Spirit, and send forth from heaven the ray of thy light.")
            ],
            scripture: [
                MassScripture(reference: "Acts 2:1–4", text: "And when the days of the Pentecost were accomplished, they were all together in one place: And suddenly there came a sound from heaven, as of a mighty wind coming, and it filled the whole house where they were sitting. And there appeared to them parted tongues as it were of fire, and it sat upon every one of them: And they were all filled with the Holy Ghost.")
            ],
            meaning: "The fifty days end where the Church began: the Spirit poured out on Mary and the Apostles, sending them to every nation. The Easter mystery is complete.",
            citation: "CCC 731–732, 1287",
            links: [
                ce("15614b", "Pentecost", "The feast, its vigil, and its octave"),
                ce("15342a", "Veni Sancte Spiritus", "The history of the Pentecost Sequence")
            ],
            season: .easter
        )
    ]

    // MARK: The Masses of a life

    private static let occasions: [MassCelebration] = [
        MassCelebration(
            id: "occasion.funeral", kind: .occasion,
            title: "The Funeral Mass", latinTitle: "Missa exsequialis; Missa pro defunctis",
            when: "After a death, usually within a week",
            summary: "The Church's prayer for one who has died, offered at the altar where they were nourished in life.",
            differences: [
                "At the door the coffin is sprinkled with holy water and covered with a white pall, recalling the baptismal garment; the Paschal candle stands beside it.",
                "The homily speaks of the hope of the Resurrection; it is not a eulogy.",
                "After Communion, the Final Commendation: the body is incensed and sprinkled, and the people sing farewell.",
                "The procession leaves to the In Paradisum.",
                "Vestments may be white, violet, or black."
            ],
            lines: [
                line(.all, "Requiem aeternam dona eis, Domine, et lux perpetua luceat eis.", "Eternal rest grant unto them, O Lord, and let perpetual light shine upon them."),
                line(.all, "In paradisum deducant te Angeli; in tuo adventu suscipiant te Martyres, et perducant te in civitatem sanctam Ierusalem.", "May the Angels lead thee into paradise; may the Martyrs receive thee at thy coming, and lead thee into the holy city Jerusalem.")
            ],
            scripture: [
                MassScripture(reference: "John 11:25–26", text: "Jesus said to her: I am the resurrection and the life: he that believeth in me, although he be dead, shall live: And every one that liveth, and believeth in me, shall not die for ever."),
                MassScripture(reference: "2 Machabees 12:46", text: "It is therefore a holy and wholesome thought to pray for the dead, that they may be loosed from sins.")
            ],
            meaning: "The Church commends the dead to the Father's mercy, prays for their purification, and consoles the living with the hope of the Resurrection. Cremation is permitted, but the ashes are to be buried or placed in a sacred place, not scattered or kept at home.",
            citation: "CCC 1680–1690; Ad resurgendum cum Christo (2016)",
            interpretations: [
                MassInterpretation(kind: .history, text: "The older Requiem Mass, in black, omitted the Gloria and the Creed and sang the sequence Dies irae — “Day of wrath.”"),
                MassInterpretation(kind: .custom, text: "Catholics have Masses offered for the dead, especially on the anniversary of a death and in November.")
            ],
            links: [
                ce("12776d", "Requiem Masses", "The history of the Requiem and the Dies irae"),
                see("ccc.p5c", "Catechism 1684–1690", "The celebration of Christian funerals", "https://www.vatican.va/archive/ENG0015/__P5C.HTM"),
                see("adoremus.deceased", "Rite Questions: Saints and the Deceased — Adoremus", "The rules for Funeral Masses",
                    "https://adoremus.org/2024/11/rite-questions-common-questions-and-answers-about-liturgical-celebrations-for-the-saints-and-the-deceased/")
            ]
        ),
        MassCelebration(
            id: "occasion.wedding", kind: .occasion,
            title: "The Nuptial Mass", latinTitle: "Missa pro sponsis",
            when: "A wedding between Catholics, usually within Mass",
            summary: "The bride and groom marry each other before the Church, and their marriage is sealed at the altar.",
            differences: [
                "After the homily, the priest asks whether they come freely, will love and honour each other for life, and will accept children lovingly from God.",
                "They exchange their consent — in the Latin Church the spouses themselves are the ministers of the sacrament; the priest receives their consent in the name of the Church.",
                "The rings are blessed and exchanged.",
                "After the Lord's Prayer, the priest gives the solemn Nuptial Blessing over the bride and groom.",
                "When a Catholic marries a baptized non-Catholic, the wedding is usually celebrated without Mass."
            ],
            scripture: [
                MassScripture(reference: "Matthew 19:6", text: "Therefore now they are not two, but one flesh. What therefore God hath joined together, let no man put asunder."),
                MassScripture(reference: "John 2:1–2", text: "And the third day, there was a marriage in Cana of Galilee: and the mother of Jesus was there. And Jesus also was invited, and his disciples, to the marriage.")
            ],
            meaning: "Marriage is celebrated within the Mass because the self-gift of husband and wife is joined to Christ's self-gift to the Church, which the Eucharist makes present.",
            citation: "CCC 1621–1624",
            links: [
                ce("10005a", "Nuptial Mass", "The history of the Nuptial Mass"),
                see("ccc.p52", "Catechism 1621–1624", "The celebration of marriage", "https://www.vatican.va/archive/ENG0015/__P52.HTM"),
                see("adoremus.nuptial", "Matrimony and the Nuptial Blessing — Adoremus", "The Nuptial Blessing as an epiclesis",
                    "https://adoremus.org/2015/11/introduction-sacrament-matrimony-nuptial-blessing/")
            ]
        ),
        MassCelebration(
            id: "occasion.confirmation-ordination", kind: .occasion,
            title: "Confirmation and Ordination", latinTitle: "Confirmatio; Ordinatio",
            when: "Usually with the bishop, after the Gospel",
            summary: "Both sacraments are normally given within Mass, after the Gospel and homily, so that they lead into the Eucharist.",
            differences: [
                "Confirmation: the candidates renew their baptismal promises; the bishop extends his hands over them and anoints each on the forehead with chrism.",
                "Ordination: the candidate is presented and chosen, promises obedience, and lies prostrate while the Litany of the Saints is sung.",
                "The bishop lays hands on him in silence — the essential sign — and says the prayer of ordination.",
                "A new priest's hands are anointed with chrism, and he receives the paten and chalice; a deacon receives the Book of the Gospels."
            ],
            lines: [
                line(.priest, "Accipe signaculum doni Spiritus Sancti.", "Receive the seal of the gift of the Holy Spirit. (Confirmation)")
            ],
            scripture: [
                MassScripture(reference: "Acts 8:17", text: "Then they laid their hands upon them, and they received the Holy Ghost."),
                MassScripture(reference: "2 Timothy 1:6", text: "For which cause I admonish thee, that thou stir up the grace of God which is in thee, by the imposition of my hands.")
            ],
            meaning: "The laying on of hands goes back to the Apostles. Celebrated at Mass, Confirmation completes Baptism on the way to the altar, and ordination gives the Church the ministers of the altar.",
            citation: "CCC 1293–1301, 1572–1574",
            links: [
                see("ccc.p3r", "Catechism 1293–1301", "The signs and rite of Confirmation", "https://www.vatican.va/archive/ENG0015/__P3R.HTM"),
                see("ccc.p4v", "Catechism 1572–1574", "The celebration of ordination", "https://www.vatican.va/archive/ENG0015/__P4V.HTM"),
                ce("04215b", "Confirmation", "The history of the rite"),
                ce("11279a", "Holy Orders", "The history of ordination")
            ]
        )
    ]

    // MARK: Choices within the Mass

    private static let choices = MassCelebration(
        id: "options.within-the-mass", kind: .options,
        title: "The choices the Missal gives", latinTitle: "Optiones in Missali",
        when: "At every Mass",
        summary: "The Mass is always the same Mass, but the Missal offers choices — so one Sunday's Mass can sound different from the next, or from the parish down the road.",
        differences: [
            "The Penitential Act: the Confiteor; a short dialogue (“Have mercy on us, O Lord. — For we have sinned against thee.”); or invocations with the Kyrie. On Sundays, the sprinkling with holy water may replace it.",
            "The Creed: the Nicene Creed, or — especially in Lent and Easter Time — the Apostles' Creed, the baptismal creed of the Roman Church.",
            "The Eucharistic Prayer: the Roman Canon (I), the short Prayer II, Prayer III, Prayer IV with its own preface, two for Reconciliation, and four for Various Needs — with nearly a hundred prefaces for the seasons and feasts.",
            "The Mystery of Faith: three acclamations to choose from.",
            "Communion: under the form of bread alone, or under both kinds; on the tongue or in the hand; standing or kneeling.",
            "The Dismissal: four forms, including “Go and announce the Gospel of the Lord” and “Go in peace, glorifying the Lord by your life.”",
            "The music: the Missal's own chants — the Entrance, Offertory, and Communion antiphons — or suitable hymns; in Latin or the people's language."
        ],
        meaning: "The choices serve the day, the season, and the people gathered — never the taste of the moment. What may not change is laid down by the Church, and no one, “even if he be a priest, may add, remove, or change anything in the liturgy on his own authority.”",
        citation: "Sacrosanctum Concilium 22; GIRM 24, 51–52, 67–68, 364–365",
        links: [
            see("girm", "General Instruction of the Roman Missal", "51–52, 67–68, 364–365: the choices and when to make them",
                "https://www.vatican.va/roman_curia/congregations/ccdds/documents/rc_con_ccdds_doc_20030317_ordinamento-messale_en.html"),
            see("adoremus.order", "On the Order of Mass — Adoremus", "The penitential options, the Kyrie, and the four dismissals", "https://adoremus.org/2020/11/on-the-order-of-mass/"),
            see("adoremus.arinze", "Cardinal Arinze Reports Missal Changes — Adoremus", "Where the new dismissals came from",
                "https://adoremus.org/2008/11/cardinal-arinze-reports-missal-changes-to-synod/"),
            ce("01793a", "Asperges", "The sprinkling rite"),
            MassGuide.eucharisticPrayers
        ]
    )

    /// The choices the Missal gives at each part, shown on that part's page.
    static let options: [String: [String]] = [
        "mass.penitential": [
            "The Confiteor (given here).",
            "A short dialogue: “Have mercy on us, O Lord. — For we have sinned against thee. — Show us, O Lord, thy mercy. — And grant us thy salvation.” (Miserere nostri, Domine…)",
            "Invocations of Christ, each answered “Lord, have mercy” or “Christ, have mercy.”",
            "On Sundays, especially in Easter Time, the blessing and sprinkling of water in memory of Baptism."
        ],
        "mass.kyrie": ["Said after the Confiteor or the short dialogue; already included when the invocations are used."],
        "mass.gloria": ["Sung on Sundays outside Advent and Lent, on solemnities and feasts, and at special celebrations; otherwise omitted."],
        "mass.readings": ["On weekdays one reading before the psalm; on Sundays and solemnities two. The psalm may be sung or said, and on some days replaced by a seasonal psalm."],
        "mass.creed": ["The Nicene-Constantinopolitan Creed, or the Apostles' Creed, especially in Lent and Easter Time. Said on Sundays and solemnities."],
        "mass.preface": ["Nearly a hundred prefaces, for the seasons, the feasts of the Lord, Our Lady, the saints, and the dead."],
        "mass.epiclesis": ["Eucharistic Prayer I (the Roman Canon), II, III, or IV; two for Reconciliation; four for Various Needs."],
        "mass.mystery-of-faith": [
            "“We proclaim thy death, O Lord…” (Mortem tuam annuntiamus)",
            "“As often as we eat this bread and drink this chalice…” (Quotiescumque manducamus)",
            "“Save us, Saviour of the world…” (Salvator mundi)"
        ],
        "mass.communion": ["Under the form of bread alone, or under both kinds. On the tongue or, where permitted, in the hand. Standing or kneeling."],
        "mass.dismissal": [
            "Ite, missa est — “Go, it is the dismissal.”",
            "Ite ad Evangelium Domini nuntiandum — “Go and announce the Gospel of the Lord.”",
            "Ite in pace, glorificando vita vestra Dominum — “Go in peace, glorifying the Lord by your life.”",
            "Ite in pace — “Go in peace.”",
            "In the Easter octave and at Pentecost, a double Alleluia is added."
        ]
    ]
}
