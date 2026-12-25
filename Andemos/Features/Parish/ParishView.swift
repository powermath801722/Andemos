//
//  ParishView.swift
//  Andemos
//
//  Home parish, temporary visits, and exploration — a real context, not a Boolean.
//

import SwiftUI

struct ParishView: View {
    let environment: AppEnvironment

    @State private var isChoosingContext = false
    @State private var isPostingTimes = false
    /// Bumped when staff posts change, so the times card reads them again.
    @State private var staffPostsRevision = 0

    @Environment(\.andemosReduceMotion) private var reduceMotion

    private var today: Date { AndemosClock.now }

    private var activeContext: ActiveParishContext {
        (try? environment.parishStore.activeContext(at: today)) ?? .none
    }

    private var activeParish: ParishReference? {
        (try? environment.parishStore.activeParish(at: today)) ?? nil
    }

    /// A sample parish, shown only in development and TestFlight builds and
    /// labeled Example wherever its details appear.
    private var isSampleParish: Bool { SampleContent.isSample(parishID: activeContext.parishID) }

    /// Where a tapped marker on the drawing takes the reader.
    @State private var markerTarget: String?

    var body: some View {
        ScrollViewReader { proxy in
        ScrollView {
            VStack(alignment: .leading, spacing: AndemosSpacing.large) {
                header
                illustration
                contextCard
                findCard
                scheduleCard.id("times")
                ParishHolyDaysCard(environment: environment, parish: activeParish)
                    .id("holyDays")
                ParishSacramentsSection(parish: activeParish)
                    .id("sacraments")
                eventsSection.id("events")
                volunteerSection.id("volunteer")
                ministriesSection
                yourMonthCard
                // The parish's own funding requests live in the Give tab, so
                // they are not repeated here.
            }
            .padding(AndemosSpacing.large)
            .andemosPage()
        }
        .onChange(of: markerTarget) { _, target in
            guard let target else { return }
            withAnimation { proxy.scrollTo(target, anchor: .top) }
            markerTarget = nil
        }
        // Home's "Confession times" opens the tab at the parish's times.
        .onChange(of: environment.requestedParishSection, initial: true) { _, section in
            guard let section else { return }
            environment.requestedParishSection = nil
            Task { @MainActor in
                // Once the tab is on screen and laid out.
                andemosAnimated(reduceMotion: reduceMotion, duration: AndemosMotion.parishStateChange) {
                    proxy.scrollTo(section, anchor: .top)
                }
            }
        }
        }
        .andemosScreenBackground()
        .navigationTitle("Parish")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About the parish page", title: "About the parish page") {
                    ParishInfo(showsSamples: environment.distribution.showsSampleContent)
                }
            }
        }
        .sheet(isPresented: $isChoosingContext) {
            ParishContextSheet(environment: environment)
                .andemosDisplayPreferences()
        }
    }

    // MARK: - Find

    private var findCard: some View {
        NavigationLink {
            ParishSearchView(environment: environment)
        } label: {
            HStack(spacing: AndemosSpacing.medium) {
                Image(systemName: "globe.europe.africa")
                    .font(.andemos(.title2))
                    .foregroundStyle(AndemosColors.onEmphasisSurface)
                    .frame(width: 48, height: 48)
                    .background(AndemosColors.emphasisSurface, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
                VStack(alignment: .leading, spacing: 2) {
                    Text("Find a parish anywhere")
                        .font(.andemos(.body).weight(.semibold))
                        .foregroundStyle(.primary)
                    Text("By city, state, country, or continent — on Apple Maps")
                        .font(.andemos(.footnote))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.andemos(.footnote).weight(.semibold))
                    .foregroundStyle(.tertiary)
            }
            .padding(AndemosSpacing.standard)
            .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.large))
            .overlay {
                RoundedRectangle(cornerRadius: AndemosRadius.large).strokeBorder(AndemosColors.hairline, lineWidth: 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Parish life

    @ViewBuilder
    private var eventsSection: some View {
        if let parishID = activeContext.parishID {
            let events = SampleContent.events(for: parishID)
            section(label: "Coming up", title: "Events") {
                if events.isEmpty {
                    Text("This parish has not published events to Andemos.").andemosSupporting()
                } else {
                    ForEach(events) { event in
                        NavigationLink {
                            ParishEventDetailView(event: event)
                        } label: {
                            ParishEventRow(event: event)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var volunteerSection: some View {
        if let parishID = activeContext.parishID {
            let opportunities = SampleContent.volunteerOpportunities(for: parishID)
            section(label: "Serve", title: "Volunteer opportunities") {
                if opportunities.isEmpty {
                    Text("No volunteer needs published right now.").andemosSupporting()
                } else {
                    ForEach(opportunities) { opportunity in
                        NavigationLink {
                            VolunteerDetailView(opportunity: opportunity)
                        } label: {
                            VolunteerRow(opportunity: opportunity)
                        }
                        .buttonStyle(.plain)
                    }
                }

                // Service begins nearest home and reaches outward: the
                // parish first, then the Church's wider works of mercy.
                NavigationLink {
                    VolunteerProgramsView()
                } label: {
                    FormationLinkRow(
                        title: "Serve beyond your parish",
                        detail: "Catholic volunteer programs near home and for a year or more",
                        symbol: "hands.sparkles",
                        tint: FormationTheme.charity.tint,
                        trailing: "\(VolunteerProgramsView.programs.count)"
                    )
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("parish.volunteerPrograms")
            }
        }
    }

    @ViewBuilder
    private var ministriesSection: some View {
        if let parishID = activeContext.parishID {
            let ministries = SampleContent.ministries(for: parishID)
            if !ministries.isEmpty {
                section(label: "Belong", title: "Ministries and groups") {
                    if isSampleParish {
                        ExampleTag("Example ministries")
                    }
                    HorizontalShelf(spacing: AndemosSpacing.small) {
                        ForEach(ministries) { ministry in
                            ShelfCard(width: 190, tint: AndemosColors.brass) {
                                Image(systemName: ministry.symbolName)
                                    .font(.andemos(.title3))
                                    .foregroundStyle(AndemosColors.brass)
                                Text(ministry.name).font(.andemos(.headline))
                                Text(ministry.summary)
                                    .font(.andemos(.caption))
                                    .foregroundStyle(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                                Label(ministry.meets, systemImage: "clock")
                                    .font(.andemos(.caption2).weight(.semibold))
                                    .foregroundStyle(AndemosColors.accent)
                            }
                        }
                    }
                }
            }
        }
    }

    private func section<Content: View>(label: String, title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            VStack(alignment: .leading, spacing: 2) {
                AndemosSectionLabel(text: .verbatim(label))
                Text(title).font(.andemos(.title3).weight(.semibold))
            }
            content()
        }
    }

    // MARK: - Sections

    private var header: some View {
        Text("A place to belong, serve, and give.")
            .andemosDisplay()
    }

    /// The parish as the community lives it. The reader's own month is a
    /// separate card below, so the two are never confused for one view.
    private var illustration: some View {
        let day = environment.liturgicalCalendar.day(for: today)
        return ParishIllustration(
            activity: SampleContent.activity(for: activeContext.parishID, at: today),
            liturgicalDay: day,
            onSelectMarker: { marker in
                markerTarget = switch marker {
                case .volunteerEvent, .pantryNeed: "volunteer"
                case .requestFulfilled: "events"
                }
            }
        )
        .frame(height: 230)
        .clipShape(RoundedRectangle(cornerRadius: AndemosRadius.xLarge))
    }

    /// What the reader brought to parish life this month, in plain numbers,
    /// with the way into the full picture.
    private var yourMonthCard: some View {
        let summary = try? environment.practiceEngine.impact(
            for: .month,
            at: today,
            includesVirtuePoints: false,
            liturgical: environment.liturgicalCalendar
        )
        return NavigationLink {
            ImpactView(environment: environment)
        } label: {
            VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Your month").font(.andemos(.title3).weight(.semibold))
                        Text(today.formatted(.dateTime.month(.wide)))
                            .font(.andemos(.subheadline))
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.andemos(.footnote).weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
                HStack(spacing: AndemosSpacing.small) {
                    let practices = summary?.practicesRecorded ?? 0
                    let prayers = summary?.formationSessions.count ?? 0
                    let thanks = summary?.intentionsAnswered ?? 0
                    monthStat(CountedFigure(count: practices, phrase: String(localized: "\(practices) practices", comment: "Impact snapshot figure: practices recorded this month. The number is shown large above the noun.")), symbol: "checkmark.circle")
                    monthStat(CountedFigure(count: prayers, phrase: String(localized: "\(prayers) prayers", comment: "Parish month figure: prayer and study sessions this month. The number is shown large above the noun.")), symbol: "book")
                    monthStat(CountedFigure(count: thanks, phrase: String(localized: "\(thanks) thanks given", comment: "Parish month figure: prayer intentions marked answered with thanks this month. The number is shown large above the rest of the phrase.")), symbol: "hands.and.sparkles")
                }
                Text("Only you can see this.")
                    .font(.andemos(.caption))
                    .foregroundStyle(.secondary)
            }
            .padding(AndemosSpacing.standard)
            .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.large))
            .overlay { RoundedRectangle(cornerRadius: AndemosRadius.large).strokeBorder(AndemosColors.hairline, lineWidth: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens your Impact for the month")
    }

    private func monthStat(_ figure: CountedFigure, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Image(systemName: symbol).font(.andemos(.caption)).foregroundStyle(AndemosColors.accent)
            Text(figure.number).font(.andemosSerif(.title2).weight(.semibold)).monospacedDigit()
            Text(figure.label).font(.andemos(.caption)).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(AndemosSpacing.medium)
        .background(AndemosColors.accent.opacity(0.06), in: RoundedRectangle(cornerRadius: AndemosRadius.small))
    }

    private var contextCard: some View {
        AndemosCard {
            AndemosSectionLabel(text: "Your parish")

            Text(activeParish?.name ?? "No parish chosen")
                .andemosHeadline()

            if let activeParish {
                Text(activeParish.locationDescription)
                    .font(.andemos(.subheadline))
                    .foregroundStyle(.secondary)

                if isSampleParish {
                    ExampleTag("Example parish — not a real church. Its times, events, and contacts are made up.")
                } else {
                    VerificationBadge(level: activeParish.verification)
                }

                if activeParish.source == .appleMaps {
                    NavigationLink {
                        ParishListingDetailView(environment: environment, reference: activeParish)
                    } label: {
                        Label("Map, contact, and directions", systemImage: "map")
                            .font(.andemos(.subheadline).weight(.semibold))
                    }
                    .tint(AndemosColors.accent)
                }
            }

            switch activeContext {
            case .visiting(_, let visit):
                let remaining = visit.daysRemaining(at: today)
                Label(
                    remaining == 1
                        ? "Visiting · 1 day left"
                        : "Visiting · \(remaining) days left",
                    systemImage: "suitcase.rolling"
                )
                .font(.andemos(.footnote).weight(.semibold))
                .foregroundStyle(AndemosColors.warning)

                Text("Your home parish stays the same.")
                    .andemosDisclosure()

                Button("Return to my home parish") {
                    environment.perform { try environment.parishStore.endVisit() }
                }
                .font(.andemos(.body).weight(.semibold))
                .tint(AndemosColors.accent)

            case .home:
                Label("Home parish", systemImage: "house")
                    .font(.andemos(.footnote).weight(.semibold))
                    .foregroundStyle(AndemosColors.success)

            case .none:
                Text("Find your parish on Apple Maps and make it your home parish. Andemos shows its contact details and the holy days kept there.")
                    .andemosSupporting()
            }

            if activeParish == nil {
                // No parish yet — an App Store reader's first visit. Search
                // first; the chooser lists only parishes already found.
                NavigationLink {
                    ParishSearchView(environment: environment)
                } label: {
                    Label("Find my parish", systemImage: "magnifyingglass")
                        .font(.andemos(.body).weight(.semibold))
                }
                .tint(AndemosColors.accent)
                .accessibilityIdentifier("parish.findParish")
            } else {
                Button("Change parish") {
                    isChoosingContext = true
                }
                .font(.andemos(.body).weight(.semibold))
                .tint(AndemosColors.accent)
            }
        }
    }

    @ViewBuilder
    private var scheduleCard: some View {
        if let parishID = activeContext.parishID {
            // The parish's times, then what its staff have posted here.
            let _ = staffPostsRevision
            let published = SampleContent.schedules[parishID] ?? []
            let posted = ParishStaffPosts.posts(for: parishID)
            let schedules = published + posted
            AndemosCard {
                AndemosSectionLabel(text: "Mass and confession times")

                if isSampleParish && !published.isEmpty {
                    ExampleTag("Example times — not a real schedule")
                }

                if schedules.isEmpty {
                    Text("No times posted yet. Call the parish office to check.")
                        .andemosSupporting()
                }

                ForEach(schedules) { schedule in
                    let isStaffPost = posted.contains { $0.id == schedule.id }
                    VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                        Label(schedule.kind.title, systemImage: scheduleSymbol(schedule.kind))
                            .font(.andemos(.body).weight(.semibold))

                        Text("\(schedule.dayDescription) · \(schedule.timeDescription)")
                            .font(.andemos(.subheadline))
                            .fixedSize(horizontal: false, vertical: true)

                        // Only when it matters: a traveller needs to know the
                        // times are on another clock.
                        if let zone = TimeZone(identifier: schedule.timeZoneIdentifier), zone != .current {
                            Text(timeZoneDescription(schedule.timeZoneIdentifier))
                                .andemosSupporting()
                        }

                        // A sample's times carry the one Example label above,
                        // never a verification level.
                        if isStaffPost || !isSampleParish, schedule.verification < .parishConfirmed {
                            VerificationBadge(level: schedule.verification)
                        }
                        if isStaffPost, let note = schedule.sourceNote {
                            Text(note).font(.andemos(.caption)).foregroundStyle(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .combine)
                    .contextMenu {
                        if isStaffPost {
                            Button("Remove this post", systemImage: "trash", role: .destructive) {
                                ParishStaffPosts.remove(schedule.id, for: parishID)
                                staffPostsRevision += 1
                            }
                        }
                    }

                    if schedule.id != schedules.last?.id {
                        Divider()
                    }
                }

                Text("Confirm times with the parish before you travel.")
                    .andemosDisclosure()

                Button {
                    isPostingTimes = true
                } label: {
                    Label("Parish staff? Post your times", systemImage: "square.and.pencil")
                        .font(.andemos(.subheadline).weight(.semibold))
                }
                .accessibilityIdentifier("parish.postTimes")
            }
            .sheet(isPresented: $isPostingTimes, onDismiss: { staffPostsRevision += 1 }) {
                PostParishTimesSheet(parishID: parishID, parishName: activeParish?.name ?? "")
                    .andemosDisplayPreferences()
            }
        }
    }

    private func scheduleSymbol(_ kind: LiturgicalSchedule.Kind) -> String {
        switch kind {
        case .mass: "building.columns"
        case .confession: "arrow.uturn.backward.circle"
        case .adoration: "sun.max"
        }
    }

    private func timeZoneDescription(_ identifier: String) -> String {
        guard let zone = TimeZone(identifier: identifier) else {
            return "Times shown in the parish's local time"
        }
        let name = zone.localizedName(for: .generic, locale: .current) ?? identifier
        return zone == .current
            ? "\(name) · your current time zone"
            : "\(name) · not your current time zone"
    }
}

/// Andemos for Parishes, as a prototype: parish staff post their own times.
struct PostParishTimesSheet: View {
    let parishID: UUID
    let parishName: String

    @Environment(\.dismiss) private var dismiss
    @State private var kind: LiturgicalSchedule.Kind = .mass
    @State private var days = ""
    @State private var times = ""

    private var canPost: Bool {
        !days.trimmingCharacters(in: .whitespaces).isEmpty && !times.trimmingCharacters(in: .whitespaces).isEmpty
    }

    var body: some View {
        NavigationStack {
            AndemosForm {
                Section {
                    Picker("What", selection: $kind) {
                        Text("Mass").tag(LiturgicalSchedule.Kind.mass)
                        Text("Confession").tag(LiturgicalSchedule.Kind.confession)
                        Text("Adoration").tag(LiturgicalSchedule.Kind.adoration)
                    }
                    .pickerStyle(.menu)
                    TextField("Days, e.g. Saturday", text: $days)
                    TextField("Times, e.g. 3:30–4:30 PM", text: $times)
                } header: {
                    Text(parishName.isEmpty ? "Your parish" : parishName)
                } footer: {
                    Text("Shown as Unverified, and kept on this device for now.")
                }
            }
            .andemosListBackground()
            .navigationTitle("Post times")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Post") {
                        ParishStaffPosts.post(kind, days: days, times: times, for: parishID)
                        dismiss()
                    }
                    .disabled(!canPost)
                    .accessibilityIdentifier("parish.postTimes.save")
                }
            }
        }
        .presentationDetents([.medium])
    }
}

/// How the parish page works: what is sample data, where times come from,
/// visits, and what stays private.
struct ParishInfo: View {
    /// Development and TestFlight builds, which include the sample parishes.
    var showsSamples = false

    var body: some View {
        if showsSamples {
            AndemosInfoSection("Example parishes", symbol: "testtube.2",
                "Saint Brigid, Holy Redeemer, and Saint Monica — with their events, volunteer needs, and ministries — are made-up examples in test builds, and are labeled Example.",
                "Parishes you find with search are real listings from Apple Maps.")
        } else {
            AndemosInfoSection("Finding your parish", symbol: "magnifyingglass",
                "Parishes you find with search are real listings from Apple Maps.")
        }
        AndemosInfoSection("Mass and confession times", symbol: "clock",
            "Times change, so confirm them with the parish before you travel.",
            "Parish staff can post times. Posts are marked Unverified until Andemos for Parishes can confirm who posted them, and for now they stay on this device.")
        AndemosInfoSection("Holy days and sacraments", symbol: "calendar.badge.exclamationmark",
            "Holy days follow your country’s bishops’ conference.")
        if showsSamples {
            AndemosInfoSection("Example contacts", symbol: "phone",
                "The example parishes’ holy-day Mass times, phone numbers, and emails are made up and reach no one.")
        }
        AndemosInfoSection("Bulletins and announcements", symbol: "newspaper",
            .verbatim(ParishDirectoryLinks.announcementsNote))
        AndemosInfoSection("Visiting another parish", symbol: "suitcase.rolling",
            "Visit a parish for a few days without changing your home parish. Andemos shows your home parish again when the visit ends.")
        AndemosInfoSection("Private", symbol: "lock",
            "Choosing a parish changes only what Andemos shows you. It isn’t a record of parish membership, and Andemos doesn’t tell a parish that you chose it.",
            "Your month, drawn from your own practices, is only visible to you.")
        AndemosInfoWhy(.innerLifeIsYours, "Belonging to a parish is lived there, not tracked here. Andemos shows the parish’s life; it keeps yours to itself.")
    }
}
