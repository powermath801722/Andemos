//
//  FastingRules.swift
//  Andemos
//
//  Fasting and abstinence as the Church asks it, day by day: the universal
//  law (canons 1249–1253, CCC 2043), and the norms of a bishops' conference
//  only where Andemos has checked them against what the conference publishes —
//  the United States (USCCB), Canada (CCCB), and England and Wales (CBCEW).
//  Everywhere else Andemos shows the universal law and says the conference may
//  add details.
//
//  Andemos states the discipline and then gets out of the way. It never keeps a
//  record of who fasted, never counts, and never tells a particular person
//  they must fast: illness, pregnancy, age, and a pastor's dispensation all
//  excuse, and are said plainly (Charter, Principle 1).
//

import Foundation

// MARK: - Age

/// The reader's age, by the bands the law uses, if they choose to say it.
/// Kept on this device only; never required.
nonisolated enum PenanceAge: String, CaseIterable, Identifiable, Codable, Sendable {
    case unspecified
    case under14
    case fourteenToSeventeen
    case eighteenToFiftyEight
    case fiftyNineOrOlder

    var id: String { rawValue }

    /// The band for an age in completed years. Abstinence binds from the
    /// fourteenth birthday; fasting from the eighteenth until the beginning
    /// of the sixtieth year — the fifty-ninth birthday (canon 1252).
    init(age: Int) {
        switch age {
        case ..<14: self = .under14
        case 14..<18: self = .fourteenToSeventeen
        case 18..<59: self = .eighteenToFiftyEight
        default: self = .fiftyNineOrOlder
        }
    }

    var title: String {
        switch self {
        case .unspecified: String(localized: "Rather not say")
        case .under14: String(localized: "Under 14")
        case .fourteenToSeventeen: String(localized: "14 to 17")
        case .eighteenToFiftyEight: String(localized: "18 to 58")
        case .fiftyNineOrOlder: String(localized: "59 or older")
        }
    }

    /// Whether the law of abstinence binds; nil when the reader hasn't said.
    var abstains: Bool? {
        switch self {
        case .unspecified: nil
        case .under14: false
        default: true
        }
    }

    /// Whether the law of fasting binds; nil when the reader hasn't said.
    var fasts: Bool? {
        switch self {
        case .unspecified: nil
        case .eighteenToFiftyEight: true
        default: false
        }
    }
}

// MARK: - Conference

