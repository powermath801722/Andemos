//
//  ParishHolyDays.swift
//  Andemos
//
//  Holy days of obligation: the universal list (canon 1246 §1) and the
//  conferences whose own norms Andemos has checked against an official source.
//
//  - United States: the USCCB's complementary norm to canon 1246 §2
//    (decree of 13 December 1991, confirmed by the Holy See in 1992). When
//    1 January, 15 August, or 1 November falls on a Saturday or a Monday,
//    the precept to attend Mass is abrogated. The Immaculate Conception and
//    Christmas always oblige. The Ascension obliges only where a province
//    keeps it on Thursday; elsewhere it is kept on the Seventh Sunday of
//    Easter (decree of 1999).
//  - Canada: the CCCB keeps two holy days besides Sundays — Mary, the Holy
//    Mother of God (1 January) and Christmas (25 December).
//
//  Any other conference is shown the universal list, with a note that the
//  conference may have moved or dispensed some of these days.
//
//  Charter: nothing here records whether anyone went to Mass. It is a
//  calendar, nothing more.
//

import Foundation

/// One holy day of obligation in a given year.
nonisolated struct HolyDayOfObligation: Identifiable, Hashable, Sendable {
    enum Kind: String, CaseIterable, Sendable {
        case maryMotherOfGod
        case epiphany
        case joseph
        case ascension
        case corpusChristi
        case peterAndPaul
        case assumption
        case allSaints
        case immaculateConception
        case christmas

        var title: String {
            switch self {
            case .maryMotherOfGod: String(localized: "Mary, the Holy Mother of God")
            case .epiphany: String(localized: "The Epiphany of the Lord")
            case .joseph: String(localized: "Saint Joseph")
            case .ascension: String(localized: "The Ascension of the Lord")
            case .corpusChristi: String(localized: "The Body and Blood of Christ")
            case .peterAndPaul: String(localized: "Saints Peter and Paul")
            case .assumption: String(localized: "The Assumption of Mary")
            case .allSaints: String(localized: "All Saints")
            case .immaculateConception: String(localized: "The Immaculate Conception")
            case .christmas: String(localized: "Christmas")
            }
        }

        var symbolName: String {
            switch self {
            case .maryMotherOfGod, .assumption, .immaculateConception: "sparkle"
            case .epiphany: "star"
            case .joseph: "hammer"
            case .ascension: "cloud.sun"
            case .corpusChristi: "circle.circle"
            case .peterAndPaul: "key"
            case .allSaints: "person.3"
            case .christmas: "star.circle"
            }
        }
    }

    /// Why a holy day does not oblige this year, or what is special about it.
    enum Note: String, Hashable, Sendable {
        /// 1 January, 15 August, or 1 November on a Saturday (United States).
        case abrogatedSaturday
        /// 1 January, 15 August, or 1 November on a Monday (United States).
        case abrogatedMonday
        /// The Immaculate Conception moved from a Sunday of Advent to Monday;
        /// the obligation does not move with it (United States).
        case transferredWithoutObligation
        /// The day falls on a Sunday, so the Sunday Mass keeps both.
        case onSunday
        /// Kept on a Sunday where the conference has moved it.
        case keptOnSunday

        var text: String {
            switch self {
            case .abrogatedSaturday:
                String(localized: "Not a day of obligation this year, because it falls on a Saturday. Mass is still celebrated, and all are welcome.")
            case .abrogatedMonday:
                String(localized: "Not a day of obligation this year, because it falls on a Monday. Mass is still celebrated, and all are welcome.")
            case .transferredWithoutObligation:
                String(localized: "Moved to Monday because December 8 is a Sunday of Advent. The obligation is kept by the Sunday Mass.")
            case .onSunday:
                String(localized: "Falls on a Sunday this year, so your Sunday Mass keeps it.")
            case .keptOnSunday:
                String(localized: "Kept on a Sunday where you are, so your Sunday Mass keeps it.")
            }
        }
    }

    let kind: Kind
    let date: Date
    let isObligatory: Bool
    let note: Note?

    var id: String { "\(kind.rawValue).\(Int(date.timeIntervalSinceReferenceDate))" }
}

