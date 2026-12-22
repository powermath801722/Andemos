//
//  DisplaySettingsView.swift
//  Andemos
//
//  Settings › Display, text, and haptics: in the manner of the Settings app's
//  Display & Brightness and Accessibility panes. Every control writes a
//  `DisplayPreferences` key through `@AppStorage`; the root applies them all
//  (`andemosDisplayPreferences()`), so the previews here — and the pane itself —
//  change the moment a setting does.
//

import SwiftUI

struct DisplaySettingsView: View {
    private typealias Key = DisplayPreferences.Key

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
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.liturgicalTheme) private var theme

    @State private var hapticTrial = 0
    @State private var isConfirmingReset = false

    var body: some View {
        AndemosList {
            appearanceSection
            textSection
            inkSection
            accentSection
            hapticsSection
            motionSection

            Section {
                Button("Reset to defaults", systemImage: "arrow.counterclockwise") {
                    isConfirmingReset = true
                }
                .accessibilityIdentifier("display.reset")
            } footer: {
                Text("Back to your iPhone’s settings and the season’s color.")
            }
        }
        .andemosListBackground()
        .navigationTitle("Display, text, and haptics")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Reset display, text, and haptics?", isPresented: $isConfirmingReset, titleVisibility: .visible) {
            Button("Reset", role: .destructive) {
                DisplayPreferences.reset(in: .standard)
            }
        }
    }

    // MARK: - Appearance

    private var appearanceSection: some View {
        Section {
            // Side by side, as in Display & Brightness; one under another at
            // the largest sizes, so no name is cut short.
            let layout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: AndemosSpacing.standard))
                : AnyLayout(HStackLayout(alignment: .top, spacing: AndemosSpacing.standard))
            layout {
                ForEach(AppearanceMode.allCases) { mode in
                    AppearanceOption(mode: mode, isSelected: appearance == mode) {
                        appearance = mode
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, AndemosSpacing.small)
        } header: {
            Text("Appearance")
        } footer: {
            Text("Automatic follows your iPhone. Mass Mode always stays dark.")
        }
    }

    // MARK: - Text

    private var textSection: some View {
        Section {
            TextSample()

            Toggle(isOn: $usesSystemTextSize) {
                SettingsRowLabel(title: "Use iPhone text size", symbol: "iphone", tint: AndemosColors.mutedInk)
            }
            .tint(AndemosColors.accent)
            .accessibilityIdentifier("display.systemTextSize")

            if !usesSystemTextSize {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Text(Self.sizeName(DisplayPreferences.size(at: textSizeIndex)))
                        .font(.andemos(.subheadline).weight(.semibold))
                        .foregroundStyle(.secondary)
                    Slider(
                        value: Binding(
                            get: { Double(textSizeIndex) },
                            set: { textSizeIndex = Int($0.rounded()) }
                        ),
                        in: 0...Double(DisplayPreferences.textSizes.count - 1),
                        step: 1
                    ) {
                        Text("Text size")
                    } minimumValueLabel: {
                        Image(systemName: "textformat.size.smaller").accessibilityHidden(true)
                    } maximumValueLabel: {
                        Image(systemName: "textformat.size.larger").accessibilityHidden(true)
                    }
                    .tint(AndemosColors.accent)
                    .accessibilityValue(Self.sizeName(DisplayPreferences.size(at: textSizeIndex)))
                    .accessibilityIdentifier("display.textSize")
                }
                .padding(.vertical, AndemosSpacing.xSmall)
            }

            Toggle(isOn: $boldText) {
                SettingsRowLabel(title: "Bold text", symbol: "bold", tint: AndemosColors.mutedInk)
            }
            .tint(AndemosColors.accent)
            .accessibilityIdentifier("display.boldText")
        } header: {
            Text("Text")
        } footer: {
            Text(usesSystemTextSize
                 ? "Andemos follows Text Size in your iPhone’s settings."
                 : "Only Andemos changes. Your iPhone’s Text Size stays as it is.")
        }
    }

    /// A plain name for each step of the slider.
    static func sizeName(_ size: DynamicTypeSize) -> String {
        switch size {
        case .xSmall: String(localized: "Extra small")
        case .small: String(localized: "Small")
        case .medium: String(localized: "Medium")
        case .large: String(localized: "Default")
        case .xLarge: String(localized: "Large")
        case .xxLarge: String(localized: "Larger")
        case .xxxLarge: String(localized: "Largest")
        case .accessibility1: String(localized: "Larger accessibility size 1")
        case .accessibility2: String(localized: "Larger accessibility size 2")
        case .accessibility3: String(localized: "Larger accessibility size 3")
        case .accessibility4: String(localized: "Larger accessibility size 4")
        case .accessibility5: String(localized: "Larger accessibility size 5")
        @unknown default: String(localized: "Custom")
        }
    }

    // MARK: - Letter color

    private var inkSection: some View {
        Section {
            ForEach(ReadingInk.allCases) { option in
                Button {
                    ink = option
                } label: {
                    // The sample above the words at the largest sizes, so
                    // "Standard" keeps the row's width instead of breaking
                    // mid-word beside it.
                    let layout = dynamicTypeSize.isAccessibilitySize
                        ? AnyLayout(VStackLayout(alignment: .leading, spacing: AndemosSpacing.small))
                        : AnyLayout(HStackLayout(spacing: AndemosSpacing.medium))
                    layout {
                        // Each sample is drawn in its own ink.
                        Text(verbatim: "Aa")
                            .font(.andemosSerif(.title2))
                            .foregroundStyle(ReadingColor(role: .primary))
                            .frame(minWidth: 44)
                            .padding(.vertical, AndemosSpacing.xSmall)
                            .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.small / 1.5, style: .continuous))
                            .overlay {
                                RoundedRectangle(cornerRadius: AndemosRadius.small / 1.5, style: .continuous)
                                    .strokeBorder(AndemosColors.hairline, lineWidth: 1)
                            }
                            .environment(\.andemosReadingInk, option)
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(option.title)
                                .foregroundStyle(ReadingColor(role: .primary))
                            Text(option.detail)
                                .font(.andemos(.footnote))
                                .foregroundStyle(ReadingColor(role: .secondary))
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .environment(\.andemosReadingInk, option)
                        Spacer(minLength: 0)
                        if ink == option {
                            Image(systemName: "checkmark")
                                .font(.andemos(.body).weight(.semibold))
                                .foregroundStyle(AndemosColors.accent)
                                .accessibilityHidden(true)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(ink == option ? .isSelected : [])
                .accessibilityIdentifier("display.ink.\(option.rawValue)")
            }
        } header: {
            Text("Letter color")
        } footer: {
            Text("For every page in Andemos. Warm ink is gentler on the eyes during long prayers.")
        }
    }

    // MARK: - Accent

    private var accentSection: some View {
        Section {
            Button {
                accent = .season
            } label: {
                HStack(spacing: AndemosSpacing.medium) {
                    SettingsIcon(symbol: "leaf", tint: theme.accent)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(AccentChoice.season.title)
                        Text("Today: \(theme.color.title)")
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    if accent == .season {
                        Image(systemName: "checkmark")
                            .font(.andemos(.body).weight(.semibold))
                            .foregroundStyle(AndemosColors.accent)
                            .accessibilityHidden(true)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(accent == .season ? .isSelected : [])
            .accessibilityIdentifier("display.accent.season")

            VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                Text("Or keep one color all year")
                    .font(.andemos(.subheadline))
                    .foregroundStyle(.secondary)
                HStack(spacing: 0) {
                    ForEach(AccentChoice.fixed) { choice in
                        AccentSwatch(choice: choice, isSelected: accent == choice) {
                            accent = choice
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
                if accent != .season {
                    Text(accent.title)
                        .font(.andemos(.subheadline).weight(.semibold))
                        .foregroundStyle(AndemosColors.accent)
                }
            }
            .padding(.vertical, AndemosSpacing.xSmall)
        } header: {
            Text("Accent")
        } footer: {
            Text("Buttons and highlights. Pages still wear the season’s color.")
        }
    }

    // MARK: - Haptics

    private var hapticsSection: some View {
        Section {
            Toggle(isOn: $hapticsOn) {
                SettingsRowLabel(title: "Haptics", symbol: "hand.tap", tint: FormationTheme.mission.tint)
            }
            .tint(AndemosColors.accent)
            .accessibilityIdentifier("display.haptics")

            if hapticsOn {
                Picker(selection: $hapticStrength) {
                    ForEach(HapticStrength.allCases) { Text($0.title).tag($0) }
                } label: {
                    SettingsRowLabel(title: "Strength", symbol: "waveform", tint: FormationTheme.mission.tint)
                }
                .pickerStyle(.menu)
                .accessibilityIdentifier("display.hapticStrength")

                Toggle(isOn: $prayerBeads) {
                    SettingsRowLabel(
                        title: "Prayer beads",
                        symbol: "circle.dotted",
                        tint: FormationTheme.prayer.tint,
                        subtitle: "A light tap for each bead of the Rosary"
                    )
                }
                .tint(AndemosColors.accent)
                .accessibilityIdentifier("display.prayerBeads")

                Button {
                    hapticTrial += 1
                } label: {
                    SettingsRowLabel(title: "Feel it", symbol: "hand.point.up.left", tint: FormationTheme.mission.tint)
                }
                .andemosHaptic(.recorded, trigger: hapticTrial)
            }
        } header: {
            Text("Haptics")
        } footer: {
            Text(hapticsOn
                 ? "Andemos taps back when you record a practice, finish a session, or move along the Rosary."
                 : "Andemos stays still in your hand.")
        }
    }

    // MARK: - Motion

    private var motionSection: some View {
        Section {
            Toggle(isOn: Binding(
                get: { reducesMotion || systemReducesMotion },
                set: { reducesMotion = $0 }
            )) {
                SettingsRowLabel(title: "Reduce motion in Andemos", symbol: "circle.dotted.and.circle", tint: FormationTheme.sacramentalLife.tint)
            }
            .tint(AndemosColors.accent)
            .disabled(systemReducesMotion)
            .accessibilityIdentifier("display.reduceMotion")
        } header: {
            Text("Motion")
        } footer: {
            Text(systemReducesMotion
                 ? "On, because Reduce Motion is on in your iPhone’s settings."
                 : "Pages change without sliding or springing. Seasonal drawings are in Liturgical calendar.")
        }
    }
}

// MARK: - Appearance option

/// A small Andemos page in one appearance, with a round check beneath, as in
/// Display & Brightness.
private struct AppearanceOption: View {
    let mode: AppearanceMode
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: AndemosSpacing.small) {
                thumbnail
                    .frame(width: 74, height: 120)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(isSelected ? AndemosColors.accent : AndemosColors.hairline, lineWidth: isSelected ? 2.5 : 1)
                    }
                Text(mode.title)
                    .font(.andemos(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
                    .multilineTextAlignment(.center)
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.andemos(.title3))
                    .foregroundStyle(isSelected ? AnyShapeStyle(AndemosColors.accent) : AnyShapeStyle(.tertiary))
            }
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(mode.title)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("display.appearance.\(mode.rawValue)")
    }

    @ViewBuilder
    private var thumbnail: some View {
        switch mode {
        case .light:
            MiniPage().environment(\.colorScheme, .light)
        case .dark:
            MiniPage().environment(\.colorScheme, .dark)
        case .automatic:
            // Half light, half dark.
            ZStack {
                MiniPage().environment(\.colorScheme, .light)
                MiniPage().environment(\.colorScheme, .dark)
                    .mask(alignment: .trailing) {
                        Rectangle().frame(width: 37)
                    }
            }
        }
    }
}

/// A page of Andemos in miniature: the season's background, a card with lines
/// of text in the reader's ink, and an accent button.
private struct MiniPage: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Capsule().fill(ReadingColor(role: .primary)).frame(width: 34, height: 5)
            VStack(alignment: .leading, spacing: 4) {
                Capsule().fill(ReadingColor(role: .primary)).frame(height: 4)
                Capsule().fill(ReadingColor(role: .secondary)).frame(width: 30, height: 4)
                Capsule().fill(ReadingColor(role: .secondary)).frame(width: 38, height: 4)
            }
            .padding(6)
            .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: 6, style: .continuous))
            Spacer(minLength: 0)
            Capsule().fill(AndemosColors.accent).frame(height: 10)
        }
        .padding(8)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(AndemosColors.seasonalBackground)
    }
}