/// Whose norms apply: a bishops' conference Andemos has checked, or the
/// universal law alone.
nonisolated enum PenanceConference: String, CaseIterable, Identifiable, Sendable {
    case unitedStates
    case canada
    case englandAndWales
    case universal

    var id: String { rawValue }

    /// The conference for one of Andemos's national calendars.
    static func forCalendar(id: String) -> PenanceConference {
        switch id {
        case NationalCalendar.unitedStates.id: .unitedStates
        case "CA": .canada
        case "GB-ENG", "GB-WLS": .englandAndWales
        default: .universal
        }
    }

    var name: String {
        switch self {
        case .unitedStates: String(localized: "United States Conference of Catholic Bishops")
        case .canada: String(localized: "Canadian Conference of Catholic Bishops")
        case .englandAndWales: String(localized: "Catholic Bishops’ Conference of England and Wales")
        case .universal: String(localized: "The universal law of the Church")
        }
    }

    /// Whether Andemos has checked this conference's own published norms.
    var isCheckedAgainstConference: Bool { self != .universal }

    /// The conference's own page, where the reader can read the norms.
    var source: (title: String, url: URL)? {
        switch self {
        case .unitedStates:
            ("USCCB · Fast and abstinence", URL(string: "https://www.usccb.org/prayer-and-worship/liturgical-year-and-calendar/lent/catholic-information-on-lenten-fast-and-abstinence")!)
        case .canada:
            ("CCCB · Keeping Friday", URL(string: "https://www.cccb.ca/document/keeping-friday/")!)
        case .englandAndWales:
            ("CBCEW · Friday penance", URL(string: "https://www.cbcew.org.uk/friday-penance/")!)
        case .universal:
            ("Code of Canon Law · canons 1249–1253", URL(string: "https://www.vatican.va/archive/cod-iuris-canonici/eng/documents/cic_lib4-cann1244-1253_en.html")!)
        }
    }

    /// A second source, where the conference has one.
    var secondarySource: (title: String, url: URL)? {
        switch self {
        case .unitedStates:
            ("USCCB · Pastoral Statement on Penance and Abstinence (1966)", URL(string: "https://www.usccb.org/prayer-and-worship/liturgical-year-and-calendar/lent/us-bishops-pastoral-statement-on-penance-and-abstinence")!)
        default:
            nil
        }
    }

    /// The norms, in a few plain lines.
    var rules: [String] {
        let solemnity = String(localized: "When a solemnity falls on a Friday, that Friday’s penance is lifted (canon 1251).")
        switch self {
        case .unitedStates:
            return [
                String(localized: "Ash Wednesday and Good Friday are days of fasting and abstinence."),
                String(localized: "The Fridays of Lent are days of abstinence from meat."),
                String(localized: "Every other Friday is a day of penance. Abstaining from meat comes first, but you may choose another penance, such as prayer or a work of mercy."),
                String(localized: "Abstinence binds from age 14. Fasting binds from age 18 until age 59."),
                String(localized: "On a fast day, eat one full meal, and two smaller meals that together aren’t equal to a full meal."),
                solemnity
            ]
        case .canada:
            return [
                String(localized: "Ash Wednesday and Good Friday are days of fasting and abstinence."),
                String(localized: "Every Friday is a day of abstinence from meat, or of a special act of charity or piety in its place."),
                String(localized: "Ash Wednesday and the weekdays of Lent are days of special penance."),
                String(localized: "Abstinence binds from age 14. Fasting binds from age 18 until age 59."),
                solemnity
            ]
        case .englandAndWales:
            return [
                String(localized: "Ash Wednesday and Good Friday are days of fasting and abstinence."),
                String(localized: "Every Friday of the year is a day of abstinence from meat. If you don’t eat meat, give up another food you usually eat."),
                String(localized: "Abstinence binds from age 14. Fasting binds from age 18 until age 59."),
                solemnity
            ]
        case .universal:
            return [
                String(localized: "Every Friday, and the season of Lent, are days of penance (canon 1250)."),
                String(localized: "Ash Wednesday and Good Friday are days of fasting and abstinence (canon 1251)."),
                String(localized: "Fridays are days of abstinence from meat, or from another food as your bishops’ conference decides (canon 1251)."),
                String(localized: "Abstinence binds from age 14. Fasting binds from age 18 until the beginning of the sixtieth year (canon 1252)."),
                String(localized: "Your bishops’ conference may set other penances in their place, especially works of charity and prayer (canon 1253)."),
                solemnity
            ]
        }
    }
}

// MARK: - The day

/// What the Church asks on a day, for those the law binds.
nonisolated enum PenanceObligation: String, Equatable, Sendable {
    case none
    /// Ash Wednesday and Good Friday.
    case fastAndAbstinence
    /// Abstinence from meat, with no other penance in its place.
    case abstinence
    /// Abstinence, or another penance the conference allows in its place.
    case abstinenceOrOtherPenance
    /// A Friday of penance whose form the reader chooses (the United States
    /// outside Lent).
    case penanceOfYourChoice
}

