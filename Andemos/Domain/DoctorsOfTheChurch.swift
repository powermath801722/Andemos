//
//  DoctorsOfTheChurch.swift
//  Andemos
//
//  The thirty-eight Doctors of the Church, in the order they were proclaimed,
//  each with the work they are best known for and a link to read it.
//
//  Where New Advent publishes the Doctor's own writing (the Fathers in the
//  Nicene and Post-Nicene collection, and the Summa), the link opens that
//  writing. Otherwise it opens the Vatican's own text about the Doctor: the
//  general audience in which Benedict XVI presented them, or the document
//  that proclaimed them a Doctor. Every link was checked before it was added.
//  Facts only, no commentary (Charter 4).
//

import Foundation

nonisolated struct ChurchDoctor: Identifiable, Hashable, Sendable {
    let id: String
    let name: String
    /// Years of life.
    let lived: String
    let proclaimedYear: Int
    let proclaimedBy: String
    /// The writing the Doctor is best known for.
    let knownFor: String
    /// What the link opens.
    let linkTitle: String
    let url: URL?

    /// The Doctor as a row in Learn › Primary sources.
    var source: PrimarySource {
        PrimarySource(
            id: "doctor.\(id)",
            title: name,
            detail: String(localized: "\(lived) · Doctor since \(String(proclaimedYear)), \(proclaimedBy)"),
            url: url,
            note: String(localized: "Known for \(knownFor). Opens: \(linkTitle).")
        )
    }
}

