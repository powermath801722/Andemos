//
//  AndemosRootView.swift
//  Andemos
//
//  Five destinations and More, in a floating Liquid Glass tab bar. More holds
//  the account, the calendar, Quiet Mode and Mass Mode, and Settings. Every
//  tab but Home has a back button to Home on its first screen; pages pushed
//  within a tab have the system back button. The tab bar always stays in
//  full; the navigation bar slides away as the reader scrolls down a page
//  and returns, back button and all, back at the top. While it is away, a
//  floating glass back button does the same thing
//  (`andemosHidesNavigationBarOnScroll()`).
//

import AuthenticationServices
import SwiftData
import SwiftUI

enum AndemosTab: String, CaseIterable, Identifiable, Hashable {
    case home
    case practice
    case parish
    case give
    case learn
    case more

    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: String(localized: "Home")
        case .practice: String(localized: "Practice")
        case .parish: String(localized: "Parish")
        case .give: String(localized: "Give")
        case .learn: String(localized: "Learn")
        case .more: String(localized: "More")
        }
    }

    /// Outline variants. The tab bar fills the selected one.
    var symbol: String {
        switch self {
        case .home: "house"
        case .practice: "checkmark.circle"
        case .parish: "building.2"
        case .give: "heart"
        case .learn: "book.closed"
        case .more: "ellipsis.circle"
        }
    }
}

struct AndemosRootView: View {
    @Bindable var environment: AppEnvironment

    @State private var selectedTab: AndemosTab = .home
    @State private var isTabBarMinimized = false
    /// Tabs built so far; each is created on first visit and then kept, so
    /// switching back returns to where the reader was.
    @State private var openedTabs: Set<AndemosTab> = [.home]
    /// The instant the liturgical day is computed for. Refreshed on return to
    /// the foreground and at midnight, so the season's color changes on time.
    @State private var now = Date()
    /// Bumped when the reader taps the tab they are already on.
    @State private var stackResets: [AndemosTab: Int] = [:]

    @Environment(\.scenePhase) private var scenePhase

    /// The day the app shows: the tester's date if one is set, else today.
    private var liturgicalDay: LiturgicalDay? {
        environment.liturgicalCalendar.day(for: environment.testDate == nil ? now : AndemosClock.now)
    }

    /// The real day, for the Home Screen icon, which never follows a test date.
    private var realLiturgicalDay: LiturgicalDay? {
        environment.liturgicalCalendar.day(for: now)
    }

    /// The color the Home Screen icon should wear: today's theme color, or the
    /// primary green icon when the reader has turned matching off.
    private var homeScreenIconColor: LiturgicalColor {
        environment.matchesAppIconToDay ? (realLiturgicalDay?.themeColor ?? .green) : .green
    }

