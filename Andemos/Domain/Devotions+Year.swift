//
//  Devotions+Year.swift
//  Andemos
//
//  Prayer through the whole of the Church's year, not only Advent:
//
//  • A guide to each season — Advent, Christmas, Ordinary Time, Lent, the
//    Paschal Triduum, and Easter to Pentecost — with its prayers, chaplets,
//    novenas, intentions, and customs.
//  • The day of the week's traditional dedication, so Ordinary Time has its
//    own rhythm of prayer every day.
//  • A prayer for the saint of the day, from the Common of the Saints, with
//    the saint's name filled in.
//  • The great days: Ash Wednesday, the Triduum, the Easter octave, Pentecost,
//    Trinity Sunday, Corpus Christi, the Epiphany, Candlemas, the Annunciation,
//    All Saints, All Souls, and the Immaculate Conception.
//

import Foundation

// MARK: - The saints' collects

nonisolated enum SaintsCommon {

    /// The kinds of saint the Missal's Common provides a collect for.
    enum Common: String, CaseIterable, Sendable {
        case martyr, martyrs, bishop, doctor, virgin, holy, holyMany

        var title: String {
            switch self {
            case .martyr: String(localized: "For a martyr")
            case .martyrs: String(localized: "For several martyrs")
            case .bishop: String(localized: "For a pope or bishop")
            case .doctor: String(localized: "For a Doctor of the Church")
            case .virgin: String(localized: "For a virgin")
            case .holy: String(localized: "For a holy man or woman")
            case .holyMany: String(localized: "For several saints")
            }
        }

        private static let conclusion = "Through our Lord Jesus Christ, thy Son, who liveth and reigneth with thee in the unity of the Holy Ghost, God, world without end. Amen."

        /// The collect with the saint's name in place of N.
        func collect(for name: String) -> String {
            let body: String
            switch self {
            case .martyr:
                body = "Grant, we beseech thee, almighty God, that we who keep the heavenly birthday of blessed \(name), thy Martyr, may through that intercession be strengthened in the love of thy name."
            case .martyrs:
                let who = name.hasPrefix("the ") ? name : "thy holy Martyrs \(name)"
                body = "O God, who grantest us to keep the heavenly birthday of \(who): grant us to rejoice in their company in everlasting bliss."
            case .bishop:
                body = "Grant, we beseech thee, almighty God, that the venerable feast of blessed \(name), thy Confessor and Bishop, may increase in us both devotion and salvation."
            case .doctor:
                body = "O God, who didst give blessed \(name) to thy people as a minister of eternal salvation: grant, we beseech thee, that we may be worthy to have as our intercessor in heaven the one whom we had on earth as a teacher of life."
            case .virgin:
                body = "Hear us, O God our Saviour: that as we rejoice in the feast of blessed \(name), thy Virgin, so we may be taught the affection of loving devotion."
            case .holy:
                body = "Be attentive, O Lord, to the prayers we bring thee on the feast of blessed \(name): that we, who put no trust in our own justice, may be helped by the prayers of one who pleased thee."
            case .holyMany:
                body = "Be attentive, O Lord, to the prayers we bring thee on the feast of thy Saints \(name): that we, who put no trust in our own justice, may be helped by the prayers of those who pleased thee."
            }
            return body + " " + Self.conclusion
        }
    }

    /// Which collect fits a celebration, the name to put in it, and the name
    /// to call on. Nil for celebrations that aren't of saints — the Lord, Our
    /// Lady, the angels, a dedication.
    static func reading(of celebration: Celebration) -> (common: Common, name: String, invocation: String)? {
        let title = celebration.title
        guard !title.contains("Archangel"),
              title.hasPrefix("Saint ") || title.hasPrefix("Saints ") || title.hasPrefix("Blessed ")
                || (title.hasPrefix("The ") && title.contains("Martyrs")) else { return nil }

        let head = title.components(separatedBy: ", ").first ?? title
        let roles = title.dropFirst(head.count)
        let withCompanions = title.contains("Companions")
        let plural = title.hasPrefix("Saints ") || title.hasPrefix("The ") || withCompanions

        var name = head
        for prefix in ["Saints ", "Saint ", "Blessed "] where name.hasPrefix(prefix) {
            name = String(name.dropFirst(prefix.count))
            break
        }
        if name.hasPrefix("The ") { name = "the " + name.dropFirst(4) }
        let invocation = head + (withCompanions ? " and Companions" : "")
        if withCompanions { name += " and Companions" }

        let isMartyr = celebration.color == .red && title.contains("Martyr")
        let common: Common
        switch (plural, isMartyr) {
        case (true, true): common = .martyrs
        case (true, false): common = .holyMany
        case (false, true): common = .martyr
        case (false, false):
            if roles.contains("Doctor") { common = .doctor }
            else if roles.contains("Virgin") { common = .virgin }
            else if roles.contains("Pope") || roles.contains("Bishop") { common = .bishop }
            else { common = .holy }
        }
        return (common, name, invocation)
    }

    /// A prayer for a saint's day, ready to pray.
    static func prayer(for celebration: Celebration) -> Prayer? {
        guard let reading = reading(of: celebration) else { return nil }
        var note = celebration.summary
        if !celebration.patronage.isEmpty {
            note += " " + String(localized: "Patron of \(celebration.patronage.formatted(.list(type: .and))).")
        }
        return Prayer(
            id: "prayer.saint.\(celebration.id)",
            title: String(localized: "On the feast of \(reading.invocation)"),
            category: .saints,
            text: reading.common.collect(for: reading.name) + "\n\n" + String(localized: "\(reading.invocation), pray for us."),
            note: note,
            source: PrayerLibrary.YearEdition.fromTheMissal
        )
    }
}

