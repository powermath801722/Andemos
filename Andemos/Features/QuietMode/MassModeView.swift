//
//  MassModeView.swift
//  Andemos
//
//  Quiet Mode and Mass Mode are separate experiences that share a visual style:
//  the season's own background, dark and dimmed for church, in the reader's
//  ink, and one info sheet (`MassModeInfo`) that explains them both.
//
//  Neither is ever activated by location. Location is not reliable evidence that
//  someone is at Mass, and inferring it would collect sensitive data for no good
//  reason.
//

import SwiftUI

/// A minimal interface for the duration of Mass.
///
/// It suppresses prompts. It does not administer, replace, or record the reception
/// of the Eucharist, and it makes no claim about confession or disposition.
struct MassModeView: View {
    let environment: AppEnvironment

    @Environment(\.dismiss) private var dismiss
    @Environment(\.andemosReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var isWritingReflection = false
    @State private var reflection = ""
    @State private var isShowingPrayer = false

    private var day: LiturgicalDay? { environment.liturgicalCalendar.day(for: AndemosClock.now) }

    var body: some View {
        ZStack {
            // The season's own page, as everywhere in Andemos — its wash, today's
            // feast halo, and its drawing — in its dark form: violet in Advent
            // and Lent, sage in Ordinary Time, red on Pentecost.
            AndemosScreenBackground()
            // Then dimmed toward the foot of the screen, where the words and
            // buttons sit, so it stays calm enough for a church and the text
            // never competes with the drawing.
            LinearGradient(
                colors: [.black.opacity(0.1), .black.opacity(0.45)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            .accessibilityHidden(true)

            // The page scrolls when large text needs more than a screen; the
            // spacers still center it on a screen when it fits.
            GeometryReader { proxy in
                ScrollView {
                    page
                        .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        // Dark whatever the reader's appearance (see `andemosDisplayPreferences`),
        // and resolved dark here too, so the season's colors take their
        // night form on this page.
        .environment(\.colorScheme, .dark)
        .preferredColorScheme(.dark)
        .sheet(isPresented: $isWritingReflection) {
            reflectionSheet
                // Dark, like the page it rises over.
                .andemosDisplayPreferences(appliesAppearance: false)
        }
    }

    /// Everything on the page, centered when it fits on one screen.
    private var page: some View {
        VStack(spacing: AndemosSpacing.large) {
            if !isShowingPrayer { Spacer() }

            VStack(spacing: AndemosSpacing.medium) {
                LatinCross()
                    .fill(AndemosColors.accent)
                    .frame(width: 34, height: 72)
                    .accessibilityHidden(true)

                Text("Mass Mode")
                    .font(.andemosSerif(.title2))
                    .foregroundStyle(.primary)

                Text("Andemos will stay out of the way.")
                    .font(.andemos(.subheadline))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .foregroundStyle(.secondary)

                if let day {
                    HStack(spacing: AndemosSpacing.small) {
                        Circle()
                            .fill(LiturgicalTheme.resolve(day.color).vestment)
                            .frame(width: 8, height: 8)
                            .accessibilityHidden(true)
                        Text(day.title)
                            .font(.andemosSerif(.footnote))
                            .foregroundStyle(.primary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.top, AndemosSpacing.small)
                }
            }
            .accessibilityElement(children: .combine)

            if let prayer = PrayerLibrary.prayer(id: "prayer.anima-christi") {
                Button {
                    andemosAnimated(reduceMotion: reduceMotion, duration: AndemosMotion.quietModeEntry) { isShowingPrayer.toggle() }
                } label: {
                    Label(isShowingPrayer ? "Hide prayer" : "A prayer after Communion", systemImage: "hands.and.sparkles")
                        .font(.andemos(.footnote).weight(.semibold))
                        .foregroundStyle(AndemosColors.accent)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .buttonStyle(.plain)

                if isShowingPrayer {
                    // The whole prayer, every line; the page scrolls
                    // around it at large text sizes.
                    VStack(spacing: AndemosSpacing.medium) {
                            Text(prayer.title)
                                .font(.andemosSerif(.title3).weight(.semibold))
                                .foregroundStyle(AndemosColors.accent)
                            Text(prayer.text)
                                .font(.andemosSerif(.body))
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                                .fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity)
                    .transition(.opacity)
                }
            }

            if !isShowingPrayer {
                Spacer()
                suppressionNotes
            }

            VStack(spacing: AndemosSpacing.medium) {
                // The whole capsule is the button; before, only the words
                // inside the gold bar answered a tap.
                Button {
                    isWritingReflection = true
                } label: {
                    Text("End Mass Mode")
                        .font(.andemos(.body).weight(.semibold))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, AndemosSpacing.xSmall)
                        .foregroundStyle(AndemosColors.onAccent)
                }
                .buttonStyle(.glassProminent)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
                .tint(AndemosColors.accent)

                Button { dismiss() } label: {
                    Text("Leave without a reflection")
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .font(.andemos(.subheadline))
                .foregroundStyle(.secondary)
                .buttonStyle(.plain)
            }
        }
        .padding(AndemosSpacing.large)
        .frame(maxWidth: AndemosLayout.readingWidth)
    }

    /// What Mass Mode holds back, hidden while the prayer is open.
    private var suppressionNotes: some View {
        VStack(spacing: AndemosSpacing.medium) {
            VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                suppressionRow("No donation prompts")
                suppressionRow("No points, streaks, or badges")
                suppressionRow("No promotional notifications from Andemos")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(dynamicTypeSize.isAccessibilitySize ? AndemosSpacing.medium : AndemosSpacing.standard)
            // A dark card washed with the season's accent, so it belongs to
            // the page around it in every season — the emphasis surface is
            // ivory in Christmas and Easter Time — with the reader's ink on top.
            .background {
                RoundedRectangle(cornerRadius: AndemosRadius.large)
                    .fill(AndemosColors.surface.opacity(0.8))
                    .overlay {
                        RoundedRectangle(cornerRadius: AndemosRadius.large)
                            .fill(AndemosColors.accent.opacity(0.1))
                    }
            }
            .overlay {
                RoundedRectangle(cornerRadius: AndemosRadius.large)
                    .strokeBorder(AndemosColors.accent.opacity(0.3), lineWidth: 1)
            }

            // An honest limit, in a line; the rest is in the info sheet.
            AndemosInfoLine(
                "Your device’s notifications and Focus are unchanged.",
                label: "About Mass Mode",
                title: "About Mass Mode",
                identifier: "massMode.info"
            ) {
                MassModeInfo()
            }
        }
    }

    /// A checkmark and what is held back. At the largest text sizes the mark
    /// sits above the words, so "notifications" keeps the card's full width
    /// instead of breaking mid-word beside it.
    @ViewBuilder
    private func suppressionRow(_ text: LocalizedStringResource) -> some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                    Image(systemName: "checkmark")
                        .foregroundStyle(AndemosColors.accent)
                        .accessibilityHidden(true)
                    Text(text)
                }
            } else {
                Label {
                    Text(text)
                } icon: {
                    Image(systemName: "checkmark")
                        .foregroundStyle(AndemosColors.accent)
                }
            }
        }
        .font(.andemos(.subheadline))
        .foregroundStyle(.primary)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var reflectionSheet: some View {
        NavigationStack {
            AndemosForm {
                Section {
                    TextField(
                        "Anything you want to remember",
                        text: $reflection,
                        axis: .vertical
                    )
                    .lineLimit(4...12)
                } header: {
                    Text("A private reflection")
                } footer: {
                    AndemosInfoLine("Optional, and visible only to you.", label: "About reflections", title: "About your reflection") {
                        AndemosInfoSection("Where it goes", symbol: "book.closed",
                            "A saved reflection goes to your private journal in Practice.")
                        AndemosInfoSection("Who can read it", symbol: "lock",
                            "Only you. Andemos doesn’t send reflections to a parish, to another person, or to an AI service.")
                        AndemosInfoWhy(.innerLifeIsYours, "What you carry away from Mass is yours alone.")
                    }
                }
            }
            .andemosHidesNavigationBarOnScroll()
            .navigationTitle("Afterward")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Skip") { finish(saving: false) }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { finish(saving: true) }
                        .disabled(
                            reflection.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        )
                }
            }
        }
        .presentationDetents([.medium])
    }

    private func finish(saving: Bool) {
        if saving {
            environment.perform {
                try environment.practiceEngine.saveReflection(reflection, on: Date())
            }
        }
        reflection = ""
        isWritingReflection = false
        dismiss()
    }
}

/// What Mass Mode and Quiet Mode do and don't do — shared by Mass Mode and
/// the Quiet Mode & Mass Mode settings.
struct MassModeInfo: View {
    var body: some View {
        AndemosInfoSection("Mass Mode", symbol: "moon.stars",
            "A still, dark page for the length of Mass: no donation prompts, no points, streaks, or badges, and no promotional notifications from Andemos.",
            "End it afterward to write a private reflection, or leave without one.")
        AndemosInfoSection("Quiet Mode", symbol: "speaker.slash",
            "Hides appeals and offers throughout Andemos — the funding request on Home and the offer of plans in Learn — until you turn it off.")
        AndemosInfoSection("An honest limit", symbol: "bell.slash",
            "Both silence only Andemos’s own prompts. They don’t change your device’s notifications or your Focus settings; use a Focus to silence your iPhone.")
        AndemosInfoSection("Never automatic", symbol: "location.slash",
            "Andemos never turns either on by location. Where you are is no proof that you are at Mass, and guessing would collect sensitive data for no good reason.")
        AndemosInfoWhy(.sacramentsAreProtected, "At Mass the app should disappear. Nothing in Andemos competes with the liturgy, and Andemos never records that you were there.")
    }
}
