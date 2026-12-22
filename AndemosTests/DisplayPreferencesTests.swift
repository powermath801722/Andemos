//
//  DisplayPreferencesTests.swift
//  AndemosTests
//
//  Display, text, and haptics settings start by following the iPhone and the
//  season, survive a relaunch, reset cleanly, and keep the app still when
//  haptics are off. The pane is declared once and found by search.
//

import Foundation
import SwiftUI
import Testing
@testable import Andemos

@MainActor
@Suite("Display, text, and haptics")
struct DisplayPreferencesTests {

    private func defaults() throws -> UserDefaults {
        try #require(UserDefaults(suiteName: "DisplayPreferencesTests.\(UUID().uuidString)"))
    }

    @Test func defaultsFollowTheIPhoneAndTheSeason() throws {
        let preferences = DisplayPreferences(defaults: try defaults())
        #expect(preferences == .default)
        #expect(preferences.appearance == .automatic)
        #expect(preferences.appearance.colorScheme == nil)
        #expect(preferences.usesSystemTextSize)
        #expect(preferences.appliedTextSize == nil)
        #expect(!preferences.boldText)
        #expect(preferences.ink == .standard)
        #expect(preferences.accent == .season)
        #expect(preferences.accent.palette == nil)
        #expect(preferences.haptics == HapticSettings(isOn: true, strength: .standard, prayerBeads: true))
        #expect(!preferences.reducesMotion)
    }

    @Test func everySettingSurvivesARelaunch() throws {
        let defaults = try defaults()
        var preferences = DisplayPreferences()
        preferences.appearance = .dark
        preferences.usesSystemTextSize = false
        preferences.textSize = .accessibility2
        preferences.boldText = true
        preferences.ink = .warm
        preferences.accent = .marian
        preferences.haptics = HapticSettings(isOn: true, strength: .strong, prayerBeads: false)
        preferences.reducesMotion = true
        preferences.save(to: defaults)

        let reloaded = DisplayPreferences(defaults: defaults)
        #expect(reloaded == preferences)
        #expect(reloaded.appliedTextSize == .accessibility2)
        #expect(reloaded.appearance.colorScheme == .dark)
    }

    @Test func resetReturnsEveryKeyToItsDefault() throws {
        let defaults = try defaults()
        var preferences = DisplayPreferences()
        preferences.appearance = .light
        preferences.ink = .highContrast
        preferences.accent = .oxblood
        preferences.haptics.isOn = false
        preferences.save(to: defaults)

        DisplayPreferences.reset(in: defaults)

        #expect(DisplayPreferences(defaults: defaults) == .default)
        for key in DisplayPreferences.Key.all {
            #expect(defaults.object(forKey: key) == nil, "\(key) was left behind")
        }
    }

    @Test func unreadableValuesFallBackToTheDefaults() throws {
        let defaults = try defaults()
        defaults.set("sepia", forKey: DisplayPreferences.Key.ink)
        defaults.set("neon", forKey: DisplayPreferences.Key.accent)
        defaults.set(99, forKey: DisplayPreferences.Key.textSizeIndex)
        let preferences = DisplayPreferences(defaults: defaults)
        #expect(preferences.ink == .standard)
        #expect(preferences.accent == .season)
        // Out of range clamps to the largest size rather than failing.
        #expect(preferences.textSize == DisplayPreferences.textSizes.last)
    }

    @Test func textSizeSliderCoversEveryDynamicTypeSize() {
        #expect(DisplayPreferences.textSizes.first == .xSmall)
        #expect(DisplayPreferences.textSizes.last == .accessibility5)
        for (index, size) in DisplayPreferences.textSizes.enumerated() {
            #expect(DisplayPreferences.index(of: size) == index)
            #expect(DisplayPreferences.size(at: index) == size)
        }
        #expect(DisplayPreferences.size(at: -3) == .xSmall)
    }

    @Test func hapticsOffSilencesEveryMoment() {
        for strength in HapticStrength.allCases {
            let off = HapticSettings(isOn: false, strength: strength, prayerBeads: true)
            #expect(off.feedback(for: .bead) == nil)
            #expect(off.feedback(for: .recorded) == nil)
            #expect(off.feedback(for: .success) == nil)
        }
    }

    @Test func prayerBeadsHaveTheirOwnSwitch() {
        let noBeads = HapticSettings(isOn: true, strength: .standard, prayerBeads: false)
        #expect(noBeads.feedback(for: .bead) == nil)
        #expect(noBeads.feedback(for: .recorded) != nil)
        #expect(noBeads.feedback(for: .success) != nil)
    }

    @Test func standardStrengthKeepsAndemosHapticsAsTheyWere() {
        let standard = HapticSettings()
        #expect(standard.feedback(for: .bead) == .selection)
        #expect(standard.feedback(for: .recorded) == .impact(weight: .light))
        #expect(standard.feedback(for: .success) == .success)
    }

    @Test func strengthChangesTheTap() {
        let light = HapticSettings(isOn: true, strength: .light, prayerBeads: true)
        let strong = HapticSettings(isOn: true, strength: .strong, prayerBeads: true)
        let standard = HapticSettings()
        #expect(light.feedback(for: .recorded) != standard.feedback(for: .recorded))
        #expect(strong.feedback(for: .recorded) != standard.feedback(for: .recorded))
        #expect(light.feedback(for: .bead) != standard.feedback(for: .bead))
        #expect(strong.feedback(for: .bead) != standard.feedback(for: .bead))
        #expect(light.feedback(for: .success) != standard.feedback(for: .success))
    }

    @Test func reduceMotionCombinesWithTheSystem() {
        var preferences = DisplayPreferences()
        #expect(!preferences.reducesMotion(system: false))
        #expect(preferences.reducesMotion(system: true))
        preferences.reducesMotion = true
        #expect(preferences.reducesMotion(system: false))
    }

    @Test func everyFixedAccentHasAPalette() {
        #expect(!AccentChoice.fixed.contains(.season))
        #expect(AccentChoice.fixed.count == AccentChoice.allCases.count - 1)
        for choice in AccentChoice.fixed {
            #expect(choice.palette != nil, "\(choice) has no colors")
        }
    }

    @Test func thePaneIsListedAndFoundBySearch() {
        #expect(SettingsSection.you.panes.contains(.display))
        for word in ["dark mode", "text size", "bold", "haptics", "warm", "accent", "reduce motion"] {
            #expect(SettingsPane.search(word).contains(.display), "\(word) did not find the pane")
        }
    }
}
