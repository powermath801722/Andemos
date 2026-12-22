//
//  LiturgicalCalendar.swift
//  Andemos
//
//  The General Roman Calendar, computed rather than hard-coded.
//
//  Movable feasts all derive from Easter, which derives from the Gregorian
//  computus. Nothing here is a table of dates for a handful of years, because such
//  a table silently becomes wrong (Charter, Principle 4).
//
//  SCOPE AND LIMITS. This implements the General Roman Calendar. It does not carry
//  proper calendars for particular dioceses, religious institutes, or nations,
//  which add and transfer celebrations. `LiturgicalCalendarOptions` covers the
//  common national transfers; anything beyond that requires a maintained,
//  authoritative calendar source and review by the competent authority.
//

import Foundation

// MARK: - Seasons, colors, ranks

/// The seasons of the liturgical year.
nonisolated enum LiturgicalSeason: String, CaseIterable, Codable, Sendable {
    case advent
    case christmas
    case ordinaryTime
    case lent
    case paschalTriduum
    case easter

    var title: String {
        switch self {
        case .advent: String(localized: "Advent")
        case .christmas: String(localized: "Christmas")
        case .ordinaryTime: String(localized: "Ordinary Time")
        case .lent: String(localized: "Lent")
        case .paschalTriduum: String(localized: "The Sacred Paschal Triduum")
        case .easter: String(localized: "Easter")
        }
    }

    /// A short, plain description of the season's character.
    var character: String {
        switch self {
        case .advent:
            String(localized: "Watchful waiting for the coming of the Lord.")
        case .christmas:
            String(localized: "The Word made flesh, dwelling among us.")
        case .ordinaryTime:
            String(localized: "Week by week, the Sunday Gospel walks through the life of Jesus.")
        case .lent:
            String(localized: "Prayer, fasting, and almsgiving, turning back toward God.")
        case .paschalTriduum:
            String(localized: "Holy Thursday evening to Easter Sunday: the Lord’s passion, death, and rising.")
        case .easter:
            String(localized: "Fifty days of rejoicing in the Resurrection.")
        }
    }

    /// The season's ordinary color, before any celebration overrides it.
    var defaultColor: LiturgicalColor {
        switch self {
        case .advent, .lent: .violet
        case .christmas, .easter: .white
        case .ordinaryTime: .green
        case .paschalTriduum: .white
        }
    }
}

/// Liturgical colors.
///
/// The interface takes its palette from this, so the app genuinely changes with
/// the day rather than decorating a fixed theme.
nonisolated enum LiturgicalColor: String, CaseIterable, Codable, Sendable {
    case green
    case violet
    case white
    case red
    case rose
    case gold
    case black

    var title: String {
        switch self {
        case .green: String(localized: "Green")
        case .violet: String(localized: "Violet")
        case .white: String(localized: "White")
        case .red: String(localized: "Red")
        case .rose: String(localized: "Rose")
        case .gold: String(localized: "Gold")
        case .black: String(localized: "Black")
        }
    }

    /// What the Church signifies by this color, in one line.
    var meaning: String {
        switch self {
        case .green: String(localized: "The ordinary Sundays and weekdays of the year.")
        case .violet: String(localized: "The weeks of getting ready, in Advent and Lent.")
        case .white: String(localized: "Christmas, Easter, and the feasts of the Lord, Our Lady, and most saints.")
        case .red: String(localized: "Pentecost, the Passion, and the martyrs.")
        case .rose: String(localized: "Joy halfway through Advent and Lent.")
        case .gold: String(localized: "Worn on the greatest feasts in place of white.")
        case .black: String(localized: "Funerals and Masses for the dead, in some places.")
        }
    }

    /// The color said the way a parishioner would, e.g. "Priests wear white".
    /// Shown instead of a bare color name, which readers took for a theme.
    var vestmentPhrase: String {
        switch self {
        case .green: String(localized: "Priests wear green")
        case .violet: String(localized: "Priests wear violet")
        case .white: String(localized: "Priests wear white")
        case .red: String(localized: "Priests wear red")
        case .rose: String(localized: "Priests wear rose")
        case .gold: String(localized: "Priests wear gold")
        case .black: String(localized: "Priests wear black")
        }
    }
}