// MARK: - The days of the week

/// The traditional dedication of each day of the week.
nonisolated struct WeekdayDedication: Identifiable, Hashable, Sendable {
    /// 1 is Sunday, as in `Calendar`.
    let weekday: Int
    let title: String
    let aspiration: String
    let intention: String
    let prayerID: String

    var id: Int { weekday }

    var dayName: String {
        let symbols = Calendar.liturgical.weekdaySymbols
        return symbols.indices.contains(weekday - 1) ? symbols[weekday - 1] : ""
    }

    var prayer: Prayer? { PrayerLibrary.prayer(id: prayerID) }

    static let all: [WeekdayDedication] = [
        WeekdayDedication(weekday: 1, title: "The Most Holy Trinity",
                          aspiration: "Holy, holy, holy, Lord God of hosts: the earth is full of Thy glory. Glory be to the Father, glory be to the Son, glory be to the Holy Ghost.",
                          intention: "For the Church gathered at every Mass today, and for those who are kept from it.",
                          prayerID: "prayer.te-deum"),
        WeekdayDedication(weekday: 2, title: "The Holy Souls",
                          aspiration: "Eternal rest grant unto them, O Lord, and let perpetual light shine upon them.",
                          intention: "For the dead — family, friends, and those with no one to pray for them.",
                          prayerID: "prayer.de-profundis"),
        WeekdayDedication(weekday: 3, title: "The Holy Angels",
                          aspiration: "Holy Angels, our guardians, defend us in the battle, that we may not perish in the dreadful judgment.",
                          intention: "For protection for those we love, and for travelers.",
                          prayerID: "prayer.guardian-angel"),
        WeekdayDedication(weekday: 4, title: "St. Joseph",
                          aspiration: "St. Joseph, foster-father of our Lord Jesus Christ and true spouse of Mary the Virgin, pray for us.",
                          intention: "For fathers, for workers and those looking for work, and for a happy death.",
                          prayerID: "prayer.memorare-st-joseph"),
        WeekdayDedication(weekday: 5, title: "The Blessed Sacrament",
                          aspiration: "O Sacrament most holy, O Sacrament divine, all praise and all thanksgiving be every moment Thine.",
                          intention: "For priests, and for vocations to the priesthood.",
                          prayerID: "prayer.spiritual-communion"),
        WeekdayDedication(weekday: 6, title: "The Passion and the Sacred Heart",
                          aspiration: "We adore Thee, O Christ, and we bless Thee; because by Thy holy cross Thou hast redeemed the world.",
                          intention: "For sinners, beginning with ourselves, and for all who suffer.",
                          prayerID: "prayer.before-a-crucifix"),
        WeekdayDedication(weekday: 7, title: "Our Lady",
                          aspiration: "Holy Mary, Mother of God, pray for us.",
                          intention: "For mothers, for families, and for peace.",
                          prayerID: "prayer.memorare")
    ]

    static func of(_ date: Date, calendar: Calendar = .liturgical) -> WeekdayDedication {
        all[calendar.component(.weekday, from: date) - 1]
    }

    /// "First Friday" or "First Saturday", the monthly days of reparation.
    static func firstDay(of date: Date, calendar: Calendar = .liturgical) -> String? {
        let parts = calendar.dateComponents([.weekday, .day], from: date)
        guard let day = parts.day, day <= 7 else { return nil }
        switch parts.weekday {
        case 6: return String(localized: "First Friday, in honour of the Sacred Heart")
        case 7: return String(localized: "First Saturday, in honour of the Immaculate Heart of Mary")
        default: return nil
        }
    }

    static let source = "Aspirations: \(PrayerLibrary.Edition.raccolta)"
}

