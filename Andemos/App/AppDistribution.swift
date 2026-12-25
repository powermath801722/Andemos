//
//  AppDistribution.swift
//  Andemos
//
//  How this copy of Andemos reached the device, and so what it may show.
//
//  The sample parishes, sample funding appeals, and tester tools are for the
//  people building and testing Andemos. A reader who downloads the app from
//  the App Store never sees them: they start with no parish and find their
//  own.
//

import Foundation
import StoreKit

nonisolated enum AppDistribution: String, Sendable, CaseIterable {
    /// Built and run from Xcode (Debug, or a Release build signed by Xcode).
    case development
    /// Installed from TestFlight.
    case testFlight
    /// Downloaded from the App Store — and the answer whenever the build type
    /// can't be determined, since showing no samples is the safe mistake.
    case appStore

    /// Whether the sample parishes, their events and times, and the sample
    /// funding appeals may appear — always labeled "Example".
    var showsSampleContent: Bool { self != .appStore }

    /// Whether Settings lists the usability-testing and teaching-review tools.
    var showsTesterTools: Bool { self != .appStore }

    /// What the app assumes before `resolve()` returns: development in Debug
    /// builds and under UI tests, which never come from the App Store, and
    /// the App Store otherwise, so nothing sample flashes up on a reader's
    /// screen while StoreKit answers.
    static func launchDefault(arguments: [String] = CommandLine.arguments) -> AppDistribution {
        #if DEBUG
        return .development
        #else
        return arguments.contains("-AndemosUITesting") ? .development : .appStore
        #endif
    }

    /// Maps the App Store's signed environment to a distribution. Anything
    /// unknown — or no environment at all — is treated as the App Store.
    static func from(_ environment: AppStore.Environment?) -> AppDistribution {
        switch environment {
        case .xcode?: .development
        case .sandbox?: .testFlight
        default: .appStore
        }
    }

    /// Works out the distribution once at launch. Debug builds and UI tests
    /// answer at once; otherwise StoreKit's app transaction says where the
    /// app came from. An error — offline on first launch, for instance — or
    /// an unverified transaction counts as the App Store.
    static func resolve(arguments: [String] = CommandLine.arguments) async -> AppDistribution {
        let fallback = launchDefault(arguments: arguments)
        guard fallback == .appStore else { return fallback }
        do {
            switch try await AppTransaction.shared {
            case .verified(let transaction):
                return from(transaction.environment)
            case .unverified:
                return .appStore
            }
        } catch {
            return .appStore
        }
    }
}