nonisolated struct PenanceDay: Identifiable, Equatable, Sendable {
    enum Occasion: String, Equatable, Sendable {
        case ashWednesday, goodFriday, holySaturday, fridayOfLent, weekdayOfLent, friday, ordinary
    }

    let date: Date
    let occasion: Occasion
    let obligation: PenanceObligation
    let conference: PenanceConference
    /// The solemnity that lifts a Friday's penance, if one falls today.
    let liftingSolemnity: String?

    var id: Date { date }

    /// Whether there is anything to say about the day at all.
    var isNotable: Bool {
        obligation != .none || liftingSolemnity != nil || occasion == .holySaturday
    }

    /// A short title, e.g. "Fasting and abstinence".
    var title: String? {
        if liftingSolemnity != nil { return String(localized: "No Friday penance: a solemnity") }
        switch obligation {
        case .fastAndAbstinence: return String(localized: "Fasting and abstinence")
        case .abstinence: return String(localized: "Abstinence from meat")
        case .abstinenceOrOtherPenance: return String(localized: "Abstinence, or another penance")
        case .penanceOfYourChoice: return String(localized: "A Friday of penance")
        case .none:
            return occasion == .holySaturday ? String(localized: "The paschal fast, if you can") : nil
        }
    }

    /// The headline for today, e.g. "Today is a day of abstinence".
    var todayHeadline: String? {
        if let liftingSolemnity {
            return String(localized: "No Friday penance today: it’s \(liftingSolemnity)")
        }
        switch obligation {
        case .fastAndAbstinence: return String(localized: "Today is a day of fasting and abstinence")
        case .abstinence: return String(localized: "Today is a day of abstinence")
        case .abstinenceOrOtherPenance: return String(localized: "Today is a day of abstinence or another penance")
        case .penanceOfYourChoice: return String(localized: "Today is a Friday of penance")
        case .none:
            return occasion == .holySaturday ? String(localized: "Today the paschal fast is encouraged") : nil
        }
    }

    /// What it asks, in a line or two.
    var detail: String? {
        if liftingSolemnity != nil {
            return String(localized: "A great feast lifts the Friday penance (canon 1251). Rejoice.")
        }
        switch obligation {
        case .none:
            return occasion == .holySaturday
                ? String(localized: "Not required. The Church encourages keeping Good Friday’s fast until the Easter Vigil where you can (Sacrosanctum Concilium 110).")
                : nil
        case .fastAndAbstinence:
            return String(localized: "No meat. One full meal, and two smaller meals that together aren’t equal to it.")
        case .abstinence:
            return conference == .englandAndWales
                ? String(localized: "No meat. If you don’t eat meat, give up another food you usually eat.")
                : String(localized: "No meat today.")
        case .abstinenceOrOtherPenance:
            return conference == .canada
                ? String(localized: "No meat, or a special act of charity or piety in its place.")
                : String(localized: "No meat, or another penance your bishops’ conference allows. Your bishops’ conference may add details — ask your parish.")
        case .penanceOfYourChoice:
            return String(localized: "Some penance of your choice. Abstaining from meat comes first; prayer or a work of mercy also keep the day.")
        }
    }

    /// What the day asks of someone of a given age, or nil when the reader
    /// hasn't said, or there's nothing to ask.
    func personalNote(for age: PenanceAge) -> String? {
        guard liftingSolemnity == nil, obligation != .none,
              let abstains = age.abstains, let fasts = age.fasts else { return nil }
        if !abstains {
            return String(localized: "You aren’t bound yet. A small sacrifice offered with love is a good way to share in the day.")
        }
        switch obligation {
        case .fastAndAbstinence:
            if fasts { return String(localized: "For you: fasting and abstinence.") }
            return age == .fiftyNineOrOlder
                ? String(localized: "For you: abstinence. You’re past the age of fasting, though you may still offer a small one.")
                : String(localized: "For you: abstinence. Fasting begins at 18.")
        case .abstinence, .abstinenceOrOtherPenance:
            return String(localized: "For you: abstinence, from age 14.")
        case .penanceOfYourChoice:
            return String(localized: "For you: a penance of your choice.")
        case .none:
            return nil
        }
    }
}

// MARK: - The rules

