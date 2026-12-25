//
//  FaithStages.swift
//  Andemos
//
//  Growing in faith, age by age: where a child might begin with prayer,
//  Scripture, the Mass, and the Catechism, stage by stage and sacrament by
//  sacrament — for parents and catechists.
//
//  Readiness, not ratings. The Church asks that her teaching be adapted to
//  age and maturity (CCC 24) and gives parents the first say (CCC 2221–2223),
//  but she does not rate the Word of God. So nothing here locks anything or
//  warns against any passage: it suggests where to start, and parents decide.
//  Andemos never asks for a child's name or birthday; the optional age band
//  (fasting) and state of life (examination) stay on the device.
//
//  Study notes (Charter 4): shown with `StudyNotes.disclosure` until reviewed.
//  Sacramental ages follow canon law and the reader's own diocese. The stages
//  describe the most common path in the Latin Church in the United States;
//  `otherPaths` names the many children whose path differs.
//

import Foundation

nonisolated enum FaithStage: Int, CaseIterable, Identifiable, Comparable, Sendable {
    case littleOnes
    case firstSacraments
    case middleChildhood
    case confirmationYears
    case highSchool
    case adults

    var id: Int { rawValue }

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }

    var title: String {
        switch self {
        case .littleOnes: String(localized: "Little ones")
        case .firstSacraments: String(localized: "First Reconciliation and First Communion")
        case .middleChildhood: String(localized: "Growing up in the faith")
        case .confirmationYears: String(localized: "The Confirmation years")
        case .highSchool: String(localized: "High school")
        case .adults: String(localized: "Adults")
        }
    }

    /// Ages and U.S. grades, approximately — dioceses and children differ.
    /// Suggestions only, never minimums (`agesAreSuggestions`).
    var ages: String {
        switch self {
        case .littleOnes: String(localized: "Birth to about 6 · before grade 1")
        case .firstSacraments: String(localized: "About 7 to 8 · often grade 2")
        case .middleChildhood: String(localized: "About 8 to 11 · grades 3 to 5")
        case .confirmationYears: String(localized: "About 11 to 14 · grades 6 to 8, as your diocese sets")
        case .highSchool: String(localized: "About 14 to 18 · grades 9 to 12")
        case .adults: String(localized: "18 and up, and anyone entering the Church")
        }
    }

    var symbolName: String {
        switch self {
        case .littleOnes: "figure.and.child.holdinghands"
        case .firstSacraments: "sun.max"
        case .middleChildhood: "book"
        case .confirmationYears: "flame"
        case .highSchool: "graduationcap"
        case .adults: "person.2"
        }
    }

    /// The sacrament or milestone of this stage, and where the Church sets it.
    var milestone: String {
        switch self {
        case .littleOnes:
            String(localized: "Baptism, usually in infancy. Parents promise to raise the child in the faith, and the home becomes the first school of prayer (CCC 1251, 2223).")
        case .firstSacraments:
            String(localized: "In the Latin Church, children baptized as infants are usually prepared at the age of reason — presumed at about seven (CIC c. 97 §2) — for First Communion, with sacramental confession first (CIC c. 914). Some dioceses also confirm at this age.")
        case .middleChildhood:
            String(localized: "Living the sacraments already received: Sunday Mass and regular confession, and learning the seasons of the Church’s year.")
        case .confirmationYears:
            String(localized: "Confirmation, at the age the bishops’ conference sets (CIC c. 891). In the United States it falls between the age of discretion and about sixteen; many dioceses confirm in middle school, some earlier, with First Communion.")
        case .highSchool:
            String(localized: "Living as a confirmed disciple: discerning a vocation, and learning to give reasons for the hope within (1 Peter 3:15).")
        case .adults:
            String(localized: "Lifelong formation. Adults seeking Baptism, or full communion, are welcomed through the Order of Christian Initiation of Adults (OCIA).")
        }
    }

    var prayer: [String] {
        switch self {
        case .littleOnes: [
            String(localized: "The Sign of the Cross, and grace before and after meals"),
            String(localized: "The Guardian Angel prayer at bedtime"),
            String(localized: "The Our Father, the Hail Mary, and the Glory Be, learned a line at a time, by praying them together")
        ]
        case .firstSacraments: [
            String(localized: "An Act of Contrition, before First Reconciliation"),
            String(localized: "A simple examination of conscience, in a child’s words"),
            String(localized: "The Apostles’ Creed, begun"),
            String(localized: "A short prayer of thanks after Communion")
        ]
        case .middleChildhood: [
            String(localized: "A decade of the Rosary, then the whole Rosary"),
            String(localized: "The Morning Offering, the Angelus, and the Memorare"),
            String(localized: "The Prayer of Saint Francis and the Saint Michael prayer"),
            String(localized: "Eternal Rest, for those who have died")
        ]
        case .confirmationYears: [
            String(localized: "Come, Holy Spirit"),
            String(localized: "The Acts of Faith, Hope, and Love"),
            String(localized: "Lectio Divina and the daily Examen"),
            String(localized: "The Anima Christi after Communion")
        ]
        case .highSchool: [
            String(localized: "Morning and Evening Prayer from the Liturgy of the Hours"),
            String(localized: "The Jesus Prayer, and silent prayer before the Blessed Sacrament"),
            String(localized: "The prayer for vocations")
        ]
        case .adults: [
            String(localized: "The Liturgy of the Hours, the Church’s daily prayer"),
            String(localized: "A rule of life, and spiritual direction")
        ]
        }
    }

    var scripture: [String] {
        switch self {
        case .littleOnes: [
            String(localized: "Read aloud from a children’s Bible: the Nativity, the Good Shepherd, Jesus blessing the children, the healings"),
            String(localized: "Short lines from the Psalms to pray and remember")
        ]
        case .firstSacraments: [
            String(localized: "The parables of mercy: the Lost Sheep and the Prodigal Son (Luke 15)"),
            String(localized: "The Last Supper and the road to Emmaus (Luke 22, 24)"),
            String(localized: "The readings of the Lectionary for Masses with Children, where it is used")
        ]
        case .middleChildhood: [
            String(localized: "A whole Gospel — Mark or Luke — read with a parent"),
            String(localized: "The great stories of the Old Testament: Abraham, Joseph, Moses, Ruth, David"),
            String(localized: "The Acts of the Apostles")
        ]
        case .confirmationYears: [
            String(localized: "The whole New Testament, beginning with the Gospels"),
            String(localized: "The Psalms as prayer, and the prophets with guidance"),
            String(localized: "Pentecost and the gifts of the Spirit (Acts 2; Isaiah 11:1–3; Galatians 5:22–23)")
        ]
        case .highSchool: [
            String(localized: "The whole Bible, with a study Bible’s notes"),
            String(localized: "The Wisdom books, and how the Old Testament points to Christ")
        ]
        case .adults: [
            String(localized: "The whole of Scripture, read with the Church — Dei Verbum, and the Sunday Lectionary’s three-year cycle")
        ]
        }
    }

    var mass: [String] {
        switch self {
        case .littleOnes: [
            String(localized: "Coming to Sunday Mass together; pointing to the altar, the crucifix, the tabernacle"),
            String(localized: "The Children’s Liturgy of the Word, where the parish offers it")
        ]
        case .firstSacraments: [
            String(localized: "The people’s responses, and what happens at the consecration"),
            String(localized: "Reverence for the Eucharist: the fast before Communion, and how to receive")
        ]
        case .middleChildhood: [
            String(localized: "The two great parts — the Liturgy of the Word and the Liturgy of the Eucharist"),
            String(localized: "The seasons and colors of the year"),
            String(localized: "Serving at the altar, where the parish invites it")
        ]
        case .confirmationYears: [
            String(localized: "Why each part of the Mass is there, and where it comes from"),
            String(localized: "The Easter Triduum — Holy Thursday, Good Friday, and the Easter Vigil")
        ]
        case .highSchool: [
            String(localized: "The Eucharistic Prayers and their sources; the Mass as sacrifice and meal (CCC 1356–1372)"),
            String(localized: "Serving the liturgy as reader, musician, or minister, as the parish invites")
        ]
        case .adults: [
            String(localized: "The General Instruction of the Roman Missal, and Sacrosanctum Concilium")
        ]
        }
    }

    var teaching: [String] {
        switch self {
        case .littleOnes: [
            String(localized: "Taught by example at home more than by any book: that God made us, loves us, and is near")
        ]
        case .firstSacraments: [
            String(localized: "The parish or diocesan preparation program, which presents CCC 1322–1419 and 1422–1498 in a child’s terms")
        ]
        case .middleChildhood: [
            String(localized: "The parish religious education program or Catholic school curriculum"),
            String(localized: "Lives of the saints")
        ]
        case .confirmationYears: [
            String(localized: "The Compendium of the Catechism (2005), whose questions and answers suit this age, with a catechist"),
            String(localized: "Confirmation: CCC 1285–1321")
        ]
        case .highSchool: [
            String(localized: "The Catechism itself, with a mentor"),
            String(localized: "The Church’s social teaching, and the call to a vocation")
        ]
        case .adults: [
            String(localized: "The Catechism of the Catholic Church, and the United States Catholic Catechism for Adults")
        ]
        }
    }

    /// The Andemos features that suit this stage.
    var inAndemos: [String] {
        switch self {
        case .littleOnes: [
            String(localized: "Learn › Prayer, prayed together; saints’ stories read aloud")
        ]
        case .firstSacraments: [
            String(localized: "The Act of Contrition and the Sacraments guide, with a parent")
        ]
        case .middleChildhood: [
            String(localized: "The guided Rosary; the colors of the liturgical year; the Gospels in 90 days, read with a parent")
        ]
        case .confirmationYears: [
            String(localized: "The Examen, Lectio Divina, and the virtues; the New Testament in a year")
        ]
        case .highSchool: [
            String(localized: "The Catechism in a year, with a mentor; Charity and Mission")
        ]
        case .adults: [
            String(localized: "Everything in Andemos")
        ]
        }
    }

    // MARK: Andemos's own resources

    /// Where a prayer in the library is often first learned.
    static func whereOftenLearned(prayerID: String) -> FaithStage? {
        switch prayerID {
        case "prayer.sign-of-the-cross", "prayer.our-father", "prayer.hail-mary", "prayer.glory-be",
             "prayer.guardian-angel", "prayer.grace-before-meals", "prayer.grace-after-meals":
            .littleOnes
        case "prayer.act-of-contrition", "prayer.apostles-creed":
            .firstSacraments
        case "prayer.angelus", "prayer.regina-caeli", "prayer.memorare", "prayer.hail-holy-queen", "prayer.fatima",
             "prayer.morning-offering", "prayer.eternal-rest", "prayer.peace", "prayer.st-michael":
            .middleChildhood
        case "prayer.come-holy-spirit", "prayer.act-of-faith", "prayer.act-of-hope", "prayer.act-of-love",
             "prayer.anima-christi":
            .confirmationYears
        case "prayer.jesus-prayer", "prayer.for-vocations":
            .highSchool
        // The wider treasury (PrayerLibrary+Traditional.swift).
        case "prayer.sub-tuum", "prayer.st-andrew-christmas", "prayer.advent-collects", "prayer.o-antiphons",
             "prayer.divine-praises", "prayer.adeste-fideles", "prayer.epiphany-blessing",
             "prayer.good-friday-cross", "prayer.ave-maria-purisima":
            .middleChildhood
        case "prayer.miserere", "prayer.pange-lingua", "prayer.victimae-paschali":
            .confirmationYears
        case "prayer.common-of-saints":
            .highSchool
        case "prayer.spiritual-communion", "prayer.veni-creator", "prayer.veni-sancte-spiritus", "prayer.magnificat",
             "prayer.litany-loreto", "prayer.st-joseph-leo", "prayer.memorare-st-joseph", "prayer.aquinas-before-study",
             "prayer.divine-mercy-chaplet", "prayer.holy-souls", "prayer.tantum-ergo", "prayer.o-salutaris",
             "prayer.alma-redemptoris", "prayer.ave-regina-caelorum", "prayer.queen-of-the-rosary",
             "prayer.patrick-breastplate":
            .confirmationYears
        case "prayer.before-a-crucifix", "prayer.benedictus", "prayer.nunc-dimittis", "prayer.te-deum",
             "prayer.de-profundis", "prayer.litany-st-joseph", "prayer.litany-humility", "prayer.suscipe",
             "prayer.teresa-bookmark", "prayer.augustine-restless", "prayer.richard-chichester",
             "prayer.newman-mission", "prayer.stabat-mater", "prayer.church-and-nation":
            .highSchool
        case "prayer.aquinas-before-communion", "prayer.aquinas-after-communion", "prayer.augustine-too-late":
            .adults
        default:
            nil
        }
    }

    /// Where a reading plan suits a reader best — younger readers are welcome
    /// with a parent.
    static func suggestedStart(for plan: ReadingPlan) -> FaithStage {
        switch plan {
        case .salvationHistory, .psalmsIn30Days: .middleChildhood
        case .wisdomBooks, .compendiumInAYear: .confirmationYears
        case .gospelsIn90Days: .middleChildhood
        case .newTestamentInAYear: .confirmationYears
        case .catechismInAYear: .highSchool
        }
    }

    // MARK: Principles

    /// Children whose path to the sacraments differs from the stages above —
    /// all of them equally at home in the Church.
    static let otherPaths: [String] = [
        String(localized: "Eastern Catholic Churches give Baptism, Chrismation (Confirmation), and the Eucharist together, in infancy (CCC 1233, 1290–1292). Formation then follows the child, not the order of the sacraments."),
        String(localized: "Some Latin dioceses keep the “restored order”: Confirmation before First Communion, often both at about seven."),
        String(localized: "Children baptized after infancy — at about seven or older — are initiated through the Order of Christian Initiation adapted for children, often receiving Baptism, Confirmation, and First Communion together."),
        String(localized: "Children with disabilities are never kept from the sacraments for their disability. Readiness is judged by what a child can express, in words or otherwise, with the help of their family and parish."),
        String(localized: "A child in danger of death may receive the sacraments at once, whatever their age."),
        String(localized: "Families who come to the faith later, or return to it, begin wherever they are. Any stage can be started at any age.")
    ]

    /// Shown under every stage's ages.
    static let agesAreSuggestions = String(localized: "Suggested ages, never minimums. Many children are ready for more, sooner — follow your child.")

    static let principles: [String] = [
        String(localized: "Parents are the first teachers of the faith. This guide suggests; you decide (CCC 2221–2223)."),
        String(localized: "Every age here is a suggestion, not a minimum. A child who is ready to pray, read, or study something sooner should be welcomed to it — nothing in Andemos is held back by age."),
        String(localized: "Every child grows differently. Begin where your child is, not where an age says they should be."),
        String(localized: "Scripture is God’s word for every age. Some passages — war, cruelty, sin told plainly — are best read with a parent who can explain them, not kept from a child."),
        String(localized: "The Church adapts how the faith is taught to age and maturity (CCC 24), as in the Directory for Masses with Children and the Lectionary for Masses with Children."),
        String(localized: "Sacramental ages and order follow canon law, your Church, and your diocese — and not every child follows the common path. Ask your parish about its preparation programs."),
        String(localized: "On the most delicate subjects, the Church entrusts timing to parents, who know their children best."),
        String(localized: "Andemos never asks for a child’s name or birthday. The optional age range and state of life you choose elsewhere stay on this device, and Andemos never receives them.")
    ]

    static let sources: [StudySource] = [
        .catechism,
        .canonLaw,
        StudySource(id: "source.dfc", title: "Directory for Catechesis (2020)",
                    detail: "Pontifical Council for the Promotion of the New Evangelization; catechesis for each age. Sold in print; the USCCB’s page has free study guides.",
                    url: URL(string: "https://www.usccb.org/resources/directory-catechesis-new-edition")),
        StudySource(id: "source.dmc", title: "Directory for Masses with Children (1973)",
                    detail: "Congregation for Divine Worship. Printed in the USCCB’s Masses with Children; not published online.", url: nil),
        StudySource(id: "source.compendium", title: "Compendium of the Catechism of the Catholic Church (2005)",
                    detail: "Questions and answers summarizing the Catechism",
                    url: URL(string: "https://www.vatican.va/archive/compendium_ccc/documents/archive_2005_compendium-ccc_en.html")),
        StudySource(id: "source.usccb.c891", title: "USCCB complementary norm for canon 891",
                    detail: "The age of Confirmation in the dioceses of the United States",
                    url: URL(string: "https://www.usccb.org/beliefs-and-teachings/what-we-believe/canon-law/complementary-norms/canon-891-age-for-confirmation")),
        StudySource(id: "source.usccb.disabilities", title: "Guidelines for the Celebration of the Sacraments with Persons with Disabilities",
                    detail: "United States Conference of Catholic Bishops",
                    url: URL(string: "https://www.usccb.org/committees/divine-worship/policies/guidelines-sacraments-persons-with-disabilities")),
        StudySource(id: "source.ocia", title: "Order of Christian Initiation of Adults",
                    detail: "Including its rite adapted for children of catechetical age",
                    url: URL(string: "https://www.usccb.org/committees/evangelization-catechesis/ocia"))
    ]
}
