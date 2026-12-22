//
//  AndemosDisplay.swift
//  Andemos
//
//  Applies the reader's display, text, and haptics settings
//  (`DisplayPreferences`) to the whole app, through the design system rather
//  than screen by screen:
//
//  - Letter color: the environment's foreground styles are `ReadingColor`s,
//    so every `Text` — and every `.secondary` and `.tertiary` — takes the
//    chosen ink, and `AndemosColors.mutedText` follows it too.
//  - Accent: `SeasonalColor` resolves `.accent` and `.onAccent` from a fixed
//    choice when there is one, so `AndemosColors.accent` and every tint follow.
//  - Haptics: `andemosHaptic(_:trigger:)` is the one way Andemos taps back, and it
//    stays silent when haptics are off.
//  - Motion: `andemosReduceMotion` combines the system's Reduce Motion with Andemos's.
//

import SwiftUI
import UIKit

// MARK: - Environment

private nonisolated struct ReadingInkKey: EnvironmentKey {
    static let defaultValue = ReadingInk.standard
}

private nonisolated struct AccentChoiceKey: EnvironmentKey {
    static let defaultValue = AccentChoice.season
}

private nonisolated struct HapticSettingsKey: EnvironmentKey {
    static let defaultValue = HapticSettings()
}

private nonisolated struct AndemosReduceMotionKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    /// The color of the letters.
    nonisolated var andemosReadingInk: ReadingInk {
        get { self[ReadingInkKey.self] }
        set { self[ReadingInkKey.self] = newValue }
    }

    /// A fixed accent in place of the season's, or `.season`.
    nonisolated var andemosAccent: AccentChoice {
        get { self[AccentChoiceKey.self] }
        set { self[AccentChoiceKey.self] = newValue }
    }

    /// Whether, and how firmly, Andemos taps back.
    nonisolated var andemosHaptics: HapticSettings {
        get { self[HapticSettingsKey.self] }
        set { self[HapticSettingsKey.self] = newValue }
    }

    /// Reduce Motion: the system's setting or Andemos's own. Read this rather
    /// than `accessibilityReduceMotion`, which only knows the system's.
    nonisolated var andemosReduceMotion: Bool {
        get { self[AndemosReduceMotionKey.self] }
        set { self[AndemosReduceMotionKey.self] = newValue }
    }
}

// MARK: - Letter color

/// A text color that follows the reader's chosen ink, in light and dark.
nonisolated struct ReadingColor: ShapeStyle, Hashable {
    enum Role: Hashable, Sendable {
        case primary
        case secondary
        case tertiary
        /// Eyebrows, disclosures, and citations.
        case muted
    }

    let role: Role

    func resolve(in environment: EnvironmentValues) -> Color.ResolvedHDR {
        Self.color(role, ink: environment.andemosReadingInk).resolveHDR(in: environment)
    }

    /// Every pair is at least 4.5:1 against Andemos's pages and cards, except
    /// tertiary, which — like the system's — is for what may recede.
    static func color(_ role: Role, ink: ReadingInk) -> Color {
        switch (ink, role) {
        case (.standard, .primary): Color(uiColor: .label)
        // Solid rather than the system's translucent secondary, which fell
        // to about 3.2:1 on the seasons' light pages.
        case (.standard, .secondary): dynamic(light: (84, 84, 90), dark: (174, 174, 180))
        case (.standard, .tertiary): Color(uiColor: .tertiaryLabel)
        case (.standard, .muted): dynamic(light: (84, 96, 90), dark: (156, 167, 161))

        // Brown-black ink on the page, cream in the dark.
        case (.warm, .primary): dynamic(light: (58, 42, 30), dark: (240, 228, 208))
        case (.warm, .secondary): dynamic(light: (104, 84, 66), dark: (204, 188, 164))
        case (.warm, .tertiary): dynamic(light: (154, 136, 116), dark: (150, 136, 118))
        case (.warm, .muted): dynamic(light: (106, 85, 66), dark: (194, 176, 152))

        case (.highContrast, .primary): dynamic(light: (0, 0, 0), dark: (255, 255, 255))
        case (.highContrast, .secondary): dynamic(light: (50, 50, 52), dark: (226, 226, 230))
        case (.highContrast, .tertiary): dynamic(light: (92, 92, 96), dark: (176, 176, 182))
        case (.highContrast, .muted): dynamic(light: (52, 62, 58), dark: (208, 216, 211))
        }
    }
}

// MARK: - Accent

extension AccentChoice {
    /// The fixed accent and the color drawn on it; nil for the season's.
    nonisolated var palette: (accent: Color, onAccent: Color)? {
        switch self {
        case .season:
            nil
        case .forest:
            (LiturgicalTheme.resolve(.green).accent, LiturgicalTheme.resolve(.green).onAccent)
        case .marian:
            (dynamic(light: (36, 70, 128), dark: (142, 174, 224)), dynamic(light: (248, 250, 253), dark: (12, 20, 36)))
        case .brass:
            (LiturgicalTheme.resolve(.gold).accent, LiturgicalTheme.resolve(.gold).onAccent)
        case .oxblood:
            (dynamic(light: (112, 32, 36), dark: (214, 130, 126)), dynamic(light: (253, 245, 244), dark: (30, 10, 10)))
        case .slate:
            (dynamic(light: (64, 74, 86), dark: (176, 188, 202)), dynamic(light: (248, 249, 251), dark: (16, 20, 26)))
        }
    }
}