nonisolated enum DoctorsOfTheChurch {

    private static func newAdvent(_ path: String) -> URL? { URL(string: "https://www.newadvent.org/" + path) }
    private static func vatican(_ path: String) -> URL? { URL(string: "https://www.vatican.va/content/" + path) }
    private static func benedictAudience(_ date: String) -> URL? {
        let year = date.prefix(4)
        return vatican("benedict-xvi/en/audiences/\(year)/documents/hf_ben-xvi_aud_\(date).html")
    }

    private static let benedictTalk = String(localized: "Benedict XVI’s general audience on this Doctor")

    static let all: [ChurchDoctor] = [
        ChurchDoctor(id: "gregory-the-great", name: "Saint Gregory the Great", lived: "c. 540–604", proclaimedYear: 1298, proclaimedBy: "Boniface VIII",
                     knownFor: "the Pastoral Rule", linkTitle: "the Pastoral Rule, at New Advent", url: newAdvent("fathers/3601.htm")),
        ChurchDoctor(id: "ambrose", name: "Saint Ambrose", lived: "c. 340–397", proclaimedYear: 1298, proclaimedBy: "Boniface VIII",
                     knownFor: "On the Mysteries", linkTitle: "On the Mysteries, at New Advent", url: newAdvent("fathers/3405.htm")),
        ChurchDoctor(id: "augustine", name: "Saint Augustine", lived: "354–430", proclaimedYear: 1298, proclaimedBy: "Boniface VIII",
                     knownFor: "the Confessions and the City of God", linkTitle: "the Confessions, at New Advent", url: newAdvent("fathers/1101.htm")),
        ChurchDoctor(id: "jerome", name: "Saint Jerome", lived: "c. 347–420", proclaimedYear: 1298, proclaimedBy: "Boniface VIII",
                     knownFor: "the Vulgate translation of the Bible, and his letters", linkTitle: "his letters, at New Advent", url: newAdvent("fathers/3001.htm")),
        ChurchDoctor(id: "thomas-aquinas", name: "Saint Thomas Aquinas", lived: "1225–1274", proclaimedYear: 1567, proclaimedBy: "Pius V",
                     knownFor: "the Summa Theologiae", linkTitle: "the Summa Theologiae, at New Advent", url: newAdvent("summa/")),
        ChurchDoctor(id: "john-chrysostom", name: "Saint John Chrysostom", lived: "c. 347–407", proclaimedYear: 1568, proclaimedBy: "Pius V",
                     knownFor: "his homilies on the Gospels and Saint Paul", linkTitle: "the Homilies on Matthew, at New Advent", url: newAdvent("fathers/2001.htm")),
        ChurchDoctor(id: "basil", name: "Saint Basil the Great", lived: "c. 330–379", proclaimedYear: 1568, proclaimedBy: "Pius V",
                     knownFor: "On the Holy Spirit", linkTitle: "On the Holy Spirit, at New Advent", url: newAdvent("fathers/3203.htm")),
        ChurchDoctor(id: "gregory-nazianzen", name: "Saint Gregory Nazianzen", lived: "c. 329–390", proclaimedYear: 1568, proclaimedBy: "Pius V",
                     knownFor: "the Theological Orations", linkTitle: "his orations, at New Advent", url: newAdvent("fathers/3102.htm")),
        ChurchDoctor(id: "athanasius", name: "Saint Athanasius", lived: "c. 296–373", proclaimedYear: 1568, proclaimedBy: "Pius V",
                     knownFor: "On the Incarnation", linkTitle: "On the Incarnation, at New Advent", url: newAdvent("fathers/2802.htm")),
        ChurchDoctor(id: "bonaventure", name: "Saint Bonaventure", lived: "1221–1274", proclaimedYear: 1588, proclaimedBy: "Sixtus V",
                     knownFor: "The Journey of the Mind into God", linkTitle: benedictTalk, url: benedictAudience("20100303")),
        ChurchDoctor(id: "anselm", name: "Saint Anselm", lived: "1033–1109", proclaimedYear: 1720, proclaimedBy: "Clement XI",
                     knownFor: "the Proslogion — “faith seeking understanding”", linkTitle: benedictTalk, url: benedictAudience("20090923")),
        ChurchDoctor(id: "isidore", name: "Saint Isidore of Seville", lived: "c. 560–636", proclaimedYear: 1722, proclaimedBy: "Innocent XIII",
                     knownFor: "the Etymologies", linkTitle: benedictTalk, url: benedictAudience("20080618")),
        ChurchDoctor(id: "peter-chrysologus", name: "Saint Peter Chrysologus", lived: "c. 380–450", proclaimedYear: 1729, proclaimedBy: "Benedict XIII",
                     knownFor: "his sermons", linkTitle: "the Catholic Encyclopedia’s article on him, at New Advent", url: newAdvent("cathen/11762c.htm")),
        ChurchDoctor(id: "leo-the-great", name: "Saint Leo the Great", lived: "c. 400–461", proclaimedYear: 1754, proclaimedBy: "Benedict XIV",
                     knownFor: "the Tome to Flavian, and his sermons", linkTitle: "his sermons, at New Advent", url: newAdvent("fathers/3603.htm")),
        ChurchDoctor(id: "peter-damian", name: "Saint Peter Damian", lived: "1007–1072", proclaimedYear: 1828, proclaimedBy: "Leo XII",
                     knownFor: "his letters on reform and the monastic life", linkTitle: benedictTalk, url: benedictAudience("20090909")),
        ChurchDoctor(id: "bernard", name: "Saint Bernard of Clairvaux", lived: "1090–1153", proclaimedYear: 1830, proclaimedBy: "Pius VIII",
                     knownFor: "On Loving God, and his sermons on the Song of Songs", linkTitle: benedictTalk, url: benedictAudience("20091021")),
        ChurchDoctor(id: "hilary", name: "Saint Hilary of Poitiers", lived: "c. 310–367", proclaimedYear: 1851, proclaimedBy: "Pius IX",
                     knownFor: "On the Trinity", linkTitle: "On the Trinity, at New Advent", url: newAdvent("fathers/3302.htm")),
        ChurchDoctor(id: "alphonsus", name: "Saint Alphonsus Liguori", lived: "1696–1787", proclaimedYear: 1871, proclaimedBy: "Pius IX",
                     knownFor: "The Great Means of Prayer, and his moral theology", linkTitle: benedictTalk, url: benedictAudience("20110330")),
        ChurchDoctor(id: "francis-de-sales", name: "Saint Francis de Sales", lived: "1567–1622", proclaimedYear: 1877, proclaimedBy: "Pius IX",
                     knownFor: "Introduction to the Devout Life", linkTitle: benedictTalk, url: benedictAudience("20110302")),
        ChurchDoctor(id: "cyril-of-alexandria", name: "Saint Cyril of Alexandria", lived: "c. 376–444", proclaimedYear: 1883, proclaimedBy: "Leo XIII",
                     knownFor: "his letters defending Mary as Mother of God", linkTitle: benedictTalk, url: benedictAudience("20071003")),
        ChurchDoctor(id: "cyril-of-jerusalem", name: "Saint Cyril of Jerusalem", lived: "c. 313–386", proclaimedYear: 1883, proclaimedBy: "Leo XIII",
                     knownFor: "the Catechetical Lectures", linkTitle: "the Catechetical Lectures, at New Advent", url: newAdvent("fathers/3101.htm")),
        ChurchDoctor(id: "john-damascene", name: "Saint John Damascene", lived: "c. 675–749", proclaimedYear: 1890, proclaimedBy: "Leo XIII",
                     knownFor: "An Exposition of the Orthodox Faith", linkTitle: "the Exposition, at New Advent", url: newAdvent("fathers/3304.htm")),
        ChurchDoctor(id: "bede", name: "Saint Bede the Venerable", lived: "c. 673–735", proclaimedYear: 1899, proclaimedBy: "Leo XIII",
                     knownFor: "the Ecclesiastical History of the English People", linkTitle: benedictTalk, url: benedictAudience("20090218")),
        ChurchDoctor(id: "ephrem", name: "Saint Ephrem the Syrian", lived: "c. 306–373", proclaimedYear: 1920, proclaimedBy: "Benedict XV",
                     knownFor: "his hymns", linkTitle: "the Nisibene Hymns, at New Advent", url: newAdvent("fathers/3702.htm")),
        ChurchDoctor(id: "peter-canisius", name: "Saint Peter Canisius", lived: "1521–1597", proclaimedYear: 1925, proclaimedBy: "Pius XI",
                     knownFor: "his catechisms", linkTitle: benedictTalk, url: benedictAudience("20110209")),
        ChurchDoctor(id: "john-of-the-cross", name: "Saint John of the Cross", lived: "1542–1591", proclaimedYear: 1926, proclaimedBy: "Pius XI",
                     knownFor: "The Dark Night and The Ascent of Mount Carmel", linkTitle: benedictTalk, url: benedictAudience("20110216")),
        ChurchDoctor(id: "robert-bellarmine", name: "Saint Robert Bellarmine", lived: "1542–1621", proclaimedYear: 1931, proclaimedBy: "Pius XI",
                     knownFor: "his catechism and the Controversies", linkTitle: benedictTalk, url: benedictAudience("20110223")),
        ChurchDoctor(id: "albert", name: "Saint Albert the Great", lived: "c. 1200–1280", proclaimedYear: 1931, proclaimedBy: "Pius XI",
                     knownFor: "his writings on theology and the natural world", linkTitle: benedictTalk, url: benedictAudience("20100324")),
        ChurchDoctor(id: "anthony", name: "Saint Anthony of Padua", lived: "1195–1231", proclaimedYear: 1946, proclaimedBy: "Pius XII",
                     knownFor: "his sermons", linkTitle: benedictTalk, url: benedictAudience("20100210")),
        ChurchDoctor(id: "lawrence-of-brindisi", name: "Saint Lawrence of Brindisi", lived: "1559–1619", proclaimedYear: 1959, proclaimedBy: "John XXIII",
                     knownFor: "his sermons on Mary", linkTitle: benedictTalk, url: benedictAudience("20110323")),
        ChurchDoctor(id: "teresa-of-avila", name: "Saint Teresa of Ávila", lived: "1515–1582", proclaimedYear: 1970, proclaimedBy: "Paul VI",
                     knownFor: "The Interior Castle and her Life", linkTitle: benedictTalk, url: benedictAudience("20110202")),
        ChurchDoctor(id: "catherine-of-siena", name: "Saint Catherine of Siena", lived: "1347–1380", proclaimedYear: 1970, proclaimedBy: "Paul VI",
                     knownFor: "The Dialogue", linkTitle: benedictTalk, url: benedictAudience("20101124")),
        ChurchDoctor(id: "therese", name: "Saint Thérèse of Lisieux", lived: "1873–1897", proclaimedYear: 1997, proclaimedBy: "John Paul II",
                     knownFor: "Story of a Soul", linkTitle: "Divini Amoris Scientia, the letter proclaiming her a Doctor",
                     url: vatican("john-paul-ii/en/apost_letters/1997/documents/hf_jp-ii_apl_19101997_divini-amoris.html")),
        ChurchDoctor(id: "john-of-avila", name: "Saint John of Ávila", lived: "1499–1569", proclaimedYear: 2012, proclaimedBy: "Benedict XVI",
                     knownFor: "Audi, filia", linkTitle: "the letter proclaiming him a Doctor",
                     url: vatican("benedict-xvi/en/apost_letters/documents/hf_ben-xvi_apl_20121007_giovanni-avila.html")),
        ChurchDoctor(id: "hildegard", name: "Saint Hildegard of Bingen", lived: "1098–1179", proclaimedYear: 2012, proclaimedBy: "Benedict XVI",
                     knownFor: "Scivias", linkTitle: "the letter proclaiming her a Doctor",
                     url: vatican("benedict-xvi/en/apost_letters/documents/hf_ben-xvi_apl_20121007_ildegarda-bingen.html")),
        ChurchDoctor(id: "gregory-of-narek", name: "Saint Gregory of Narek", lived: "c. 951–1003", proclaimedYear: 2015, proclaimedBy: "Francis",
                     knownFor: "the Book of Lamentations, a book of prayers", linkTitle: "Pope Francis’s message proclaiming him a Doctor",
                     url: vatican("francesco/en/messages/pont-messages/2015/documents/papa-francesco_20150412_messaggio-armeni.html")),
        ChurchDoctor(id: "irenaeus", name: "Saint Irenaeus of Lyon", lived: "c. 130–202", proclaimedYear: 2022, proclaimedBy: "Francis",
                     knownFor: "Against Heresies", linkTitle: "Against Heresies, at New Advent", url: newAdvent("fathers/0103.htm")),
        ChurchDoctor(id: "newman", name: "Saint John Henry Newman", lived: "1801–1890", proclaimedYear: 2025, proclaimedBy: "Leo XIV",
                     knownFor: "the Apologia pro Vita Sua and the Essay on the Development of Christian Doctrine",
                     linkTitle: "Pope Leo XIV’s homily proclaiming him a Doctor",
                     url: vatican("leo-xiv/en/homilies/2025/documents/20251101-messa-giubileo-formatori.html"))
    ]

    static func doctor(id: String) -> ChurchDoctor? {
        all.first { $0.id == id }
    }

    static func source(_ id: String) -> PrimarySource? {
        doctor(id: id)?.source
    }
}