    var body: some View {
        // Each tab keeps its own navigation stack alive, built the first time
        // it is opened. A plain container rather than `TabView`: with six tabs
        // on iPhone, `TabView` moves the fifth and sixth into UIKit's own
        // "More" navigation controller, which stacks a second navigation bar
        // and back button over Learn and More.
        ZStack {
            ForEach(AndemosTab.allCases) { tab in
                if openedTabs.contains(tab) {
                    let isSelected = tab == selectedTab
                    NavigationStack {
                        rootView(for: tab)
                            // Every tab but Home keeps a way back to Home, so a
                            // page reached from Home — even one on another tab —
                            // always has a back button. It sits on the tab's
                            // first screen only; pushed pages keep their single
                            // system back button, so the two never appear together.
                            .toolbar {
                                if tab != .home {
                                    ToolbarItem(placement: .topBarLeading) {
                                        Button {
                                            selectedTab = .home
                                        } label: {
                                            Label("Home", systemImage: "chevron.backward")
                                        }
                                        .accessibilityLabel("Back to Home")
                                        .accessibilityIdentifier("tab.backToHome")
                                    }
                                }
                            }
                            // One title style on every tab.
                            .navigationBarTitleDisplayMode(.inline)
                        // The tab bar stays full size: as a pill it covered the
                        // last button on most pages and took an extra tap to
                        // switch tabs.
                    }
                    // Tapping the tab you're on goes back to its first screen,
                    // as in Apple's apps: a new identity rebuilds the stack.
                    // A new test date rebuilds it too, so every page
                    // recomputes its day.
                    .id(TabStackIdentity(resets: stackResets[tab, default: 0], testDate: environment.testDate))
                    // The floating back button on a tab's first screen goes
                    // to Home, as the bar's does — on every tab but Home.
                    .environment(\.andemosTabOffersHome, tab != .home)
                    // Switching back to a tab shows its bar again.
                    .environment(\.andemosTabIsSelected, isSelected)
                    // Every scroll view and list in the tab — and on every page
                    // pushed inside it — ends its content above the floating
                    // bar, so the last line is never hidden beneath it. The
                    // margin is inherited through the stack, unlike a safe-area
                    // inset, which the stack's pages did not receive.
                    .contentMargins(.bottom, AndemosTabBar.reservedHeight + AndemosSpacing.large, for: .scrollContent)
                    // The scroll indicator ends there too, so the reader can
                    // see how far the page runs — top to bottom — without the
                    // indicator sliding under the tab bar.
                    .contentMargins(.bottom, AndemosTabBar.reservedHeight, for: .scrollIndicators)
                    .scrollIndicators(.visible, axes: .vertical)
                    // Pages scroll up and down only; a card a fraction too wide
                    // must never let a page drift sideways under the thumb.
                    .scrollBounceBehavior(.basedOnSize, axes: .horizontal)
                    .opacity(isSelected ? 1 : 0)
                    .allowsHitTesting(isSelected)
                    .accessibilityHidden(!isSelected)
                }
            }
        }
        // A preview is never mistaken for today: while one is on, every tab
        // says so and offers the way back.
        .safeAreaInset(edge: .top, spacing: 0) {
            VStack(spacing: 0) {
                if let testDate = environment.testDate {
                    TestDateBanner(date: testDate) { environment.testDate = nil }
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
                if let preview = environment.seasonPreview {
                    SeasonPreviewBanner(occasion: preview) { environment.seasonPreview = nil }
                        .transition(.move(edge: .top).combined(with: .opacity))
                }
            }
        }
        // Floats over the content, which scrolls beneath the glass and stops
        // above it thanks to the content margin on each tab's stack.
        .overlay(alignment: .bottom) {
            AndemosTabBar(selection: $selectedTab, isMinimized: $isTabBarMinimized) { tab in
                stackResets[tab, default: 0] += 1
            }
                // Stays put behind the keyboard instead of riding above it.
                .ignoresSafeArea(.keyboard, edges: .bottom)
        }
        .onChange(of: environment.requestedTab) { _, tab in
            guard let tab else { return }
            selectedTab = tab
            environment.requestedTab = nil
        }
        .onChange(of: selectedTab, initial: true) { _, tab in
            openedTabs.insert(tab)
            // Each destination opens with the full bar showing.
            isTabBarMinimized = false
        }
        // Every tab can reach study pages, saints, and Impact, which read the
        // environment to add practices and record reflections.
        .environment(environment)
        .tint(AndemosColors.accent)
        .task {
            environment.bootstrap()
            // Xcode, TestFlight, or the App Store: decides whether the sample
            // parishes appear. Awaited here, after the first frame, so the
            // interface never waits on StoreKit.
            await environment.resolveDistribution()
        }
        // Prayers, devotions, and saints in Spotlight, once per content change.
        .task { await AndemosSpotlight.indexIfNeeded() }
        .task {
            // Prices and the plan come from the App Store, never a saved flag.
            await environment.membershipStore.load()
        }
        .task {
            await environment.verifyAppleCredential()
            // Sent when the reader stops using Sign in with Apple with Andemos.
            for await _ in NotificationCenter.default.notifications(named: ASAuthorizationAppleIDProvider.credentialRevokedNotification) {
                await environment.verifyAppleCredential()
            }
        }
        .task(id: HomeScreenIconRequest(color: homeScreenIconColor, isActive: scenePhase == .active)) {
            // Today's real color — never the season preview — so the Home
            // Screen icon always matches the date. iOS cancels an icon change
            // asked for before the app is active (as it is while launching),
            // so this waits for the active phase and asks again each time the
            // app comes back, until the icon matches.
            guard scenePhase == .active else { return }
            await SeasonalAppIconUpdater.apply(homeScreenIconColor)
        }
        .task {
            // Fired by the system at midnight and on time-zone or clock changes.
            for await _ in NotificationCenter.default.notifications(named: UIApplication.significantTimeChangeNotification) {
                now = Date()
            }
        }
        // The widgets follow every recorded practice, the calendar setting,
        // and the turn of the day.
        .onChange(of: WidgetSnapshotTrigger(
            practices: environment.practiceEngine.revision,
            transfers: environment.transfersSolemnitiesToSunday,
            nation: environment.nationalCalendar.id,
            day: Calendar.current.startOfDay(for: now)
        ), initial: true) {
            AndemosWidgetSnapshot.publish(from: environment, at: now)
        }
        .onChange(of: scenePhase) { _, phase in
            // A visit can lapse while the app is backgrounded, so expiry is
            // re-evaluated on return rather than trusted from the last launch.
            if phase == .active {
                now = Date()
                environment.refreshVisitExpiry()
                Task { await environment.verifyAppleCredential() }
            }
        }
        // First launch: the welcome, the bishops' conference, and an
        // optional account.
        .fullScreenCover(isPresented: Binding(
            get: { !environment.hasCompletedOnboarding },
            set: { if !$0 { environment.hasCompletedOnboarding = true } }
        )) {
            OnboardingView(environment: environment)
                .liturgicalEnvironment(liturgicalDay, colorOverride: environment.seasonPreview?.color, occasionOverride: environment.seasonPreview)
                .andemosDisplayPreferences()
        }
        // A prayer opened from Siri or Shortcuts.
        .sheet(item: $environment.requestedPrayer) { prayer in
            NavigationStack {
                PrayerDetailView(prayer: prayer)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { environment.requestedPrayer = nil }
                        }
                    }
            }
            .liturgicalEnvironment(liturgicalDay, colorOverride: environment.seasonPreview?.color, occasionOverride: environment.seasonPreview)
            .andemosDisplayPreferences()
        }
        // A chaplet, novena, or the Stations opened from Siri or Spotlight.
        .sheet(item: $environment.requestedDevotion) { devotion in
            NavigationStack {
                DevotionDetailView(
                    devotion: devotion,
                    day: DevotionCalendar.novenaDay(of: devotion, on: AndemosClock.now, options: environment.liturgicalCalendar.options)
                )
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { environment.requestedDevotion = nil }
                    }
                }
            }
            .liturgicalEnvironment(liturgicalDay, colorOverride: environment.seasonPreview?.color, occasionOverride: environment.seasonPreview)
            .andemosDisplayPreferences()
        }
        // A saint opened from Siri or Spotlight.
        .sheet(item: $environment.requestedSaint) { row in
            NavigationStack {
                Group {
                    switch row.destination {
                    case .entry(let entry): SaintIndexEntryView(entry: entry)
                    case .profile(let profile): SaintDetailView(saint: profile)
                    case .witness(let witness): NationalWitnessView(witness: witness)
                    }
                }
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Done") { environment.requestedSaint = nil }
                    }
                }
            }
            .liturgicalEnvironment(liturgicalDay, colorOverride: environment.seasonPreview?.color, occasionOverride: environment.seasonPreview)
            .andemosDisplayPreferences()
        }
        // One Mass Mode, presented here whichever control asks for it.
        .fullScreenCover(isPresented: $environment.isMassModePresented) {
            MassModeView(environment: environment)
                .liturgicalEnvironment(liturgicalDay, colorOverride: environment.seasonPreview?.color, occasionOverride: environment.seasonPreview)
                // Text size, letters, and haptics as everywhere; always dark.
                .andemosDisplayPreferences(appliesAppearance: false)
        }
        .alert(
            "Your parish visit has ended",
            isPresented: Binding(
                get: { environment.visitExpiredNotice },
                set: { if !$0 { environment.visitExpiredNotice = false } }
            )
        ) {
            Button("OK") { environment.visitExpiredNotice = false }
        } message: {
            Text("Andemos is showing your home parish again. You can start a new visit at any time.")
        }
        .andemosErrorAlert(environment)
        // Sources, PDFs, and parish websites open inside Andemos.
        .inAppBrowsing()
        // Outermost, so the tab bar tint, every tab, and every sheet presented
        // from within them resolve `AndemosColors` accents against today's color.
        .liturgicalEnvironment(liturgicalDay, colorOverride: environment.seasonPreview?.color, occasionOverride: environment.seasonPreview)
        .animation(.easeInOut(duration: AndemosMotion.parishStateChange), value: environment.seasonPreview)
        // The reader's appearance, text size, letter color, accent, haptics,
        // and motion settings, for every tab, sheet, and cover.
        .andemosDisplayPreferences()
    }

    @ViewBuilder
    private func rootView(for tab: AndemosTab) -> some View {
        switch tab {
        case .home:
            HomeView(
                environment: environment,
                onSelectPractice: { selectedTab = .practice },
                onSelectParish: { selectedTab = .parish },
                onSelectGive: { selectedTab = .give }
            )
        case .practice:
            PracticeView(environment: environment)
        case .parish:
            ParishView(environment: environment)
        case .give:
            GivingView()
        case .learn:
            FormationView()
        case .more:
            MoreView(environment: environment)
        }
    }
}

