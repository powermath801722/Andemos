//
//  ParishContextStore.swift
//  Andemos
//
//  The temporary-parish system. A visit expires by date arithmetic, never by a
//  flag that something has to remember to clear.
//

import Foundation
import SwiftData

nonisolated enum ParishContextError: Error, Equatable {
    case unknownParish(UUID)
    case invalidVisit(ParishVisitError)
    case saveFailed(String)
}

/// Owns the user's home parish, their temporary visit, and their reflection
/// preferences.
@Observable
final class ParishContextStore {
    /// Incremented on every successful write. See `PracticeEngine.revision` —
    /// reads touch it so a later write invalidates any view that displayed them.
    private(set) var revision: Int = 0

    private let context: ModelContext
    private let calendar: Calendar

    init(context: ModelContext, calendar: Calendar = .current) {
        self.context = context
        self.calendar = calendar
    }

    // MARK: - Reading

    func parishContext() throws(ParishContextError) -> ParishContext {
        try settings().parishContext
    }

    /// Which parish to show, and why, at a given instant.
    func activeContext(at date: Date) throws(ParishContextError) -> ActiveParishContext {
        try parishContext().resolved(at: date)
    }

    /// The parish record for the currently active context, if it is cached.
    func activeParish(at date: Date) throws(ParishContextError) -> ParishReference? {
        guard let parishID = try activeContext(at: date).parishID else { return nil }
        return try storedParish(parishID)?.asReference
    }

    func parish(_ parishID: UUID) throws(ParishContextError) -> ParishReference? {
        try storedParish(parishID)?.asReference
    }

    func cachedParishes() throws(ParishContextError) -> [ParishReference] {
        let descriptor = FetchDescriptor<StoredParish>(
            sortBy: [SortDescriptor(\.name)]
        )
        return try fetch(descriptor).map(\.asReference)
    }

    func reflectionPreferences() throws(ParishContextError) -> ReflectionPreferences {
        try settings().reflectionPreferences
    }

    func isQuietModeEnabled() throws(ParishContextError) -> Bool {
        try settings().quietModeEnabled
    }

    // MARK: - Writing

    /// Caches a parish record for offline display.
    func cache(_ reference: ParishReference) throws(ParishContextError) {
        if let existing = try storedParish(reference.id) {
            // Refreshes every field, including the address, phone, website, and
            // coordinates added for worldwide search.
            existing.apply(reference)
        } else {
            context.insert(StoredParish(reference: reference))
        }
        try save()
    }

    /// Removes cached parishes, and the home parish or visit that pointed at
    /// any of them — used to take the sample parishes off an App Store copy
    /// that was once a TestFlight build. Writes only when something changes.
    func removeCachedParishes(_ parishIDs: Set<UUID>) throws(ParishContextError) {
        guard !parishIDs.isEmpty else { return }
        var changed = false

        let row = try settings()
        var domainContext = row.parishContext
        if let visit = domainContext.activeVisit, parishIDs.contains(visit.parishID) {
            domainContext.endVisit()
            changed = true
        }
        if let home = domainContext.homeParishID, parishIDs.contains(home) {
            domainContext.setHomeParish(nil)
            changed = true
        }
        if changed { row.apply(domainContext) }

        for parishID in parishIDs {
            if let stored = try storedParish(parishID) {
                context.delete(stored)
                changed = true
            }
        }
        if changed { try save() }
    }

    /// Sets the home parish. This is a browsing context, not a claim of formal
    /// parish membership.
    func setHomeParish(_ parishID: UUID?) throws(ParishContextError) {
        if let parishID, try storedParish(parishID) == nil {
            throw .unknownParish(parishID)
        }

        let row = try settings()
        var context = row.parishContext
        context.setHomeParish(parishID)
        row.apply(context)
        try save()
    }

    /// Begins a temporary visit for a preset duration.
    func beginVisit(
        to parishID: UUID,
        duration: VisitDuration,
        startingAt start: Date
    ) throws(ParishContextError) {
        try beginVisit(
            to: parishID,
            from: start,
            until: duration.endDate(from: start, in: calendar)
        )
    }

    /// Begins a temporary visit over an explicit range.
    func beginVisit(
        to parishID: UUID,
        from start: Date,
        until end: Date
    ) throws(ParishContextError) {
        guard try storedParish(parishID) != nil else {
            throw .unknownParish(parishID)
        }

        let row = try settings()
        var domainContext = row.parishContext
        do {
            try domainContext.beginVisit(to: parishID, from: start, until: end)
        } catch {
            throw .invalidVisit(error)
        }
        row.apply(domainContext)
        try save()
    }

    /// Returns to the home parish immediately.
    func endVisit() throws(ParishContextError) {
        let row = try settings()
        var domainContext = row.parishContext
        domainContext.endVisit()
        row.apply(domainContext)
        try save()
    }

    /// Discards a lapsed visit. Call on launch and on foreground.
    ///
    /// Returns `true` when a visit was actually discarded, so the caller can tell
    /// the user that their visit ended while they were away.
    @discardableResult
    func pruneExpiredVisit(at date: Date) throws(ParishContextError) -> Bool {
        let row = try settings()
        var domainContext = row.parishContext
        guard domainContext.pruneExpiredVisit(at: date) else { return false }
        row.apply(domainContext)
        try save()
        return true
    }

    func setReflectionPreferences(
        _ preferences: ReflectionPreferences
    ) throws(ParishContextError) {
        let row = try settings()
        row.reflectionPreferences = preferences
        try save()
    }

    func setQuietModeEnabled(_ enabled: Bool) throws(ParishContextError) {
        let row = try settings()
        row.quietModeEnabled = enabled
        try save()
    }

    // MARK: - Private

    /// The single settings row, created on first access.
    private func settings() throws(ParishContextError) -> StoredUserSettings {
        var descriptor = FetchDescriptor<StoredUserSettings>(
            predicate: #Predicate { $0.isSingleton == true }
        )
        descriptor.fetchLimit = 1
        descriptor.includePendingChanges = true

        if let existing = try fetch(descriptor).first {
            return existing
        }

        let row = StoredUserSettings()
        context.insert(row)
        try save()
        return row
    }

    private func storedParish(
        _ parishID: UUID
    ) throws(ParishContextError) -> StoredParish? {
        var descriptor = FetchDescriptor<StoredParish>(
            predicate: #Predicate { $0.parishID == parishID }
        )
        descriptor.fetchLimit = 1
        descriptor.includePendingChanges = true
        return try fetch(descriptor).first
    }

    private func fetch<T: PersistentModel>(
        _ descriptor: FetchDescriptor<T>
    ) throws(ParishContextError) -> [T] {
        // Registers this read with the Observation framework. See `revision`.
        _ = revision

        do {
            return try context.fetch(descriptor)
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
    }

    private func save() throws(ParishContextError) {
        do {
            try context.save()
        } catch {
            throw .saveFailed(error.localizedDescription)
        }
        revision += 1
    }
}
