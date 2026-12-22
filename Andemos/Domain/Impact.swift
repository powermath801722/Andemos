//
//  Impact.swift
//  Andemos
//
//  "Your Impact": what you chose to practice and support over a period.
//
//  Not a leaderboard and not a score. Nothing here is compared with anyone,
//  ranked, or weighted by spiritual value. Gifts and service are what the
//  reader recorded privately — Andemos moves no money and verifies nothing — and
//  Virtue Points appear only for readers who turned them on (Charter, Principle 1).
//

import Foundation

// MARK: - Contributions the reader records

/// Something done for others that the reader chose to note.
nonisolated enum ContributionKind: String, CaseIterable, Identifiable, Codable, Sendable {
    /// Time given in service, recorded in minutes.
    case service
    /// Money given, recorded in minor units.
    case gift
    /// A work of mercy, recorded once.
    case workOfMercy

    var id: String { rawValue }

    var title: String {
        switch self {
        case .service: String(localized: "Time in service")
        case .gift: String(localized: "A gift")
        case .workOfMercy: String(localized: "A work of mercy")
        }
    }

    var symbolName: String {
        switch self {
        case .service: "clock"
        case .gift: "gift"
        case .workOfMercy: "heart"
        }
    }
}

nonisolated struct Contribution: Identifiable, Equatable, Sendable {
    let id: UUID
    let kind: ContributionKind
    /// Minutes for service, minor units for a gift, 1 for a work of mercy.
    let quantity: Int
    let currencyCode: String?
    let note: String
    let date: Date
}

// MARK: - Formation sessions

/// A completed act of prayer or study the app can recognize on its own.
nonisolated enum FormationSessionKind: String, CaseIterable, Codable, Sendable {
    case rosary
    case guidedPrayer
    case scriptureReading
    case saintReflection
    case studyCards

    var title: String {
        switch self {
        case .rosary: String(localized: "Rosary prayed")
        case .guidedPrayer: String(localized: "Guided prayer")
        case .scriptureReading: String(localized: "Scripture read")
        case .saintReflection: String(localized: "Saint reflection")
        case .studyCards: String(localized: "Study session")
        }
    }

    var symbolName: String {
        switch self {
        case .rosary: "circle.dotted"
        case .guidedPrayer: "moon.stars"
        case .scriptureReading: "text.book.closed"
        case .saintReflection: "person.crop.circle"
        case .studyCards: "rectangle.on.rectangle"
        }
    }
}

nonisolated struct FormationSession: Identifiable, Equatable, Sendable {
    let id: UUID
    let kind: FormationSessionKind
    let title: String
    let completedAt: Date
}

// MARK: - Counted figures

/// A count shown large above its noun, as on the Impact tiles.
///
/// The phrase comes from one plural-aware localized string ("3 practices"),
/// so the noun agrees with the count in every language; the number is then
/// lifted out so it can be styled on its own line.
nonisolated struct CountedFigure: Equatable, Sendable {
    let number: String
    let label: String

    init(count: Int, phrase: String) {
        let candidates = [String(count), count.formatted()]
        if let range = candidates.lazy.compactMap({ phrase.range(of: $0) }).first {
            number = String(phrase[range])
            label = phrase.replacingCharacters(in: range, with: "").trimmingCharacters(in: .whitespaces)
        } else {
            number = count.formatted()
            label = phrase
        }
    }
}

// MARK: - Periods

nonisolated enum ImpactPeriod: String, CaseIterable, Identifiable, Sendable {
    case week
    case month
    case season
    case year

    var id: String { rawValue }

    var title: String {
        switch self {
        case .week: String(localized: "This week")
        case .month: String(localized: "This month")
        case .season: String(localized: "This season")
        case .year: String(localized: "This year")
        }
    }

    var shortTitle: String {
        switch self {
        case .week: String(localized: "Week")
        case .month: String(localized: "Month")
        case .season: String(localized: "Season")
        case .year: String(localized: "Year")
        }
    }

    /// Shown when the ledger is empty for this period.
    var nothingRecorded: String {
        switch self {
        case .week: String(localized: "Nothing recorded this week.", comment: "Impact ledger, empty for the current week.")
        case .month: String(localized: "Nothing recorded this month.", comment: "Impact ledger, empty for the current month.")
        case .season: String(localized: "Nothing recorded this season.", comment: "Impact ledger, empty for the current liturgical season.")
        case .year: String(localized: "Nothing recorded this year.", comment: "Impact ledger, empty for the current year.")
        }
    }

    /// The interval this period covers, ending at `date`'s day.
    ///
    /// "Season" is the current liturgical season, found by walking back to the
    /// first day that belongs to it.
    func interval(
        endingAt date: Date,
        calendar: Calendar = .current,
        liturgical: LiturgicalCalendar = LiturgicalCalendar()
    ) -> DateInterval {
        let today = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: today) ?? date

        let start: Date
        switch self {
        case .week:
            start = calendar.dateInterval(of: .weekOfYear, for: today)?.start ?? today
        case .month:
            start = calendar.dateInterval(of: .month, for: today)?.start ?? today
        case .year:
            start = calendar.dateInterval(of: .year, for: today)?.start ?? today
        case .season:
            guard let season = liturgical.day(for: today)?.season else { start = today; break }
            var cursor = today
            // Ordinary Time after Pentecost is the longest stretch, about 34 weeks.
            for _ in 0..<250 {
                guard let previous = calendar.date(byAdding: .day, value: -1, to: cursor),
                      liturgical.day(for: previous)?.season == season
                else { break }
                cursor = previous
            }
            start = cursor
        }
        return DateInterval(start: start, end: max(end, start))
    }
}