// MARK: - Accent swatch

private struct AccentSwatch: View {
    let choice: AccentChoice
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Circle()
                .fill(choice.palette?.accent ?? AndemosColors.accent)
                .frame(width: 34, height: 34)
                .overlay {
                    if isSelected {
                        Image(systemName: "checkmark")
                            .font(.andemos(.footnote).weight(.bold))
                            .foregroundStyle(choice.palette?.onAccent ?? AndemosColors.onAccent)
                    }
                }
                .padding(4)
                .overlay {
                    Circle().strokeBorder(isSelected ? (choice.palette?.accent ?? AndemosColors.accent) : .clear, lineWidth: 2)
                }
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(choice.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
        .accessibilityIdentifier("display.accent.\(choice.rawValue)")
    }
}

// MARK: - Text sample

/// A morning prayer in Andemos's own styles, so the text settings show at once.
private struct TextSample: View {
    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text("Morning offering").andemosEyebrow()
            Text("O Jesus, through the Immaculate Heart of Mary").andemosHeadline()
            Text("I offer you my prayers, works, joys, and sufferings of this day.")
                .andemosBody()
            Text("Traditional prayer").andemosDisclosure()
        }
        .padding(.vertical, AndemosSpacing.small)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Sample text")
    }
}

#Preview {
    NavigationStack {
        DisplaySettingsView()
    }
    .andemosDisplayPreferences()
}