/// The rank of a celebration, which decides what outranks what.
///
/// `Comparable` so precedence is resolved by the type rather than by whichever
/// entry happens to come first in a list.
nonisolated enum LiturgicalRank: Int, Comparable, Codable, Sendable {
    case ferial = 0
    case optionalMemorial = 1
    case memorial = 2
    case sunday = 3
    case feast = 4
    case feastOfTheLord = 5
    case solemnity = 6

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }

    var title: String {
        switch self {
        case .ferial: String(localized: "Weekday")
        case .optionalMemorial: String(localized: "Optional Memorial")
        case .memorial: String(localized: "Memorial")
        case .sunday: String(localized: "Sunday")
        case .feast: String(localized: "Feast")
        case .feastOfTheLord: String(localized: "Feast of the Lord")
        case .solemnity: String(localized: "Solemnity")
        }
    }

    /// The rank in everyday words, for places a reader glances at rather than
    /// studies. The calendar keeps the formal `title`.
    var plainTitle: String {
        switch self {
        case .ferial: String(localized: "Weekday")
        case .optionalMemorial, .memorial: String(localized: "Saint’s day")
        case .sunday: String(localized: "Sunday")
        case .feast: String(localized: "Feast day")
        case .feastOfTheLord: String(localized: "Feast of the Lord")
        case .solemnity: String(localized: "Great feast")
        }
    }
}

// MARK: - Computus

/// Calculation of Easter and the dates that depend on it.
nonisolated enum Computus {

    /// The date of Easter Sunday in the Gregorian calendar.
    ///
    /// Meeus/Jones/Butcher algorithm. Returns the date at the start of day in the
    /// supplied calendar.
    static func easter(year: Int, in calendar: Calendar = .liturgical) -> Date? {
        let a = year % 19
        let b = year / 100
        let c = year % 100
        let d = b / 4
        let e = b % 4
        let f = (b + 8) / 25
        let g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4
        let k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let numerator = h + l - 7 * m + 114
        let month = numerator / 31
        let day = numerator % 31 + 1

        return calendar.date(
            from: DateComponents(year: year, month: month, day: day)
        )
    }

    /// The Orthodox (Julian-reckoned) Easter, projected onto the Gregorian
    /// calendar. Offered for reference only; Andemos's calendar is the Roman one.
    static func julianEaster(year: Int, in calendar: Calendar = .liturgical) -> Date? {
        let a = year % 4
        let b = year % 7
        let c = year % 19
        let d = (19 * c + 15) % 30
        let e = (2 * a + 4 * b - d + 34) % 7
        let numerator = d + e + 114
        let month = numerator / 31
        let day = numerator % 31 + 1

        // Julian → Gregorian offset, valid 1900–2099.
        guard
            let julianDate = calendar.date(
                from: DateComponents(year: year, month: month, day: day)
            )
        else { return nil }
        return calendar.date(byAdding: .day, value: 13, to: julianDate)
    }
}

// MARK: - Regional options

/// National and diocesan variations that genuinely change the calendar.
///
/// Defaults follow the universal calendar (Ascension on Thursday, Epiphany on
/// 6 January). Many conferences transfer these to Sunday; the app must be told
/// which, rather than guessing from a device locale.
nonisolated struct LiturgicalCalendarOptions: Equatable, Codable, Sendable {
    var ascensionTransferredToSunday: Bool
    var epiphanyTransferredToSunday: Bool
    var corpusChristiTransferredToSunday: Bool

    /// The universal calendar as published.
    static let universal = LiturgicalCalendarOptions(
        ascensionTransferredToSunday: false,
        epiphanyTransferredToSunday: false,
        corpusChristiTransferredToSunday: false
    )

    /// A common configuration in the United States, where most provinces transfer
    /// Ascension, and Epiphany and Corpus Christi are observed on Sunday.
    ///
    /// Illustrative. Confirm against the proper calendar of the actual diocese.
    static let unitedStatesTypical = LiturgicalCalendarOptions(
        ascensionTransferredToSunday: true,
        epiphanyTransferredToSunday: true,
        corpusChristiTransferredToSunday: true
    )
}

// MARK: - The year

