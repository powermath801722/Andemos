//
//  RosaryLiveActivity.swift
//  Andemos
//
//  Keeps the Rosary's place on the Lock Screen and in the Dynamic Island
//  while the reader prays with the phone set down. Starts with the guided
//  Rosary, follows each step, and ends when the reader leaves it.
//

import ActivityKit
import Foundation

@Observable
final class RosaryLiveActivity {
    @ObservationIgnored private var activity: Activity<RosaryActivityAttributes>?

    /// Starts an activity for this set of mysteries. Does nothing when the
    /// reader has turned Live Activities off for Andemos.
    func start(set: RosaryMysterySet, colorName: String, at step: RosaryStep) {
        guard activity == nil, ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = RosaryActivityAttributes(mysteriesTitle: set.title, colorName: colorName)
        activity = try? Activity.request(
            attributes: attributes,
            content: ActivityContent(state: Self.state(set: set, step: step, isFinished: false), staleDate: nil)
        )
    }

    func update(set: RosaryMysterySet, step: RosaryStep, isFinished: Bool) {
        guard let activity else { return }
        let content = ActivityContent(state: Self.state(set: set, step: step, isFinished: isFinished), staleDate: nil)
        Task { await activity.update(content) }
    }

    /// Ends the activity; a finished Rosary lingers briefly, an interrupted
    /// one disappears at once.
    func end(set: RosaryMysterySet, step: RosaryStep, isFinished: Bool) {
        guard let activity else { return }
        self.activity = nil
        let content = ActivityContent(state: Self.state(set: set, step: step, isFinished: isFinished), staleDate: nil)
        Task {
            await activity.end(content, dismissalPolicy: isFinished ? .after(.now.addingTimeInterval(15 * 60)) : .immediate)
        }
    }

    private static func state(set: RosaryMysterySet, step: RosaryStep, isFinished: Bool) -> RosaryActivityAttributes.ContentState {
        // Opening prayers count as before the first decade; closing prayers
        // as after the fifth.
        let decade = step.decade ?? (step.index == 0 || step.kind == .creed ? 1 : 5)
        let mystery = set.mysteries[max(0, min(decade - 1, set.mysteries.count - 1))].title
        let bead = step.decade != nil ? (step.beadNumber ?? (step.kind == .gloryBe || step.kind == .fatima ? 10 : 0)) : 0
        return .init(decade: decade, mystery: mystery, bead: bead, isFinished: isFinished)
    }
}