/// What the widget snapshot depends on.
private struct WidgetSnapshotTrigger: Equatable {
    let practices: Int
    let transfers: Bool
    let nation: String
    let day: Date
}

/// What the Home Screen icon depends on: the color, and whether the app is
/// active, since iOS only changes the icon for an active app.
private struct HomeScreenIconRequest: Equatable {
    let color: LiturgicalColor
    let isActive: Bool
}

// MARK: - Season preview banner

/// "Previewing Lent — not today", with a button back to today.
struct SeasonPreviewBanner: View {
    let occasion: LiturgicalOccasion
    let onReturnToToday: () -> Void

    var body: some View {
        HStack(spacing: AndemosSpacing.small) {
            Image(systemName: "eye")
                .accessibilityHidden(true)
            Text("Previewing \(occasion.title) — not today")
                .font(.andemos(.footnote).weight(.semibold))
                .lineLimit(2)
            Spacer(minLength: AndemosSpacing.small)
            Button("Today", action: onReturnToToday)
                .font(.andemos(.footnote).weight(.bold))
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .tint(AndemosColors.onEmphasisSurface)
                .accessibilityIdentifier("preview.returnToToday")
        }
        .foregroundStyle(AndemosColors.onEmphasisSurface)
        .padding(.horizontal, AndemosSpacing.standard)
        .padding(.vertical, AndemosSpacing.small)
        .background(AndemosColors.emphasisSurface)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("preview.banner")
    }
}