/// Every principal date of one liturgical year, computed from Easter.
///
/// A liturgical year runs from the First Sunday of Advent to the Saturday before
/// the next. `civilYear` is the year in which Easter falls.
nonisolated struct LiturgicalYear: Equatable, Sendable {
    let civilYear: Int
    let options: LiturgicalCalendarOptions

    let easter: Date
    let ashWednesday: Date
    let palmSunday: Date
    let holyThursday: Date
    let goodFriday: Date
    let holySaturday: Date
    let divineMercySunday: Date
    let ascension: Date
    let pentecost: Date
    let trinitySunday: Date
    let corpusChristi: Date
    let sacredHeart: Date
    let immaculateHeartOfMary: Date
    /// Laetare Sunday, the fourth Sunday of Lent.
    let laetareSunday: Date

    /// Epiphany for *this* civil year, which belongs to the previous liturgical year.
    let epiphany: Date
    /// Baptism of the Lord, which closes Christmas.
    let baptismOfTheLord: Date

    /// Advent beginning in this civil year — the start of the *next* liturgical year.
    let adventStart: Date
    /// Gaudete Sunday, the third Sunday of Advent.
    let gaudeteSunday: Date
    /// Christ the King, the last Sunday of the liturgical year ending this Advent.
    let christTheKing: Date
    let christmas: Date

    /// - Parameter calendar: must be the same calendar used to compare these dates
    ///   later. Building the year in one time zone and comparing in another shifts
    ///   every boundary by the offset and puts days in the wrong season.
    init?(
        civilYear: Int,
        options: LiturgicalCalendarOptions = .universal,
        calendar: Calendar = .liturgical
    ) {
        guard
            let easter = Computus.easter(year: civilYear, in: calendar),
            let epiphanyDate = Self.epiphany(civilYear: civilYear, options: options, in: calendar),
            let baptism = Self.baptismOfTheLord(
                civilYear: civilYear,
                epiphany: epiphanyDate,
                options: options,
                in: calendar
            ),
            let christmas = calendar.date(
                from: DateComponents(year: civilYear, month: 12, day: 25)
            ),
            let adventStart = Self.adventStart(christmas: christmas, in: calendar)
        else { return nil }

        func shift(_ days: Int) -> Date? {
            calendar.date(byAdding: .day, value: days, to: easter)
        }

        guard
            let ashWednesday = shift(-46),
            let laetare = shift(-21),
            let palmSunday = shift(-7),
            let holyThursday = shift(-3),
            let goodFriday = shift(-2),
            let holySaturday = shift(-1),
            let divineMercy = shift(7),
            let pentecost = shift(49),
            let trinity = shift(56),
            let sacredHeart = shift(68),
            let immaculateHeart = shift(69),
            let christTheKing = calendar.date(byAdding: .day, value: -7, to: adventStart),
            let gaudete = calendar.date(byAdding: .day, value: 14, to: adventStart)
        else { return nil }

        // Ascension falls on the Thursday forty days after Easter, or on the
        // following Sunday where the conference has transferred it.
        guard
            let ascension = shift(options.ascensionTransferredToSunday ? 42 : 39),
            let corpusChristi = shift(options.corpusChristiTransferredToSunday ? 63 : 60)
        else { return nil }

        self.civilYear = civilYear
        self.options = options
        self.easter = easter
        self.ashWednesday = ashWednesday
        self.laetareSunday = laetare
        self.palmSunday = palmSunday
        self.holyThursday = holyThursday
        self.goodFriday = goodFriday
        self.holySaturday = holySaturday
        self.divineMercySunday = divineMercy
        self.ascension = ascension
        self.pentecost = pentecost
        self.trinitySunday = trinity
        self.corpusChristi = corpusChristi
        self.sacredHeart = sacredHeart
        self.immaculateHeartOfMary = immaculateHeart
        self.epiphany = epiphanyDate
        self.baptismOfTheLord = baptism
        self.adventStart = adventStart
        self.gaudeteSunday = gaudete
        self.christTheKing = christTheKing
        self.christmas = christmas
    }

    // MARK: Christmas-cycle helpers

    /// Epiphany: 6 January, or the Sunday between 2 and 8 January where transferred.
    private static func epiphany(
        civilYear: Int,
        options: LiturgicalCalendarOptions,
        in calendar: Calendar
    ) -> Date? {
        guard
            let sixth = calendar.date(
                from: DateComponents(year: civilYear, month: 1, day: 6)
            )
        else { return nil }

        guard options.epiphanyTransferredToSunday else { return sixth }

        // The Sunday falling between 2 and 8 January inclusive.
        guard
            let january2 = calendar.date(
                from: DateComponents(year: civilYear, month: 1, day: 2)
            )
        else { return nil }
        return calendar.nextOrSame(weekday: .sunday, onOrAfter: january2)
    }

    /// Baptism of the Lord: the Sunday after Epiphany.
    ///
    /// Where Epiphany is transferred to 7 or 8 January, the Baptism is observed on
    /// the following Monday, because there is no intervening Sunday.
    private static func baptismOfTheLord(
        civilYear: Int,
        epiphany: Date,
        options: LiturgicalCalendarOptions,
        in calendar: Calendar
    ) -> Date? {
        guard
            let dayAfterEpiphany = calendar.date(byAdding: .day, value: 1, to: epiphany)
        else { return nil }

        guard
            let sunday = calendar.nextOrSame(weekday: .sunday, onOrAfter: dayAfterEpiphany)
        else { return nil }

        let epiphanyDay = calendar.component(.day, from: epiphany)
        if options.epiphanyTransferredToSunday, epiphanyDay >= 7 {
            return calendar.date(byAdding: .day, value: 1, to: epiphany)
        }
        return sunday
    }

    /// The First Sunday of Advent: the fourth Sunday before Christmas Day.
    private static func adventStart(christmas: Date, in calendar: Calendar) -> Date? {
        // The Sunday on or before 24 December is the Fourth Sunday of Advent.
        guard
            let christmasEve = calendar.date(byAdding: .day, value: -1, to: christmas),
            let fourthSunday = calendar.previousOrSame(weekday: .sunday, onOrBefore: christmasEve)
        else { return nil }
        return calendar.date(byAdding: .day, value: -21, to: fourthSunday)
    }
}

