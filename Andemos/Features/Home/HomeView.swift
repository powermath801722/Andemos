//
//  HomeView.swift
//  Andemos
//
//  Three distinct zones: today's invitation, the next few practices, and the
//  living parish. Not a long stack of identical rounded cards. Above them, a
//  small grid of shortcuts sorts the rest of Andemos into ten places, each one
//  tap away (`HomeShortcutGrid`).
//

import SwiftUI

struct HomeView: View {
    let environment: AppEnvironment
    let onSelectPractice: () -> Void
    let onSelectParish: () -> Void
    let onSelectGive: () -> Void

    @Environment(\.andemosReduceMotion) private var reduceMotion

    private var liturgicalDay: LiturgicalDay? {
        environment.liturgicalCalendar.day(for: today)
    }

    /// Quiet Mode removes promotional content, including funding appeals.
    private var isQuiet: Bool {
        environment.isQuietModeEnabled
    }

    private var preferences: ReflectionPreferences {
        (try? environment.parishStore.reflectionPreferences()) ?? .default
    }

    /// How many practices Home shows before deferring to the Practice tab.
    private let previewCount = 3

    private var today: Date { AndemosClock.now }

    /// Reads use `try?` because they run during view-body evaluation, where
    /// recording an error would mutate observable state mid-update.
    private var practices: [DailyPractice] {
        (try? environment.practiceEngine.dailyPractices(on: today)) ?? []
    }

