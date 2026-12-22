//
//  ParishContextTests.swift
//  AndemosTests
//
//  The temporary-parish system: a visit must expire at exactly the right instant,
//  and must never quietly replace the user's home parish.
//

import Foundation
import SwiftData
import Testing
@testable import Andemos

@Suite("Parish visits")
struct ParishVisitTests {

    private let start = Date(timeIntervalSince1970: 1_760_000_000)
    private let home = UUID()
    private let away = UUID()

    private func visit(days: Int) throws -> ParishVisit {
        try ParishVisit(
            parishID: away,
            startedAt: start,
            endsAt: start.addingTimeInterval(Double(days) * 86_400)
        )
    }

    @Test("A visit is active from its start instant")
    func activeAtStart() throws {
        let subject = try visit(days: 7)
        #expect(subject.isActive(at: start))
    }

    @Test("A visit is not active before it begins")
    func inactiveBeforeStart() throws {
        let subject = try visit(days: 7)
        #expect(!subject.isActive(at: start.addingTimeInterval(-1)))
    }

    @Test("A visit expires at exactly its end instant, which is exclusive")
    func expiresExactlyAtEnd() throws {
        let subject = try visit(days: 7)
        let end = start.addingTimeInterval(7 * 86_400)

        // One second before the end: still active.
        #expect(subject.isActive(at: end.addingTimeInterval(-1)))
        // At the end: over. The boundary is the thing most likely to be wrong.
        #expect(!subject.isActive(at: end))
        #expect(subject.hasExpired(at: end))
        #expect(subject.hasExpired(at: end.addingTimeInterval(1)))
    }

    @Test("A visit that ends before it starts is refused")
    func backwardsVisitIsRefused() {
        #expect(throws: ParishVisitError.endsBeforeItStarts) {
            try ParishVisit(
                parishID: away,
                startedAt: start,
                endsAt: start.addingTimeInterval(-60)
            )
        }
    }

    @Test("A zero-length visit is refused")
    func zeroLengthVisitIsRefused() {
        #expect(throws: ParishVisitError.endsBeforeItStarts) {
            try ParishVisit(parishID: away, startedAt: start, endsAt: start)
        }
    }

    @Test("Days remaining rounds up so the final partial day still counts")
    func daysRemainingRoundsUp() throws {
        let subject = try visit(days: 7)
        #expect(subject.daysRemaining(at: start) == 7)
        #expect(subject.daysRemaining(at: start.addingTimeInterval(86_400)) == 6)
        // Twelve hours left reads as one day, not zero.
        #expect(
            subject.daysRemaining(at: start.addingTimeInterval(6.5 * 86_400)) == 1
        )
        #expect(subject.daysRemaining(at: start.addingTimeInterval(7 * 86_400)) == 0)
    }

    @Test("Preset durations produce the expected end date", arguments: VisitDuration.allCases)
    func presetDurations(duration: VisitDuration) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC")!

        let end = duration.endDate(from: start, in: calendar)
        let days = calendar.dateComponents([.day], from: start, to: end).day

        #expect(days == duration.rawValue)
    }
}

@Suite("Parish context resolution")
struct ParishContextResolutionTests {

    private let start = Date(timeIntervalSince1970: 1_760_000_000)
    private let home = UUID()
    private let away = UUID()

    private func context() throws -> ParishContext {
        var context = ParishContext(homeParishID: home, activeVisit: nil)
        try context.beginVisit(
            to: away,
            from: start,
            until: start.addingTimeInterval(7 * 86_400)
        )
        return context
    }

    @Test("An active visit wins over the home parish")
    func visitTakesPrecedence() throws {
        let subject = try context()
        #expect(subject.currentParishID(at: start) == away)
        #expect(subject.resolved(at: start).isVisit)
    }

    @Test("An expired visit falls back to the home parish automatically")
    func expiredVisitFallsBackToHome() throws {
        let subject = try context()
        let afterEnd = start.addingTimeInterval(8 * 86_400)

        // Nothing was cleared — resolution is computed, so a visit that lapsed
        // while the app was closed still resolves correctly.
        #expect(subject.currentParishID(at: afterEnd) == home)
        #expect(!subject.resolved(at: afterEnd).isVisit)
    }

    @Test("A visit never changes the stored home parish")
    func visitDoesNotChangeHome() throws {
        let subject = try context()
        #expect(subject.homeParishID == home)
    }

    @Test("Visiting your own home parish is refused")
    func cannotVisitHomeParish() {
        var subject = ParishContext(homeParishID: home, activeVisit: nil)
        #expect(throws: ParishVisitError.visitingHomeParish) {
            try subject.beginVisit(
                to: home,
                from: start,
                until: start.addingTimeInterval(86_400)
            )
        }
    }

    @Test("Ending a visit returns to the home parish immediately")
    func endingVisitReturnsHome() throws {
        var subject = try context()
        subject.endVisit()
        #expect(subject.currentParishID(at: start) == home)
    }

    @Test("Pruning discards a lapsed visit and reports that it did")
    func pruningDiscardsLapsedVisit() throws {
        var subject = try context()
        let afterEnd = start.addingTimeInterval(8 * 86_400)

        let didPrune = subject.pruneExpiredVisit(at: afterEnd)
        #expect(didPrune)
        #expect(subject.activeVisit == nil)

        // Idempotent: a second prune has nothing to do.
        let didPruneAgain = subject.pruneExpiredVisit(at: afterEnd)
        #expect(!didPruneAgain)
    }

    @Test("Pruning leaves an active visit alone")
    func pruningKeepsActiveVisit() throws {
        var subject = try context()
        let didPrune = subject.pruneExpiredVisit(at: start.addingTimeInterval(86_400))
        #expect(!didPrune)
        #expect(subject.activeVisit != nil)
    }

    @Test("Adopting the parish you are visiting as home clears the visit")
    func adoptingVisitedParishClearsVisit() throws {
        var subject = try context()
        subject.setHomeParish(away)

        #expect(subject.homeParishID == away)
        // Otherwise the user would be "visiting" their own parish.
        #expect(subject.activeVisit == nil)
        #expect(!subject.resolved(at: start).isVisit)
    }

    @Test("With no parish at all, nothing resolves")
    func emptyContextResolvesToNone() {
        #expect(ParishContext.empty.resolved(at: start) == .none)
        #expect(ParishContext.empty.currentParishID(at: start) == nil)
    }
}

