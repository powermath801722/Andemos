//
//  PracticeEngineTests.swift
//  AndemosTests
//
//  The persistent practice engine: recording must be idempotent per practice per
//  day, and must survive a relaunch.
//

import Foundation
import SwiftData
import Testing
@testable import Andemos

@Suite("Practice engine", .serialized)
@MainActor
struct PracticeEngineTests {

    /// An engine together with the container that backs it.
    ///
    /// The container must be held for as long as the engine is used. `PracticeEngine`
    /// keeps only a `ModelContext`, and a context whose container has been
    /// deallocated traps inside SwiftData on the next fetch.
    private struct Harness {
        let container: ModelContainer
        let engine: PracticeEngine
    }

    private var calendar: Calendar { TestStore.calendar() }

    private var today: Date {
        calendar.date(from: DateComponents(year: 2026, month: 10, day: 14, hour: 9))!
    }

    private func makeHarness() throws -> Harness {
        let container = try TestStore.makeContainer()
        return Harness(
            container: container,
            engine: PracticeEngine(context: container.mainContext, calendar: calendar)
        )
    }

    private func seeded() throws -> Harness {
        let harness = try makeHarness()
        try harness.engine.seedDefaultRuleOfLifeIfEmpty()
        return harness
    }

    // MARK: - Rule of life

    @Test("A starting rule of life is installed on first run")
    func seedsDefaultRuleOfLife() throws {
        let harness = try seeded()
        #expect(try harness.engine.habits().count == 5)
    }

    @Test("Seeding twice does not duplicate the rule of life")
    func seedingIsIdempotent() throws {
        let harness = try seeded()
        try harness.engine.seedDefaultRuleOfLifeIfEmpty()
        #expect(try harness.engine.habits().count == 5)
    }

    @Test("Practices keep the order the user put them in")
    func habitsAreOrdered() throws {
        let harness = try seeded()
        let indexes = try harness.engine.habits().map(\.sortIndex)
        #expect(indexes == indexes.sorted())
    }

    @Test("An added practice appears at the end of the rule of life")
    func addedPracticeIsAppended() throws {
        let harness = try seeded()
        try harness.engine.addHabit(
            title: "Fast from the news",
            detail: "Until noon",
            category: .temperance
        )

        let habits = try harness.engine.habits()
        #expect(habits.count == 6)
        #expect(habits.last?.title == "Fast from the news")
        #expect(habits.last?.category == .temperance)
    }

    @Test("An archived practice disappears from the rule but keeps its records")
    func archivingPreservesRecords() throws {
        let harness = try seeded()
        let habit = try #require(try harness.engine.habits().first)

        try harness.engine.recordPractice(habitID: habit.id, on: today)
        try harness.engine.archiveHabit(habit.id)

        #expect(try !harness.engine.habits().contains { $0.id == habit.id })
        // The record is still there: history keeps its meaning.
        #expect(try harness.engine.virtuePoints(on: today) == 1)
    }

