//
//  SaintIndexView.swift
//  Andemos
//
//  All saints, A to Z: a searchable list with a letter index. A saint Andemos
//  tells opens their page; any other opens a short page of what the sources
//  state, with links to them.
//

import SwiftUI

struct SaintIndexView: View {
    @State private var query = ""

    private var isSearching: Bool { !query.trimmingCharacters(in: .whitespaces).isEmpty }

    var body: some View {
        AndemosList {
            if isSearching {
                let results = SaintIndex.search(query)
                if results.isEmpty {
                    ContentUnavailableView.search(text: query)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(results) { row in
                        SaintIndexRowLink(row: row)
                    }
                }
            } else {
                Section {
                    Text("\(SaintIndex.rows.count) saints. Each page shows only what its sources say.")
                        .font(.andemos(.subheadline))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .listRowBackground(Color.clear)
                }
                .sectionIndexLabel(nil as String?)
                ForEach(SaintIndex.sections, id: \.letter) { section in
                    Section(section.letter) {
                        ForEach(section.rows) { row in
                            SaintIndexRowLink(row: row)
                        }
                    }
                    .sectionIndexLabel(section.letter)
                }
            }
        }
        .listSectionIndexVisibility(isSearching ? .hidden : .visible)
        .andemosListBackground()
        .searchable(text: $query, prompt: "Search by name")
        .navigationTitle("All saints, A to Z")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// A row that opens the right page for its saint.
private struct SaintIndexRowLink: View {
    let row: SaintIndex.Row

    var body: some View {
        NavigationLink {
            switch row.destination {
            case .entry(let entry): SaintIndexEntryView(entry: entry)
            case .profile(let profile): SaintDetailView(saint: profile)
            case .witness(let witness): NationalWitnessView(witness: witness)
            }
        } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(row.name)
                    .font(.andemos(.body).weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                if !row.detail.isEmpty {
                    Text(row.detail)
                        .font(.andemos(.footnote))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .accessibilityElement(children: .combine)
        }
    }
}

// MARK: - Entry page

/// What the sources state about one saint, and where to read more.
struct SaintIndexEntryView: View {
    let entry: SaintIndexEntry

    var body: some View {
        AndemosList {
            Section {
                VStack(alignment: .leading, spacing: 4) {
                    Text(entry.name)
                        .font(.andemosSerif(.title))
                        .fixedSize(horizontal: false, vertical: true)
                    if let descriptor = entry.descriptor {
                        Text(descriptor)
                            .font(.andemosSerif(.title3).italic())
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(.vertical, 4)
                .accessibilityElement(children: .combine)
                .listRowBackground(Color.clear)
            }

            if entry.died != nil || entry.feast != nil || entry.canonized != nil {
                Section("Facts") {
                    if let died = entry.died {
                        fact("Died", value: died)
                    }
                    if let feast = entry.feast {
                        fact("Feast day", value: feast.title,
                             note: entry.feastIsFromMartyrology ? "In the Roman Martyrology" : "As the sources give it")
                    }
                    if let canonized = entry.canonized {
                        if let url = canonized.url {
                            Link(destination: url) {
                                fact("Canonized", value: canonized.dateTitle, note: "By \(canonized.pope) · vatican.va", isLink: true)
                            }
                        } else {
                            fact("Canonized", value: canonized.dateTitle, note: "By \(canonized.pope)")
                        }
                    }
                }
            }

            let passages = WitnessSources.passages(for: entry.id)
            if !passages.isEmpty {
                Section {
                    WitnessSourcesBlock(passages: passages, title: "Who this saint was")
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets(top: AndemosSpacing.small, leading: AndemosSpacing.standard,
                                                  bottom: AndemosSpacing.small, trailing: AndemosSpacing.standard))
                    if let feast = entry.feast {
                        FeastDayActions(invitation: FeastDayInvitation(title: entry.name, monthDay: feast, passage: passages.first))
                            .listRowBackground(Color.clear)
                    }
                }
            }

            Section {
                ForEach(entry.sources, id: \.self) { source in
                    if let url = source.url {
                        Link(destination: url) {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(source.title)
                                        .font(.andemos(.body))
                                        .foregroundStyle(.primary)
                                        .fixedSize(horizontal: false, vertical: true)
                                    Text(source.detail)
                                        .font(.andemos(.footnote))
                                        .foregroundStyle(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                Spacer(minLength: 0)
                                Image(systemName: "arrow.up.right")
                                    .font(.andemos(.footnote).weight(.semibold))
                                    .foregroundStyle(.tertiary)
                                    .accessibilityHidden(true)
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
            } header: {
                Text("Sources")
            } footer: {
                Text(passages.isEmpty
                     ? "Andemos hasn’t written this saint’s story. Dates here aren’t part of the Mass calendar."
                     : "Dates here aren’t part of the Mass calendar.")
            }
        }
        .andemosListBackground()
        .navigationTitle(entry.name)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func fact(_ label: LocalizedStringKey, value: String, note: String? = nil, isLink: Bool = false) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(label)
                .foregroundStyle(.secondary)
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(value)
                    .foregroundStyle(.primary)
                if let note {
                    Text(note)
                        .font(.andemos(.footnote))
                        .foregroundStyle(isLink ? Color.accentColor : .secondary)
                }
            }
            .multilineTextAlignment(.trailing)
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack { SaintIndexView() }
}

#Preview("A saint from the Encyclopedia") {
    NavigationStack {
        if let entry = SaintIndex.fromTheEncyclopedia.first(where: { $0.name == "Theodore of Studium" }) {
            SaintIndexEntryView(entry: entry)
        }
    }
}
