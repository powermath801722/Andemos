//
//  PrimarySources.swift
//  Andemos
//
//  The Church's own texts: the ecumenical councils, the encyclicals, the
//  Fathers, and the foundational documents — each with only its facts (name,
//  dates, place, author) and a link to the Vatican's own text. No summaries
//  and no commentary, so nothing here needs review (Charter 4): the reader
//  goes to the source.
//
//  Every address below was checked against vatican.va when it was added.
//  Where the Vatican publishes no text online, the entry says so and carries
//  no link — never a guessed one.
//

import Foundation

/// One entry in the index.
nonisolated struct PrimarySource: Identifiable, Hashable, Sendable {
    let id: String
    let title: String
    /// Facts only: dates, place, author.
    let detail: String
    let url: URL?
    /// Said when there is no link, or when the text isn't in English.
    var note: String? = nil
}

/// One of the twenty-one ecumenical councils.
nonisolated struct EcumenicalCouncil: Identifiable, Sendable {
    let number: Int
    let name: String
    let years: String
    let place: String
    let popes: String
    let documents: [PrimarySource]
    /// Where the Vatican hosts the council's texts.
    let url: URL?
    let note: String?

    var id: Int { number }
}

nonisolated enum PrimarySources {

    private static let vatican = "https://www.vatican.va"

    private static func link(_ path: String) -> URL? { URL(string: vatican + path) }

    /// Any entry in the index, the Doctors included, by its id.
    static func source(id: String) -> PrimarySource? {
        (vaticanII + vaticanI + encyclicalIndexes + landmarkEncyclicals + fathers + foundations
         + DoctorsOfTheChurch.all.map(\.source)).first { $0.id == id }
    }

    /// One part of the Code of Canon Law, at the Vatican.
    static func canonLaw(_ page: String, title: String, detail: String) -> PrimarySource {
        PrimarySource(id: "cic.\(page)", title: title, detail: detail,
                      url: link("/archive/cod-iuris-canonici/eng/documents/cic_\(page)_en.html"))
    }

    // MARK: Councils

    /// The Second Vatican Council's sixteen documents.
    static let vaticanII: [PrimarySource] = [
        PrimarySource(id: "vat2.lumen-gentium", title: "Lumen Gentium", detail: "Dogmatic Constitution on the Church · 1964", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19641121_lumen-gentium_en.html")),
        PrimarySource(id: "vat2.dei-verbum", title: "Dei Verbum", detail: "Dogmatic Constitution on Divine Revelation · 1965", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19651118_dei-verbum_en.html")),
        PrimarySource(id: "vat2.sacrosanctum-concilium", title: "Sacrosanctum Concilium", detail: "Constitution on the Sacred Liturgy · 1963", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19631204_sacrosanctum-concilium_en.html")),
        PrimarySource(id: "vat2.gaudium-et-spes", title: "Gaudium et Spes", detail: "Pastoral Constitution on the Church in the Modern World · 1965", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_const_19651207_gaudium-et-spes_en.html")),
        PrimarySource(id: "vat2.christus-dominus", title: "Christus Dominus", detail: "Decree on the Pastoral Office of Bishops · 1965", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_decree_19651028_christus-dominus_en.html")),
        PrimarySource(id: "vat2.presbyterorum-ordinis", title: "Presbyterorum Ordinis", detail: "Decree on the Ministry and Life of Priests · 1965", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_decree_19651207_presbyterorum-ordinis_en.html")),
        PrimarySource(id: "vat2.optatam-totius", title: "Optatam Totius", detail: "Decree on Priestly Training · 1965", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_decree_19651028_optatam-totius_en.html")),
        PrimarySource(id: "vat2.perfectae-caritatis", title: "Perfectae Caritatis", detail: "Decree on the Renewal of Religious Life · 1965", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_decree_19651028_perfectae-caritatis_en.html")),
        PrimarySource(id: "vat2.apostolicam-actuositatem", title: "Apostolicam Actuositatem", detail: "Decree on the Apostolate of the Laity · 1965", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_decree_19651118_apostolicam-actuositatem_en.html")),
        PrimarySource(id: "vat2.ad-gentes", title: "Ad Gentes", detail: "Decree on the Mission Activity of the Church · 1965", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_decree_19651207_ad-gentes_en.html")),
        PrimarySource(id: "vat2.unitatis-redintegratio", title: "Unitatis Redintegratio", detail: "Decree on Ecumenism · 1964", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_decree_19641121_unitatis-redintegratio_en.html")),
        PrimarySource(id: "vat2.orientalium-ecclesiarum", title: "Orientalium Ecclesiarum", detail: "Decree on the Catholic Churches of the Eastern Rite · 1964", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_decree_19641121_orientalium-ecclesiarum_en.html")),
        PrimarySource(id: "vat2.inter-mirifica", title: "Inter Mirifica", detail: "Decree on the Media of Social Communications · 1963", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_decree_19631204_inter-mirifica_en.html")),
        PrimarySource(id: "vat2.dignitatis-humanae", title: "Dignitatis Humanae", detail: "Declaration on Religious Freedom · 1965", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_decl_19651207_dignitatis-humanae_en.html")),
        PrimarySource(id: "vat2.nostra-aetate", title: "Nostra Aetate", detail: "Declaration on the Relation of the Church to Non-Christian Religions · 1965", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_decl_19651028_nostra-aetate_en.html")),
        PrimarySource(id: "vat2.gravissimum-educationis", title: "Gravissimum Educationis", detail: "Declaration on Christian Education · 1965", url: link("/archive/hist_councils/ii_vatican_council/documents/vat-ii_decl_19651028_gravissimum-educationis_en.html"))
    ]

    static let vaticanI: [PrimarySource] = [
        PrimarySource(id: "vat1.dei-filius", title: "Dei Filius", detail: "Dogmatic Constitution on the Catholic Faith · 1870",
                      url: link("/archive/hist_councils/i-vatican-council/index.htm"), note: "Published by the Vatican in Latin and Italian."),
        PrimarySource(id: "vat1.pastor-aeternus", title: "Pastor Aeternus", detail: "Dogmatic Constitution on the Church of Christ · 1870",
                      url: link("/archive/hist_councils/i-vatican-council/index.htm"), note: "Published by the Vatican in Latin and Italian.")
    ]

    private static func newAdvent(_ path: String) -> URL? { URL(string: "https://www.newadvent.org/" + path) }

    /// Councils 1–7: their creeds, canons, and decrees in English, from the
    /// Nicene and Post-Nicene Fathers at New Advent.
    private static let decreesAtNewAdvent = "Opens its canons and decrees in English, at New Advent. The Vatican doesn’t publish them online."
    /// Councils 8–19: no English text is published by the Vatican or New
    /// Advent, so the link opens the Catholic Encyclopedia's article.
    private static let articleAtNewAdvent = "Opens the Catholic Encyclopedia’s article on it, at New Advent. The Vatican doesn’t publish its texts online."

    static let councils: [EcumenicalCouncil] = [
        EcumenicalCouncil(number: 1, name: "First Council of Nicaea", years: "325", place: "Nicaea", popes: "Sylvester I", documents: [], url: newAdvent("fathers/3801.htm"), note: decreesAtNewAdvent),
        EcumenicalCouncil(number: 2, name: "First Council of Constantinople", years: "381", place: "Constantinople", popes: "Damasus I", documents: [], url: newAdvent("fathers/3808.htm"), note: decreesAtNewAdvent),
        EcumenicalCouncil(number: 3, name: "Council of Ephesus", years: "431", place: "Ephesus", popes: "Celestine I", documents: [], url: newAdvent("fathers/3810.htm"), note: decreesAtNewAdvent),
        EcumenicalCouncil(number: 4, name: "Council of Chalcedon", years: "451", place: "Chalcedon", popes: "Leo I", documents: [], url: newAdvent("fathers/3811.htm"), note: decreesAtNewAdvent),
        EcumenicalCouncil(number: 5, name: "Second Council of Constantinople", years: "553", place: "Constantinople", popes: "Vigilius", documents: [], url: newAdvent("fathers/3812.htm"), note: decreesAtNewAdvent),
        EcumenicalCouncil(number: 6, name: "Third Council of Constantinople", years: "680–681", place: "Constantinople", popes: "Agatho; Leo II", documents: [], url: newAdvent("fathers/3813.htm"), note: decreesAtNewAdvent),
        EcumenicalCouncil(number: 7, name: "Second Council of Nicaea", years: "787", place: "Nicaea", popes: "Adrian I", documents: [], url: newAdvent("fathers/3819.htm"), note: decreesAtNewAdvent),
        EcumenicalCouncil(number: 8, name: "Fourth Council of Constantinople", years: "869–870", place: "Constantinople", popes: "Adrian II", documents: [], url: newAdvent("cathen/04310b.htm"), note: articleAtNewAdvent),
        EcumenicalCouncil(number: 9, name: "First Lateran Council", years: "1123", place: "Rome", popes: "Callistus II", documents: [], url: newAdvent("cathen/09016b.htm"), note: articleAtNewAdvent),
        EcumenicalCouncil(number: 10, name: "Second Lateran Council", years: "1139", place: "Rome", popes: "Innocent II", documents: [], url: newAdvent("cathen/09017a.htm"), note: articleAtNewAdvent),
        EcumenicalCouncil(number: 11, name: "Third Lateran Council", years: "1179", place: "Rome", popes: "Alexander III", documents: [], url: newAdvent("cathen/09017b.htm"), note: articleAtNewAdvent),
        EcumenicalCouncil(number: 12, name: "Fourth Lateran Council", years: "1215", place: "Rome", popes: "Innocent III", documents: [], url: newAdvent("cathen/09018a.htm"), note: articleAtNewAdvent),
        EcumenicalCouncil(number: 13, name: "First Council of Lyon", years: "1245", place: "Lyon", popes: "Innocent IV", documents: [], url: newAdvent("cathen/09476b.htm"), note: articleAtNewAdvent),
        EcumenicalCouncil(number: 14, name: "Second Council of Lyon", years: "1274", place: "Lyon", popes: "Gregory X", documents: [], url: newAdvent("cathen/09476c.htm"), note: articleAtNewAdvent),
        EcumenicalCouncil(number: 15, name: "Council of Vienne", years: "1311–1312", place: "Vienne", popes: "Clement V", documents: [], url: newAdvent("cathen/15423a.htm"), note: articleAtNewAdvent),
        EcumenicalCouncil(number: 16, name: "Council of Constance", years: "1414–1418", place: "Constance", popes: "Martin V, elected at the council", documents: [], url: newAdvent("cathen/04288a.htm"), note: articleAtNewAdvent),
        EcumenicalCouncil(number: 17, name: "Council of Basel–Ferrara–Florence", years: "1431–1445", place: "Basel, Ferrara, and Florence", popes: "Eugene IV", documents: [], url: newAdvent("cathen/06111a.htm"), note: articleAtNewAdvent),
        EcumenicalCouncil(number: 18, name: "Fifth Lateran Council", years: "1512–1517", place: "Rome", popes: "Julius II; Leo X", documents: [], url: newAdvent("cathen/09018b.htm"), note: articleAtNewAdvent),
        EcumenicalCouncil(number: 19, name: "Council of Trent", years: "1545–1563", place: "Trent", popes: "Paul III; Julius III; Pius IV", documents: [], url: newAdvent("cathen/15030c.htm"), note: articleAtNewAdvent),
        EcumenicalCouncil(number: 20, name: "First Vatican Council", years: "1869–1870", place: "Rome", popes: "Pius IX", documents: vaticanI, url: link("/archive/hist_councils/i-vatican-council/index.htm"), note: "Published by the Vatican in Latin and Italian."),
        EcumenicalCouncil(number: 21, name: "Second Vatican Council", years: "1962–1965", place: "Rome", popes: "John XXIII; Paul VI", documents: vaticanII, url: link("/archive/hist_councils/ii_vatican_council/index.htm"), note: nil)
    ]

    // MARK: Encyclicals

    /// Each pope's encyclicals, as the Vatican indexes them, most recent first.
    static let encyclicalIndexes: [PrimarySource] = [
        PrimarySource(id: "popes.leo-xiv", title: "Leo XIV", detail: "Pope, 2025–", url: link("/content/leo-xiv/en/encyclicals.index.html")),
        PrimarySource(id: "popes.francesco", title: "Francis", detail: "Pope, 2013–2025", url: link("/content/francesco/en/encyclicals.index.html")),
        PrimarySource(id: "popes.benedict-xvi", title: "Benedict XVI", detail: "Pope, 2005–2013", url: link("/content/benedict-xvi/en/encyclicals.index.html")),
        PrimarySource(id: "popes.john-paul-ii", title: "John Paul II", detail: "Pope, 1978–2005", url: link("/content/john-paul-ii/en/encyclicals.index.html")),
        PrimarySource(id: "popes.paul-vi", title: "Paul VI", detail: "Pope, 1963–1978", url: link("/content/paul-vi/en/encyclicals.index.html")),
        PrimarySource(id: "popes.john-xxiii", title: "John XXIII", detail: "Pope, 1958–1963", url: link("/content/john-xxiii/en/encyclicals.index.html")),
        PrimarySource(id: "popes.pius-xii", title: "Pius XII", detail: "Pope, 1939–1958", url: link("/content/pius-xii/en/encyclicals.index.html")),
        PrimarySource(id: "popes.pius-xi", title: "Pius XI", detail: "Pope, 1922–1939", url: link("/content/pius-xi/en/encyclicals.index.html")),
        PrimarySource(id: "popes.benedict-xv", title: "Benedict XV", detail: "Pope, 1914–1922", url: link("/content/benedict-xv/en/encyclicals.index.html")),
        PrimarySource(id: "popes.pius-x", title: "Pius X", detail: "Pope, 1903–1914", url: link("/content/pius-x/en/encyclicals.index.html")),
        PrimarySource(id: "popes.leo-xiii", title: "Leo XIII", detail: "Pope, 1878–1903", url: link("/content/leo-xiii/en/encyclicals.index.html"))
    ]

    /// Encyclicals the Church often returns to, in order.
    static let landmarkEncyclicals: [PrimarySource] = [
        PrimarySource(id: "enc.rerum-novarum", title: "Rerum Novarum", detail: "Leo XIII · 1891", url: link("/content/leo-xiii/en/encyclicals/documents/hf_l-xiii_enc_15051891_rerum-novarum.html")),
        PrimarySource(id: "enc.pascendi-dominici-gregis", title: "Pascendi Dominici Gregis", detail: "Pius X · 1907", url: link("/content/pius-x/en/encyclicals/documents/hf_p-x_enc_19070908_pascendi-dominici-gregis.html")),
        PrimarySource(id: "enc.quadragesimo-anno", title: "Quadragesimo Anno", detail: "Pius XI · 1931", url: link("/content/pius-xi/en/encyclicals/documents/hf_p-xi_enc_19310515_quadragesimo-anno.html")),
        PrimarySource(id: "enc.mystici-corporis-christi", title: "Mystici Corporis Christi", detail: "Pius XII · 1943", url: link("/content/pius-xii/en/encyclicals/documents/hf_p-xii_enc_29061943_mystici-corporis-christi.html")),
        PrimarySource(id: "enc.divino-afflante-spiritu", title: "Divino Afflante Spiritu", detail: "Pius XII · 1943", url: link("/content/pius-xii/en/encyclicals/documents/hf_p-xii_enc_30091943_divino-afflante-spiritu.html")),
        PrimarySource(id: "enc.mediator-dei", title: "Mediator Dei", detail: "Pius XII · 1947", url: link("/content/pius-xii/en/encyclicals/documents/hf_p-xii_enc_20111947_mediator-dei.html")),
        PrimarySource(id: "enc.pacem-in-terris", title: "Pacem in Terris", detail: "John XXIII · 1963", url: link("/content/john-xxiii/en/encyclicals/documents/hf_j-xxiii_enc_11041963_pacem.html")),
        PrimarySource(id: "enc.populorum-progressio", title: "Populorum Progressio", detail: "Paul VI · 1967", url: link("/content/paul-vi/en/encyclicals/documents/hf_p-vi_enc_26031967_populorum.html")),
        PrimarySource(id: "enc.humanae-vitae", title: "Humanae Vitae", detail: "Paul VI · 1968", url: link("/content/paul-vi/en/encyclicals/documents/hf_p-vi_enc_25071968_humanae-vitae.html")),
        PrimarySource(id: "enc.redemptor-hominis", title: "Redemptor Hominis", detail: "John Paul II · 1979", url: link("/content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_04031979_redemptor-hominis.html")),
        PrimarySource(id: "enc.laborem-exercens", title: "Laborem Exercens", detail: "John Paul II · 1981", url: link("/content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_14091981_laborem-exercens.html")),
        PrimarySource(id: "enc.redemptoris-missio", title: "Redemptoris Missio", detail: "John Paul II · 1990", url: link("/content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_07121990_redemptoris-missio.html")),
        PrimarySource(id: "enc.veritatis-splendor", title: "Veritatis Splendor", detail: "John Paul II · 1993", url: link("/content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_06081993_veritatis-splendor.html")),
        PrimarySource(id: "enc.evangelium-vitae", title: "Evangelium Vitae", detail: "John Paul II · 1995", url: link("/content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_25031995_evangelium-vitae.html")),
        PrimarySource(id: "enc.fides-et-ratio", title: "Fides et Ratio", detail: "John Paul II · 1998", url: link("/content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_14091998_fides-et-ratio.html")),
        PrimarySource(id: "enc.ecclesia-de-eucharistia", title: "Ecclesia de Eucharistia", detail: "John Paul II · 2003", url: link("/content/john-paul-ii/en/encyclicals/documents/hf_jp-ii_enc_20030417_eccl-de-euch.html")),
        PrimarySource(id: "enc.deus-caritas-est", title: "Deus Caritas Est", detail: "Benedict XVI · 2005", url: link("/content/benedict-xvi/en/encyclicals/documents/hf_ben-xvi_enc_20051225_deus-caritas-est.html")),
        PrimarySource(id: "enc.spe-salvi", title: "Spe Salvi", detail: "Benedict XVI · 2007", url: link("/content/benedict-xvi/en/encyclicals/documents/hf_ben-xvi_enc_20071130_spe-salvi.html")),
        PrimarySource(id: "enc.caritas-in-veritate", title: "Caritas in Veritate", detail: "Benedict XVI · 2009", url: link("/content/benedict-xvi/en/encyclicals/documents/hf_ben-xvi_enc_20090629_caritas-in-veritate.html")),
        PrimarySource(id: "enc.lumen-fidei", title: "Lumen Fidei", detail: "Francis · 2013", url: link("/content/francesco/en/encyclicals/documents/papa-francesco_20130629_enciclica-lumen-fidei.html")),
        PrimarySource(id: "enc.laudato-si", title: "Laudato Si’", detail: "Francis · 2015", url: link("/content/francesco/en/encyclicals/documents/papa-francesco_20150524_enciclica-laudato-si.html")),
        PrimarySource(id: "enc.fratelli-tutti", title: "Fratelli Tutti", detail: "Francis · 2020", url: link("/content/francesco/en/encyclicals/documents/papa-francesco_20201003_enciclica-fratelli-tutti.html")),
        PrimarySource(id: "enc.dilexit-nos", title: "Dilexit Nos", detail: "Francis · 2024", url: link("/content/francesco/en/encyclicals/documents/20241024-enciclica-dilexit-nos.html"))
    ]

    // MARK: Fathers

    /// The Fathers of the Church, in order of their lives. Their writings
    /// aren't published on vatican.va; each links to the general audience in
    /// which Pope Benedict XVI presented them (2007–2008).
    static let fathers: [PrimarySource] = [
        PrimarySource(id: "father.20070307", title: "Saint Clement of Rome", detail: "d. c. 99 · Rome · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070307.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070314", title: "Saint Ignatius of Antioch", detail: "d. c. 107 · Antioch · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070314.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070321", title: "Saint Justin Martyr", detail: "c. 100–165 · Rome · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070321.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070328", title: "Saint Irenaeus of Lyon", detail: "c. 130–202 · Lyon · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070328.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070418", title: "Clement of Alexandria", detail: "c. 150–215 · Alexandria · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070418.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070425", title: "Origen of Alexandria", detail: "c. 185–254 · Alexandria and Caesarea · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070425.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070530", title: "Tertullian", detail: "c. 155–220 · Carthage · wrote in Latin", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070530.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070606", title: "Saint Cyprian of Carthage", detail: "d. 258 · Carthage · wrote in Latin", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070606.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070613", title: "Eusebius of Caesarea", detail: "c. 260–340 · Caesarea · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070613.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20071121", title: "Aphraates", detail: "c. 270–345 · Persia · wrote in Syriac", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20071121.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070620", title: "Saint Athanasius", detail: "c. 296–373 · Alexandria · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070620.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20071128", title: "Saint Ephrem the Syrian", detail: "c. 306–373 · Nisibis and Edessa · wrote in Syriac", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20071128.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20071010", title: "Saint Hilary of Poitiers", detail: "c. 310–367 · Poitiers · wrote in Latin", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20071010.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20071017", title: "Saint Eusebius of Vercelli", detail: "c. 283–371 · Vercelli · wrote in Latin", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20071017.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070627", title: "Saint Cyril of Jerusalem", detail: "c. 313–386 · Jerusalem · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070627.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070704", title: "Saint Basil the Great", detail: "c. 330–379 · Caesarea in Cappadocia · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070704.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070808", title: "Saint Gregory of Nazianzus", detail: "c. 329–390 · Nazianzus and Constantinople · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070808.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070829", title: "Saint Gregory of Nyssa", detail: "c. 335–395 · Nyssa · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070829.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20071024", title: "Saint Ambrose", detail: "c. 340–397 · Milan · wrote in Latin", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20071024.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20070919", title: "Saint John Chrysostom", detail: "c. 347–407 · Antioch and Constantinople · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20070919.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20071205", title: "Saint Chromatius of Aquileia", detail: "d. c. 407 · Aquileia · wrote in Latin", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20071205.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20071107", title: "Saint Jerome", detail: "c. 347–420 · Rome and Bethlehem · wrote in Latin", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20071107.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20071031", title: "Saint Maximus of Turin", detail: "d. c. 420 · Turin · wrote in Latin", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20071031.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20080109", title: "Saint Augustine of Hippo", detail: "354–430 · Hippo · wrote in Latin", url: link("/content/benedict-xvi/en/audiences/2008/documents/hf_ben-xvi_aud_20080109.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20071212", title: "Saint Paulinus of Nola", detail: "c. 354–431 · Nola · wrote in Latin", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20071212.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20071003", title: "Saint Cyril of Alexandria", detail: "c. 376–444 · Alexandria · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2007/documents/hf_ben-xvi_aud_20071003.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20080305", title: "Saint Leo the Great", detail: "d. 461 · Rome · wrote in Latin", url: link("/content/benedict-xvi/en/audiences/2008/documents/hf_ben-xvi_aud_20080305.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20080528", title: "Saint Gregory the Great", detail: "c. 540–604 · Rome · wrote in Latin", url: link("/content/benedict-xvi/en/audiences/2008/documents/hf_ben-xvi_aud_20080528.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20080618", title: "Saint Isidore of Seville", detail: "c. 560–636 · Seville · wrote in Latin", url: link("/content/benedict-xvi/en/audiences/2008/documents/hf_ben-xvi_aud_20080618.html"), note: "Benedict XVI’s general audience on this Father."),
        PrimarySource(id: "father.20080625", title: "Saint Maximus the Confessor", detail: "c. 580–662 · Constantinople · wrote in Greek", url: link("/content/benedict-xvi/en/audiences/2008/documents/hf_ben-xvi_aud_20080625.html"), note: "Benedict XVI’s general audience on this Father.")
    ]

    // MARK: Foundations

    static let foundations: [PrimarySource] = [
        PrimarySource(id: "found.ccc", title: "Catechism of the Catholic Church", detail: "Second edition · 1997", url: link("/archive/ENG0015/_INDEX.HTM")),
        PrimarySource(id: "found.compendium", title: "Compendium of the Catechism of the Catholic Church", detail: "2005", url: link("/archive/compendium_ccc/documents/archive_2005_compendium-ccc_en.html")),
        PrimarySource(id: "found.cic", title: "Code of Canon Law", detail: "The Latin Church · 1983", url: link("/archive/cod-iuris-canonici/cic_index_en.html")),
        PrimarySource(id: "found.cceo", title: "Code of Canons of the Eastern Churches", detail: "1990", url: link("/content/john-paul-ii/en/apost_constitutions/documents/hf_jp-ii_apc_19901018_index-codex-can-eccl-orient.html")),
        PrimarySource(id: "found.social", title: "Compendium of the Social Doctrine of the Church", detail: "2004", url: link("/roman_curia/pontifical_councils/justpeace/documents/rc_pc_justpeace_doc_20060526_compendio-dott-soc_en.html")),
        PrimarySource(id: "found.girm", title: "General Instruction of the Roman Missal", detail: "2002", url: link("/roman_curia/congregations/ccdds/documents/rc_con_ccdds_doc_20030317_ordinamento-messale_en.html"))
    ]

    /// Every link in the index.
    static var allLinks: [URL] {
        (vaticanII + vaticanI + encyclicalIndexes + landmarkEncyclicals + fathers + foundations).compactMap(\.url)
            + councils.compactMap(\.url)
    }
}
