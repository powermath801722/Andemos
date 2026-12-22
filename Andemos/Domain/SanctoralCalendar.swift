//
//  SanctoralCalendar.swift
//  Andemos
//
//  Celebrations of the General Roman Calendar: the fixed sanctoral cycle plus the
//  movable celebrations that hang off Easter.
//
//  The fixed cycle itself lives in `SanctoralCycle.swift`: the General Roman
//  Calendar with the proper calendar of the United States, as the USCCB
//  publishes it. This file decides where each celebration lands in a given
//  year — which ones move, which yield to the season, and which the season
//  lowers to a commemoration — following the Universal Norms on the Liturgical
//  Year and the USCCB's published calendars, which the tests check day by day.
//

import Foundation

/// A single celebration of the calendar.
nonisolated struct Celebration: Identifiable, Equatable, Sendable {
    /// Stable identifier. Never reuse or renumber — these are persisted.
    let id: String
    let title: String
    /// A shorter form for tight spaces. Falls back to `title`.
    let shortTitle: String?
    let rank: LiturgicalRank
    let color: LiturgicalColor
    /// One or two sentences on who this is and why the Church remembers them.
    let summary: String
    /// What this person or mystery is invoked for.
    let patronage: [String]
    /// The virtue the Church holds up in this witness.
    let virtue: String?
    /// The proper calendar this comes from, e.g. "United States", or nil for
    /// the General Roman Calendar.
    let properTo: String?
    /// A feast that, like a Feast of the Lord, replaces a Sunday in Ordinary
    /// Time — the Dedication of the Lateran Basilica.
    let keptOnSunday: Bool

    var displayTitle: String { shortTitle ?? title }

    /// What the rank is called on screen. The Day of Prayer for the Unborn takes
    /// a memorial's place in the calendar but is not a memorial of a saint, and
    /// All Souls is a commemoration of its own kind.
    var rankTitle: String {
        switch id {
        case "sanctoral.dayOfPrayerForTheUnborn": String(localized: "Day of Prayer")
        case "sanctoral.allSouls": String(localized: "Commemoration")
        default: rank.title
        }
    }

    /// The rank in everyday words — "Saint’s day" rather than "Memorial".
    var plainRankTitle: String {
        guard rankTitle == rank.title else { return rankTitle }
        // "Saint’s day" only when the day honors a saint or a blessed; the
        // Dedication of a basilica or a title of Our Lady is a memorial.
        if rank == .memorial || rank == .optionalMemorial {
            let honorsAPerson = ["Saint", "Saints", "Blessed", "Ss."].contains { title.hasPrefix($0) }
            return honorsAPerson ? rank.plainTitle : String(localized: "Memorial")
        }
        return rank.plainTitle
    }

    init(
        id: String,
        title: String,
        shortTitle: String? = nil,
        rank: LiturgicalRank,
        color: LiturgicalColor,
        summary: String,
        patronage: [String] = [],
        virtue: String? = nil,
        properTo: String? = nil,
        keptOnSunday: Bool = false
    ) {
        self.id = id
        self.title = title
        self.shortTitle = shortTitle
        self.rank = rank
        self.color = color
        self.summary = summary
        self.patronage = patronage
        self.virtue = virtue
        self.properTo = properTo
        self.keptOnSunday = keptOnSunday
    }

    /// The same celebration at a lower rank: a memorial the season keeps only as
    /// an optional commemoration.
    func lowered(to rank: LiturgicalRank) -> Celebration {
        Celebration(
            id: id, title: title, shortTitle: shortTitle, rank: min(rank, self.rank), color: color,
            summary: summary, patronage: patronage, virtue: virtue, properTo: properTo,
            keptOnSunday: keptOnSunday
        )
    }
}

/// A celebration fixed to a calendar date.
nonisolated struct FixedCelebration: Identifiable, Equatable, Sendable {
    let month: Int
    let day: Int
    let celebration: Celebration

    var id: String { celebration.id }
}

