//
//  PracticeEngine.swift
//  Andemos
//
//  The persistent practice engine. Recording is idempotent per practice per day.
//

import Foundation
import SwiftData

nonisolated enum PracticeEngineError: Error, Equatable {
    case unknownHabit(UUID)
    case saveFailed(String)
}

/// Reads and writes the user's rule of life and their practice records.
///
/// Views call this type; they never touch `ModelContext` directly, and they never
/// compute Virtue Points themselves.
@Observable
final class PracticeEngine {
    /// Incremented on every successful write.
    ///
    /// SwiftData changes made through a `ModelContext` do not themselves
    /// invalidate a SwiftUI view — only `@Query` observes the store directly.
    /// Every read here touches `revision`, which registers the read with the
    /// Observation framework, so a later write re-renders whatever displayed it.
    private(set) var revision: Int = 0

    private let context: ModelContext
    private let calendar: Calendar

    init(context: ModelContext, calendar: Calendar = .current) {
        self.context = context
        self.calendar = calendar
    }

    // MARK: - Rule of life

    /// Installs a starting rule of life the first time the app runs.
    ///
    /// These are suggestions the user can edit or remove, not obligations.
    func seedDefaultRuleOfLifeIfEmpty() throws(PracticeEngineError) {
        let existing = try fetch(FetchDescriptor<StoredHabit>())
        guard existing.isEmpty else { return }

        let defaults: [(String, String, PracticeCategory)] = [
            ("Morning prayer", "A few quiet minutes", .prayer),
            ("Read Scripture", "Today's chosen passage", .scripture),
            ("Pray a decade of the Rosary", "At your own pace", .prayer),
            ("An act of charity", "One concrete act of love", .charity),
            ("Evening reflection", "Review the day in prayer", .prayer)
        ]

        for (index, entry) in defaults.enumerated() {
            context.insert(
                StoredHabit(
                    title: entry.0,
                    detail: entry.1,
                    category: entry.2,
                    sortIndex: index
                )
            )
        }
        try save()
    }

    /// The user's active practices, in their chosen order.
    ///
    /// A rule of life is a handful of rows, so this fetches them all and filters
    /// and sorts in Swift rather than pushing a predicate and a multi-key sort
    /// into the store. That keeps pending inserts visible and behaves predictably.
    func habits() throws(PracticeEngineError) -> [Habit] {
        var descriptor = FetchDescriptor<StoredHabit>()
        descriptor.includePendingChanges = true

        return try fetch(descriptor)
            .filter { !$0.isArchived }
            .sorted {
                $0.sortIndex == $1.sortIndex
                    ? $0.createdAt < $1.createdAt
                    : $0.sortIndex < $1.sortIndex
            }
            .map(\.asHabit)
    }

    func addHabit(
        title: String,
        detail: String,
        category: PracticeCategory
    ) throws(PracticeEngineError) {
        let count = try fetch(FetchDescriptor<StoredHabit>()).count
        context.insert(
            StoredHabit(
                title: title,
                detail: detail,
                category: category,
                sortIndex: count
            )
        )
        try save()
    }

    /// Archives rather than deletes, so past records keep their meaning.
    func archiveHabit(_ habitID: UUID) throws(PracticeEngineError) {
        guard let stored = try storedHabit(habitID) else {
            throw .unknownHabit(habitID)
        }
        stored.isArchived = true
        try save()
    }

    // MARK: - Daily state

    /// Every active practice paired with its record for the given day.
    func dailyPractices(on date: Date) throws(PracticeEngineError) -> [DailyPractice] {
        let dayKey = PracticeDay.key(for: date, in: calendar)
        let recordsByHabit = try records(forDayKey: dayKey)
            .reduce(into: [UUID: PracticeRecord]()) { result, entry in
                result[entry.habitID] = entry.asRecord
            }

        return try habits().map { habit in
            DailyPractice(habit: habit, record: recordsByHabit[habit.id])
        }
    }

    func completedCount(on date: Date) throws(PracticeEngineError) -> Int {
        try dailyPractices(on: date).count(where: \.isCompleted)
    }

