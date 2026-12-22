//
//  Practice.swift
//  Andemos
//
//  Domain model for personal practice. See CatholicProductCharter.md.
//

import Foundation

/// The categories a user-chosen practice can belong to.
///
/// There is deliberately no `sacrament` case. Sacramental life is a separate
/// feature area, not a habit category (Charter, Principle 2).
///
/// Raw values are persistence identifiers and must never change. Display text is
/// kept separate so it can be localized without migrating stored data.
nonisolated enum PracticeCategory: String, CaseIterable, Identifiable, Codable, Sendable {
    case prayer
    case scripture
    case charity
    case service
    case temperance
    case learning
    /// For a practice that fits none of the others — family time, rest, a
    /// fast from the phone. Readers should never have to force one in.
    case other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .prayer: String(localized: "Prayer")
        case .scripture: String(localized: "Scripture")
        case .charity: String(localized: "Charity")
        case .service: String(localized: "Service")
        case .temperance: String(localized: "Self-control")
        case .learning: String(localized: "Learning")
        case .other: String(localized: "Something else")
        }
    }

    var symbolName: String {
        switch self {
        case .prayer: "hands.and.sparkles"
        case .scripture: "text.book.closed"
        case .charity: "heart"
        case .service: "person.2"
        case .temperance: "leaf"
        case .learning: "book.closed"
        case .other: "sparkles"
        }
    }

    /// A placeholder for the title field, so the reader sees what fits.
    var titleExample: String {
        switch self {
        case .prayer: String(localized: "e.g. Morning offering")
        case .scripture: String(localized: "e.g. Read the day’s Gospel")
        case .charity: String(localized: "e.g. Call someone who is lonely")
        case .service: String(localized: "e.g. Help at the food pantry")
        case .temperance: String(localized: "e.g. No phone at dinner")
        case .learning: String(localized: "e.g. Read a page of the Catechism")
        case .other: String(localized: "e.g. Family walk after Mass")
        }
    }
}

/// The seven sacraments of the Catholic Church (CCC 1210–1666).
///
/// This type exists so that sacramental events can be *classified and refused* by
/// the points policy. It is not a progress checklist.
nonisolated enum Sacrament: String, CaseIterable, Identifiable, Codable, Sendable {
    case baptism
    case confirmation
    case eucharist
    case penance
    case anointingOfTheSick
    case holyOrders
    case matrimony

    var id: String { rawValue }

    var title: String {
        switch self {
        case .baptism: String(localized: "Baptism")
        case .confirmation: String(localized: "Confirmation")
        case .eucharist: String(localized: "Eucharist")
        case .penance: String(localized: "Penance and Reconciliation")
        case .anointingOfTheSick: String(localized: "Anointing of the Sick")
        case .holyOrders: String(localized: "Holy Orders")
        case .matrimony: String(localized: "Matrimony")
        }
    }
}

/// A user-selected practice definition — one line of a personal rule of life.
nonisolated struct Habit: Identifiable, Equatable, Sendable {
    let id: UUID
    var title: String
    var detail: String
    var category: PracticeCategory
    /// Position within the user's rule of life. Stable across launches.
    var sortIndex: Int

    init(
        id: UUID = UUID(),
        title: String,
        detail: String,
        category: PracticeCategory,
        sortIndex: Int = 0
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.category = category
        self.sortIndex = sortIndex
    }
}

/// A single recorded practice event.
///
/// `dayKey` is the local calendar day the practice is credited to, encoded as
/// `yyyyMMdd`. Recording is idempotent per `(habitID, dayKey)` so that a repeated
/// tap or a retried network request cannot produce two distinct events.
nonisolated struct PracticeRecord: Identifiable, Equatable, Sendable {
    let id: UUID
    let habitID: UUID
    let dayKey: Int
    let recordedAt: Date
    let category: PracticeCategory

    init(
        id: UUID = UUID(),
        habitID: UUID,
        dayKey: Int,
        recordedAt: Date,
        category: PracticeCategory
    ) {
        self.id = id
        self.habitID = habitID
        self.dayKey = dayKey
        self.recordedAt = recordedAt
        self.category = category
    }
}

/// Converts between dates and the `yyyyMMdd` day key used to credit practices.
///
/// A practice belongs to the day the user experienced, so the key is derived in an
/// explicit calendar rather than from UTC.
nonisolated enum PracticeDay {
    static func key(for date: Date, in calendar: Calendar = .current) -> Int {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        guard let year = parts.year, let month = parts.month, let day = parts.day else {
            return 0
        }
        return year * 10_000 + month * 100 + day
    }

    /// The start of the day a key refers to, if the key is well formed.
    static func startOfDay(forKey key: Int, in calendar: Calendar = .current) -> Date? {
        let year = key / 10_000
        let month = (key / 100) % 100
        let day = key % 100
        guard (1...12).contains(month), (1...31).contains(day) else { return nil }
        return calendar.date(from: DateComponents(year: year, month: month, day: day))
    }
}

/// A pairing of a practice with its state for one particular day, for display.
nonisolated struct DailyPractice: Identifiable, Equatable, Sendable {
    let habit: Habit
    let record: PracticeRecord?

    var id: UUID { habit.id }
    var isCompleted: Bool { record != nil }
}

/// A private reflection, as shown in the journal.
nonisolated struct Reflection: Identifiable, Equatable, Sendable {
    let id: UUID
    let dayKey: Int
    let createdAt: Date
    let body: String
}

/// A private prayer intention.
nonisolated struct PrayerIntention: Identifiable, Equatable, Sendable {
    let id: UUID
    let text: String
    let createdAt: Date
    /// Set when the user marks the intention as answered, to give thanks.
    let answeredAt: Date?

    var isAnswered: Bool { answeredAt != nil }
}

/// How many practices were recorded on one day, for the history strip.
nonisolated struct PracticeDaySummary: Identifiable, Equatable, Sendable {
    let date: Date
    let recordedCount: Int
    let practiceCount: Int

    var id: Date { date }

    /// Clamped, so archiving a practice later cannot draw a bar above full.
    var fraction: Double {
        guard practiceCount > 0 else { return 0 }
        return min(1, Double(recordedCount) / Double(practiceCount))
    }
}
