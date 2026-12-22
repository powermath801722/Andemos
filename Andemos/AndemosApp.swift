//
//  AndemosApp.swift
//  Andemos
//
//  Created by Jacob Ignatius Lain on 10/14/26.
//

import AppIntents
import SwiftData
import SwiftUI

@main
struct AndemosApp: App {
    @State private var launcher: AndemosLauncher

    /// Set by the UI tests. Animations are switched off so XCTest never waits
    /// on — or loses count of — the tab bar's spring and Liquid Glass morphs,
    /// which otherwise logs "animationDidStop without a matching
    /// animationDidStart" and can stall or flake a run.
    private let isUITesting = CommandLine.arguments.contains("-AndemosUITesting")

    /// Set when Andemos is only the host for the unit tests. The tests build
    /// their own stores, so the app shows nothing and does no launch work —
    /// no StoreKit requests, no Home Screen icon change and its system alert,
    /// no onboarding — which keeps the run fast and free of interruptions.
    private let isHostingUnitTests =
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
        && !CommandLine.arguments.contains("-AndemosUITesting")

    init() {
        if isUITesting {
            UIView.setAnimationsEnabled(false)
        }
        // UI tests that create accounts or walk through onboarding start
        // from an empty store each run, so no earlier run can change the result.
        // The unit-test host never touches the reader's store either.
        let hostsUnitTests = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
            && !CommandLine.arguments.contains("-AndemosUITesting")
        let launcher = AndemosLauncher(
            usesInMemoryStore: hostsUnitTests || CommandLine.arguments.contains("-AndemosUITestingFreshStore")
        )
        _launcher = State(initialValue: launcher)

        // App Intents reach the store through the launcher, which may still
        // be showing the recovery screen.
        AppDependencyManager.shared.add(dependency: launcher)
        AndemosShortcuts.updateAppShortcutParameters()

        // Navigation bar titles in EB Garamond, like every other heading.
        AndemosTypeface.applyToNavigationBars()
    }

    var body: some Scene {
        WindowGroup {
            if isHostingUnitTests {
                Color.clear
            } else {
                switch launcher.state {
                case .ready(let container, let environment):
                    AndemosRootView(environment: environment)
                        .modelContainer(container)
                        .transaction { transaction in
                            if isUITesting {
                                transaction.disablesAnimations = true
                                transaction.animation = nil
                            }
                        }
                case .failed(let message):
                    StoreRecoveryView(message: message, launcher: launcher)
                }
            }
        }
    }
}