    /// Virtue Points recorded on a day.
    ///
    /// Delegates every decision to `VirtuePointPolicy`, which is the only authority
    /// on eligibility (Charter, Principle 1).
    func virtuePoints(on date: Date) throws(PracticeEngineError) -> Int {
        let dayKey = PracticeDay.key(for: date, in: calendar)
        let kinds = try records(forDayKey: dayKey)
            .map { PracticeEventKind.chosenPractice($0.category) }
        return VirtuePointPolicy.points(for: kinds)
    }

    // MARK: - Recording

    /// Records a practice as completed for a day.
    ///
    /// Idempotent: calling this repeatedly for the same practice and day returns the
    /// record that already exists instead of inserting a second event. A double tap
    /// or a retried request therefore cannot inflate a count.
    @discardableResult
    func recordPractice(
        habitID: UUID,
        on date: Date
    ) throws(PracticeEngineError) -> PracticeRecord {
        guard let habit = try storedHabit(habitID) else {
            throw .unknownHabit(habitID)
        }

        let dayKey = PracticeDay.key(for: date, in: calendar)
        if let existing = try entry(habitID: habitID, dayKey: dayKey) {
            return existing.asRecord
        }

        let entry = StoredPracticeEntry(
            habitID: habitID,
            dayKey: dayKey,
            recordedAt: date,
            category: habit.category
        )
        context.insert(entry)
        try save()
        return entry.asRecord
    }

    /// Removes a day's record for a practice. Safe to call when nothing is recorded.
    func undoPractice(
        habitID: UUID,
        on date: Date
    ) throws(PracticeEngineError) {
        let dayKey = PracticeDay.key(for: date, in: calendar)
        guard let existing = try entry(habitID: habitID, dayKey: dayKey) else { return }
        context.delete(existing)
        try save()
    }

    /// Flips a practice between recorded and not recorded.
    @discardableResult
    func togglePractice(
        habitID: UUID,
        on date: Date
    ) throws(PracticeEngineError) -> Bool {
        let dayKey = PracticeDay.key(for: date, in: calendar)
        if try entry(habitID: habitID, dayKey: dayKey) != nil {
            try undoPractice(habitID: habitID, on: date)
            return false
        }
        try recordPractice(habitID: habitID, on: date)
        return true
    }

    // MARK: - Reflections

    /// Saves a private reflection. Never leaves the device's own store.
    func saveReflection(_ body: String, on date: Date) throws(PracticeEngineError) {
        let trimmed = body.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        context.insert(
            StoredReflection(
                dayKey: PracticeDay.key(for: date, in: calendar),
                createdAt: date,
                body: trimmed
            )
        )
        try save()
    }

    /// Every reflection, newest first.
    func reflections() throws(PracticeEngineError) -> [Reflection] {
        var descriptor = FetchDescriptor<StoredReflection>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        descriptor.includePendingChanges = true
        return try fetch(descriptor).map {
            Reflection(id: $0.reflectionID, dayKey: $0.dayKey, createdAt: $0.createdAt, body: $0.body)
        }
    }

    func deleteReflection(_ reflectionID: UUID) throws(PracticeEngineError) {
        var descriptor = FetchDescriptor<StoredReflection>(
            predicate: #Predicate { $0.reflectionID == reflectionID }
        )
        descriptor.includePendingChanges = true
        for row in try fetch(descriptor) { context.delete(row) }
        try save()
    }

    // MARK: - Intentions

    /// Open intentions first, newest first within each group.
    func intentions() throws(PracticeEngineError) -> [PrayerIntention] {
        var descriptor = FetchDescriptor<StoredIntention>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        descriptor.includePendingChanges = true
        let all = try fetch(descriptor).map {
            PrayerIntention(id: $0.intentionID, text: $0.text, createdAt: $0.createdAt, answeredAt: $0.answeredAt)
        }
        return all.filter { !$0.isAnswered } + all.filter(\.isAnswered)
    }