// MARK: - A single day

/// One day of the liturgical year, resolved.
nonisolated struct LiturgicalDay: Equatable, Sendable {
    let date: Date
    let season: LiturgicalSeason
    /// Week of the season, 1-based. Nil where the concept does not apply.
    let weekOfSeason: Int?
    let color: LiturgicalColor
    let rank: LiturgicalRank
    /// What the day is called, e.g. "Good Friday" or "Thursday of the Third Week of Lent".
    let title: String
    /// Celebrations observed today, highest rank first.
    let celebrations: [Celebration]
    /// Optional memorials the faithful may observe today.
    let optionalMemorials: [Celebration]

    var primaryCelebration: Celebration? { celebrations.first }

    var isSunday: Bool {
        Calendar.liturgical.component(.weekday, from: date) == 1
    }

    /// Whether the day asks for fasting or abstinence under the universal law.
    ///
    /// Reports the Church's discipline only. It makes no judgement about any
    /// individual, who may be excused for age, health, or circumstance — see
    /// `FastingGuidance` (Charter, "Virtue Points policy").
    var universalPenitentialObservance: PenitentialObservance {
        let calendar = Calendar.liturgical
        let weekday = calendar.component(.weekday, from: date)
        let isFriday = weekday == 6

        if season == .paschalTriduum,
           let primaryCelebration, primaryCelebration.id == "triduum.goodFriday" {
            return .fastAndAbstinence
        }
        if title == "Ash Wednesday" {
            return .fastAndAbstinence
        }
        if season == .lent, isFriday {
            return .abstinence
        }
        if isFriday {
            return .fridayPenance
        }
        return .none
    }
}

/// The Church's penitential discipline for a day.
nonisolated enum PenitentialObservance: String, Equatable, Sendable {
    case none
    /// Fridays outside Lent: some act of penance, which need not be abstinence.
    case fridayPenance
    case abstinence
    case fastAndAbstinence

    var title: String? {
        switch self {
        case .none: nil
        case .fridayPenance: String(localized: "A day of penance")
        case .abstinence: String(localized: "Abstinence")
        case .fastAndAbstinence: String(localized: "Fast and abstinence")
        }
    }

    var explanation: String? {
        switch self {
        case .none:
            nil
        case .fridayPenance:
            String(localized: "Fridays are days of penance. The form is left to you — abstinence from meat is the traditional one.")
        case .abstinence:
            String(localized: "Those bound abstain from meat. Ordinarily this binds from age fourteen.")
        case .fastAndAbstinence:
            String(localized: "Those bound fast and abstain from meat. Fasting ordinarily binds from age eighteen until the beginning of one's sixtieth year.")
        }
    }
}