/// Which rule a bishops' conference follows.
nonisolated enum HolyDayConference: Equatable, Sendable {
    /// The USCCB's norm. `ascensionOnThursday` is true in the provinces of
    /// Boston, Hartford, New York, Newark, Omaha, and Philadelphia.
    case unitedStates(ascensionOnThursday: Bool)
    case canada
    /// The universal list of canon 1246 §1, with the dates of this calendar.
    case universal(LiturgicalCalendarOptions)

    /// The rule for a national calendar. Andemos keeps only the conferences it
    /// has checked against an official source; every other shows the
    /// universal list with a note to ask the parish.
    static func forCalendar(_ calendar: NationalCalendar, options: LiturgicalCalendarOptions) -> HolyDayConference {
        switch calendar.id {
        case NationalCalendar.unitedStates.id:
            .unitedStates(ascensionOnThursday: !options.ascensionTransferredToSunday)
        case "CA":
            .canada
        default:
            .universal(options)
        }
    }

    /// Whether Andemos has the conference's own norm, not only the universal list.
    var isConferenceSpecific: Bool {
        if case .universal = self { return false }
        return true
    }
}

nonisolated enum HolyDaysOfObligation {

    /// The universal list (canon 1246 §1), in calendar order.
    static let universalList: [HolyDayOfObligation.Kind] = [
        .maryMotherOfGod, .epiphany, .joseph, .ascension, .corpusChristi,
        .peterAndPaul, .assumption, .allSaints, .immaculateConception, .christmas
    ]

    /// The holy days of one civil year, in date order. A United States holy
    /// day whose obligation is abrogated stays in the list, marked as such,
    /// so the reader isn't left wondering where it went.
    static func days(
        in year: Int,
        conference: HolyDayConference,
        calendar: Calendar = .liturgical
    ) -> [HolyDayOfObligation] {
        func date(_ month: Int, _ day: Int) -> Date? {
            calendar.date(from: DateComponents(year: year, month: month, day: day))
        }
        func weekday(_ date: Date) -> Int { calendar.component(.weekday, from: date) }
        func onSunday(_ date: Date) -> HolyDayOfObligation.Note? { weekday(date) == 1 ? .onSunday : nil }

        var result: [HolyDayOfObligation] = []

        switch conference {
        case .unitedStates(let ascensionOnThursday):
            // 1 January, 15 August, 1 November: abrogated on Saturday or Monday.
            for (kind, month, day) in [(HolyDayOfObligation.Kind.maryMotherOfGod, 1, 1), (.assumption, 8, 15), (.allSaints, 11, 1)] {
                guard let day = date(month, day) else { continue }
                switch weekday(day) {
                case 7: result.append(.init(kind: kind, date: day, isObligatory: false, note: .abrogatedSaturday))
                case 2: result.append(.init(kind: kind, date: day, isObligatory: false, note: .abrogatedMonday))
                default: result.append(.init(kind: kind, date: day, isObligatory: true, note: onSunday(day)))
                }
            }
            if ascensionOnThursday,
               let liturgical = LiturgicalYear(civilYear: year, options: .universal, calendar: calendar) {
                result.append(.init(kind: .ascension, date: liturgical.ascension, isObligatory: true, note: nil))
            }
            if let immaculate = date(12, 8) {
                if weekday(immaculate) == 1, let monday = calendar.date(byAdding: .day, value: 1, to: immaculate) {
                    result.append(.init(kind: .immaculateConception, date: monday, isObligatory: false, note: .transferredWithoutObligation))
                } else {
                    result.append(.init(kind: .immaculateConception, date: immaculate, isObligatory: true, note: nil))
                }
            }
            if let christmas = date(12, 25) {
                result.append(.init(kind: .christmas, date: christmas, isObligatory: true, note: onSunday(christmas)))
            }

        case .canada:
            for (kind, month, day) in [(HolyDayOfObligation.Kind.maryMotherOfGod, 1, 1), (.christmas, 12, 25)] {
                guard let day = date(month, day) else { continue }
                result.append(.init(kind: kind, date: day, isObligatory: true, note: onSunday(day)))
            }

        case .universal(let options):
            guard let liturgical = LiturgicalYear(civilYear: year, options: options, calendar: calendar) else { return [] }
            for kind in universalList {
                guard let (day, note) = universalDate(kind, year: year, liturgical: liturgical, options: options, calendar: calendar) else { continue }
                result.append(.init(kind: kind, date: day, isObligatory: true, note: note ?? onSunday(day)))
            }
        }

        return result.sorted { $0.date < $1.date }
    }

    /// The next holy days from a date (today included), across the turn of
    /// the year.
    static func upcoming(
        from start: Date,
        conference: HolyDayConference,
        count: Int,
        calendar: Calendar = .liturgical
    ) -> [HolyDayOfObligation] {
        let today = calendar.startOfDay(for: start)
        let year = calendar.component(.year, from: today)
        let days = (year...(year + 1)).flatMap { days(in: $0, conference: conference, calendar: calendar) }
        return Array(days.filter { $0.date >= today }.prefix(count))
    }

    /// A universal holy day's date under a calendar's options, and a note
    /// when the conference keeps it on a Sunday.
    private static func universalDate(
        _ kind: HolyDayOfObligation.Kind,
        year: Int,
        liturgical: LiturgicalYear,
        options: LiturgicalCalendarOptions,
        calendar: Calendar
    ) -> (Date, HolyDayOfObligation.Note?)? {
        func date(_ month: Int, _ day: Int) -> Date? {
            calendar.date(from: DateComponents(year: year, month: month, day: day))
        }
        switch kind {
        case .maryMotherOfGod: return date(1, 1).map { ($0, nil) }
        case .epiphany: return (liturgical.epiphany, options.epiphanyTransferredToSunday ? .keptOnSunday : nil)
        case .ascension: return (liturgical.ascension, options.ascensionTransferredToSunday ? .keptOnSunday : nil)
        case .corpusChristi: return (liturgical.corpusChristi, options.corpusChristiTransferredToSunday ? .keptOnSunday : nil)
        case .peterAndPaul: return date(6, 29).map { ($0, nil) }
        case .assumption: return date(8, 15).map { ($0, nil) }
        case .allSaints: return date(11, 1).map { ($0, nil) }
        case .christmas: return date(12, 25).map { ($0, nil) }
        case .immaculateConception:
            // A Sunday of Advent takes precedence; the solemnity moves to Monday.
            guard let day = date(12, 8) else { return nil }
            if calendar.component(.weekday, from: day) == 1 {
                return calendar.date(byAdding: .day, value: 1, to: day).map { ($0, nil) }
            }
            return (day, nil)
        case .joseph:
            // In Holy Week, the Saturday before Palm Sunday; on a Sunday of
            // Lent, the Monday after (CDW, 2008).
            guard let day = date(3, 19) else { return nil }
            if day >= liturgical.palmSunday && day <= liturgical.easter {
                return calendar.date(byAdding: .day, value: -1, to: liturgical.palmSunday).map { ($0, nil) }
            }
            if calendar.component(.weekday, from: day) == 1 {
                return calendar.date(byAdding: .day, value: 1, to: day).map { ($0, nil) }
            }
            return (day, nil)
        }
    }

    // MARK: Sources

    /// Where each rule comes from. Every address is https.
    static let sources: [ParishSourceLink] = [
        ParishSourceLink(
            title: "Code of Canon Law, canons 1244–1253",
            url: ParishSourceLink.url("https://www.vatican.va/archive/cod-iuris-canonici/eng/documents/cic_lib4-cann1244-1253_en.html")
        ),
        ParishSourceLink(
            title: "USCCB — complementary norm to canon 1246",
            url: ParishSourceLink.url("https://www.usccb.org/beliefs-and-teachings/what-we-believe/canon-law/complementary-norms/canon-1246")
        ),
        ParishSourceLink(
            title: "CCCB — Celebrating the season of Christmas",
            url: ParishSourceLink.url("https://www.cccb.ca/document/celebrating-the-season-of-christmas/")
        ),
        ParishSourceLink(
            title: "Catechism of the Catholic Church, 2180–2183",
            url: ParishSourceLink.url("https://www.vatican.va/archive/ENG0015/_INDEX.HTM")
        )
    ]
}

/// A reputable source Andemos cites for parish and giving content.
nonisolated struct ParishSourceLink: Hashable, Sendable {
    let title: String
    let url: URL

    /// Every literal is a well-formed https address; a malformed one is a
    /// programming error the tests catch.
    static func url(_ string: String) -> URL {
        URL(string: string) ?? URL(filePath: "/")
    }
}