    @Namespace private var transitions
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AndemosSpacing.xLarge) {
                // Today in the Church first: the day, its Scripture, the
                // prayer of the hour and today's witness. The shortcuts
                // follow, so at the largest text sizes the day is still the
                // first thing on the screen.
                VStack(alignment: .leading, spacing: AndemosSpacing.large) {
                    masthead
                    todayHero
                    momentsRow
                }
                if let profile = (try? environment.accountStore.profile()) ?? nil,
                   let patron = environment.memberStore.patronFeastToday(today) {
                    PatronFeastCard(saint: patron, name: profile.displayName.split(separator: " ").first.map(String.init))
                }
                prayWithTheChurch
                VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                    AndemosSectionLabel(text: "Shortcuts")
                    HomeShortcutGrid(environment: environment)
                }
                practiceZone
                parishZone
                // Sample appeals only, so only where samples may appear
                // (development and TestFlight); never in an App Store copy.
                if !isQuiet && environment.distribution.showsSampleContent {
                    needZone
                }
            }
            .padding(AndemosSpacing.large)
            .andemosPage()
        }
        // Practices swipe to record, as in a list.
        .swipeActionsContainer()
        .andemosScreenBackground()
        .navigationTitle("Andemos")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Pray with the Church

    /// The novena under way, tonight's O Antiphon, the season's prayers —
    /// three at most, and the way to all of them.
    private var prayWithTheChurch: some View {
        let items = DevotionCalendar.today(today, liturgicalDay: liturgicalDay, options: environment.liturgicalCalendar.options)
        return VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            AndemosSectionLabel(text: "Pray with the Church today")
            TodayDevotionList(items: items, limit: 3)
            NavigationLink {
                DevotionsView()
            } label: {
                Label("Novenas, chaplets, and the Stations", systemImage: "chevron.right")
                    .labelStyle(TrailingIconLabelStyle())
                    .font(.andemos(.subheadline).weight(.semibold))
                    .foregroundStyle(FormationTheme.prayer.tint)
            }
            .accessibilityIdentifier("home.devotions")
        }
    }

    // MARK: - Zone 1 · Masthead

    private var masthead: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text(today.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                .andemosEyebrow()

            Text(greeting)
                .andemosDisplay()
            // Today's celebration and its color are on the pane below.
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: - Today in the Church

    /// The day on stained glass, with its Scripture; the whole pane opens
    /// Lectio Divina with the passage, zooming out of the card.
    @ViewBuilder
    private var todayHero: some View {
        let invitation = DailyInvitationLibrary.invitation(for: today)
        if let liturgicalDay {
            NavigationLink {
                GuidedPrayerView(
                    guide: .lectio,
                    theme: .scripture,
                    reading: invitation.flatMap { invitation in
                        invitation.passageText.map {
                            ScriptureReading(reference: invitation.scriptureReference, text: $0)
                        }
                    }
                )
                .andemosZoomDestination(id: "today", in: transitions, reduceMotion: reduceMotion)
            } label: {
                TodayInTheChurchHero(day: liturgicalDay, invitation: invitation)
                    .matchedTransitionSource(id: "today", in: transitions)
            }
            .buttonStyle(.plain)
            .accessibilityHint("Pray with this verse using Lectio Divina")
            .accessibilityIdentifier("home.today")
            .contextMenu {
                if let invitation {
                    ShareLink(item: [invitation.passageText, invitation.scriptureReference].compactMap(\.self).joined(separator: "\n")) {
                        Label("Share this verse", systemImage: "square.and.arrow.up")
                    }
                }
            }
        }
    }

    // MARK: - The prayer of this hour, and today's witness

    /// Side by side at the usual sizes; one above the other when the text
    /// is large, so neither card squeezes its words.
    private var momentsRow: some View {
        let layout = dynamicTypeSize > .large
            ? AnyLayout(VStackLayout(spacing: AndemosSpacing.medium))
            : AnyLayout(HStackLayout(alignment: .top, spacing: AndemosSpacing.medium))
        return GlassEffectContainer(spacing: AndemosSpacing.medium) {
            layout {
                prayNowCard
                witnessCard
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private var prayNowCard: some View {
        let hour = Calendar.current.component(.hour, from: today)
        if let moment = PrayerStudy.rhythm.first(where: { $0.isCurrent(hour: hour) }) {
            NavigationLink {
                Group {
                    if let guide = moment.guide {
                        GuidedPrayerView(guide: guide, theme: .prayer)
                    } else if let id = moment.prayerID, let prayer = PrayerLibrary.prayer(id: id) {
                        PrayerDetailView(prayer: prayer)
                    } else {
                        PrayerFormationView()
                    }
                }
                .andemosZoomDestination(id: "prayNow", in: transitions, reduceMotion: reduceMotion)
            } label: {
                HomeMomentCard(eyebrow: "Pray today", title: moment.title, detail: moment.detail) {
                    Image(systemName: moment.symbolName)
                        .font(.andemos(.title3).weight(.medium))
                        .foregroundStyle(FormationTheme.prayer.tint)
                        .frame(height: 30)
                        .accessibilityHidden(true)
                }
                .matchedTransitionSource(id: "prayNow", in: transitions)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.prayNow")
        }
    }

    @ViewBuilder
    private var witnessCard: some View {
        if let saint = SaintLibrary.witness(for: liturgicalDay, date: today) {
            NavigationLink {
                SaintDetailView(saint: saint)
                    .andemosZoomDestination(id: "witness", in: transitions, reduceMotion: reduceMotion)
            } label: {
                HomeMomentCard(eyebrow: "A witness for today", title: saint.name, detail: "“\(saint.epithet)”", italicDetail: true) {
                    SaintWindow(saint: saint)
                }
                .matchedTransitionSource(id: "witness", in: transitions)
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("home.witness")
        }
    }

    /// The USCCB's page for a day's readings, e.g. …/readings/111826.cfm.
    static func massReadingsURL(for date: Date) -> URL? {
        let parts = Calendar(identifier: .gregorian).dateComponents([.month, .day, .year], from: date)
        guard let month = parts.month, let day = parts.day, let year = parts.year else { return nil }
        let stamp = String(format: "%02d%02d%02d", month, day, year % 100)
        return URL(string: "https://bible.usccb.org/bible/readings/\(stamp).cfm")
    }

    // MARK: - Zone 3 · The next few practices

    private var practiceZone: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            HStack(alignment: .firstTextBaseline) {
                Text("Your practices")
                    .font(.andemos(.title3).weight(.semibold))
                Spacer()
                Text("\(practices.count(where: \.isCompleted)) of \(practices.count)")
                    .font(.andemos(.subheadline))
                    .foregroundStyle(.secondary)
                    .monospacedDigit()
            }

            // Shown only for readers who asked for streaks (Charter, Principle 1).
            if preferences.effectivelyShowsStreaks,
               let streak = try? environment.practiceEngine.currentStreak(endingOn: today), streak > 0 {
                Label("\(streak)-day rhythm", systemImage: "calendar.badge.checkmark")
                    .font(.andemos(.footnote).weight(.semibold))
                    .foregroundStyle(AndemosColors.success)
            }

            ForEach(practices.prefix(previewCount)) { practice in
                PracticeRow(practice: practice) {
                    toggle(practice)
                }
                .padding(.horizontal, AndemosSpacing.standard)
                .padding(.vertical, AndemosSpacing.small)
                .background(
                    AndemosColors.surface,
                    in: RoundedRectangle(cornerRadius: AndemosRadius.medium, style: .continuous)
                )
                .andemosPracticeActions(practice) { toggle(practice) }
            }

            AndemosPrimaryButton(
                title: practices.count > previewCount ? "See all \(practices.count) practices" : "Open Practice",
                systemImage: "arrow.right",
                action: onSelectPractice
            )
        }
    }

    // MARK: - Zone 4 · The living parish

    @ViewBuilder
    private var parishZone: some View {
        if activeParish == nil {
            noParishZone
        } else {
            chosenParishZone
        }
    }

    /// No parish yet — every App Store reader's first launch. One clear way
    /// to find it, rather than an empty card.
    private var noParishZone: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            AndemosSectionLabel(text: "Your parish")
            AndemosCard {
                Text("Find your parish")
                    .andemosHeadline()
                Text("Search by city or neighborhood on Apple Maps, then make your church your home parish. Andemos shows its contact details and the holy days kept there.")
                    .andemosSupporting()
                NavigationLink {
                    ParishSearchView(environment: environment)
                } label: {
                    Label("Find my parish", systemImage: "magnifyingglass")
                        .font(.andemos(.body).weight(.semibold))
                }
                .tint(AndemosColors.accent)
                .accessibilityIdentifier("home.findParish")
            }
        }
    }

    private var chosenParishZone: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            AndemosSectionLabel(text: "Your parish")

            // The illustration is a navigation surface, not decoration.
            Button(action: onSelectParish) {
                VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                    ParishIllustration(activity: SampleContent.activity(for: activeContext.parishID, at: today), liturgicalDay: liturgicalDay)
                        .frame(height: 190)
                        .clipShape(RoundedRectangle(cornerRadius: AndemosRadius.large))

                    VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                        Text(parishName)
                            .font(.andemos(.title3).weight(.semibold))
                            .foregroundStyle(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                        if SampleContent.isSample(activeParish) {
                            ExampleTag("Example parish — not a real church")
                        }

                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint("Opens the parish tab")

            if isVisiting {
                Label("You are visiting another parish", systemImage: "suitcase.rolling")
                    .font(.andemos(.footnote).weight(.medium))
                    .foregroundStyle(AndemosColors.warning)
            }

            if let parishID = activeContext.parishID,
               let event = SampleContent.events(for: parishID).first {
                NavigationLink {
                    ParishEventDetailView(event: event)
                } label: {
                    ParishEventRow(event: event)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Zone 5 · One concrete need

    @ViewBuilder
    private var needZone: some View {
        if let request = SampleContent.featuredFundingRequest {
            VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                AndemosSectionLabel(text: "A need near you")

                FundingCard(request: request, onOpenDetails: onSelectGive)
            }
        }
    }

    // MARK: - Helpers

    private var activeContext: ActiveParishContext {
        (try? environment.parishStore.activeContext(at: today)) ?? .none
    }

    private var isVisiting: Bool { activeContext.isVisit }

    /// "Good morning, Jacob" — the reader's first name when they have a
    /// profile, and the time of day either way.
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: today)
        let salutation = switch hour {
        case 5..<12: String(localized: "Good morning")
        case 12..<17: String(localized: "Good afternoon")
        default: String(localized: "Good evening")
        }
        let profile = (try? environment.accountStore.profile()) ?? nil
        guard let firstName = profile?.displayName.split(separator: " ").first else {
            return salutation
        }
        return "\(salutation), \(firstName)"
    }

    private var activeParish: ParishReference? {
        (try? environment.parishStore.activeParish(at: today)) ?? nil
    }

    private var parishName: String {
        activeParish?.name ?? "Life around the parish"
    }

    /// Records or undoes a practice, then saves. A personal practice deliberately
    /// does *not* change the parish illustration (Charter, Principle 1).
    private func toggle(_ practice: DailyPractice) {
        andemosAnimated(reduceMotion: reduceMotion) {
            environment.perform {
                try environment.practiceEngine.togglePractice(
                    habitID: practice.habit.id,
                    on: today
                )
            }
        }
    }
}
