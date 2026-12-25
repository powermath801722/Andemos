//
//  OnboardingView.swift
//  Andemos
//
//  First launch: a welcome, the bishops' conference question, the home
//  parish, and an optional account. Andemos never guesses the conference from
//  the device's region; it asks, and the answer can be changed in Settings ›
//  Liturgical calendar.
//

import SwiftUI

struct OnboardingView: View {
    @Bindable var environment: AppEnvironment

    @State private var path: [Step] = []
    @State private var authenticationMode = AuthenticationMode.createAccount

    enum Step: Hashable {
        case conference
        case parish
        case account
    }

    var body: some View {
        NavigationStack(path: $path) {
            welcome
                .navigationDestination(for: Step.self) { step in
                    switch step {
                    case .conference: conference
                    case .parish: parish
                    case .account: account
                    }
                }
        }
        // Presented above the root view, so it needs today's tint of its own.
        .tint(AndemosColors.accent)
        .interactiveDismissDisabled()
    }

    private func finish() {
        environment.hasCompletedOnboarding = true
    }

    // MARK: - Welcome

    private var welcome: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.large) {
            Spacer()
            AndemosIcon(variant: .seasonal)
                .frame(width: 88, height: 88)
                .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                Text("Welcome").andemosEyebrow()
                Text("A rule of life, in the rhythm of the Church’s year.").andemosDisplay()
                Text("Pray, grow in your faith, find your parish, and serve — at your own pace. Prayer is always free.")
                    .andemosSupporting()
            }
            Spacer()
            AndemosPrimaryButton(title: String(localized: "Begin"), systemImage: "arrow.right") {
                path.append(.conference)
            }
            .accessibilityIdentifier("onboarding.begin")
        }
        .padding(AndemosSpacing.large)
        .andemosScreenBackground()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Skip", action: finish)
            }
        }
    }

    // MARK: - Bishops' conference

    private var conference: some View {
        AndemosList {
            Section {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Text("Your bishops’ conference").andemosEyebrow()
                    Text("Where do you live?")
                        .font(.andemosSerif(.title))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Each country keeps its own saints and decides which feasts move to Sunday.")
                        .andemosSupporting()
                }
                .listRowBackground(Color.clear)
                // Standard leading inset: at zero, the row's rounded clip
                // cut the first letter of the title and the last line.
                .listRowInsets(.vertical, 0)
            }

            Section {
                NavigationLink {
                    NationalCalendarPicker(title: "Your country", selection: $environment.nationalCalendarID)
                } label: {
                    LabeledContent("Country", value: environment.homeCalendar.name)
                }
                .accessibilityIdentifier("onboarding.country")
            }

            if environment.homeCalendar.id == NationalCalendar.unitedStates.id {
            Section {
                conferenceChoice(
                    transfers: true,
                    title: "On Sunday",
                    detail: "As in most of the United States, and in many other countries"
                )
                conferenceChoice(
                    transfers: false,
                    title: "On their own days",
                    detail: "January 6, the Thursday of the sixth week of Easter, and the Thursday after Trinity Sunday"
                )
            } header: {
                Text("Epiphany, Ascension, and Corpus Christi")
            } footer: {
                Text("Not sure? Your diocese or parish bulletin will say.")
            }
            }
        }
        .andemosListBackground()
        .navigationTitle("Calendar")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About calendars", title: "About the calendar") {
                    AndemosInfoSection("Change it later", symbol: "gearshape",
                        "You can change your country, and when these feasts are kept, at any time in Settings › Liturgical calendar.")
                    CalendarSourcesInfo()
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            AndemosPrimaryButton(title: String(localized: "Continue"), systemImage: "arrow.right") {
                path.append(.parish)
            }
            .accessibilityIdentifier("onboarding.continue")
            .padding(AndemosSpacing.large)
        }
    }

    private func conferenceChoice(transfers: Bool, title: LocalizedStringResource, detail: LocalizedStringResource) -> some View {
        let isSelected = environment.transfersSolemnitiesToSunday == transfers
        return Button {
            environment.transfersSolemnitiesToSunday = transfers
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).foregroundStyle(.primary)
                    Text(detail).font(.andemos(.caption)).foregroundStyle(.secondary)
                }
                Spacer()
                // A trailing checkmark, as in iOS Settings, rather than
                // radio circles.
                Image(systemName: "checkmark")
                    .font(.andemos(.body).weight(.semibold))
                    .foregroundStyle(AndemosColors.accent)
                    .opacity(isSelected ? 1 : 0)
                    .accessibilityHidden(true)
            }
        }
        // Primary text, not the tint: these are choices, not links.
        .tint(.primary)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: - Home parish

    private var homeParishID: UUID? {
        (try? environment.parishStore.parishContext().homeParishID) ?? nil
    }

    private var parish: some View {
        AndemosList {
            Section {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Text("Your home parish").andemosEyebrow()
                    Text("Where do you usually go to Mass?")
                        .font(.andemosSerif(.title))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Andemos shows its Mass times, events, and needs.")
                        .andemosSupporting()
                }
                .listRowBackground(Color.clear)
                // Standard leading inset: at zero, the row's rounded clip
                // cut the first letter of the title and the last line.
                .listRowInsets(.vertical, 0)
            }

            Section {
                NavigationLink {
                    ParishSearchView(environment: environment)
                } label: {
                    Label("Find my parish anywhere", systemImage: "magnifyingglass")
                }
                .accessibilityIdentifier("onboarding.findParish")
            } footer: {
                Text("Open your church and tap “Make this my home parish.”")
            }

            let cached = (try? environment.parishStore.cachedParishes()) ?? []
            if !cached.isEmpty {
                Section {
                    ForEach(cached) { reference in
                        parishChoice(reference)
                    }
                } header: {
                    Text("Parishes on this device")
                } footer: {
                    if cached.contains(where: { SampleContent.isSample($0) }) {
                        Text("Saint Brigid, Holy Redeemer, and Saint Monica are made-up examples, in test builds only.")
                    }
                }
            }
        }
        .andemosListBackground()
        .navigationTitle("Parish")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About the parish", title: "About your parish") {
                    AndemosInfoSection("Finding it", symbol: "magnifyingglass",
                        "Search a city or neighborhood, open your church, and tap “Make this my home parish.” Parishes you find are added to this list.")
                    ParishInfo(showsSamples: environment.distribution.showsSampleContent)
                }
            }
        }
        .safeAreaInset(edge: .bottom) {
            AndemosPrimaryButton(title: String(localized: "Continue"), systemImage: "arrow.right") {
                path.append(.account)
            }
            .accessibilityIdentifier("onboarding.parishContinue")
            .padding(AndemosSpacing.large)
        }
    }

    private func parishChoice(_ reference: ParishReference) -> some View {
        let isSelected = homeParishID == reference.id
        return Button {
            environment.perform { try environment.parishStore.setHomeParish(reference.id) }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: reference.name).foregroundStyle(.primary)
                    Text(verbatim: reference.locationDescription).font(.andemos(.caption)).foregroundStyle(.secondary)
                    if SampleContent.isSample(reference) {
                        ExampleTag("Example parish")
                    }
                }
                Spacer()
                // A trailing checkmark, as in iOS Settings, rather than
                // radio circles.
                Image(systemName: "checkmark")
                    .font(.andemos(.body).weight(.semibold))
                    .foregroundStyle(AndemosColors.accent)
                    .opacity(isSelected ? 1 : 0)
                    .accessibilityHidden(true)
            }
        }
        // Primary text, not the tint: these are choices, not links.
        .tint(.primary)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: - Account

    private var account: some View {
        AuthenticationForm(environment: environment, mode: $authenticationMode, onSignedIn: finish)
            // A glass button over the scroll edge effect, rather than a flat
            // opaque band.
            .safeAreaBar(edge: .bottom) {
                Button(action: finish) {
                    Text("Continue without an account")
                        .font(.andemos(.body).weight(.semibold))
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.glass)
                .buttonBorderShape(.capsule)
                .controlSize(.large)
                .padding(.horizontal, AndemosSpacing.large)
                .padding(.bottom, AndemosSpacing.small)
                .accessibilityIdentifier("onboarding.withoutAccount")
            }
    }
}
