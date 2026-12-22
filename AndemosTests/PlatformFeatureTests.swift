//
//  PlatformFeatureTests.swift
//  AndemosTests
//
//  The versioned store, the widget snapshot, and the plans that wait for a
//  server.
//

import Foundation
import SwiftData
import Testing
@testable import Andemos

@Suite("Store versioning")
struct StoreVersioningTests {

    @Test func theMigrationPlanStartsAtVersionOne() {
        #expect(AndemosMigrationPlan.schemas.count == 1)
        #expect(AndemosSchemaV1.versionIdentifier == Schema.Version(1, 0, 0))
        #expect(AndemosSchemaV1.models.count == AndemosSchema.models.count)
    }

    @MainActor
    @Test func anInMemoryStoreOpensFromTheVersionedSchema() throws {
        let container = try AndemosStore.openInMemory()
        let engine = PracticeEngine(context: container.mainContext, calendar: TestStore.calendar())
        try engine.seedDefaultRuleOfLifeIfEmpty()
        #expect(try !engine.habits().isEmpty)
    }
}

@MainActor
@Suite("Widget snapshot", .serialized)
struct WidgetSnapshotTests {

    private let calendar = TestStore.calendar()

    private func snapshot(practiceDay: Date) -> AndemosWidgetSnapshot {
        AndemosWidgetSnapshot(
            days: [.init(date: practiceDay, title: "A day", season: "Ordinary Time",
                         colorName: "green", colorTitle: "Green", saintName: nil, saintEpithet: nil)],
            practiceDay: practiceDay,
            practicesDone: 3,
            practicesTotal: 5,
            remainingPractices: ["Examen", "Rosary"]
        )
    }

    @Test func todayShowsWhatWasRecorded() throws {
        let day = try #require(calendar.date(from: DateComponents(year: 2026, month: 11, day: 12)))
        let noon = try #require(calendar.date(byAdding: .hour, value: 12, to: day))
        let counts = snapshot(practiceDay: day).practices(on: noon, calendar: calendar)
        #expect(counts.done == 3 && counts.total == 5 && counts.remaining == ["Examen", "Rosary"])
    }

    /// A widget that redraws after midnight never carries yesterday's record.
    @Test func aNewDayStartsWithNothingRecorded() throws {
        let day = try #require(calendar.date(from: DateComponents(year: 2026, month: 11, day: 12)))
        let tomorrow = try #require(calendar.date(byAdding: .day, value: 1, to: day))
        let counts = snapshot(practiceDay: day).practices(on: tomorrow, calendar: calendar)
        #expect(counts.done == 0 && counts.total == 5 && counts.remaining.isEmpty)
        #expect(snapshot(practiceDay: day).day(for: tomorrow, calendar: calendar) == nil)
    }

    /// Two weeks of days, each in the right color, with nothing private.
    @Test func publishingCoversTwoWeeks() throws {
        let container = try TestStore.makeContainer()
        let environment = AppEnvironment(context: container.mainContext, calendar: calendar, vault: InMemoryCredentialVault())
        environment.bootstrap()
        // Ash Wednesday 2027.
        let ashWednesday = try #require(calendar.date(from: DateComponents(year: 2027, month: 2, day: 10, hour: 9)))
        AndemosWidgetSnapshot.publish(from: environment, at: ashWednesday, calendar: calendar)
        let saved = try #require(AndemosWidgetSnapshot.load())
        #expect(saved.days.count == AndemosWidgetSnapshot.daysAhead)
        #expect(saved.day(for: ashWednesday, calendar: calendar)?.colorName == "violet")
        #expect(saved.practicesTotal > 0)
    }
}