// MARK: - Persistence

@Suite("Parish context store", .serialized)
@MainActor
struct ParishContextStoreTests {

    private let start = Date(timeIntervalSince1970: 1_760_000_000)

    /// A store together with the container that backs it.
    ///
    /// The container must stay alive for as long as the store is used.
    /// `ParishContextStore` keeps only a `ModelContext`, and a context whose
    /// container has been deallocated traps inside SwiftData on the next fetch.
    private struct Harness {
        let container: ModelContainer
        let store: ParishContextStore
    }

    /// A fresh, isolated in-memory store per test, so tests cannot contaminate
    /// each other.
    private func makeStore() throws -> Harness {
        let container = try TestStore.makeContainer()
        return Harness(
            container: container,
            store: ParishContextStore(
                context: container.mainContext,
                calendar: TestStore.calendar(timeZone: "UTC")
            )
        )
    }

    @Test("A home parish survives being written and read back")
    func homeParishPersists() throws {
        let harness = try makeStore()
        let store = harness.store
        let parish = SampleContent.parishes[0]

        try store.cache(parish)
        try store.setHomeParish(parish.id)

        #expect(try store.parishContext().homeParishID == parish.id)
        #expect(try store.activeParish(at: start)?.id == parish.id)
    }

    @Test("An uncached parish cannot be set as home")
    func unknownHomeParishIsRefused() throws {
        let harness = try makeStore()
        let store = harness.store
        let stranger = UUID()

        #expect(throws: ParishContextError.unknownParish(stranger)) {
            try store.setHomeParish(stranger)
        }
    }

    @Test("An uncached parish cannot be visited")
    func unknownVisitParishIsRefused() throws {
        let harness = try makeStore()
        let store = harness.store
        let stranger = UUID()

        #expect(throws: ParishContextError.unknownParish(stranger)) {
            try store.beginVisit(to: stranger, duration: .week, startingAt: start)
        }
    }

    @Test("A stored visit expires without anything having to clear it")
    func storedVisitExpiresOnItsOwn() throws {
        let harness = try makeStore()
        let store = harness.store
        let home = SampleContent.parishes[0]
        let away = SampleContent.parishes[1]

        try store.cache(home)
        try store.cache(away)
        try store.setHomeParish(home.id)
        try store.beginVisit(to: away.id, duration: .week, startingAt: start)

        #expect(try store.activeContext(at: start).parishID == away.id)

        // Seven days later the visit is over, with no write in between.
        let afterEnd = start.addingTimeInterval(8 * 86_400)
        #expect(try store.activeContext(at: afterEnd).parishID == home.id)

        #expect(try store.pruneExpiredVisit(at: afterEnd))
        #expect(try store.parishContext().activeVisit == nil)
        #expect(try store.parishContext().homeParishID == home.id)
    }

    @Test("A visit with a backwards range is refused")
    func backwardsStoredVisitIsRefused() throws {
        let harness = try makeStore()
        let store = harness.store
        let away = SampleContent.parishes[1]
        try store.cache(away)

        #expect(
            throws: ParishContextError.invalidVisit(.endsBeforeItStarts)
        ) {
            try store.beginVisit(
                to: away.id,
                from: start,
                until: start.addingTimeInterval(-86_400)
            )
        }
    }

    @Test("Caching the same parish twice updates rather than duplicates it")
    func cachingIsIdempotent() throws {
        let harness = try makeStore()
        let store = harness.store
        var parish = SampleContent.parishes[0]

        try store.cache(parish)
        parish.name = "Renamed"
        parish.verification = .dioceseConfirmed
        try store.cache(parish)

        let cached = try store.cachedParishes().filter { $0.id == parish.id }
        #expect(cached.count == 1)
        #expect(cached.first?.name == "Renamed")
        #expect(cached.first?.verification == .dioceseConfirmed)
    }

    @Test("Reflection preferences default to off and then persist")
    func reflectionPreferencesPersist() throws {
        let harness = try makeStore()
        let store = harness.store

        #expect(try store.reflectionPreferences() == .default)

        try store.setReflectionPreferences(
            ReflectionPreferences(recordsVirtuePoints: true, showsStreaks: true)
        )

        #expect(try store.reflectionPreferences().recordsVirtuePoints)
        #expect(try store.reflectionPreferences().showsStreaks)
    }

    @Test("Quiet Mode is off by default and then persists")
    func quietModePersists() throws {
        let harness = try makeStore()
        let store = harness.store

        #expect(try !store.isQuietModeEnabled())
        try store.setQuietModeEnabled(true)
        #expect(try store.isQuietModeEnabled())
    }
}