    func addIntention(_ text: String, at date: Date = AndemosClock.now) throws(PracticeEngineError) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        context.insert(StoredIntention(text: trimmed, createdAt: date))
        try save()
    }

    /// Marks an intention answered, or reopens it.
    func toggleAnswered(_ intentionID: UUID, at date: Date = AndemosClock.now) throws(PracticeEngineError) {
        guard let row = try storedIntention(intentionID) else { return }
        row.answeredAt = row.answeredAt == nil ? date : nil
        try save()
    }

    func deleteIntention(_ intentionID: UUID) throws(PracticeEngineError) {
        guard let row = try storedIntention(intentionID) else { return }
        context.delete(row)
        try save()
    }

    // MARK: - Formation sessions

    /// Notes that a prayer or study session was completed. At most one per kind
    /// and title per day, so revisiting a page does not inflate anything.
    func recordFormationSession(
        _ kind: FormationSessionKind,
        title: String,
        at date: Date = AndemosClock.now
    ) throws(PracticeEngineError) {
        let start = calendar.startOfDay(for: date)
        let end = calendar.date(byAdding: .day, value: 1, to: start) ?? date
        let kindRaw = kind.rawValue
        var descriptor = FetchDescriptor<StoredFormationSession>(
            predicate: #Predicate {
                $0.kindRaw == kindRaw && $0.title == title && $0.completedAt >= start && $0.completedAt < end
            }
        )
        descriptor.fetchLimit = 1
        descriptor.includePendingChanges = true
        guard try fetch(descriptor).isEmpty else { return }
        context.insert(StoredFormationSession(kind: kind, title: title, completedAt: date))
        try save()
    }

    func formationSessions(in interval: DateInterval) throws(PracticeEngineError) -> [FormationSession] {
        let start = interval.start
        let end = interval.end
        var descriptor = FetchDescriptor<StoredFormationSession>(
            predicate: #Predicate { $0.completedAt >= start && $0.completedAt < end },
            sortBy: [SortDescriptor(\.completedAt, order: .reverse)]
        )
        descriptor.includePendingChanges = true
        return try fetch(descriptor).map(\.asSession)
    }

    // MARK: - Contributions

    func addContribution(
        _ kind: ContributionKind,
        quantity: Int,
        currencyCode: String? = nil,
        note: String,
        on date: Date = AndemosClock.now
    ) throws(PracticeEngineError) {
        guard quantity > 0 else { return }
        context.insert(
            StoredContribution(
                kind: kind,
                quantity: quantity,
                currencyCode: kind == .gift ? (currencyCode ?? "USD") : nil,
                note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                date: date
            )
        )
        try save()
    }

    func contributions(in interval: DateInterval) throws(PracticeEngineError) -> [Contribution] {
        let start = interval.start
        let end = interval.end
        var descriptor = FetchDescriptor<StoredContribution>(
            predicate: #Predicate { $0.date >= start && $0.date < end },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.includePendingChanges = true
        return try fetch(descriptor).map(\.asContribution)
    }

    func deleteContribution(_ contributionID: UUID) throws(PracticeEngineError) {
        var descriptor = FetchDescriptor<StoredContribution>(
            predicate: #Predicate { $0.contributionID == contributionID }
        )
        descriptor.includePendingChanges = true
        for row in try fetch(descriptor) { context.delete(row) }
        try save()
    }

    // MARK: - Impact

    /// What the reader chose to practice and support over a period.
    ///
    /// Virtue Points are computed only by `VirtuePointPolicy`, and only when the
    /// reader has asked for them: chosen practices and completed formation are
    /// eligible; gifts and service never are (Charter, Principles 1 and 3).
    func impact(
        for period: ImpactPeriod,
        at date: Date,
        includesVirtuePoints: Bool,
        liturgical: LiturgicalCalendar = LiturgicalCalendar()
    ) throws(PracticeEngineError) -> ImpactSummary {
        let interval = period.interval(endingAt: date, calendar: calendar, liturgical: liturgical)
        let startKey = PracticeDay.key(for: interval.start, in: calendar)
        let endKey = PracticeDay.key(for: interval.end, in: calendar)

        var recordDescriptor = FetchDescriptor<StoredPracticeEntry>(
            predicate: #Predicate { $0.dayKey >= startKey && $0.dayKey < endKey }
        )
        recordDescriptor.includePendingChanges = true
        let records = try fetch(recordDescriptor)

        let byCategory = Dictionary(grouping: records, by: \.category).mapValues(\.count)
        let sessions = try formationSessions(in: interval)

        let reflectionsWritten = try reflections().count(where: { interval.contains($0.createdAt) })
        let allIntentions = try intentions()

        let points: Int? = includesVirtuePoints
            ? VirtuePointPolicy.points(
                for: records.map { PracticeEventKind.chosenPractice($0.category) }
                    + sessions.map { _ in PracticeEventKind.formationLesson }
            )
            : nil

        return ImpactSummary(
            period: period,
            interval: interval,
            practicesRecorded: records.count,
            activeDays: Set(records.map(\.dayKey)).count,
            byCategory: byCategory,
            formationSessions: sessions,
            reflectionsWritten: reflectionsWritten,
            intentionsAdded: allIntentions.count(where: { interval.contains($0.createdAt) }),
            intentionsAnswered: allIntentions.count(where: { $0.answeredAt.map(interval.contains) ?? false }),
            openIntentions: allIntentions.count(where: { !$0.isAnswered }),
            contributions: try contributions(in: interval),
            virtuePoints: points
        )
    }

    // MARK: - History

    /// One summary per day for the `days` ending on `date`, oldest first.
    ///
    /// Measured against today's rule of life: the history is a mirror for the
    /// reader, not an audit, so it does not reconstruct past rules.
    func history(days: Int, endingOn date: Date) throws(PracticeEngineError) -> [PracticeDaySummary] {
        guard days > 0 else { return [] }
        let practiceCount = try habits().count
        let today = calendar.startOfDay(for: date)
        var summaries: [PracticeDaySummary] = []
        for offset in (0..<days).reversed() {
            guard let day = calendar.date(byAdding: .day, value: -offset, to: today) else { continue }
            let count = try records(forDayKey: PracticeDay.key(for: day, in: calendar)).count
            summaries.append(PracticeDaySummary(date: day, recordedCount: count, practiceCount: practiceCount))
        }
        return summaries
    }

    /// Consecutive days, ending today or yesterday, with at least one record.
    ///
    /// Today not yet recorded does not break a streak — the day is not over.
    /// Shown only when the reader has asked for streaks (Charter, Principle 1).
    func currentStreak(endingOn date: Date) throws(PracticeEngineError) -> Int {
        var day = calendar.startOfDay(for: date)
        if try records(forDayKey: PracticeDay.key(for: day, in: calendar)).isEmpty {
            guard let yesterday = calendar.date(byAdding: .day, value: -1, to: day) else { return 0 }
            day = yesterday
        }
        var streak = 0
        // Bounded, so a corrupted store cannot loop forever.
        while streak < 3_650,
              try !records(forDayKey: PracticeDay.key(for: day, in: calendar)).isEmpty {
            streak += 1
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return streak
    }

    // MARK: - Private

    private func storedHabit(_ habitID: UUID) throws(PracticeEngineError) -> StoredHabit? {
        var descriptor = FetchDescriptor<StoredHabit>(
            predicate: #Predicate { $0.habitID == habitID }
        )
        descriptor.fetchLimit = 1
        descriptor.includePendingChanges = true
        return try fetch(descriptor).first
    }

    private func storedIntention(_ intentionID: UUID) throws(PracticeEngineError) -> StoredIntention? {
        var descriptor = FetchDescriptor<StoredIntention>(
            predicate: #Predicate { $0.intentionID == intentionID }
        )
        descriptor.fetchLimit = 1
        descriptor.includePendingChanges = true
        return try fetch(descriptor).first
    }

    private func entry(
        habitID: UUID,
        dayKey: Int
    ) throws(PracticeEngineError) -> StoredPracticeEntry? {
        var descriptor = FetchDescriptor<StoredPracticeEntry>(
            predicate: #Predicate { $0.habitID == habitID && $0.dayKey == dayKey }
        )
        descriptor.fetchLimit = 1
        // Pending inserts must be visible, or two taps in the same run loop turn
        // could each decide that nothing is recorded yet.
        descriptor.includePendingChanges = true
        return try fetch(descriptor).first
    }

    private func records(
        forDayKey dayKey: Int
    ) throws(PracticeEngineError) -> [StoredPracticeEntry] {
        var descriptor = FetchDescriptor<StoredPracticeEntry>(
            predicate: #Predicate { $0.dayKey == dayKey }
        )
        descriptor.includePendingChanges = true
        return try fetch(descriptor)
    }

    private func fetch<T: PersistentModel>(
        _ descriptor: FetchDescriptor<T>
    ) throws(PracticeEngineError) -> [T] {
        // Registers this read with the Observation framework. See `revision`.
        _ = revision

        do {
            return try context.fetch(descriptor)
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
    }

    private func save() throws(PracticeEngineError) {
        do {
            try context.save()
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
        revision += 1
    }
}
