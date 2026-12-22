//
//  VirtuePointPolicy.swift
//  Andemos
//
//  Charter Principle 1 — Grace is not a score.
//  Charter Principle 2 — Sacraments are protected experiences.
//  Charter Principle 3 — Charity is not a competition.
//

import Foundation

/// Classification of every event the app can record.
///
/// The points policy takes this type rather than a string or a raw habit, so the
/// set of point-bearing events is closed at the type level. A new kind of event
/// cannot silently become point-bearing: adding a case here produces a compiler
/// error in `VirtuePointPolicy.points(for:)` until someone makes a decision about it.
nonisolated enum PracticeEventKind: Equatable, Sendable {
    /// An ordinary practice the user chose to add to their rule of life.
    case chosenPractice(PracticeCategory)
    /// A formation lesson or reflection the user completed.
    case formationLesson
    /// The user privately noted that they received a sacrament.
    case sacramentalParticipation(Sacrament)
    /// The user privately noted that they attended Mass.
    case massAttendance
    /// The user made a donation.
    case donation
}

/// The single authority on whether an event records Virtue Points.
///
/// No other type in the application may convert an event into points. Views
/// receive totals; they never compute them.
nonisolated enum VirtuePointPolicy {

    /// The disclosure that must accompany any displayed point total.
    static let disclosure = """
        Virtue Points record practices you choose to track. \
        They do not measure holiness, grace, or God's favor.
        """

    /// Points recorded for one ordinary chosen practice.
    ///
    /// Every eligible practice is worth the same amount. Weighting practices
    /// against each other would be a claim about their relative spiritual value,
    /// which this application does not make.
    static let pointsPerEligibleEvent = 1

    /// Whether an event may record points at all.
    static func isEligible(_ kind: PracticeEventKind) -> Bool {
        switch kind {
        case .chosenPractice, .formationLesson:
            true

        // Receiving a sacrament is not an achievement (Principle 2).
        case .sacramentalParticipation:
            false

        // Mass attendance may be recorded privately, without a reward (Principle 2).
        case .massAttendance:
            false

        // Giving is not rewarded in proportion to its amount, or at all (Principle 3).
        case .donation:
            false
        }
    }

    /// Points recorded for a single event. Always zero for ineligible events.
    static func points(for kind: PracticeEventKind) -> Int {
        isEligible(kind) ? pointsPerEligibleEvent : 0
    }

    /// Points recorded for a collection of events.
    static func points(for kinds: some Sequence<PracticeEventKind>) -> Int {
        kinds.reduce(0) { $0 + points(for: $1) }
    }

    /// A missed practice never incurs a penalty. Provided so that no caller is
    /// tempted to invent a negative adjustment of its own.
    static func penaltyForMissedPractice() -> Int { 0 }
}

/// User control over whether points and streaks are shown at all.
///
/// Points are an optional reflection mechanism. A user who turns them off must see
/// no total, no streak, and no catch-up prompt anywhere in the interface.
nonisolated struct ReflectionPreferences: Equatable, Codable, Sendable {
    var recordsVirtuePoints: Bool
    var showsStreaks: Bool

    /// Points and streaks are off until the user asks for them.
    static let `default` = ReflectionPreferences(
        recordsVirtuePoints: false,
        showsStreaks: false
    )

    /// Streaks are meaningless when points are off, so they are reported off too.
    var effectivelyShowsStreaks: Bool {
        recordsVirtuePoints && showsStreaks
    }
}