// MARK: - The seasons

/// One season of the Church's year: what to pray, what to pray for, and how
/// the Church keeps it.
nonisolated struct SeasonGuide: Identifiable, Hashable, Sendable {
    let season: LiturgicalSeason
    let intention: String
    let customs: [String]
    let prayerIDs: [String]
    let devotions: [Devotion]

    var id: String { season.rawValue }
    var prayers: [Prayer] { prayerIDs.compactMap(PrayerLibrary.prayer(id:)) }

    static func of(_ season: LiturgicalSeason) -> SeasonGuide {
        all.first { $0.season == season } ?? all[0]
    }

    static let all: [SeasonGuide] = [
        SeasonGuide(
            season: .advent,
            intention: "For a watchful heart; for mothers and families waiting for a child; for all who wait in darkness for a light.",
            customs: [
                "Light the Advent wreath at dinner, one more candle each week, with that Sunday's prayer.",
                "Begin the St. Andrew Christmas Novena on November 30 — fifteen times a day until Christmas.",
                "From December 17 to 23, pray the O Antiphon of the evening.",
                "Keep a Jesse Tree: one ornament a day for the ancestors and prophets who waited for Christ.",
                "In the Philippines, Simbang Gabi — nine dawn Masses from December 16; in Mexico, Las Posadas from house to house.",
                "Make a good Confession before Christmas."
            ],
            prayerIDs: ["prayer.advent-collects", "prayer.o-antiphons", "prayer.st-andrew-christmas",
                        "prayer.alma-redemptoris", "prayer.angelus", "prayer.ave-maria-purisima", "prayer.magnificat"],
            devotions: [DevotionLibrary.stAndrewChristmas, DevotionLibrary.immaculateConceptionNovena,
                        DevotionLibrary.guadalupeNovena, DevotionLibrary.christmasNovena,
                        DevotionLibrary.immaculateConception]
        ),
        SeasonGuide(
            season: .christmas,
            intention: "For families and children; for the homeless and for refugees, as the Holy Family once was.",
            customs: [
                "Bless the crib and pray before it as a family; the Magi arrive on the Epiphany.",
                "Keep all twelve days of Christmas, to the Epiphany — and the season itself to the Baptism of the Lord.",
                "Sing the Te Deum on December 31 and call on the Holy Spirit on January 1.",
                "On the Epiphany, chalk the door and bless the home.",
                "On February 2, Candlemas, bring candles to be blessed: the light of the Christmas cycle carried into the year."
            ],
            prayerIDs: ["prayer.adeste-fideles", "prayer.epiphany-blessing", "prayer.te-deum", "prayer.veni-creator",
                        "prayer.nunc-dimittis", "prayer.alma-redemptoris", "prayer.divine-praises"],
            devotions: [DevotionLibrary.holyInfancy]
        ),
        SeasonGuide(
            season: .ordinaryTime,
            intention: "For holiness in ordinary work and family life; for our parish; and for the Holy Father's intention this month.",
            customs: [
                "Each day of the week has its own dedication — the Trinity on Sunday, the Holy Souls on Monday, the Angels on Tuesday, St. Joseph on Wednesday, the Blessed Sacrament on Thursday, the Passion on Friday, Our Lady on Saturday.",
                "Keep First Fridays in honour of the Sacred Heart, and First Saturdays in honour of the Immaculate Heart of Mary.",
                "Keep Sunday as a day of rest, worship, and family.",
                "Every month has its devotion: the Sacred Heart in June, the Precious Blood in July, the Rosary in October, the Holy Souls in November.",
                "On a saint's day, pray the saint's collect — Andemos fills in the name."
            ],
            prayerIDs: ["prayer.angelus", "prayer.morning-offering", "prayer.divine-praises", "prayer.common-of-saints",
                        "prayer.magnificat", "prayer.hail-holy-queen", "prayer.litany-loreto", "prayer.holy-souls"],
            devotions: [DevotionLibrary.sacredHeart, DevotionLibrary.preciousBlood, DevotionLibrary.stMichael,
                        DevotionLibrary.sevenSorrows, DevotionLibrary.sacredHeartNovena,
                        DevotionLibrary.assumptionNovena, DevotionLibrary.holySoulsNovena]
        ),
        SeasonGuide(
            season: .lent,
            intention: "For the catechumens who will be baptized at Easter; for sinners, beginning with ourselves; and for the poor our fasting helps.",
            customs: [
                "Fast and abstain on Ash Wednesday and Good Friday; abstain from meat on the Fridays of Lent.",
                "Pray the Stations of the Cross on Fridays.",
                "Give alms — what fasting saves, give away.",
                "Make a good Confession before Easter.",
                "The Gloria and the Alleluia fall silent until the Easter Vigil."
            ],
            prayerIDs: ["prayer.miserere", "prayer.act-of-contrition", "prayer.before-a-crucifix", "prayer.anima-christi",
                        "prayer.stabat-mater", "prayer.ave-regina-caelorum", "prayer.litany-humility"],
            devotions: [DevotionLibrary.stationsOfTheCross, DevotionLibrary.sevenSorrows,
                        DevotionLibrary.fiveWounds, DevotionLibrary.preciousBlood, DevotionLibrary.stJosephNovena]
        ),
        SeasonGuide(
            season: .paschalTriduum,
            intention: "For the whole world, as the Church prays on Good Friday: for the Church and the Pope; for the clergy and all the faithful; for catechumens; for the unity of Christians; for the Jewish people; for those who do not believe in Christ, and those who do not believe in God; for those in public office; and for all in tribulation.",
            customs: [
                "Holy Thursday: after the Mass of the Lord's Supper, keep watch an hour at the altar of repose. In the Philippines and Latin America, visit seven churches — the Visita Iglesia.",
                "Good Friday: fast and abstain; keep the hours from noon to three in quiet; venerate the Cross; begin the Divine Mercy Novena.",
                "Holy Saturday: the Church waits at the tomb with Our Lady. No Mass is said until the Vigil.",
                "The Easter Vigil: the new fire, the Exsultet, and the baptism of the catechumens."
            ],
            prayerIDs: ["prayer.pange-lingua", "prayer.good-friday-cross", "prayer.stabat-mater", "prayer.before-a-crucifix",
                        "prayer.miserere"],
            devotions: [DevotionLibrary.stationsOfTheCross, DevotionLibrary.divineMercyNovena,
                        DevotionLibrary.divineMercy, DevotionLibrary.sevenSorrows]
        ),
        SeasonGuide(
            season: .easter,
            intention: "For the newly baptized; for joy in the Resurrection; and, as Pentecost draws near, for a new outpouring of the Holy Spirit on the Church.",
            customs: [
                "Sing the Easter Sequence through the octave, and the Regina Caeli in place of the Angelus until Pentecost.",
                "Keep Divine Mercy Sunday, the octave day of Easter.",
                "Pray the Novena to the Holy Spirit from the day after the Ascension — the first novena, prayed by Mary and the Apostles in the upper room (Acts 1:14).",
                "On Pentecost, pray the Golden Sequence, Veni Sancte Spiritus.",
                "May is Mary's month: crown her statue."
            ],
            prayerIDs: ["prayer.victimae-paschali", "prayer.regina-caeli", "prayer.veni-creator", "prayer.veni-sancte-spiritus",
                        "prayer.come-holy-spirit", "prayer.te-deum", "prayer.litany-loreto"],
            devotions: [DevotionLibrary.divineMercy, DevotionLibrary.divineMercyNovena,
                        DevotionLibrary.holySpiritNovena, DevotionLibrary.holySpirit]
        )
    ]
}