// MARK: - The summary

nonisolated struct ImpactSummary: Equatable, Sendable {
    let period: ImpactPeriod
    let interval: DateInterval

    let practicesRecorded: Int
    let activeDays: Int
    let byCategory: [PracticeCategory: Int]
    let formationSessions: [FormationSession]
    let reflectionsWritten: Int
    let intentionsAdded: Int
    let intentionsAnswered: Int
    let openIntentions: Int
    let contributions: [Contribution]

    /// Nil unless the reader has turned Virtue Points on.
    let virtuePoints: Int?

    var serviceMinutes: Int {
        contributions.filter { $0.kind == .service }.reduce(0) { $0 + $1.quantity }
    }

    var worksOfMercy: Int {
        contributions.count(where: { $0.kind == .workOfMercy })
    }

    /// Gifts in the most common currency recorded. Mixed currencies are not summed.
    var giftTotal: (cents: Int64, currencyCode: String)? {
        let gifts = contributions.filter { $0.kind == .gift }
        guard !gifts.isEmpty else { return nil }
        let code = Dictionary(grouping: gifts) { $0.currencyCode ?? "USD" }
            .max { $0.value.count < $1.value.count }?.key ?? "USD"
        let cents = gifts.filter { ($0.currencyCode ?? "USD") == code }.reduce(Int64(0)) { $0 + Int64($1.quantity) }
        return (cents, code)
    }

    var giftCount: Int { contributions.count(where: { $0.kind == .gift }) }

    var dayCount: Int {
        max(1, Calendar.current.dateComponents([.day], from: interval.start, to: interval.end).day ?? 1)
    }

    var isEmpty: Bool {
        practicesRecorded == 0 && formationSessions.isEmpty && contributions.isEmpty
            && reflectionsWritten == 0 && intentionsAdded == 0
    }

    /// The illustration's personal lens for this period.
    var participation: ParishParticipation {
        ParishParticipation(
            practicesRecorded: practicesRecorded,
            serviceMinutes: serviceMinutes,
            giftsRecorded: giftCount,
            worksOfMercy: worksOfMercy,
            formationSessions: formationSessions.count,
            openIntentions: openIntentions
        )
    }

    static let disclosure = """
        This isn’t a score — just a picture of what you chose. Only you can see it.
        """

    static let scripture = ScripturePassage(
        reference: "Matthew 6:3–4",
        title: "In secret",
        note: "When you give alms, do not let your left hand know what your right is doing… and your Father who sees in secret will repay you."
    )
}

/// What the "Your participation" lens draws on the parish illustration.
///
/// Every element is capped and none of them unlock anything: the picture is a
/// way to see your period, not a building you are levelling up.
nonisolated struct ParishParticipation: Equatable, Sendable {
    var practicesRecorded: Int = 0
    var serviceMinutes: Int = 0
    var giftsRecorded: Int = 0
    var worksOfMercy: Int = 0
    var formationSessions: Int = 0
    var openIntentions: Int = 0

    static let none = ParishParticipation()

    /// Church windows: one for every five practices, up to three.
    var litChurchWindows: Int { min(3, practicesRecorded / 5 + (practicesRecorded > 0 ? 1 : 0)) }
    /// Hall windows: one for every hour of service, up to three.
    var litHallWindows: Int { min(3, (serviceMinutes + 59) / 60) }
    var formationLit: Bool { formationSessions > 0 }
    var pantryBaskets: Int { min(3, giftsRecorded) }
    var courtyardFigures: Int { min(5, worksOfMercy) }
    var votiveCandles: Int { min(7, openIntentions) }

    var accessibilityDescription: String {
        var parts = ["Your participation this period, drawn on the parish."]
        if practicesRecorded > 0 { parts.append("\(litChurchWindows) church windows lit for \(practicesRecorded) practices.") }
        if serviceMinutes > 0 { parts.append("The hall is lit for time given in service.") }
        if formationLit { parts.append("The formation house is lit for prayer and study.") }
        if giftsRecorded > 0 { parts.append("Baskets by the pantry for gifts you recorded.") }
        if worksOfMercy > 0 { parts.append("\(courtyardFigures) figures in the courtyard for works of mercy.") }
        if openIntentions > 0 { parts.append("\(votiveCandles) votive candles for the intentions you carry.") }
        if parts.count == 1 { parts.append("Nothing recorded yet; the parish waits quietly.") }
        return parts.joined(separator: " ")
    }
}