// MARK: - Haptics

extension View {
    /// Taps back for a moment in Andemos, honoring the reader's haptics settings:
    /// nothing at all when haptics are off, and no bead taps when prayer
    /// beads are off. Every haptic in the app goes through here.
    ///
    /// - Parameter condition: Whether a change of `trigger` deserves a tap —
    ///   only a practice being recorded, for instance, not one undone.
    func andemosHaptic<T: Equatable>(
        _ haptic: AndemosHaptic,
        trigger: T,
        when condition: @escaping (_ old: T, _ new: T) -> Bool = { _, _ in true }
    ) -> some View {
        modifier(AndemosHapticModifier(haptic: haptic, trigger: trigger, condition: condition))
    }
}

private struct AndemosHapticModifier<Trigger: Equatable>: ViewModifier {
    let haptic: AndemosHaptic
    let trigger: Trigger
    let condition: (Trigger, Trigger) -> Bool

    @Environment(\.andemosHaptics) private var settings

    func body(content: Content) -> some View {
        content.sensoryFeedback(trigger: trigger) { old, new in
            condition(old, new) ? settings.feedback(for: haptic) : nil
        }
    }
}

// MARK: - Applying the settings

extension View {
    /// Applies the reader's display, text, haptics, and motion settings to
    /// this view. Used at the root, and again on the content of every sheet
    /// and cover: a presentation takes its text size and appearance from the
    /// system, not from the view that presents it.
    ///
    /// - Parameter appliesAppearance: False for Mass Mode and what it
    ///   presents, which are always dark.
    func andemosDisplayPreferences(appliesAppearance: Bool = true) -> some View {
        modifier(AndemosDisplayPreferencesModifier(appliesAppearance: appliesAppearance))
    }
}

private struct AndemosDisplayPreferencesModifier: ViewModifier {
    private typealias Key = DisplayPreferences.Key

    let appliesAppearance: Bool

    @AppStorage(Key.appearance) private var appearance = AppearanceMode.automatic
    @AppStorage(Key.usesSystemTextSize) private var usesSystemTextSize = true
    @AppStorage(Key.textSizeIndex) private var textSizeIndex = DisplayPreferences.index(of: .large)
    @AppStorage(Key.boldText) private var boldText = false
    @AppStorage(Key.ink) private var ink = ReadingInk.standard
    @AppStorage(Key.accent) private var accent = AccentChoice.season
    @AppStorage(Key.hapticsOn) private var hapticsOn = true
    @AppStorage(Key.hapticStrength) private var hapticStrength = HapticStrength.standard
    @AppStorage(Key.prayerBeadHaptics) private var prayerBeads = true
    @AppStorage(Key.reducesMotion) private var reducesMotion = false

    @Environment(\.accessibilityReduceMotion) private var systemReducesMotion

    func body(content: Content) -> some View {
        // Values captured up front, so the environment transforms below
        // close over plain values rather than the modifier.
        let textSize = usesSystemTextSize ? nil : DisplayPreferences.size(at: textSizeIndex)
        let boldText = boldText

        content
            // Bold Text — the app's or the system's — for Andemos's own
            // typefaces, which don't follow `legibilityWeight` on their own.
            .modifier(AndemosBoldText())
            // Andemos's reading face for any text that names no font of its
            // own: list rows, form fields, buttons, labels.
            .font(.andemos(.body))
            // Primary, secondary, and tertiary: every `Text` and every
            // hierarchical style resolves to the reader's ink.
            .foregroundStyle(
                ReadingColor(role: .primary),
                ReadingColor(role: .secondary),
                ReadingColor(role: .tertiary)
            )
            .environment(\.andemosReadingInk, ink)
            .environment(\.andemosAccent, accent)
            .environment(\.andemosHaptics, HapticSettings(isOn: hapticsOn, strength: hapticStrength, prayerBeads: prayerBeads))
            .environment(\.andemosReduceMotion, systemReducesMotion || reducesMotion)
            // Transforms rather than conditional modifiers, so changing a
            // setting never rebuilds the tree and loses the reader's place.
            .transformEnvironment(\.dynamicTypeSize) { size in
                if let textSize { size = textSize }
            }
            .transformEnvironment(\.legibilityWeight) { weight in
                if boldText { weight = .bold }
            }
            // Mass Mode asks for dark here rather than in its own view: an
            // outer `nil` preference would otherwise win over it.
            .preferredColorScheme(appliesAppearance ? appearance.colorScheme : .dark)
    }
}

/// Turns Bold Text into bold letters for the bundled typefaces. The system
/// fonts thicken on their own when `legibilityWeight` is bold; custom fonts
/// need to be asked.
private struct AndemosBoldText: ViewModifier {
    @Environment(\.legibilityWeight) private var legibilityWeight

    func body(content: Content) -> some View {
        content.bold(legibilityWeight == .bold)
    }
}

// MARK: - Construction

/// A color with a light and a dark value, from 0–255 components.
private nonisolated func dynamic(
    light: (Double, Double, Double),
    dark: (Double, Double, Double)
) -> Color {
    let light = UIColor(red: light.0 / 255, green: light.1 / 255, blue: light.2 / 255, alpha: 1)
    let dark = UIColor(red: dark.0 / 255, green: dark.1 / 255, blue: dark.2 / 255, alpha: 1)
    return Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? dark : light
    })
}