/// The sanctoral cycle and the movable celebrations.
nonisolated enum SanctoralCalendar {

    /// Celebrations observed on a date, unsorted.
    static func celebrations(
        on day: Date,
        year: LiturgicalYear,
        previousYear: LiturgicalYear?,
        season: LiturgicalSeason,
        national: NationalCalendar = .unitedStates,
        in calendar: Calendar
    ) -> [Celebration] {
        var result = movable(on: day, year: year, previousYear: previousYear, in: calendar)

        let month = calendar.component(.month, from: day)
        let dayOfMonth = calendar.component(.day, from: day)
        let isSunday = calendar.component(.weekday, from: day) == 1

        // Most celebrations sit on their date. The few that move when impeded
        // are placed for this particular year.
        let base = (fixedByDate[month * 100 + dayOfMonth] ?? []).filter { !transferable.contains($0.id) }
            + transferableCelebrations.filter { fixed in
                transferredDate(of: fixed, year: year, in: calendar).map { calendar.isDate($0, inSameDayAs: day) } ?? false
            }
        // The nation's calendar leaves some out, re-ranks some, and adds its own.
        let candidates = base.compactMap { national.adjusting($0.celebration) }
            + national.additions(month: month, day: dayOfMonth) { id in fixedByID[id] }

        for celebration in candidates {
            let isSolemnity = celebration.rank == .solemnity

            // During the Triduum the sanctoral cycle yields entirely: nothing is
            // celebrated but the Paschal mystery.
            if season == .paschalTriduum { continue }
            // Holy Week, the Easter Octave, and Ash Wednesday admit nothing below
            // a solemnity — not even a commemoration.
            if !isSolemnity, isInHolyWeekOrEasterOctave(day, year: year, in: calendar) { continue }
            if !isSolemnity, calendar.isDate(day, inSameDayAs: year.ashWednesday) { continue }

            // On the weekdays of Lent, of Advent from 17 December, and within the
            // Octave of Christmas, a memorial is kept only as a commemoration, so
            // the day keeps the season's color.
            if celebration.rank == .memorial, !isSunday,
               season == .lent || isLateAdventOrChristmasOctave(month: month, day: dayOfMonth) {
                result.append(celebration.lowered(to: .optionalMemorial))
                continue
            }

            result.append(celebration)
        }

        return result
    }

    // MARK: - Transfers

    /// Where a movable fixed celebration falls this year, or nil for every
    /// celebration that simply stays on its date.
    ///
    /// The rules are those the USCCB applies in its published calendars:
    /// - Saint Joseph on a Sunday of Lent moves to the Monday; in Holy Week, to
    ///   the Saturday before Palm Sunday.
    /// - The Annunciation on a Sunday of Lent moves to the Monday; in Holy Week
    ///   or the Easter Octave, to the Monday after the Second Sunday of Easter.
    /// - The Immaculate Conception on the Second Sunday of Advent moves to 9 December.
    /// - The Nativity of John the Baptist yields to the Sacred Heart, moving to 23 June.
    /// - The Day of Prayer for the Unborn moves to 23 January when the 22nd is a Sunday.
    static func transferredDate(
        of fixed: FixedCelebration,
        year: LiturgicalYear,
        in calendar: Calendar
    ) -> Date? {
        let id = fixed.celebration.id
        guard Self.transferable.contains(id) else { return nil }

        // Christmas-cycle dates in December belong to the *next* liturgical
        // year, so the civil year comes from whichever year holds the date.
        let civilYear = fixed.month == 12 ? year.civilYear - 1 : year.civilYear
        guard let date = calendar.date(from: DateComponents(year: civilYear, month: fixed.month, day: fixed.day)) else {
            return nil
        }
        let isSunday = calendar.component(.weekday, from: date) == 1
        func adding(_ days: Int, to base: Date) -> Date? { calendar.date(byAdding: .day, value: days, to: base) }

        switch id {
        case "sanctoral.joseph":
            if date >= year.palmSunday, date <= year.easter {
                return adding(-1, to: year.palmSunday)
            }
            return isSunday ? adding(1, to: date) : date
        case "sanctoral.annunciation":
            if date >= year.palmSunday, date <= year.divineMercySunday {
                return adding(1, to: year.divineMercySunday)
            }
            return isSunday ? adding(1, to: date) : date
        case "sanctoral.immaculateConception", "sanctoral.dayOfPrayerForTheUnborn":
            return isSunday ? adding(1, to: date) : date
        case "sanctoral.birthOfJohnBaptist":
            return calendar.isDate(date, inSameDayAs: year.sacredHeart) ? adding(-1, to: date) : date
        default:
            return date
        }
    }

    private static let transferable: Set<String> = [
        "sanctoral.joseph", "sanctoral.annunciation", "sanctoral.immaculateConception",
        "sanctoral.birthOfJohnBaptist", "sanctoral.dayOfPrayerForTheUnborn"
    ]

    private static let transferableCelebrations = fixedCelebrations.filter { transferable.contains($0.id) }

    /// The fixed cycle indexed by month × 100 + day, so resolving a day — or a
    /// whole month grid — looks up its date instead of scanning every saint.
    private static let fixedByDate: [Int: [FixedCelebration]] = Dictionary(
        grouping: fixedCelebrations, by: { $0.month * 100 + $0.day }
    )

    /// The fixed cycle by id, for a nation that keeps one on another date.
    private static let fixedByID: [String: Celebration] = Dictionary(
        fixedCelebrations.map { ($0.id, $0.celebration) }, uniquingKeysWith: { first, _ in first }
    )

    // MARK: - Movable celebrations

    private static func movable(
        on day: Date,
        year: LiturgicalYear,
        previousYear: LiturgicalYear?,
        in calendar: Calendar
    ) -> [Celebration] {
        var result: [Celebration] = []

        func add(_ date: Date, _ celebration: Celebration) {
            if calendar.isDate(day, inSameDayAs: date) { result.append(celebration) }
        }

        add(year.ashWednesday, Celebration(
            id: "lent.ashWednesday",
            title: "Ash Wednesday",
            rank: .feastOfTheLord,
            color: .violet,
            summary: """
                Lent begins. Ashes are a sign of repentance: "Remember that you are \
                dust, and to dust you shall return."
                """,
            virtue: "Repentance"
        ))

        add(year.palmSunday, Celebration(
            id: "holyWeek.palmSunday",
            title: "Palm Sunday of the Passion of the Lord",
            shortTitle: "Palm Sunday",
            rank: .sunday,
            color: .red,
            summary: """
                The Lord enters Jerusalem to shouts of welcome, and within the week \
                the same city will call for his death.
                """
        ))

        add(year.holyThursday, Celebration(
            id: "triduum.holyThursday",
            title: "Thursday of the Lord's Supper",
            shortTitle: "Holy Thursday",
            rank: .solemnity,
            color: .white,
            summary: """
                The institution of the Eucharist and of the priesthood, and the \
                washing of feet.
                """,
            virtue: "Service"
        ))

        add(year.goodFriday, Celebration(
            id: "triduum.goodFriday",
            title: "Friday of the Passion of the Lord",
            shortTitle: "Good Friday",
            rank: .solemnity,
            color: .red,
            summary: """
                The Church keeps vigil at the Cross. No Mass is celebrated anywhere \
                in the world today.
                """
        ))

        add(year.holySaturday, Celebration(
            id: "triduum.holySaturday",
            title: "Holy Saturday",
            rank: .solemnity,
            // White, as the USCCB's calendar lists it: the color of the Easter
            // Vigil, the only Mass of the day.
            color: .white,
            summary: """
                The Lord rests in the tomb. The Church waits at the sepulchre in \
                silence until the Easter Vigil.
                """
        ))

        add(year.easter, Celebration(
            id: "easter.sunday",
            title: "Easter Sunday of the Resurrection of the Lord",
            shortTitle: "Easter Sunday",
            rank: .solemnity,
            color: .white,
            summary: "The Lord is risen. This is the feast on which every other feast depends.",
            virtue: "Hope"
        ))

        add(year.divineMercySunday, Celebration(
            id: "easter.divineMercy",
            title: "Second Sunday of Easter, or of Divine Mercy",
            shortTitle: "Divine Mercy Sunday",
            rank: .sunday,
            color: .white,
            summary: "The octave day of Easter, kept as a feast of the Lord's mercy.",
            virtue: "Mercy"
        ))

        add(year.ascension, Celebration(
            id: "easter.ascension",
            title: "The Ascension of the Lord",
            rank: .solemnity,
            color: .white,
            summary: "Christ ascends, and the Church is sent to the ends of the earth."
        ))

        add(year.pentecost, Celebration(
            id: "easter.pentecost",
            title: "Pentecost Sunday",
            rank: .solemnity,
            color: .red,
            summary: "The Holy Spirit descends on the apostles, and the Church goes out to preach.",
            virtue: "Courage"
        ))

        add(year.trinitySunday, Celebration(
            id: "ordinary.trinity",
            title: "The Most Holy Trinity",
            rank: .solemnity,
            color: .white,
            summary: "One God in three Persons — the central mystery of the Christian faith."
        ))

        add(year.corpusChristi, Celebration(
            id: "ordinary.corpusChristi",
            title: "The Most Holy Body and Blood of Christ",
            shortTitle: "Corpus Christi",
            rank: .solemnity,
            color: .white,
            summary: "The Church honors the Eucharist, and in many places carries it through the streets.",
            virtue: "Adoration"
        ))

        add(year.sacredHeart, Celebration(
            id: "ordinary.sacredHeart",
            title: "The Most Sacred Heart of Jesus",
            rank: .solemnity,
            color: .white,
            summary: "The love of Christ for humanity, under the sign of his pierced heart.",
            virtue: "Love"
        ))

        // Mary, Mother of the Church: the Monday after Pentecost, added to the
        // General Roman Calendar in 2018.
        if let monday = calendar.date(byAdding: .day, value: 1, to: year.pentecost) {
            add(monday, Celebration(
                id: "ordinary.maryMotherOfTheChurch",
                title: "The Blessed Virgin Mary, Mother of the Church",
                shortTitle: "Mary, Mother of the Church",
                rank: .memorial,
                color: .white,
                summary: "The day after Pentecost, Mary at prayer with the apostles as the Church is born.",
                virtue: "Motherly care"
            ))
        }

        add(year.immaculateHeartOfMary, Celebration(
            id: "ordinary.immaculateHeart",
            title: "The Immaculate Heart of the Blessed Virgin Mary",
            shortTitle: "Immaculate Heart of Mary",
            rank: .memorial,
            color: .white,
            summary: "The heart of the Mother of God, who kept all these things and pondered them."
        ))

        add(year.christTheKing, Celebration(
            id: "ordinary.christTheKing",
            title: "Our Lord Jesus Christ, King of the Universe",
            shortTitle: "Christ the King",
            rank: .solemnity,
            color: .white,
            summary: "The last Sunday of the liturgical year, proclaiming Christ's reign over all things."
        ))

        add(year.baptismOfTheLord, Celebration(
            id: "christmas.baptismOfTheLord",
            title: "The Baptism of the Lord",
            rank: .feastOfTheLord,
            color: .white,
            summary: "Christ is baptized in the Jordan, and Christmas Time comes to a close."
        ))

        add(year.epiphany, Celebration(
            id: "christmas.epiphany",
            title: "The Epiphany of the Lord",
            rank: .solemnity,
            color: .white,
            summary: "The Magi find the child, and the Gentiles are shown the light.",
            virtue: "Seeking"
        ))

        // Holy Family: the Sunday within the Octave of Christmas.
        if let previousYear,
           let holyFamily = holyFamily(for: previousYear, in: calendar) {
            add(holyFamily, Celebration(
                id: "christmas.holyFamily",
                title: "The Holy Family of Jesus, Mary and Joseph",
                shortTitle: "The Holy Family",
                rank: .feastOfTheLord,
                color: .white,
                summary: "The household at Nazareth, held up to every Christian family.",
                virtue: "Fidelity"
            ))
        }

        return result
    }

    /// The Sunday between Christmas and 1 January; where none falls there, 30 December.
    private static func holyFamily(
        for year: LiturgicalYear,
        in calendar: Calendar
    ) -> Date? {
        guard
            let dayAfterChristmas = calendar.date(byAdding: .day, value: 1, to: year.christmas),
            let sunday = calendar.nextOrSame(weekday: .sunday, onOrAfter: dayAfterChristmas),
            let newYear = calendar.date(
                from: DateComponents(year: year.civilYear + 1, month: 1, day: 1)
            )
        else { return nil }

        if sunday < newYear { return sunday }
        return calendar.date(from: DateComponents(year: year.civilYear, month: 12, day: 30))
    }

    /// From Palm Sunday through the Second Sunday of Easter.
    private static func isInHolyWeekOrEasterOctave(
        _ day: Date,
        year: LiturgicalYear,
        in calendar: Calendar
    ) -> Bool {
        day >= year.palmSunday && day <= year.divineMercySunday
    }

    /// 17–24 December and 29–31 December, when memorials are commemorations.
    private static func isLateAdventOrChristmasOctave(month: Int, day: Int) -> Bool {
        month == 12 && ((17...24).contains(day) || (29...31).contains(day))
    }
}
