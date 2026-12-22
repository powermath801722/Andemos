//
//  MoreView.swift
//  Andemos
//
//  What has no home in the five main tabs: the account, the liturgical
//  calendar, Quiet Mode and Mass Mode, and Settings.
//
//  Every screen in Andemos has one home. Prayer and the saints live in Learn;
//  the journal, intentions, and Impact in Practice; the parish in Parish.
//  More does not repeat them — only Home's shortcuts and the Library point
//  across, so the places people go most are one tap away.
//

import SwiftUI

struct MoreView: View {
    @Bindable var environment: AppEnvironment

    var body: some View {
        AndemosList {
            Section {
                // The card is the link, so the whole card is one real button
                // for touch, VoiceOver, and Switch Control. It draws its own
                // chevron, so the list's indicator is hidden.
                NavigationLink {
                    AccountSettingsView(environment: environment)
                } label: {
                    AccountSummaryCard(environment: environment)
                }
                .navigationLinkIndicatorVisibility(.hidden)
                .buttonStyle(.plain)
                .accessibilityLabel("Account")
                .accessibilityIdentifier("more.account")
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            QuickSettingsSection(environment: environment)

            Section {
                NavigationLink {
                    LiturgicalCalendarView(environment: environment)
                } label: {
                    SettingsRowLabel(title: "Calendar", symbol: "calendar", tint: FormationTheme.scripture.tint)
                }
            }

            QuietAndMassModeSections(environment: environment)

            Section {
                NavigationLink {
                    SettingsView(environment: environment)
                } label: {
                    SettingsRowLabel(title: "Settings", symbol: "gearshape", tint: AndemosColors.mutedInk)
                }
            }
        }
        .andemosListBackground()
        .navigationTitle("More")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Who is signed in, and how Andemos is set up right now, on today's color.
struct AccountSummaryCard: View {
    let environment: AppEnvironment

    var body: some View {
        let profile = (try? environment.accountStore.profile()) ?? nil
        let day = environment.liturgicalCalendar.day(for: AndemosClock.now)

        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            HStack(spacing: AndemosSpacing.medium) {
                if let profile {
                    ProfileAvatar(profile: profile, size: 52)
                } else {
                    AndemosIcon(variant: .seasonal)
                        .frame(width: 52, height: 52)
                        .clipShape(Circle())
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text("Account")
                        .font(.andemos(.caption).weight(.semibold))
                        .textCase(nil)
                        .foregroundStyle(AndemosColors.onEmphasisSurface.opacity(0.75))
                    Text(profile.map { "Peace be with you, \($0.displayName.split(separator: " ").first.map(String.init) ?? $0.displayName)" } ?? "Peace be with you")
                        .font(.andemosSerif(.title3))
                        .foregroundStyle(AndemosColors.onEmphasisSurface)
                    HStack(spacing: AndemosSpacing.xSmall + 2) {
                        if let day, day.hasFeastColor {
                            // Today's celebration in its own color, on the
                            // season-colored card.
                            Circle()
                                .fill(LiturgicalTheme.resolve(day.color).vestment)
                                .frame(width: 8, height: 8)
                                .overlay { Circle().strokeBorder(AndemosColors.onEmphasisSurface.opacity(0.6), lineWidth: 0.5) }
                                .accessibilityHidden(true)
                        }
                        Text(day.map { day in
                            day.hasFeastColor
                                ? "\(day.season.title) · \(day.plainRankTitle)"
                                : day.season.title
                        } ?? "Andemos")
                            .font(.andemos(.caption).weight(.semibold))
                            .foregroundStyle(AndemosColors.onEmphasisSurface.opacity(0.8))
                    }
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.andemos(.footnote).weight(.semibold))
                    .foregroundStyle(AndemosColors.onEmphasisSurface.opacity(0.6))
                    .accessibilityHidden(true)
            }

            Text(profile == nil ? "Sign in or create an account" : "Your profile, plan, and patron saint")
                .font(.andemos(.footnote).weight(.medium))
                .foregroundStyle(AndemosColors.onEmphasisSurface.opacity(0.85))
                // Clear of the cross in the lower corner at any text size.
                .padding(.trailing, AndemosSpacing.large)
        }
        .padding(AndemosSpacing.large)
        .background(AndemosColors.emphasisSurface, in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous))
        // In the lower corner, clear of the rounded edge and the chevron.
        .overlay(alignment: .bottomTrailing) {
            LatinCross(thickness: 0.3, transomPosition: 0.33)
                .fill(AndemosColors.feastAccent.mix(with: .white, by: 0.35).opacity(0.75))
                .frame(width: 12, height: 18)
                .padding(.trailing, AndemosSpacing.large)
                .padding(.bottom, AndemosSpacing.large)
                .accessibilityHidden(true)
        }
    }
}

/// The settings people change most, as real controls rather than badges on
/// the account card.
struct QuickSettingsSection: View {
    @Bindable var environment: AppEnvironment

    @State private var isChoosingParish = false

    private var preferences: ReflectionPreferences {
        (try? environment.parishStore.reflectionPreferences()) ?? .default
    }

    private var parish: ParishReference? {
        (try? environment.parishStore.activeParish(at: Date())) ?? nil
    }

    var body: some View {
        Section("Quick settings") {
            Button {
                isChoosingParish = true
            } label: {
                // The parish's name under the title, in full, rather than
                // cut short beside it.
                HStack {
                    SettingsRowLabel(
                        title: "My parish",
                        symbol: "building.2",
                        tint: FormationTheme.sacramentalLife.tint,
                        subtitle: .verbatim(parish?.name ?? String(localized: "Choose"))
                    )
                    Image(systemName: "chevron.right")
                        .font(.andemos(.footnote).weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .accessibilityHidden(true)
                }
                .accessibilityElement(children: .combine)
            }
            .tint(.primary)
            .accessibilityIdentifier("more.parish")

            Toggle(isOn: Binding(
                get: { preferences.recordsVirtuePoints },
                set: { value in
                    var updated = preferences
                    updated.recordsVirtuePoints = value
                    environment.perform { try environment.parishStore.setReflectionPreferences(updated) }
                }
            )) {
                SettingsRowLabel(title: "Count Virtue Points", symbol: "leaf", tint: FormationTheme.virtue.tint)
            }
            .tint(AndemosColors.accent)
        }
        .sheet(isPresented: $isChoosingParish) {
            ParishContextSheet(environment: environment)
                .andemosDisplayPreferences()
        }
    }
}