nonisolated enum FastingRules {

    /// What the Church asks on a date under a conference's norms.
    ///
    /// - Parameter liturgicalCalendar: the reader's calendar, used to find a
    ///   solemnity that falls on a Friday (canon 1251).
    static func day(
        for date: Date,
        conference: PenanceConference,
        liturgicalCalendar: LiturgicalCalendar = LiturgicalCalendar(),
        calendar: Calendar = .liturgical
    ) -> PenanceDay {
        let day = calendar.startOfDay(for: date)
        let isFriday = calendar.component(.weekday, from: day) == 6
        let occasion = occasion(of: day, calendar: calendar)

        func make(_ obligation: PenanceObligation, lifting: String? = nil) -> PenanceDay {
            PenanceDay(date: day, occasion: occasion, obligation: obligation, conference: conference, liftingSolemnity: lifting)
        }

        switch occasion {
        case .ashWednesday, .goodFriday:
            return make(.fastAndAbstinence)
        case .holySaturday, .weekdayOfLent, .ordinary:
            return make(.none)
        case .fridayOfLent, .friday:
            guard isFriday else { return make(.none) }
            // A solemnity on a Friday lifts the Friday penance (canon 1251).
            if let liturgical = liturgicalCalendar.day(for: day), liturgical.rank == .solemnity {
                return make(.none, lifting: liturgical.primaryCelebration?.title ?? liturgical.title)
            }
            switch (conference, occasion) {
            case (.unitedStates, .fridayOfLent): return make(.abstinence)
            case (.unitedStates, _): return make(.penanceOfYourChoice)
            case (.englandAndWales, _): return make(.abstinence)
            case (.canada, _), (.universal, _): return make(.abstinenceOrOtherPenance)
            }
        }
    }

    /// Which kind of day a date is in the penitential year.
    static func occasion(of date: Date, calendar: Calendar = .liturgical) -> PenanceDay.Occasion {
        let day = calendar.startOfDay(for: date)
        let isFriday = calendar.component(.weekday, from: day) == 6
        guard let year = LiturgicalYear(civilYear: calendar.component(.year, from: day), calendar: calendar) else {
            return isFriday ? .friday : .ordinary
        }
        if calendar.isDate(day, inSameDayAs: year.ashWednesday) { return .ashWednesday }
        if calendar.isDate(day, inSameDayAs: year.goodFriday) { return .goodFriday }
        if calendar.isDate(day, inSameDayAs: year.holySaturday) { return .holySaturday }
        // Lent runs from Ash Wednesday until the Mass of the Lord's Supper.
        if day > year.ashWednesday, day < year.holyThursday {
            return isFriday ? .fridayOfLent : .weekdayOfLent
        }
        return isFriday ? .friday : .ordinary
    }

    /// The days ahead that ask something, or that a solemnity frees, starting
    /// with `start`.
    static func upcoming(
        from start: Date,
        days: Int,
        conference: PenanceConference,
        liturgicalCalendar: LiturgicalCalendar = LiturgicalCalendar(),
        calendar: Calendar = .liturgical
    ) -> [PenanceDay] {
        let first = calendar.startOfDay(for: start)
        return (0..<max(days, 0)).compactMap { offset in
            calendar.date(byAdding: .day, value: offset, to: first)
        }
        .map { day(for: $0, conference: conference, liturgicalCalendar: liturgicalCalendar, calendar: calendar) }
        .filter(\.isNotable)
    }

    // MARK: Always

    /// Who is excused, said gently. Shared by every conference.
    static var exemptions: [String] {
        [
            String(localized: "If you are ill — including a long-term illness such as diabetes — you aren’t bound."),
            String(localized: "If you are pregnant or nursing, you aren’t bound."),
            String(localized: "Abstinence begins at 14. Fasting is from 18 until age 59."),
            String(localized: "Heavy manual work can excuse you from fasting. Ask your pastor."),
            String(localized: "For a good reason, your pastor can excuse you or change the penance to another good work (canon 1245)."),
            String(localized: "Eastern Catholics keep the law of their own Church.")
        ]
    }

    /// The fast before Holy Communion (canon 919).
    static var eucharisticFast: [String] {
        [
            String(localized: "For at least one hour before Holy Communion, take no food or drink. Water and medicine are always fine."),
            String(localized: "The elderly, the sick, and those who care for them may receive even if they ate within the hour.")
        ]
    }

    static let eucharisticFastCitation = "CIC c. 919"
    static let citation = "CIC cc. 1249–1253 · CCC 2043"
}
