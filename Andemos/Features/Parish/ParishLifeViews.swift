//
//  ParishLifeViews.swift
//  Andemos
//
//  Events, volunteer needs, ministries, worldwide search, and listing details.
//

import MapKit
import SwiftUI

// MARK: - Events

struct ParishEventRow: View {
    let event: ParishEvent

    var body: some View {
        HStack(alignment: .top, spacing: AndemosSpacing.medium) {
            VStack(spacing: 0) {
                Text(event.startsAt.formatted(.dateTime.month(.abbreviated)))
                    .font(.andemos(.caption2).weight(.bold))
                    .textCase(nil)
                Text(event.startsAt.formatted(.dateTime.day()))
                    .font(.andemosSerif(.title3).weight(.semibold))
            }
            .foregroundStyle(AndemosColors.onEmphasisSurface)
            .frame(width: 48, height: 52)
            .background(AndemosColors.emphasisSurface, in: RoundedRectangle(cornerRadius: AndemosRadius.small - 2))

            VStack(alignment: .leading, spacing: 2) {
                Label(event.kind.title, systemImage: event.kind.symbolName)
                    .font(.andemos(.caption).weight(.semibold))
                    .foregroundStyle(AndemosColors.brass)
                Text(event.title)
                    .font(.andemos(.subheadline).weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                if SampleContent.isSample(parishID: event.parishID) {
                    ExampleTag("Example event")
                }
                Text("\(event.startsAt.formatted(.dateTime.weekday(.wide).hour().minute())) · \(event.location)")
                    .font(.andemos(.caption))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.andemos(.footnote).weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(AndemosSpacing.medium)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

struct ParishEventDetailView: View {
    let event: ParishEvent

    var body: some View {
        AndemosList {
            Section {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Label(event.kind.title, systemImage: event.kind.symbolName)
                        .font(.andemos(.footnote).weight(.semibold))
                        .foregroundStyle(AndemosColors.brass)
                    Text(event.title).andemosHeadline()
                    Text(event.detail).andemosBody()
                }
                .padding(.vertical, AndemosSpacing.xSmall)
            }

            Section("When and where") {
                LabeledContent("Begins", value: event.startsAt.formatted(date: .complete, time: .shortened))
                LabeledContent("Length", value: Duration.seconds(event.durationMinutes * 60).formatted(.units(allowed: [.hours, .minutes], width: .wide)))
                LabeledContent("Where", value: event.location)
            }

            Section {
                ShareLink(
                    item: "\(event.title)\n\(event.startsAt.formatted(date: .complete, time: .shortened))\n\(event.location)",
                    subject: Text(event.title)
                ) {
                    Label("Share with a friend", systemImage: "square.and.arrow.up")
                }
            } footer: {
                VerificationBadge(level: event.verification, isExample: SampleContent.isSample(parishID: event.parishID))
            }
        }
        .andemosListBackground()
        .navigationTitle("Event")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Volunteering

struct VolunteerRow: View {
    let opportunity: VolunteerOpportunity

    var body: some View {
        HStack(alignment: .top, spacing: AndemosSpacing.medium) {
            Image(systemName: "hands.sparkles")
                .font(.andemos(.title3))
                .foregroundStyle(FormationTheme.charity.tint)
                .frame(width: 40, height: 40)
                .background(FormationTheme.charity.tint.opacity(0.1), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(opportunity.title)
                    .font(.andemos(.subheadline).weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text(opportunity.when)
                    .font(.andemos(.caption))
                    .foregroundStyle(.secondary)
                if SampleContent.isSample(parishID: opportunity.parishID) {
                    ExampleTag("Example need")
                }
                Text(opportunity.spotsOpen == 1 ? "1 place open" : "\(opportunity.spotsOpen) places open")
                    .font(.andemos(.caption).weight(.semibold))
                    .foregroundStyle(FormationTheme.charity.tint)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.andemos(.footnote).weight(.semibold))
                .foregroundStyle(.tertiary)
                .accessibilityHidden(true)
        }
        .padding(AndemosSpacing.medium)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

struct VolunteerDetailView: View {
    let opportunity: VolunteerOpportunity

    @State private var hasNotedInterest = false

    var body: some View {
        AndemosList {
            Section {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Text(opportunity.title).andemosHeadline()
                    Text(opportunity.detail).andemosBody()
                }
                .padding(.vertical, AndemosSpacing.xSmall)
            }

            Section("Details") {
                LabeledContent("When", value: opportunity.when)
                LabeledContent("Places open", value: "\(opportunity.spotsOpen)")
                LabeledContent("Contact", value: opportunity.contactRole)
            }

            Section {
                VerificationBadge(level: opportunity.verification, showsExplanation: true, isExample: SampleContent.isSample(parishID: opportunity.parishID))
            }

            Section {
                Button {
                    hasNotedInterest = true
                } label: {
                    Label(
                        hasNotedInterest ? "Noted — contact the parish office" : "I’d like to help",
                        systemImage: hasNotedInterest ? "checkmark.circle.fill" : "hand.raised"
                    )
                }
                .disabled(hasNotedInterest)
            } footer: {
                AndemosInfoLine("Andemos doesn’t send anything to the parish yet.", label: "About signing up", title: "About signing up") {
                    AndemosInfoSection("A prototype", symbol: "hammer",
                        "Andemos doesn’t yet send anything to the parish. Contact the parish office to sign up.")
                    AndemosInfoSection("When signing up arrives", symbol: "checkmark.shield",
                        "It will go through the parish’s own authenticated system.",
                        "Andemos will never share more than you choose.")
                }
            }
        }
        .andemosHidesNavigationBarOnScroll()
        .navigationTitle("Volunteer")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Worldwide search

struct ParishSearchView: View {
    let environment: AppEnvironment

    @State private var place = ""
    @State private var scope: ParishSearchScope = .city
    @State private var continent: ParishContinent = .northAmerica
    /// Nil searches the whole continent.
    @State private var country: ParishCountry?
    @State private var results: [ParishSearchResult] = []
    @State private var isSearching = false
    @State private var message: String?
    @State private var searchTask: Task<Void, Never>?
    @State private var mapPosition: MapCameraPosition = .automatic
    @FocusState private var isEditing: Bool

    private var canSearch: Bool {
        scope.isChosenFromMenus || !place.trimmingCharacters(in: .whitespaces).isEmpty
    }

    /// Pins for every result that has a location.
    private var mappedResults: [(result: ParishSearchResult, coordinate: CLLocationCoordinate2D)] {
        results.compactMap { result in
            guard let latitude = result.reference.latitude, let longitude = result.reference.longitude else { return nil }
            return (result, CLLocationCoordinate2D(latitude: latitude, longitude: longitude))
        }
    }

    var body: some View {
        AndemosList {
            // An Apple Map that fills with a pin for every church found.
            Section {
                Map(position: $mapPosition) {
                    ForEach(mappedResults, id: \.result.id) { entry in
                        Marker(entry.result.reference.name, systemImage: "building.columns", coordinate: entry.coordinate)
                            .tint(entry.result.likelihood == .catholic ? AndemosColors.forest : AndemosColors.warning)
                    }
                }
                .mapControls {
                    MapCompass()
                    MapScaleView()
                }
                .frame(height: 240)
                .overlay {
                    if isSearching {
                        ProgressView("Searching Apple Maps…")
                            .padding(AndemosSpacing.medium)
                            .background(.regularMaterial, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
                    }
                }
                .listRowInsets(EdgeInsets())
            }

            Section {
                // How big a place — a dropdown, so all eight fit without the
                // row scrolling sideways.
                Picker(selection: $scope) {
                    ForEach(ParishSearchScope.allCases) { scope in
                        Label(scope.title, systemImage: scope.symbolName).tag(scope)
                    }
                } label: {
                    Label("Search by", systemImage: scope.symbolName)
                }
                .pickerStyle(.menu)
                .accessibilityIdentifier("parishSearch.scope")

                if scope.isChosenFromMenus {
                    Picker(selection: $continent) {
                        ForEach(ParishContinent.allCases) { continent in
                            Text(continent.title).tag(continent)
                        }
                    } label: {
                        Label("Continent", systemImage: "globe")
                    }
                    .pickerStyle(.menu)

                    Picker(selection: $country) {
                        Text("All of \(continent.title)").tag(ParishCountry?.none)
                        ForEach(continent.countries) { country in
                            Text(country.name).tag(ParishCountry?.some(country))
                        }
                    } label: {
                        Label("Country", systemImage: "flag")
                    }
                    .pickerStyle(.menu)
                    .accessibilityIdentifier("parishSearch.country")
                } else {
                    HStack {
                        Image(systemName: "magnifyingglass").foregroundStyle(.secondary)
                        TextField(scope.prompt, text: $place)
                            .focused($isEditing)
                            .submitLabel(.search)
                            .onSubmit(search)
                            .autocorrectionDisabled()
                        if !place.isEmpty {
                            Button("Clear", systemImage: "xmark.circle.fill") { place = "" }
                                .labelStyle(.iconOnly)
                                .foregroundStyle(.secondary)
                                .buttonStyle(.borderless)
                        }
                    }
                }

                Button(action: search) {
                    Label(isSearching ? "Searching…" : "Find Catholic churches", systemImage: "building.columns")
                        .font(.andemos(.body).weight(.semibold))
                }
                .disabled(!canSearch)
                .accessibilityIdentifier("parishSearch.search")
            } header: {
                Text("Anywhere in the world")
            } footer: {
                Text(scope.isChosenFromMenus
                     ? "Pick a country to see its churches and cathedrals, or a whole continent for its great cathedrals and basilicas."
                     : "Searches Apple Maps in the local language, so iglesias, églises, and chiese are found too.")
            }
            .onChange(of: continent) { country = nil }

            if let message {
                Section {
                    Label(message, systemImage: "info.circle")
                        .foregroundStyle(.secondary)
                }
            }

            if !results.isEmpty {
                Section("\(results.count) places found") {
                    ForEach(results) { result in
                        NavigationLink {
                            ParishListingDetailView(environment: environment, reference: result.reference, likelihood: result.likelihood, evidence: result.evidence)
                        } label: {
                            resultRow(result)
                        }
                    }
                }
            }

            Section {
                ForEach(ParishDirectoryLinks.all) { link in
                    Link(destination: link.url) {
                        VStack(alignment: .leading, spacing: 2) {
                            Label(link.title, systemImage: "globe")
                                .font(.andemos(.body).weight(.medium))
                            Text(link.detail)
                                .font(.andemos(.footnote))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            } header: {
                Text("Official directories")
            } footer: {
                AndemosInfoLine("Bulletins and Mass times come from each parish’s own site.", label: "About parish listings", title: "About parish listings") {
                    AndemosInfoSection("The parish’s current word", symbol: "newspaper",
                        .verbatim(ParishDirectoryLinks.announcementsNote))
                    AndemosInfoSection("How search works", symbol: "magnifyingglass",
                        "Search asks Apple Maps in the local language, so iglesias, églises, and chiese are found too.",
                        "Each result is marked a Catholic church only when the listing confirms it.")
                }
            }
        }
        .andemosHidesNavigationBarOnScroll()
        .navigationTitle("Find a parish")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func resultRow(_ result: ParishSearchResult) -> some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
            Text(result.reference.name).font(.andemos(.body).weight(.medium))
            Text(result.reference.address ?? result.reference.locationDescription)
                .font(.andemos(.footnote))
                .foregroundStyle(.secondary)
                .lineLimit(2)
            HStack(spacing: AndemosSpacing.small) {
                likelihoodBadge(result.likelihood, evidence: result.evidence)
                if let distance = result.distanceMeters {
                    Text(Measurement(value: distance / 1_000, unit: UnitLength.kilometers)
                        .formatted(.measurement(width: .abbreviated, usage: .road)))
                        .font(.andemos(.caption))
                        .foregroundStyle(.secondary)
                }
            }
        }
    }

    private func search() {
        guard canSearch else { return }
        isEditing = false
        // A new search always replaces the one in progress, and the old
        // results go at once so they are never shown under the new place.
        searchTask?.cancel()
        results = []
        message = nil
        isSearching = true

        let target: ParishSearchTarget = switch (scope.isChosenFromMenus, country) {
        case (true, let country?): .country(country)
        case (true, nil): .continent(continent)
        case (false, _): .place(place, scope)
        }

        searchTask = Task {
            do {
                let found = try await ParishSearchService.search(target)
                guard !Task.isCancelled else { return }
                results = found
                mapPosition = .automatic
                if found.isEmpty {
                    message = "No churches found there. Try a bigger area, or use an official directory below."
                }
            } catch {
                let error = error as? ParishSearchError ?? .searchFailed
                // A replaced search leaves the screen to its replacement.
                guard error != .cancelled, !Task.isCancelled else { return }
                results = []
                message = switch error {
                case .emptyPlace: "Type a place to search."
                case .placeNotFound: "Apple Maps couldn’t find that place. Check the spelling or add the country."
                case .searchFailed: "Search is unavailable right now. Check your connection and try again."
                case .cancelled: nil
                }
            }
            isSearching = false
        }
    }
}

/// "Catholic church" for every confirmed Catholic church, parish, basilica, or
/// cathedral, with what confirmed it for VoiceOver and on long press.
func likelihoodBadge(
    _ likelihood: CatholicListingFilter.Likelihood,
    evidence: CatholicListingFilter.Evidence? = nil
) -> some View {
    let (title, symbol, color): (String, String, Color) = switch likelihood {
    case .catholic: ("Catholic church", "checkmark.seal.fill", AndemosColors.success)
    case .unconfirmed: ("Not yet confirmed Catholic", "questionmark.circle", AndemosColors.warning)
    case .excluded: ("Other denomination", "xmark.circle", AndemosColors.danger)
    }
    return Label(title, systemImage: symbol)
        .font(.andemos(.caption).weight(.semibold))
        .foregroundStyle(color)
        .help(evidence?.note ?? title)
        .accessibilityLabel(evidence.map { "\(title). \($0.note)" } ?? title)
}

/// A live listing: map, contact, and the choice to make it home or visit.
struct ParishListingDetailView: View {
    let environment: AppEnvironment
    let reference: ParishReference
    var likelihood: CatholicListingFilter.Likelihood?
    var evidence: CatholicListingFilter.Evidence?

    @Environment(\.dismiss) private var dismiss
    @State private var didChoose: String?

    var body: some View {
        AndemosList {
            if let latitude = reference.latitude, let longitude = reference.longitude {
                let coordinate = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
                Section {
                    Map(initialPosition: .region(MKCoordinateRegion(center: coordinate, latitudinalMeters: 800, longitudinalMeters: 800))) {
                        Marker(reference.name, systemImage: "building.columns", coordinate: coordinate)
                            .tint(AndemosColors.forest)
                    }
                    .frame(height: 200)
                    .listRowInsets(EdgeInsets())
                }
            }

            Section {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Text(reference.name).andemosHeadline()
                    if let address = reference.address {
                        Text(address).font(.andemos(.subheadline)).foregroundStyle(.secondary)
                    }
                    if let likelihood { likelihoodBadge(likelihood, evidence: evidence) }
                }
                .padding(.vertical, AndemosSpacing.xSmall)
            }

            Section("Contact") {
                if let phone = reference.phoneNumber,
                   let url = URL(string: "tel:\(phone.filter { $0.isNumber || $0 == "+" })") {
                    Link(destination: url) { Label(phone, systemImage: "phone") }
                }
                if let website = reference.website {
                    Link(destination: website) { Label(website.host() ?? "Website", systemImage: "globe") }
                }
                if let latitude = reference.latitude, let longitude = reference.longitude,
                   let url = URL(string: "https://maps.apple.com/?daddr=\(latitude),\(longitude)") {
                    Link(destination: url) { Label("Directions in Maps", systemImage: "arrow.triangle.turn.up.right.diamond") }
                }
                if reference.phoneNumber == nil, reference.website == nil, !reference.hasCoordinate {
                    Text("No contact details published.").andemosSupporting()
                }
            }

            Section {
                Button {
                    choose { try environment.parishStore.setHomeParish(reference.id) }
                    didChoose = "Set as your home parish"
                } label: {
                    Label("Make this my home parish", systemImage: "house")
                }
                Button {
                    choose {
                        try environment.parishStore.beginVisit(to: reference.id, duration: .week, startingAt: Date())
                    }
                    didChoose = "Visiting for 7 days"
                } label: {
                    Label("Visit for 7 days", systemImage: "suitcase.rolling")
                }
                if let didChoose {
                    Label(didChoose, systemImage: "checkmark.circle.fill")
                        .foregroundStyle(AndemosColors.success)
                }
            } header: {
                Text("Choose this parish")
            } footer: {
                Text("The parish isn’t notified.")
            }

            Section {
                Label(reference.source.displayLabel, systemImage: "map")
                    .font(.andemos(.footnote).weight(.semibold))
                Text(reference.source.explanation).andemosDisclosure()
            }
        }
        .andemosHidesNavigationBarOnScroll()
        .navigationTitle("Parish")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func choose(_ action: () throws -> Void) {
        environment.perform {
            try environment.parishStore.cache(reference)
            try action()
        }
    }
}

// MARK: - Volunteer programs

/// Every Catholic organization in the directory that welcomes volunteers,
/// grouped by how much of a life the service asks.
struct VolunteerProgramsView: View {
    static var programs: [CatholicOrganization] {
        OrganizationDirectory.all.filter { $0.engagement.contains(.volunteer) || $0.engagement.contains(.serveAbroad) }
    }

    private var nearHome: [CatholicOrganization] {
        Self.programs.filter { $0.engagement.contains(.volunteer) && !$0.engagement.contains(.serveAbroad) }
    }

    private var longTerm: [CatholicOrganization] {
        Self.programs.filter { $0.engagement.contains(.serveAbroad) }
    }

    var body: some View {
        FormationPage(title: "Volunteer") {
            FormationDetailHeader(
                theme: .charity,
                eyebrow: "Serve",
                title: "Catholic volunteer programs",
                subtitle: "The works of mercy, with others who share the faith.",
                symbol: "hands.sparkles"
            )

            StudyBlock(eyebrow: "An hour or a weekend", title: "Serve where you live", tint: FormationTheme.charity.tint) {
                rows(nearHome)
            }

            StudyBlock(eyebrow: "A year or more", title: "Give a season of your life", tint: FormationTheme.mission.tint) {
                rows(longTerm)
            }

            OrganizationDisclosureLine()
        }
        .environment(\.formationTopic, .charity)
    }

    private func rows(_ organizations: [CatholicOrganization]) -> some View {
        VStack(spacing: AndemosSpacing.small) {
            ForEach(organizations) { organization in
                let theme: FormationTheme = organization.area == .charity ? .charity : .mission
                NavigationLink {
                    OrganizationDetailView(organization: organization, theme: theme)
                } label: {
                    OrganizationRow(organization: organization, tint: theme.tint)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
