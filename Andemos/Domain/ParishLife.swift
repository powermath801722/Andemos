//
//  ParishLife.swift
//  Andemos
//
//  What a parish publishes about its own life: events, volunteer needs, and
//  ministries. Each item carries the same verification level as a schedule, so
//  the interface can never present a parishioner's submission as the parish's
//  own word.
//

import Foundation

/// A parish event: a liturgy beyond the regular schedule, a talk, a social.
nonisolated struct ParishEvent: Identifiable, Equatable, Sendable {
    enum Kind: String, Sendable {
        case liturgy
        case formation
        case social
        case service

        var title: String {
            switch self {
            case .liturgy: String(localized: "Liturgy")
            case .formation: String(localized: "Formation")
            case .social: String(localized: "Community")
            case .service: String(localized: "Service")
            }
        }

        var symbolName: String {
            switch self {
            case .liturgy: "building.columns"
            case .formation: "book"
            case .social: "cup.and.saucer"
            case .service: "hands.sparkles"
            }
        }
    }

    let id: UUID
    let parishID: UUID
    let kind: Kind
    let title: String
    let detail: String
    let startsAt: Date
    let durationMinutes: Int
    let location: String
    let verification: VerificationLevel

    var endsAt: Date { startsAt.addingTimeInterval(TimeInterval(durationMinutes * 60)) }

    func isInProgress(at date: Date) -> Bool {
        startsAt <= date && date < endsAt
    }
}

/// A concrete, time-bound request for help.
nonisolated struct VolunteerOpportunity: Identifiable, Equatable, Sendable {
    let id: UUID
    let parishID: UUID
    let title: String
    let detail: String
    let when: String
    let spotsOpen: Int
    /// Who to contact. A role, never a private person's details.
    let contactRole: String
    let verification: VerificationLevel
}

/// A standing group in the parish.
nonisolated struct ParishMinistry: Identifiable, Equatable, Sendable {
    let id: String
    let parishID: UUID
    let name: String
    let summary: String
    let meets: String
    let symbolName: String
}

/// Sorting and selection rules for parish life, kept out of views.
nonisolated enum ParishLife {

    /// Events from now on, soonest first. An event under way is still upcoming.
    static func upcomingEvents(
        _ events: [ParishEvent],
        for parishID: UUID,
        from date: Date
    ) -> [ParishEvent] {
        events
            .filter { $0.parishID == parishID && $0.endsAt > date }
            .sorted { $0.startsAt < $1.startsAt }
    }

    /// The illustration's state, derived from what the parish has actually
    /// published — never from anything the user did (Charter, Principle 1).
    static func activity(
        for parishID: UUID,
        events: [ParishEvent],
        volunteers: [VolunteerOpportunity],
        requests: [FundingRequest],
        at date: Date
    ) -> ParishActivity {
        let parishRequests = requests.filter { $0.parishID == parishID }
        return ParishActivity(
            eventInProgress: events.contains { $0.parishID == parishID && $0.isInProgress(at: date) },
            volunteerEventScheduled: volunteers.contains { $0.parishID == parishID && $0.spotsOpen > 0 },
            pantryHasOpenNeed: parishRequests.contains {
                $0.status.acceptsDonations && $0.title.localizedCaseInsensitiveContains("pantry")
            },
            requestRecentlyFulfilled: parishRequests.contains { $0.status == .funded }
        )
    }
}