/// Says, on every tab, that the app is showing a test date, with the way back.
struct TestDateBanner: View {
    let date: Date
    let onReturnToToday: () -> Void

    var body: some View {
        HStack(spacing: AndemosSpacing.small) {
            Image(systemName: "calendar.badge.clock")
                .accessibilityHidden(true)
            Text("Testing \(date.formatted(date: .abbreviated, time: .omitted)) — not today")
                .font(.andemos(.footnote).weight(.semibold))
                .lineLimit(2)
            Spacer(minLength: AndemosSpacing.small)
            Button("Today", action: onReturnToToday)
                .font(.andemos(.footnote).weight(.bold))
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
                .tint(AndemosColors.onEmphasisSurface)
                .accessibilityIdentifier("testDate.returnToToday")
        }
        .foregroundStyle(AndemosColors.onEmphasisSurface)
        .padding(.horizontal, AndemosSpacing.standard)
        .padding(.vertical, AndemosSpacing.small)
        .background(AndemosColors.emphasisSurface)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("testDate.banner")
    }
}

/// A tab's navigation stack identity: rebuilt on a re-tap and on a new test date.
private struct TabStackIdentity: Hashable {
    let resets: Int
    let testDate: Date?
}

// MARK: - Previews

/// The whole app over a throwaway in-memory store, optionally previewing an
/// occasion of the liturgical year.
private struct AndemosRootPreview: View {
    @State private var container: ModelContainer?
    @State private var environment: AppEnvironment?

    init(occasion: LiturgicalOccasion?) {
        let container = try? ModelContainer(
            for: Schema(AndemosSchema.models),
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        let environment = container.map { AppEnvironment(context: $0.mainContext) }
        environment?.seasonPreview = occasion
        environment?.hasCompletedOnboarding = true
        _container = State(initialValue: container)
        _environment = State(initialValue: environment)
    }

    var body: some View {
        if let container, let environment {
            AndemosRootView(environment: environment)
                .modelContainer(container)
        } else {
            ContentUnavailableView("Preview store unavailable", systemImage: "exclamationmark.triangle")
        }
    }
}

#Preview("Andemos — today") {
    AndemosRootPreview(occasion: nil)
}

#Preview("Andemos — Lent") {
    AndemosRootPreview(occasion: .lent)
}

#Preview("Andemos — Pentecost") {
    AndemosRootPreview(occasion: .pentecost)
}

#Preview("Andemos — Easter Time") {
    AndemosRootPreview(occasion: .easterSeason)
}
