//
//  ParishContextSheet.swift
//  Andemos
//
//  Choosing a context: home parish, a temporary visit, or exploration.
//
//  Changing the active context is a browsing change. It is never presented as
//  joining or leaving a parish.
//

import SwiftUI

struct ParishContextSheet: View {
    let environment: AppEnvironment

    @Environment(\.dismiss) private var dismiss

    @State private var intent: ContextIntent = .visit
    @State private var selectedParishID: UUID?
    @State private var duration: VisitDuration = .week
    @State private var usesCustomRange = false
    @State private var customEnd = Date().addingTimeInterval(7 * 86_400)

    private enum ContextIntent: String, CaseIterable, Identifiable {
        case home
        case visit
        case explore

        var id: String { rawValue }

        var title: String {
            switch self {
            case .home: String(localized: "Home parish")
            case .visit: String(localized: "Visiting")
            case .explore: String(localized: "Explore")
            }
        }

        var explanation: String {
            switch self {
            case .home:
                String(localized: "The parish you belong to. Andemos shows its events and needs by default.")
            case .visit:
                String(localized: "Browse another parish for a set period. Your home parish is unchanged and the visit ends on its own.")
            case .explore:
                String(localized: "Look at a parish without changing anything at all.")
            }
        }
    }

    private var parishes: [ParishReference] {
        (try? environment.parishStore.cachedParishes()) ?? []
    }

    private var homeParishID: UUID? {
        (try? environment.parishStore.parishContext())?.homeParishID
    }

    var body: some View {
        NavigationStack {
            AndemosForm {
                Section {
                    Picker("Context", selection: $intent) {
                        ForEach(ContextIntent.allCases) { option in
                            Text(option.title).tag(option)
                        }
                    }
                    .pickerStyle(.segmented)

                    Text(intent.explanation)
                        .andemosSupporting()
                }

                Section {
                    ForEach(parishes) { parish in
                        parishRow(parish)
                    }
                    NavigationLink {
                        ParishSearchView(environment: environment)
                    } label: {
                        Label("Search for a parish worldwide", systemImage: "magnifyingglass")
                    }
                } header: {
                    Text("Choose a place")
                } footer: {
                    // In the footer rather than a row, so it never looks tappable.
                    AndemosInfoLine("Changes only what Andemos shows you. The parish isn’t told.", label: "About choosing a parish", title: "About choosing a parish") {
                        AndemosInfoSection("Your list", symbol: "list.bullet",
                            "Parishes you open from search are saved here.")
                        AndemosInfoSection("What choosing means", symbol: "lock",
                            "Choosing a parish changes only what Andemos shows you.",
                            "It isn’t a record of parish membership, and Andemos doesn’t tell a parish that you selected it.")
                    }
                }

                if intent == .visit {
                    visitLengthSection
                }
            }
            .andemosListBackground()
            .navigationTitle("Change parish")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Confirm") { confirm() }
                        .disabled(!canConfirm)
                }
            }
        }
        .presentationDetents([.large])
        // With no home parish yet there is nothing to visit away from, so
        // the sheet starts at choosing one.
        .onAppear {
            if homeParishID == nil { intent = .home }
        }
    }

    // MARK: - Rows

    private func parishRow(_ parish: ParishReference) -> some View {
        Button {
            selectedParishID = parish.id
        } label: {
            HStack(spacing: AndemosSpacing.medium) {
                VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                    Text(parish.name)
                        .font(.andemos(.body).weight(.medium))
                        .foregroundStyle(.primary)

                    Text(parish.locationDescription)
                        .font(.andemos(.subheadline))
                        .foregroundStyle(.secondary)

                    VerificationBadge(level: parish.verification, isExample: SampleContent.isSample(parish))

                    if parish.id == homeParishID {
                        Label("Your home parish", systemImage: "house")
                            .font(.andemos(.caption).weight(.medium))
                            .foregroundStyle(AndemosColors.success)
                    }
                }

                Spacer(minLength: 0)

                // A trailing checkmark, as in iOS Settings, rather than a
                // radio button.
                Image(systemName: "checkmark")
                    .font(.andemos(.body).weight(.semibold))
                    .foregroundStyle(AndemosColors.accent)
                    .opacity(selectedParishID == parish.id ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selectedParishID == parish.id ? [.isSelected] : [])
    }

    private var visitLengthSection: some View {
        Section {
            Picker("Length", selection: $duration) {
                ForEach(VisitDuration.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.segmented)
            .disabled(usesCustomRange)

            Toggle("Choose an end date", isOn: $usesCustomRange)
                .tint(AndemosColors.accent)

            if usesCustomRange {
                DatePicker(
                    "Ends",
                    selection: $customEnd,
                    in: Date()...,
                    displayedComponents: [.date]
                )
            }
        } header: {
            Text("How long")
        } footer: {
            Text("You can return to your home parish at any time.")
        }
    }

    // MARK: - Actions

    private var canConfirm: Bool {
        guard let selectedParishID else { return false }
        return switch intent {
        // Visiting your own home parish is meaningless, so it is not offered.
        case .visit: selectedParishID != homeParishID
        case .home, .explore: true
        }
    }

    private func confirm() {
        guard let selectedParishID else { return }

        switch intent {
        case .home:
            environment.perform {
                try environment.parishStore.setHomeParish(selectedParishID)
            }

        case .visit:
            let start = Date()
            environment.perform {
                if usesCustomRange {
                    try environment.parishStore.beginVisit(
                        to: selectedParishID,
                        from: start,
                        // Run to the end of the chosen day, not to this moment on it.
                        until: endOfDay(for: customEnd)
                    )
                } else {
                    try environment.parishStore.beginVisit(
                        to: selectedParishID,
                        duration: duration,
                        startingAt: start
                    )
                }
            }

        case .explore:
            // Exploration changes nothing that is stored, by design.
            break
        }

        dismiss()
    }

    private func endOfDay(for date: Date) -> Date {
        let calendar = Calendar.current
        let startOfNextDay = calendar.date(
            byAdding: .day,
            value: 1,
            to: calendar.startOfDay(for: date)
        )
        return startOfNextDay ?? date
    }
}
