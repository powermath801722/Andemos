//
//  RosaryActivity.swift
//  Shared by Andemos and AndemosWidgetsExtension
//
//  The Live Activity for a Rosary in progress: which mysteries, which decade,
//  and which bead, on the Lock Screen and in the Dynamic Island. It carries
//  nothing personal — no intention, no name.
//

import ActivityKit
import Foundation

nonisolated struct RosaryActivityAttributes: ActivityAttributes {

    /// What changes as the reader prays.
    struct ContentState: Codable, Hashable, Sendable {
        /// 1 to 5.
        var decade: Int
        /// The mystery of this decade, e.g. "The Annunciation".
        var mystery: String
        /// Hail Marys prayed in this decade, 0 to 10.
        var bead: Int
        var isFinished: Bool

        static let beadsPerDecade = 10
        static let decades = 5
    }

    /// "The Joyful Mysteries", fixed for the whole Rosary.
    var mysteriesTitle: String
    /// A `LiturgicalColor` raw value, so the activity wears the day's color.
    var colorName: String
}