/// Context the app shows beside any fasting information.
///
/// Fasting is a discipline with real exceptions. Andemos states the law and then gets
/// out of the way; it does not instruct a particular person to fast.
nonisolated enum FastingGuidance {
    static let disclosure = """
        Andemos describes the Church's discipline. It does not know your age, health, \
        or circumstances, and it is not medical advice. Those who are ill, \
        pregnant or nursing, or otherwise unable are not bound. Speak with your \
        pastor or a doctor about your own situation.
        """
}

// MARK: - The calendar

/// Resolves any date into its liturgical day.
nonisolated struct LiturgicalCalendar: Sendable {
    let options: LiturgicalCalendarOptions
    /// The bishops' conference whose proper calendar is followed.
    let national: NationalCalendar
    private let calendar: Calendar

    init(
        options: LiturgicalCalendarOptions = .universal,
        national: NationalCalendar = .unitedStates,
        calendar: Calendar = .liturgical
    ) {
        self.options = options
        self.national = national
        self.calendar = calendar
    }

    /// The liturgical year that contains a date.
    ///
    /// Advent belongs to the following liturgical year, so a date on or after that
    /// year's Advent resolves against the next civil year's Easter.
    func year(containing date: Date) -> LiturgicalYear? {
        let civilYear = calendar.component(.year, from: date)
        guard let thisYear = LiturgicalYear(civilYear: civilYear, options: options, calendar: calendar) else {
            return nil
        }
        let day = calendar.startOfDay(for: date)

        if day >= thisYear.adventStart {
            return LiturgicalYear(civilYear: civilYear + 1, options: options, calendar: calendar)
        }
        return thisYear
    }

    /// Resolves a date into a full liturgical day.
    func day(for date: Date) -> LiturgicalDay? {
        let day = calendar.startOfDay(for: date)
        guard let year = year(containing: day) else { return nil }

        // Advent of the previous liturgical year is needed to place December days.
        let previousYear = LiturgicalYear(civilYear: year.civilYear - 1, options: options, calendar: calendar)

        let (season, week) = season(for: day, year: year, previousYear: previousYear)
        let proper = SanctoralCalendar.celebrations(
            on: day,
            year: year,
            previousYear: previousYear,
            season: season,
            national: national,
            in: calendar
        )

        var obligatory = proper.filter { $0.rank > .optionalMemorial }
        var optional = proper.filter { $0.rank == .optionalMemorial }

        // Mary, Mother of the Church prevails over any other memorial that
        // falls on the Monday after Pentecost (CDW decree, 2018).
        if obligatory.contains(where: { $0.id == "ordinary.maryMotherOfTheChurch" }) {
            obligatory.removeAll { $0.rank == .memorial && $0.id != "ordinary.maryMotherOfTheChurch" }
            optional.removeAll()
        }

        // When the Immaculate Heart meets another obligatory memorial, both
        // become optional (CDW notification, 1998).
        let memorials = obligatory.filter { $0.rank == .memorial }
        if memorials.count > 1, memorials.contains(where: { $0.id == "ordinary.immaculateHeart" }) {
            obligatory.removeAll { $0.rank == .memorial }
            optional += memorials.map { $0.lowered(to: .optionalMemorial) }
        }

        // Every Sunday outranks memorials, and also outranks the feast of a saint.
        // In Ordinary Time and Christmas Time a solemnity, a Feast of the Lord,
        // or the Dedication of the Lateran may replace it — so Saint Francis on
        // a Sunday in Ordinary Time yields to the Sunday. The Sundays of Advent,
        // Lent, and Easter yield to nothing but their own solemnities.
        let isSunday = calendar.component(.weekday, from: day) == 1
        let sundayAdmitsFeasts = season == .ordinaryTime || season == .christmas

        let ranked: [Celebration]
        if isSunday {
            ranked = obligatory.filter {
                $0.rank == .sunday || $0.rank == .solemnity
                    || (sundayAdmitsFeasts && ($0.rank == .feastOfTheLord || $0.keptOnSunday))
            }
        } else {
            ranked = obligatory
        }

        // Optional memorials belong to weekdays with no obligatory celebration.
        if isSunday || !ranked.isEmpty {
            optional.removeAll()
        }

        let primary = ranked.max { $0.rank < $1.rank }

        let resolvedColor = color(
            for: day,
            season: season,
            year: year,
            previousYear: previousYear,
            primary: primary
        )

        let resolvedRank: LiturgicalRank = {
            if let primary { return primary.rank }
            return calendar.component(.weekday, from: day) == 1 ? .sunday : .ferial
        }()

        return LiturgicalDay(
            date: day,
            season: season,
            weekOfSeason: week,
            color: resolvedColor,
            rank: resolvedRank,
            title: title(
                for: day,
                season: season,
                week: week,
                primary: primary
            ),
            celebrations: ranked.sorted { $0.rank > $1.rank },
            optionalMemorials: optional
        )
    }

    /// Resolved days across a range, for a calendar strip or an upcoming list.
    func days(from start: Date, count: Int) -> [LiturgicalDay] {
        guard count > 0 else { return [] }
        let first = calendar.startOfDay(for: start)
        return (0..<count).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: first).flatMap(day(for:))
        }
    }

    // MARK: Season

    private func season(
        for day: Date,
        year: LiturgicalYear,
        previousYear: LiturgicalYear?
    ) -> (LiturgicalSeason, Int?) {
        // Christmas season of the current liturgical year, which began last December.
        if let previousYear, day >= previousYear.christmas, day < year.baptismOfTheLord {
            return (.christmas, weeksBetween(previousYear.christmas, day) + 1)
        }
        if day == year.baptismOfTheLord {
            return (.christmas, weeksBetween(year.epiphany, day) + 1)
        }

        // Advent, which opens the liturgical year in the previous December.
        if let previousYear,
           day >= previousYear.adventStart,
           day < previousYear.christmas {
            return (.advent, weeksBetween(previousYear.adventStart, day) + 1)
        }

        if day >= year.holyThursday, day <= year.holySaturday {
            return (.paschalTriduum, nil)
        }
        if day >= year.ashWednesday, day < year.holyThursday {
            // Lent's weeks are counted from the First Sunday, not from Ash Wednesday.
            guard
                let firstSunday = calendar.date(byAdding: .day, value: -42, to: year.easter)
            else { return (.lent, nil) }
            if day < firstSunday { return (.lent, nil) }
            return (.lent, weeksBetween(firstSunday, day) + 1)
        }
        if day >= year.easter, day <= year.pentecost {
            return (.easter, weeksBetween(year.easter, day) + 1)
        }

        // Ordinary Time, in two stretches.
        if day >= year.adventStart {
            return (.advent, weeksBetween(year.adventStart, day) + 1)
        }
        return (.ordinaryTime, ordinaryTimeWeek(for: day, year: year))
    }

    /// The week of Ordinary Time.
    ///
    /// The first stretch counts forward from the Baptism of the Lord. The second
    /// counts *backwards* from Christ the King, which is always the 34th week —
    /// that is what makes the weeks line up after Pentecost's variable date.
    private func ordinaryTimeWeek(for day: Date, year: LiturgicalYear) -> Int? {
        if day < year.ashWednesday {
            guard
                let sundayAfterBaptism = calendar.nextOrSame(
                    weekday: .sunday,
                    onOrAfter: calendar.date(byAdding: .day, value: 1, to: year.baptismOfTheLord)
                        ?? year.baptismOfTheLord
                )
            else { return nil }

            if day <= year.baptismOfTheLord { return 1 }
            if day < sundayAfterBaptism { return 1 }
            return weeksBetween(sundayAfterBaptism, day) + 2
        }

        // After Pentecost: count back from the 34th week, which always ends the
        // year. Both ends are normalized to the Sunday that opens their week —
        // counting from a Wednesday would land a day in the wrong week.
        guard
            let lastWeekSunday = calendar.previousOrSame(
                weekday: .sunday,
                onOrBefore: year.christTheKing
            ),
            let thisWeekSunday = calendar.previousOrSame(weekday: .sunday, onOrBefore: day)
        else { return nil }

        let weeksBack = weeksBetween(thisWeekSunday, lastWeekSunday)
        return min(34, max(1, 34 - weeksBack))
    }

    private func weeksBetween(_ earlier: Date, _ later: Date) -> Int {
        let days = calendar.dateComponents([.day], from: earlier, to: later).day ?? 0
        return days / 7
    }

    // MARK: Color

    private func color(
        for day: Date,
        season: LiturgicalSeason,
        year: LiturgicalYear,
        previousYear: LiturgicalYear?,
        primary: Celebration?
    ) -> LiturgicalColor {
        // The Triduum has its own colors, which nothing overrides. The USCCB's
        // calendar gives Holy Saturday the white of the Easter Vigil, the one
        // Mass of that date; there is no other Mass that day.
        if day == year.holyThursday { return .white }
        if day == year.goodFriday { return .red }
        if day == year.holySaturday { return .white }

        // Rose is permitted on exactly two Sundays in the year.
        if day == year.gaudeteSunday || day == year.laetareSunday { return .rose }
        if let previousYear, day == previousYear.gaudeteSunday { return .rose }

        if day == year.pentecost { return .red }
        if day == year.palmSunday { return .red }

        // A celebration's own color wins over the season's.
        if let primary, primary.rank >= .memorial {
            return primary.color
        }

        return season.defaultColor
    }

    // MARK: Title

    private func title(
        for day: Date,
        season: LiturgicalSeason,
        week: Int?,
        primary: Celebration?
    ) -> String {
        if let primary, primary.rank >= .feast {
            return primary.title
        }

        let weekdayName = calendar.weekdaySymbols[
            calendar.component(.weekday, from: day) - 1
        ]
        let isSunday = calendar.component(.weekday, from: day) == 1

        if let primary, primary.rank >= .memorial, !isSunday {
            return primary.title
        }

        guard let week else {
            return isSunday ? "Sunday" : weekdayName
        }

        let ordinal = Self.ordinal(week)
        switch season {
        case .ordinaryTime:
            return isSunday
                ? "\(ordinal) Sunday in Ordinary Time"
                : "\(weekdayName) of the \(ordinal) Week in Ordinary Time"
        case .advent:
            return isSunday
                ? "\(ordinal) Sunday of Advent"
                : "\(weekdayName) of the \(ordinal) Week of Advent"
        case .lent:
            // The sixth week of Lent is Holy Week.
            if week == 6 {
                return isSunday ? "Palm Sunday of the Passion of the Lord" : "\(weekdayName) of Holy Week"
            }
            return isSunday
                ? "\(ordinal) Sunday of Lent"
                : "\(weekdayName) of the \(ordinal) Week of Lent"
        case .easter:
            return isSunday
                ? "\(ordinal) Sunday of Easter"
                : "\(weekdayName) of the \(ordinal) Week of Easter"
        case .christmas:
            return isSunday ? "Sunday of the Christmas Season" : "\(weekdayName) of Christmas Time"
        case .paschalTriduum:
            return weekdayName
        }
    }

    static func ordinal(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .ordinal
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}

