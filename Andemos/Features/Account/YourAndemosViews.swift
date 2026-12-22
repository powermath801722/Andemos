//
//  YourAndemosViews.swift
//  Andemos
//
//  What signing in adds: a patron saint — with a greeting on their feast and
//  a countdown to it — and prayers saved to come back to.
//

import SwiftUI

/// Account › Your Andemos.
struct YourAndemosSection: View {
    let environment: AppEnvironment
    let isSignedIn: Bool

    private var members: MemberStore { environment.memberStore }

    var body: some View {
        Section {
            if isSignedIn {
                NavigationLink {
                    PatronSaintPicker(environment: environment)
                } label: {
                    LabeledContent {
                        Text(members.patronSaint?.name ?? String(localized: "Choose"))
                            .lineLimit(1)
                    } label: {
                        Label("Patron saint", systemImage: "person.crop.circle.badge.checkmark")
                    }
                }
                if let saint = members.patronSaint, let feast = saint.nextFeast(after: AndemosClock.now) {
                    let days = Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: AndemosClock.now), to: feast).day ?? 0
                    Label(days == 0 ? String(localized: "Today is \(saint.name)’s feast")
                                    : String(localized: "\(saint.name)’s feast is in \(days) days, on \(feast.formatted(.dateTime.month(.wide).day()))"),
                          systemImage: "calendar.badge.clock")
                        .font(.andemos(.subheadline))
                        .foregroundStyle(.secondary)
                }
                NavigationLink {
                    SavedPrayersView(environment: environment)
                } label: {
                    LabeledContent {
                        Text("\(members.savedPrayerIDs.count)")
                    } label: {
                        Label("Saved prayers", systemImage: "bookmark")
                    }
                }
            } else {
                Label("Sign in to choose a patron saint — Andemos greets you on their feast — and to save the prayers you return to.", systemImage: "star")
                    .font(.andemos(.subheadline))
                    .foregroundStyle(.secondary)
            }
        } header: {
            Text("Your Andemos")
        } footer: {
            if isSignedIn {
                Text("Kept on this device with your account. Prayer itself never needs an account.")
            }
        }
    }
}

/// Choose a patron saint from the library.
struct PatronSaintPicker: View {
    let environment: AppEnvironment

    @Environment(\.dismiss) private var dismiss
    @State private var query = ""

    private var saints: [SaintProfile] {
        let all = query.trimmingCharacters(in: .whitespaces).isEmpty ? SaintLibrary.all : SaintLibrary.search(query)
        return all.sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    var body: some View {
        AndemosList {
            if environment.memberStore.patronSaint != nil {
                Section {
                    Button("No patron saint", systemImage: "xmark.circle", role: .destructive) {
                        environment.memberStore.setPatronSaint(nil)
                        dismiss()
                    }
                }
            }
            Section {
                ForEach(saints) { saint in
                    Button {
                        environment.memberStore.setPatronSaint(saint)
                        dismiss()
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(saint.name).foregroundStyle(.primary)
                                Text([saint.epithet, saint.feastLabel].compactMap(\.self).joined(separator: " · "))
                                    .font(.andemos(.caption))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if environment.memberStore.patronSaintID == saint.id {
                                Image(systemName: "checkmark").foregroundStyle(AndemosColors.accent)
                            }
                        }
                    }
                    .accessibilityAddTraits(environment.memberStore.patronSaintID == saint.id ? .isSelected : [])
                }
            } footer: {
                Text("The saint you were named for, chose at Confirmation, or simply love.")
            }
        }
        .andemosListBackground()
        .searchable(text: $query, prompt: "Search saints")
        .navigationTitle("Patron saint")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// The prayers a signed-in reader has saved.
struct SavedPrayersView: View {
    let environment: AppEnvironment

    var body: some View {
        AndemosList {
            let prayers = environment.memberStore.savedPrayers
            if prayers.isEmpty {
                ContentUnavailableView(
                    "No saved prayers yet",
                    systemImage: "bookmark",
                    description: Text("Open any prayer in Learn › Prayer and tap the bookmark to keep it here.")
                )
                .listRowBackground(Color.clear)
            } else {
                ForEach(prayers) { prayer in
                    NavigationLink(prayer.title) { PrayerDetailView(prayer: prayer) }
                }
                .onDelete { offsets in
                    for index in offsets { environment.memberStore.toggleSaved(prayers[index]) }
                }
            }
        }
        .andemosListBackground()
        .navigationTitle("Saved prayers")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// On Home, on the patron saint's feast.
struct PatronFeastCard: View {
    let saint: SaintProfile
    let name: String?

    var body: some View {
        NavigationLink {
            SaintDetailView(saint: saint)
        } label: {
            HStack(spacing: AndemosSpacing.medium) {
                Image(systemName: "sparkles")
                    .font(.andemos(.title2))
                    .foregroundStyle(AndemosColors.brass)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name.map { String(localized: "A happy feast, \($0)") } ?? String(localized: "A happy feast"))
                        .font(.andemosSerif(.headline))
                    Text("Today the Church remembers your patron, \(saint.name).")
                        .font(.andemos(.subheadline))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.andemos(.footnote).weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            .padding(AndemosSpacing.standard)
            .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.large))
            .overlay {
                RoundedRectangle(cornerRadius: AndemosRadius.large).strokeBorder(AndemosColors.brass.opacity(0.5), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("home.patronFeast")
    }
}
