//
//  DisplayPreferences.swift
//  Andemos
//
//  How Andemos looks, reads, and feels in the hand: appearance, text size and
//  weight, the color of the letters, the accent, haptics, and motion.
//
//  Each value lives under its own `UserDefaults` key, so the Settings pane
//  can bind to it with `@AppStorage` and the root view applies it app-wide
//  (`View.andemosDisplayPreferences()`). Absent means the default, so a fresh
//  install — and Reset — follow the iPhone and the liturgical season.
//

import SwiftUI

/// Light, dark, or the iPhone's own appearance.
nonisolated enum AppearanceMode: String, CaseIterable, Identifiable, Sendable {
    case automatic
    case light
    case dark

    var id: String { rawValue }

    var title: String {
        switch self {
        case .automatic: String(localized: "Automatic")
        case .light: String(localized: "Light", comment: "Appearance option: light color scheme.")
        case .dark: String(localized: "Dark")
        }
    }

    /// Nil follows the system.
    var colorScheme: ColorScheme? {
        switch self {
        case .automatic: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

/// The color of the letters, for every text style in the design system.
nonisolated enum ReadingInk: String, CaseIterable, Identifiable, Sendable {
    /// The system's label colors.
    case standard
    /// A brown-black ink on the page, gentler for long prayers; cream in the dark.
    case warm
    /// Pure black or white, with darker secondary text.
    case highContrast

    var id: String { rawValue }

    var title: String {
        switch self {
        case .standard: String(localized: "Standard")
        case .warm: String(localized: "Warm ink")
        case .highContrast: String(localized: "Higher contrast")
        }
    }

    var detail: String {
        switch self {
        case .standard: String(localized: "The iPhone’s own text colors")
        case .warm: String(localized: "Softer, like ink on paper, for long prayers")
        case .highContrast: String(localized: "Darker letters in light, brighter in dark")
        }
    }
}

/// The accent for tints and filled controls. By default it follows the
/// liturgical season; a reader may keep one of a few fixed colors instead.
nonisolated enum AccentChoice: String, CaseIterable, Identifiable, Sendable {
    case season
    case forest
    case marian
    case brass
    case oxblood
    case slate

    var id: String { rawValue }

    var title: String {
        switch self {
        case .season: String(localized: "Follow the liturgical season")
        case .forest: String(localized: "Forest")
        case .marian: String(localized: "Marian blue")
        case .brass: String(localized: "Brass")
        case .oxblood: String(localized: "Oxblood")
        case .slate: String(localized: "Slate")
        }
    }

    /// The fixed accents, in the order the picker shows them.
    static let fixed: [AccentChoice] = allCases.filter { $0 != .season }
}

/// How firmly Andemos taps back.
nonisolated enum HapticStrength: String, CaseIterable, Identifiable, Sendable {
    case light
    case standard
    case strong

    var id: String { rawValue }

    var title: String {
        switch self {
        case .light: String(localized: "haptics.strength.light", defaultValue: "Light", comment: "Haptic strength option: a gentle, soft vibration (not the light color appearance).")
        case .standard: String(localized: "Standard")
        case .strong: String(localized: "Strong")
        }
    }
}

/// The moments Andemos answers with a tap.
nonisolated enum AndemosHaptic: Sendable {
    /// Moving to the next bead of the Rosary.
    case bead
    /// A practice recorded from its row.
    case recorded
    /// Something finished: the day's practices, a course session.
    case success
    /// Reaching a decade's large bead, where its mystery is announced: a
    /// little firmer than a bead, so the fingers feel the new decade.
    case decade
    /// The turn between breathing in and breathing out in a guided prayer.
    case breath
}

/// The haptics settings the whole app reads.
nonisolated struct HapticSettings: Equatable, Sendable {
    var isOn = true
    var strength: HapticStrength = .standard
    var prayerBeads = true

    /// The feedback for a moment, or nil when the reader has turned it off.
    func feedback(for haptic: AndemosHaptic) -> SensoryFeedback? {
        guard isOn else { return nil }
        switch haptic {
        case .bead:
            guard prayerBeads else { return nil }
            return switch strength {
            case .light: .impact(flexibility: .soft, intensity: 0.4)
            case .standard: .selection
            case .strong: .impact(flexibility: .rigid, intensity: 0.8)
            }
        case .recorded:
            return switch strength {
            case .light: .impact(weight: .light, intensity: 0.5)
            case .standard: .impact(weight: .light)
            // A heavy tap, softened a little: firm without a jolt.
            case .strong: .impact(weight: .heavy, intensity: 0.75)
            }
        case .success:
            return switch strength {
            case .light: .impact(flexibility: .soft, intensity: 0.6)
            case .standard, .strong: .success
            }
        case .decade:
            guard prayerBeads else { return nil }
            return switch strength {
            case .light: .impact(flexibility: .soft, intensity: 0.6)
            case .standard: .impact(weight: .medium, intensity: 0.7)
            case .strong: .impact(weight: .heavy, intensity: 0.8)
            }
        case .breath:
            return switch strength {
            case .light: .impact(flexibility: .soft, intensity: 0.3)
            case .standard: .impact(flexibility: .soft, intensity: 0.5)
            case .strong: .impact(flexibility: .soft, intensity: 0.75)
            }
        }
    }
}

/// Every display, text, and haptics setting, read from and written to
/// `UserDefaults`.
nonisolated struct DisplayPreferences: Equatable, Sendable {
    var appearance: AppearanceMode = .automatic
    /// Follow the iPhone's Text Size; when false, `textSize` applies.
    var usesSystemTextSize = true
    var textSize: DynamicTypeSize = .large
    var boldText = false
    var ink: ReadingInk = .standard
    var accent: AccentChoice = .season
    var haptics = HapticSettings()
    /// Calmer transitions in Andemos, whatever the system setting.
    var reducesMotion = false

    static let `default` = DisplayPreferences()

    /// The keys, shared with the `@AppStorage` properties that bind to them.
    enum Key {
        static let appearance = "display.appearance"
        static let usesSystemTextSize = "display.usesSystemTextSize"
        static let textSizeIndex = "display.textSizeIndex"
        static let boldText = "display.boldText"
        static let ink = "display.ink"
        static let accent = "display.accent"
        static let hapticsOn = "haptics.isOn"
        static let hapticStrength = "haptics.strength"
        static let prayerBeadHaptics = "haptics.prayerBeads"
        static let reducesMotion = "motion.reduce"

        static let all = [
            appearance, usesSystemTextSize, textSizeIndex, boldText, ink, accent,
            hapticsOn, hapticStrength, prayerBeadHaptics, reducesMotion
        ]
    }

    /// Every Dynamic Type size, smallest first, for the in-app slider.
    static let textSizes = DynamicTypeSize.allCases

    /// The slider position of a size.
    static func index(of size: DynamicTypeSize) -> Int {
        textSizes.firstIndex(of: size) ?? textSizes.firstIndex(of: .large) ?? 0
    }

    /// The size at a slider position, clamped to the range.
    static func size(at index: Int) -> DynamicTypeSize {
        textSizes[min(max(index, 0), textSizes.count - 1)]
    }

    init() {}

    init(defaults: UserDefaults) {
        func bool(_ key: String, _ fallback: Bool) -> Bool {
            defaults.object(forKey: key) as? Bool ?? fallback
        }
        appearance = defaults.string(forKey: Key.appearance).flatMap(AppearanceMode.init) ?? .automatic
        usesSystemTextSize = bool(Key.usesSystemTextSize, true)
        textSize = (defaults.object(forKey: Key.textSizeIndex) as? Int).map(Self.size(at:)) ?? .large
        boldText = bool(Key.boldText, false)
        ink = defaults.string(forKey: Key.ink).flatMap(ReadingInk.init) ?? .standard
        accent = defaults.string(forKey: Key.accent).flatMap(AccentChoice.init) ?? .season
        haptics = HapticSettings(
            isOn: bool(Key.hapticsOn, true),
            strength: defaults.string(forKey: Key.hapticStrength).flatMap(HapticStrength.init) ?? .standard,
            prayerBeads: bool(Key.prayerBeadHaptics, true)
        )
        reducesMotion = bool(Key.reducesMotion, false)
    }

    func save(to defaults: UserDefaults) {
        defaults.set(appearance.rawValue, forKey: Key.appearance)
        defaults.set(usesSystemTextSize, forKey: Key.usesSystemTextSize)
        defaults.set(Self.index(of: textSize), forKey: Key.textSizeIndex)
        defaults.set(boldText, forKey: Key.boldText)
        defaults.set(ink.rawValue, forKey: Key.ink)
        defaults.set(accent.rawValue, forKey: Key.accent)
        defaults.set(haptics.isOn, forKey: Key.hapticsOn)
        defaults.set(haptics.strength.rawValue, forKey: Key.hapticStrength)
        defaults.set(haptics.prayerBeads, forKey: Key.prayerBeadHaptics)
        defaults.set(reducesMotion, forKey: Key.reducesMotion)
    }

    /// Back to the defaults: every key removed, so Andemos follows the iPhone again.
    static func reset(in defaults: UserDefaults) {
        for key in Key.all {
            defaults.removeObject(forKey: key)
        }
    }

    /// The Dynamic Type size to apply, or nil to leave the system's.
    var appliedTextSize: DynamicTypeSize? { usesSystemTextSize ? nil : textSize }

    /// Whether motion is reduced, combining Andemos's setting with the system's.
    func reducesMotion(system: Bool) -> Bool { system || reducesMotion }
}