// MARK: - Calendar helpers

nonisolated extension Calendar {
    /// The calendar used for all liturgical reckoning.
    ///
    /// Gregorian and explicitly rooted in the device's current time zone, because a
    /// liturgical day is a local day. Reckoning in UTC would put the feast on the
    /// wrong date for much of the world.
    static var liturgical: Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .current
        // Without a locale, month and weekday names fall back to "M01",
        // "M02"… — the reader's own language gives "January", "February".
        calendar.locale = .autoupdatingCurrent
        return calendar
    }

    enum LiturgicalWeekday: Int {
        case sunday = 1
        case monday = 2
        case tuesday = 3
        case wednesday = 4
        case thursday = 5
        case friday = 6
        case saturday = 7
    }

    /// The next given weekday on or after a date.
    func nextOrSame(weekday: LiturgicalWeekday, onOrAfter date: Date) -> Date? {
        let start = startOfDay(for: date)
        let current = component(.weekday, from: start)
        let delta = (weekday.rawValue - current + 7) % 7
        return self.date(byAdding: .day, value: delta, to: start)
    }

    /// The given weekday on or before a date.
    func previousOrSame(weekday: LiturgicalWeekday, onOrBefore date: Date) -> Date? {
        let start = startOfDay(for: date)
        let current = component(.weekday, from: start)
        let delta = (current - weekday.rawValue + 7) % 7
        return self.date(byAdding: .day, value: -delta, to: start)
    }
}
