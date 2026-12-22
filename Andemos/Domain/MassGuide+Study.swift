//
//  MassGuide+Study.swift
//  Andemos
//
//  Where to read further on each part of the Mass: the Church's documents,
//  Pope Francis's catecheses on the Mass (2017–18), the Catholic Encyclopedia
//  (1907–1913), the Fathers, and Adoremus. Every link was checked to load and
//  to be the page named (December 2026). Links only — the text stays with its
//  publisher.
//

import Foundation

nonisolated extension MassGuide {

    private static func link(_ id: String, _ title: String, _ detail: String, _ url: String) -> MassStudyLink {
        MassStudyLink(id: id, title: title, detail: detail, urlString: url)
    }

    private static func encyclopedia(_ page: String, _ title: String, _ detail: String) -> MassStudyLink {
        link("ce.\(page)", "\(title) — Catholic Encyclopedia", detail, "https://www.newadvent.org/cathen/\(page).htm")
    }

    private static func catechesis(_ date: String, _ title: String, _ detail: String) -> MassStudyLink {
        let year = date.prefix(4)
        return link("francis.\(date)", "\(title) — Pope Francis", detail,
                    "https://www.vatican.va/content/francesco/en/audiences/\(year)/documents/papa-francesco_\(date)_udienza-generale.html")
    }

    private static let girmLink = link("girm", "General Instruction of the Roman Missal", "The Church's own instruction on every part of the Mass",
                                       "https://www.vatican.va/roman_curia/congregations/ccdds/documents/rc_con_ccdds_doc_20030317_ordinamento-messale_en.html")
    private static let sacramentumCaritatis = link("sacramentum-caritatis", "Sacramentum Caritatis — Benedict XVI", "On the Eucharist; §§49–51 on the peace, Communion, and the dismissal",
                                                   "https://www.vatican.va/content/benedict-xvi/en/apost_exhortations/documents/hf_ben-xvi_exh_20070222_sacramentum-caritatis.html")
    private static let catechismSacrifice = link("ccc.p41", "Catechism 1356–1381", "Thanksgiving, memorial, sacrifice, and real presence",
                                                 "https://www.vatican.va/archive/ENG0015/__P41.HTM")

    /// Reading for the whole Mass.
    static let generalStudy: [MassStudyLink] = [
        girmLink,
        link("sacrosanctum-concilium", "Sacrosanctum Concilium — Vatican II", "The Council's constitution on the liturgy",
             "https://www.vatican.va/archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19631204_sacrosanctum-concilium_en.html"),
        link("ecclesia-de-eucharistia", "Ecclesia de Eucharistia — St. John Paul II", "The Eucharist and the Church",
             "https://www.vatican.va/content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_20030417_eccl-de-euch.html"),
        link("dominicae-cenae", "Dominicae Cenae — St. John Paul II", "The mystery and worship of the Eucharist",
             "https://www.vatican.va/content/john-paul-ii/en/letters/1980/documents/hf_jp-ii_let_19800224_dominicae-cenae.html"),
        sacramentumCaritatis,
        link("desiderio-desideravi", "Desiderio Desideravi — Pope Francis", "On the liturgical formation of the People of God",
             "https://www.vatican.va/content/francesco/en/apost_letters/documents/20220629-lettera-ap-desiderio-desideravi.html"),
        link("redemptionis-sacramentum", "Redemptionis Sacramentum", "Norms for celebrating the Eucharist rightly",
             "https://www.vatican.va/roman_curia/congregations/ccdds/documents/rc_con_ccdds_doc_20040423_redemptionis-sacramentum_en.html"),
        link("ccc.p40", "Catechism 1345–1355", "The Catechism's outline of the Mass, from St. Justin Martyr",
             "https://www.vatican.va/archive/ENG0015/__P40.HTM"),
        catechismSacrifice,
        catechesis("20171108", "Catechesis on the Mass, 1", "The first of fifteen general audiences on the Mass"),
        link("usccb.parts", "Parts of the Mass — USCCB (PDF)", "A one-page outline of every part", "https://www.usccb.org/resources/parts-of-the-mass.pdf"),
        encyclopedia("09790b", "Liturgy of the Mass", "Adrian Fortescue's history of the Roman Mass, part by part"),
        encyclopedia("10006a", "Sacrifice of the Mass", "The theology of the Mass as sacrifice"),
        link("fortescue", "Fortescue, The Mass: A Study of the Roman Liturgy (1912)", "The classic history of the Roman Rite — Internet Archive",
             "https://archive.org/details/cu31924029398553"),
        link("gihr", "Gihr, The Holy Sacrifice of the Mass (1902)", "Every prayer explained, dogmatically and devotionally — Internet Archive",
             "https://archive.org/details/holysacrificeofm00gihriala"),
        link("adoremus.order", "On the Order of Mass — Adoremus", "The rubrics and history of the Order of Mass",
             "https://adoremus.org/2020/11/on-the-order-of-mass/")
    ]

    /// Reading for each part, by part id.
    static let study: [String: [MassStudyLink]] = [
        "mass.entrance": [
            catechesis("20171220", "The Introductory Rites", "The procession, the Sign of the Cross, and the greeting"),
            encyclopedia("08081a", "Introit", "The history of the entrance chant"),
            encyclopedia("05114a", "Dominus Vobiscum", "The origin and meaning of the greeting"),
            link("adoremus.introductory", "The Introductory Rites — Adoremus", "The ceremonies from the entrance to the Collect",
                 "https://adoremus.org/2019/04/liturgical-traditions-the-introductory-rites-for-mass/")
        ],
        "mass.penitential": [
            catechesis("20180103", "The Penitential Act", "Why the Mass begins by asking for mercy"),
            link("adoremus.penitential", "The Penitential Act: What It Is and Isn't — Adoremus", "Its forms, and why it is not sacramental absolution",
                 "https://adoremus.org/2025/03/the-penitential-act-of-the-mass-what-it-is-and-what-it-is-not/"),
            encyclopedia("04222a", "Confiteor", "The history of the Confiteor"),
            encyclopedia("01793a", "Asperges", "The sprinkling with holy water that may take its place")
        ],
        "mass.kyrie": [
            encyclopedia("08714a", "Kyrie Eleison", "Its Greek origin and roots in a litany")
        ],
        "mass.gloria": [
            encyclopedia("06583a", "Gloria in Excelsis Deo", "Its origin as an Eastern morning hymn"),
            catechesis("20180110", "The Gloria and the Collect", "Praise, silence, and the opening prayer"),
            link("adoremus.gloria", "The Mass in Slow Motion: The Gloria — Adoremus", "The Gloria, line by line",
                 "https://adoremus.org/2015/02/the-mass-in-slow-motionthe-gloria/")
        ],
        "mass.collect": [
            encyclopedia("04103a", "Collect", "The form and history of the Roman collect"),
            encyclopedia("11295a", "Oremus", "The invitation “Let us pray”")
        ],
        "mass.readings": [
            catechesis("20180131", "The Liturgy of the Word", "God speaking to his people"),
            link("verbum-domini", "Verbum Domini — Benedict XVI", "The word of God in the life and mission of the Church",
                 "https://www.vatican.va/content/benedict-xvi/en/apost_exhortations/documents/hf_ben-xvi_exh_20100930_verbum-domini.html"),
            link("just.lectionary", "Overview of the Lectionary — Felix Just, S.J.", "How the three-year cycle of readings is built",
                 "https://catholic-resources.org/Lectionary/Overview.htm"),
            encyclopedia("06715a", "Gradual", "The origin of the psalm between the readings")
        ],
        "mass.alleluia": [
            encyclopedia("01319b", "Alleluia", "The Hebrew word and its use in the liturgy")
        ],
        "mass.gospel": [
            encyclopedia("06659a", "Gospel in the Liturgy", "The ceremonies that honour the Gospel book"),
            catechesis("20180207", "The Gospel and the Homily", "Christ speaks in the Gospel")
        ],
        "mass.homily": [
            link("homiletic-directory", "Homiletic Directory", "The nature and purpose of the homily",
                 "https://www.vatican.va/roman_curia/congregations/ccdds/documents/rc_con_ccdds_doc_20140629_direttorio-omiletico_en.html"),
            link("evangelii-gaudium", "Evangelii Gaudium §§135–159 — Pope Francis", "On preaching the homily",
                 "https://www.vatican.va/content/francesco/en/apost_exhortations/documents/papa-francesco_esortazione-ap_20131124_evangelii-gaudium.html"),
            encyclopedia("07448a", "Homily", "The history of preaching at Mass")
        ],
        "mass.creed": [
            catechesis("20180214", "The Creed and the Universal Prayer", "Professing the faith and praying for all"),
            encyclopedia("11049a", "Nicene Creed", "Its text and the councils behind it"),
            encyclopedia("04478a", "Creed", "The creeds, and their use at Mass")
        ],
        "mass.universal-prayer": [
            encyclopedia("08070a", "Intercession", "The theology of praying for others")
        ],
        "mass.offertory": [
            catechesis("20180228", "The Presentation of the Gifts", "The meaning of offering bread and wine"),
            link("adoremus.gifts1", "The Preparation of the Gifts, I — Adoremus", "The old and new offertory rites compared",
                 "https://adoremus.org/2019/10/the-preparation-of-the-gifts-and-the-altar-part-i/"),
            link("adoremus.gifts2", "The Preparation of the Gifts, II — Adoremus", "The procession, the washing of hands, “Pray, brethren”",
                 "https://adoremus.org/2019/11/the-preparation-of-the-gifts-and-the-altar-part-ii/"),
            encyclopedia("11217a", "Offertory", "The history of the offertory"),
            encyclopedia("11269b", "Orate Fratres", "The “Pray, brethren” dialogue")
        ],
        "mass.preface": [
            catechesis("20180307", "The Eucharistic Prayer", "From the Preface to the Great Amen"),
            encyclopedia("12384a", "Preface", "The Sursum corda dialogue and the Prefaces")
        ],
        "mass.sanctus": [
            encyclopedia("13432a", "Sanctus", "Its origin in Isaiah 6 and the early liturgies"),
            encyclopedia("07472b", "Hosanna", "What “Hosanna” means")
        ],
        "mass.epiclesis": [
            encyclopedia("05502a", "Epiklesis", "Calling down the Holy Spirit, East and West"),
            link("adoremus.ep1", "The Eucharistic Prayer, I — Adoremus", "The gestures and words at the epiclesis",
                 "https://adoremus.org/2020/01/liturgical-traditions-the-eucharistic-prayer-part-i/")
        ],
        "mass.consecration": [
            link("mysterium-fidei", "Mysterium Fidei — St. Paul VI", "On the doctrine and worship of the Eucharist",
                 "https://www.vatican.va/content/paul-vi/en/encyclicals/documents/hf_p-vi_enc_03091965_mysterium.html"),
            encyclopedia("05573a", "The Real Presence", "The doctrine of the Real Presence and transubstantiation"),
            encyclopedia("05380b", "Elevation", "How the elevation of the Host began, around 1200"),
            catechismSacrifice
        ],
        "mass.mystery-of-faith": [
            link("adoremus.mystery", "How Shall We Proclaim the Mystery of Faith? — Adoremus", "Why the words moved out of the consecration",
                 "https://adoremus.org/2007/12/how-shall-we-proclaim-the-mystery-of-faith/")
        ],
        "mass.anamnesis": [
            encyclopedia("03255c", "Canon of the Mass", "The Roman Canon, prayer by prayer"),
            link("adoremus.ep2", "The Eucharistic Prayer, II — Adoremus", "From the anamnesis to the doxology",
                 "https://adoremus.org/2020/02/liturgical-traditions-the-eucharistic-prayer-part-ii/")
        ],
        "mass.doxology": [
            encyclopedia("05150a", "Doxology", "Doxologies in the liturgy"),
            encyclopedia("01407b", "Amen", "The Amen, and the Great Amen")
        ],
        "mass.lords-prayer": [
            catechesis("20180314", "The Our Father and the Breaking of the Bread", "Preparing to receive Communion"),
            link("ccc.p9v", "Catechism 2759–2766", "The Lord's Prayer, “the summary of the whole Gospel”",
                 "https://www.vatican.va/archive/ENG0015/__P9V.HTM"),
            encyclopedia("09356a", "Lord's Prayer", "Its text and its place in the liturgy"),
            encyclopedia("05399c", "Embolism", "The “Deliver us” prayer that follows it")
        ],
        "mass.peace": [
            encyclopedia("11595a", "Pax", "The history of the kiss of peace"),
            link("adoremus.communion1", "The Rite of Communion, I — Adoremus", "The peace, the fraction, and “Behold the Lamb”",
                 "https://adoremus.org/2020/06/liturgical-traditions-the-rite-of-communion-part-i/"),
            sacramentumCaritatis
        ],
        "mass.agnus-dei": [
            encyclopedia("01221a", "Agnus Dei", "Brought into the Mass by Pope St. Sergius I"),
            link("adoremus.agnus", "Agnus Dei — Adoremus", "The meaning and use of the Lamb of God", "https://adoremus.org/2002/12/agnus-dei/")
        ],
        "mass.ecce-agnus": [
            link("adoremus.ecce", "Ecce, Agnus Dei! — Adoremus", "Its roots in John 1:29 and Revelation 19:9", "https://adoremus.org/2025/03/ecce-agnus-dei/"),
            link("adoremus.called", "Blessed Are Those Who Are Called — Adoremus", "On “Lord, I am not worthy” and the supper of the Lamb",
                 "https://adoremus.org/2007/12/blessed-are-those-who-are-called/")
        ],
        "mass.communion": [
            catechesis("20180321", "Communion", "Receiving the Lord"),
            link("ccc.p42", "Catechism 1382–1401", "Communion, the Paschal banquet", "https://www.vatican.va/archive/ENG0015/__P42.HTM"),
            encyclopedia("07402a", "Holy Communion", "The doctrine and history of Communion"),
            encyclopedia("04169b", "Communion Antiphon", "The chant sung during Communion")
        ],
        "mass.after-communion": [
            encyclopedia("12318b", "Postcommunion", "The history of the prayer after Communion"),
            catechesis("20180404", "The Concluding Rites", "Thanksgiving, and being sent")
        ],
        "mass.dismissal": [
            encyclopedia("08253a", "Ite Missa Est", "What “missa” means, and the dismissal"),
            encyclopedia("04737a", "Deo Gratias", "The people's “Thanks be to God”"),
            sacramentumCaritatis
        ]
    ]

    /// Every page to read further on a part: its own, then the study list.
    static func readings(for part: MassPart) -> [MassStudyLink] {
        var seen = Set<String>()
        return (part.links + (study[part.id] ?? [])).filter { seen.insert($0.id).inserted }
    }
}