    @Test("Archiving an unknown practice is reported, not ignored")
    func archivingUnknownHabitThrows() throws {
        let harness = try seeded()
        let stranger = UUID()

        #expect(throws: PracticeEngineError.unknownHabit(stranger)) {
            try harness.engine.archiveHabit(stranger)
        }
    }

    // MARK: - Idempotent recording

    @Test("Recording the same practice twice in one day creates one event")
    func recordingIsIdempotent() throws {
        let harness = try seeded()
        let habit = try #require(try harness.engine.habits().first)

        // Simulates a double tap, or a retried request.
        let first = try harness.engine.recordPractice(habitID: habit.id, on: today)
        let second = try harness.engine.recordPractice(habitID: habit.id, on: today)

        #expect(first.id == second.id)
        #expect(try harness.engine.completedCount(on: today) == 1)
        #expect(try harness.engine.virtuePoints(on: today) == 1)
    }

    @Test("Ten rapid records still produce one event")
    func repeatedRecordingStaysAtOne() throws {
        let harness = try seeded()
        let habit = try #require(try harness.engine.habits().first)

        for _ in 0..<10 {
            try harness.engine.recordPractice(habitID: habit.id, on: today)
        }

        #expect(try harness.engine.completedCount(on: today) == 1)
    }

    @Test("Recording at a different hour of the same day is still one event")
    func sameDayDifferentTimeIsOneEvent() throws {
        let harness = try seeded()
        let habit = try #require(try harness.engine.habits().first)

        let morning = try #require(
            calendar.date(from: DateComponents(year: 2026, month: 10, day: 14, hour: 6))
        )
        let night = try #require(
            calendar.date(from: DateComponents(year: 2026, month: 10, day: 14, hour: 22))
        )

        try harness.engine.recordPractice(habitID: habit.id, on: morning)
        try harness.engine.recordPractice(habitID: habit.id, on: night)

        #expect(try harness.engine.completedCount(on: today) == 1)
    }

    @Test("The same practice on two days is two separate events")
    func differentDaysAreSeparateEvents() throws {
        let harness = try seeded()
        let habit = try #require(try harness.engine.habits().first)
        let tomorrow = today.addingTimeInterval(86_400)

        try harness.engine.recordPractice(habitID: habit.id, on: today)
        try harness.engine.recordPractice(habitID: habit.id, on: tomorrow)

        #expect(try harness.engine.completedCount(on: today) == 1)
        #expect(try harness.engine.completedCount(on: tomorrow) == 1)
    }

    @Test("Recording an unknown practice is reported, not silently stored")
    func recordingUnknownHabitThrows() throws {
        let harness = try seeded()
        let stranger = UUID()

        #expect(throws: PracticeEngineError.unknownHabit(stranger)) {
            try harness.engine.recordPractice(habitID: stranger, on: today)
        }
    }

    // MARK: - Undo

    @Test("Undo removes the day's record")
    func undoRemovesRecord() throws {
        let harness = try seeded()
        let habit = try #require(try harness.engine.habits().first)

        try harness.engine.recordPractice(habitID: habit.id, on: today)
        try harness.engine.undoPractice(habitID: habit.id, on: today)

        #expect(try harness.engine.completedCount(on: today) == 0)
        #expect(try harness.engine.virtuePoints(on: today) == 0)
    }

    @Test("Undo with nothing recorded is harmless")
    func undoWithoutRecordIsSafe() throws {
        let harness = try seeded()
        let habit = try #require(try harness.engine.habits().first)

        try harness.engine.undoPractice(habitID: habit.id, on: today)
        #expect(try harness.engine.completedCount(on: today) == 0)
    }

    @Test("Undo only affects the day it was asked about")
    func undoIsScopedToOneDay() throws {
        let harness = try seeded()
        let habit = try #require(try harness.engine.habits().first)
        let tomorrow = today.addingTimeInterval(86_400)

        try harness.engine.recordPractice(habitID: habit.id, on: today)
        try harness.engine.recordPractice(habitID: habit.id, on: tomorrow)
        try harness.engine.undoPractice(habitID: habit.id, on: today)

        #expect(try harness.engine.completedCount(on: today) == 0)
        #expect(try harness.engine.completedCount(on: tomorrow) == 1)
    }

    @Test("Toggling flips the state and reports where it landed")
    func toggleReportsNewState() throws {
        let harness = try seeded()
        let habit = try #require(try harness.engine.habits().first)

        let turnedOn = try harness.engine.togglePractice(habitID: habit.id, on: today)
        #expect(turnedOn)
        #expect(try harness.engine.completedCount(on: today) == 1)

        let turnedOff = try harness.engine.togglePractice(habitID: habit.id, on: today)
        #expect(!turnedOff)
        #expect(try harness.engine.completedCount(on: today) == 0)
    }

    // MARK: - Daily state

    @Test("Daily practices pair each habit with that day's record")
    func dailyPracticesReflectRecords() throws {
        let harness = try seeded()
        let habits = try harness.engine.habits()
        try harness.engine.recordPractice(habitID: habits[0].id, on: today)
        try harness.engine.recordPractice(habitID: habits[2].id, on: today)

        let daily = try harness.engine.dailyPractices(on: today)

        #expect(daily.count == habits.count)
        #expect(daily[0].isCompleted)
        #expect(!daily[1].isCompleted)
        #expect(daily[2].isCompleted)
        #expect(daily.count { $0.isCompleted } == 2)
    }

    @Test("Yesterday's records do not appear on today")
    func recordsDoNotLeakAcrossDays() throws {
        let harness = try seeded()
        let habit = try #require(try harness.engine.habits().first)
        let yesterday = today.addingTimeInterval(-86_400)

        try harness.engine.recordPractice(habitID: habit.id, on: yesterday)

        #expect(try harness.engine.completedCount(on: today) == 0)
        #expect(try harness.engine.completedCount(on: yesterday) == 1)
    }

    // MARK: - Persistence

    @Test("Records survive a relaunch of the engine against the same store")
    func recordsSurviveRelaunch() throws {
        let container = try TestStore.makeContainer()

        let firstRun = PracticeEngine(context: container.mainContext, calendar: calendar)
        try firstRun.seedDefaultRuleOfLifeIfEmpty()
        let habit = try #require(try firstRun.habits().first)
        try firstRun.recordPractice(habitID: habit.id, on: today)

        // A new engine over the same store, as happens on the next launch.
        let secondRun = PracticeEngine(context: container.mainContext, calendar: calendar)
        try secondRun.seedDefaultRuleOfLifeIfEmpty()

        #expect(try secondRun.habits().count == 5)
        #expect(try secondRun.completedCount(on: today) == 1)
    }

    // MARK: - Charter Principle 1

    @Test("Points come only from chosen practices, never from a donation or a sacrament")
    func pointsComeOnlyFromChosenPractices() throws {
        let harness = try seeded()
        let habits = try harness.engine.habits()

        for habit in habits {
            try harness.engine.recordPractice(habitID: habit.id, on: today)
        }

        // Five practices, five points — the engine has no way to add anything else,
        // because it only ever builds `.chosenPractice` events.
        #expect(try harness.engine.virtuePoints(on: today) == 5)
    }

    // MARK: - Charter Principle 5

    @Test("A reflection is stored privately, with no parish attached")
    func reflectionIsStoredPrivately() throws {
        let harness = try makeHarness()

        try harness.engine.saveReflection("  A private note.  ", on: today)

        let stored = try harness.container.mainContext.fetch(
            FetchDescriptor<StoredReflection>()
        )
        #expect(stored.count == 1)
        // Trimmed, and carrying nothing that could address it to anyone.
        #expect(stored.first?.body == "A private note.")
        #expect(stored.first?.dayKey == PracticeDay.key(for: today, in: calendar))
    }

    @Test("An empty reflection is not stored")
    func emptyReflectionIsNotStored() throws {
        let harness = try makeHarness()

        try harness.engine.saveReflection("   \n  ", on: today)

        let stored = try harness.container.mainContext.fetch(
            FetchDescriptor<StoredReflection>()
        )
        #expect(stored.isEmpty)
    }
}
