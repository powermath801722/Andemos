//
//  WatchRosary.swift
//  AndemosWatch Watch App
//
//  Five decades of ten beads. Tap or turn the Digital Crown to move a bead;
//  each bead taps the wrist, and each finished decade taps it twice, so the
//  Rosary can be prayed with eyes closed.
//

import SwiftUI
import WatchKit

/// The four sets of mysteries, and the day each is customarily prayed.
enum WatchMysterySet: String, CaseIterable, Identifiable {
    case joyful, luminous, sorrowful, glorious

    var id: String { rawValue }

    var title: String {
        switch self {
        case .joyful: String(localized: "The Joyful Mysteries")
        case .luminous: String(localized: "The Luminous Mysteries")
        case .sorrowful: String(localized: "The Sorrowful Mysteries")
        case .glorious: String(localized: "The Glorious Mysteries")
        }
    }

    var mysteries: [String] {
        switch self {
        case .joyful: [
            String(localized: "The Annunciation"), String(localized: "The Visitation"),
            String(localized: "The Nativity"), String(localized: "The Presentation"),
            String(localized: "The Finding in the Temple")
        ]
        case .luminous: [
            String(localized: "The Baptism of the Lord"), String(localized: "The Wedding at Cana"),
            String(localized: "The Proclamation of the Kingdom"), String(localized: "The Transfiguration"),
            String(localized: "The Institution of the Eucharist")
        ]
        case .sorrowful: [
            String(localized: "The Agony in the Garden"), String(localized: "The Scourging at the Pillar"),
            String(localized: "The Crowning with Thorns"), String(localized: "The Carrying of the Cross"),
            String(localized: "The Crucifixion")
        ]
        case .glorious: [
            String(localized: "The Resurrection"), String(localized: "The Ascension"),
            String(localized: "The Descent of the Holy Spirit"), String(localized: "The Assumption"),
            String(localized: "The Coronation of Mary")
        ]
        }
    }

    /// Joyful on Monday and Saturday, Sorrowful on Tuesday and Friday,
    /// Glorious on Wednesday and Sunday, Luminous on Thursday.
    static func suggested(for date: Date, calendar: Calendar = .current) -> WatchMysterySet {
        switch calendar.component(.weekday, from: date) {
        case 2, 7: .joyful
        case 3, 6: .sorrowful
        case 5: .luminous
        default: .glorious
        }
    }
}

/// Where the reader is in the five decades.
struct WatchRosaryProgress: Equatable {
    static let decades = 5
    static let beadsPerDecade = 10

    /// 1 to 5.
    private(set) var decade = 1
    /// Hail Marys prayed in this decade, 0 to 10.
    private(set) var bead = 0

    var isFinished: Bool { decade == Self.decades && bead == Self.beadsPerDecade }

    /// Moves one bead. Returns true when that bead finished a decade.
    @discardableResult
    mutating func advance() -> Bool {
        guard !isFinished else { return false }
        if bead == Self.beadsPerDecade {
            decade += 1
            bead = 0
            return false
        }
        bead += 1
        return bead == Self.beadsPerDecade
    }

    mutating func goBack() {
        if bead > 0 {
            bead -= 1
        } else if decade > 1 {
            decade -= 1
            bead = Self.beadsPerDecade
        }
    }
}

struct WatchRosaryView: View {
    let mysterySet: WatchMysterySet

    @State private var progress = WatchRosaryProgress()
    @State private var crown = 0.0

    private var mystery: String { mysterySet.mysteries[progress.decade - 1] }

    var body: some View {
        VStack(spacing: 6) {
            Text(progress.isFinished ? "Amen" : "Decade \(progress.decade) of 5")
                .font(.caption2.weight(.semibold))
                .foregroundStyle(.secondary)
            Text(mystery)
                .font(.system(.headline, design: .serif))
                .multilineTextAlignment(.center)
                .lineLimit(3)
                .minimumScaleFactor(0.8)
            beads
            Text(progress.bead == WatchRosaryProgress.beadsPerDecade && !progress.isFinished
                 ? "Glory Be · tap for the next decade"
                 : "\(progress.bead) of 10")
                .font(.caption2.monospacedDigit())
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .contentShape(Rectangle())
        .onTapGesture { advance() }
        .focusable()
        // One bead for each notch of the Crown, forward or back.
        .digitalCrownRotation($crown, from: -1_000, through: 1_000, by: 1, sensitivity: .low, isContinuous: false, isHapticFeedbackEnabled: false)
        .onChange(of: crown) { old, new in
            if new > old { advance() } else if new < old { progress.goBack() }
        }
        .navigationTitle(mysterySet.title.replacingOccurrences(of: "The ", with: ""))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint("Double-tap to move to the next bead.")
    }

    private var beads: some View {
        HStack(spacing: 3) {
            ForEach(1...WatchRosaryProgress.beadsPerDecade, id: \.self) { index in
                Circle()
                    .fill(index <= progress.bead ? Color.accentColor : Color.secondary.opacity(0.3))
                    .frame(width: 10, height: 10)
            }
        }
        .accessibilityHidden(true)
    }

    private func advance() {
        guard !progress.isFinished else { return }
        let finishedDecade = progress.advance()
        let device = WKInterfaceDevice.current()
        if progress.isFinished {
            device.play(.success)
        } else if finishedDecade {
            device.play(.directionUp)
        } else {
            device.play(.click)
        }
    }
}