// MARK: - Today, through the year

nonisolated extension DevotionCalendar {

    /// The great days of the year, if the date is one.
    static func feastItems(_ date: Date, options: LiturgicalCalendarOptions, calendar: Calendar = .liturgical) -> [TodayDevotion] {
        let day = calendar.startOfDay(for: date)
        guard let year = LiturgicalYear(civilYear: calendar.component(.year, from: day), options: options, calendar: calendar) else { return [] }
        let parts = calendar.dateComponents([.month, .day], from: day)
        func on(_ other: Date) -> Bool { calendar.isDate(day, inSameDayAs: other) }
        func item(_ id: String, _ prayerID: String, _ eyebrow: String, _ detail: String, _ symbol: String) -> TodayDevotion? {
            PrayerLibrary.prayer(id: prayerID).map {
                TodayDevotion(id: "feast.\(id)", eyebrow: eyebrow, title: $0.title, detail: detail, symbolName: symbol, destination: .prayer($0))
            }
        }

        let easterOctaveEnd = calendar.date(byAdding: .day, value: 7, to: year.easter) ?? year.easter
        var items: [TodayDevotion?] = []

        if on(year.ashWednesday) {
            items.append(item("ashWednesday", "prayer.miserere", String(localized: "Ash Wednesday"),
                              String(localized: "Remember that thou art dust. Lent begins with David's psalm of repentance."), "drop"))
        }
        if on(year.holyThursday) {
            items.append(item("holyThursday", "prayer.pange-lingua", String(localized: "Holy Thursday"),
                              String(localized: "After the Mass of the Lord's Supper, watch one hour with him at the altar of repose."), "cup.and.saucer"))
        }
        if on(year.goodFriday) {
            items.append(item("goodFriday", "prayer.good-friday-cross", String(localized: "Good Friday"),
                              String(localized: "Behold the wood of the Cross. Keep the hours from noon to three in quiet."), "cross"))
        }
        if on(year.holySaturday) {
            items.append(item("holySaturday", "prayer.stabat-mater", String(localized: "Holy Saturday"),
                              String(localized: "The Church waits at the tomb with Our Lady."), "moon"))
        }
        if day >= year.easter, day <= easterOctaveEnd {
            items.append(item("easterOctave", "prayer.victimae-paschali",
                              on(year.easter) ? String(localized: "Easter Sunday") : String(localized: "The Octave of Easter"),
                              String(localized: "Christ is risen! The Easter Sequence is sung every day this week."), "sunrise"))
        }
        if on(year.pentecost) {
            items.append(item("pentecost", "prayer.veni-sancte-spiritus", String(localized: "Pentecost"),
                              String(localized: "The Golden Sequence, sung at today's Mass."), "flame"))
        }
        if on(year.trinitySunday) {
            items.append(item("trinity", "prayer.te-deum", String(localized: "Trinity Sunday"),
                              String(localized: "The Church's great hymn to the Father, the Son, and the Holy Spirit."), "triangle"))
        }
        if on(year.corpusChristi) {
            items.append(item("corpusChristi", "prayer.pange-lingua", String(localized: "Corpus Christi"),
                              String(localized: "St. Thomas Aquinas wrote this hymn for today's feast."), "sun.max.circle"))
        }
        if on(year.epiphany) {
            items.append(item("epiphany", "prayer.epiphany-blessing", String(localized: "The Epiphany"),
                              String(localized: "Chalk the door and bless your home, as the Magi found the Child in his."), "star"))
        }
        if parts.month == 2, parts.day == 2 {
            items.append(item("candlemas", "prayer.nunc-dimittis", String(localized: "Candlemas — the Presentation of the Lord"),
                              String(localized: "Simeon's song: “a light to the revelation of the Gentiles.”"), "flame"))
        }
        if parts.month == 3, parts.day == 25, day < year.palmSunday || day > easterOctaveEnd {
            items.append(item("annunciation", "prayer.angelus", String(localized: "The Annunciation"),
                              String(localized: "The Word was made flesh — the mystery the Angelus recalls three times a day."), "bell"))
        }
        if parts.month == 11, parts.day == 1 {
            items.append(item("allSaints", "prayer.te-deum", String(localized: "All Saints"),
                              String(localized: "“The glorious choir of the Apostles, the white-robed army of Martyrs, praise Thee.”"), "sparkles"))
        }
        if parts.month == 11, parts.day == 2 {
            items.append(item("allSouls", "prayer.holy-souls", String(localized: "All Souls"),
                              String(localized: "Pray for the faithful departed, and visit a cemetery if you can."), "leaf"))
        }
        if parts.month == 12, parts.day == 8 {
            items.append(item("immaculateConception", "prayer.ave-maria-purisima", String(localized: "The Immaculate Conception"),
                              String(localized: "¡Ave María Purísima! — ¡Sin pecado concebida!"), "sparkle"))
        }
        return items.compactMap(\.self)
    }

    /// The saint of the day, with a collect in their name.
    static func saintItem(_ liturgicalDay: LiturgicalDay?) -> TodayDevotion? {
        guard let liturgicalDay else { return nil }
        for celebration in liturgicalDay.celebrations + liturgicalDay.optionalMemorials
        where celebration.rank >= .optionalMemorial {
            if let prayer = SaintsCommon.prayer(for: celebration) {
                return TodayDevotion(
                    id: "saint", eyebrow: String(localized: "Today's saint"),
                    title: celebration.shortTitle ?? celebration.title,
                    detail: celebration.summary, symbolName: "person.crop.circle.badge.checkmark",
                    destination: .prayer(prayer))
            }
        }
        return nil
    }

    /// The season a date falls in, worked out from the calendar itself.
    static func season(on date: Date, options: LiturgicalCalendarOptions, calendar: Calendar = .liturgical) -> LiturgicalSeason? {
        let day = calendar.startOfDay(for: date)
        guard let year = LiturgicalYear(civilYear: calendar.component(.year, from: day), options: options, calendar: calendar) else { return nil }
        if day >= year.christmas || day <= year.baptismOfTheLord { return .christmas }
        if day >= year.adventStart { return .advent }
        if day >= year.ashWednesday, day < year.holyThursday { return .lent }
        if day >= year.holyThursday, day < year.easter { return .paschalTriduum }
        if day >= year.easter, day <= year.pentecost { return .easter }
        return .ordinaryTime
    }

    /// The season's own prayer, for the days that have no greater one.
    static func seasonItem(_ date: Date, options: LiturgicalCalendarOptions, calendar: Calendar = .liturgical) -> TodayDevotion? {
        guard let season = season(on: date, options: options, calendar: calendar) else { return nil }
        let prayerID: String
        let detail: String
        switch season {
        case .christmas:
            prayerID = "prayer.adeste-fideles"
            detail = String(localized: "Christmas lasts until the Baptism of the Lord. Come, let us adore him.")
        case .lent:
            prayerID = "prayer.miserere"
            detail = String(localized: "The psalm of repentance, for every day of Lent.")
        case .easter:
            prayerID = "prayer.regina-caeli"
            detail = String(localized: "Said in place of the Angelus from Easter to Pentecost.")
        case .advent, .ordinaryTime, .paschalTriduum:
            return nil
        }
        guard let prayer = PrayerLibrary.prayer(id: prayerID) else { return nil }
        return TodayDevotion(id: "season", eyebrow: season.title, title: prayer.title, detail: detail,
                             symbolName: "leaf", destination: .prayer(prayer))
    }

    /// The day of the week's dedication, with First Fridays and Saturdays.
    static func weekdayItem(_ date: Date, calendar: Calendar = .liturgical) -> TodayDevotion? {
        let dedication = WeekdayDedication.of(date, calendar: calendar)
        guard let prayer = dedication.prayer else { return nil }
        return TodayDevotion(
            id: "weekday",
            eyebrow: WeekdayDedication.firstDay(of: date, calendar: calendar)
                ?? String(localized: "\(dedication.dayName): \(dedication.title)"),
            title: prayer.title,
            detail: dedication.aspiration, symbolName: "calendar.day.timeline.left",
            destination: .weekday(dedication))
    }
}
