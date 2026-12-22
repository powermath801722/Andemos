//
//  PrimarySourcesView.swift
//  Andemos
//
//  Learn › The Church's own texts: the councils, the encyclicals, the Fathers,
//  the Doctors, and the foundational documents, each opening the source.
//  Free for everyone — they are the Church's, freely published.
//

import SwiftUI

struct PrimarySourcesView: View {
    enum Collection: String, CaseIterable, Identifiable {
        case councils, encyclicals, fathers, doctors, foundations
        var id: String { rawValue }

        var title: LocalizedStringResource {
            switch self {
            case .councils: "Councils"
            case .encyclicals: "Encyclicals"
            case .fathers: "Fathers"
            case .doctors: "Doctors"
            case .foundations: "Foundations"
            }
        }
    }

    @State private var collection: Collection

    init(initialCollection: Collection = .councils) {
        _collection = State(initialValue: initialCollection)
    }

    var body: some View {
        AndemosList {
            Section {
                VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                    Text("The Church’s own texts")
                        .font(.andemosSerif(.title2))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Each one opens the source itself.")
                        .andemosSupporting()
                }
                .listRowBackground(Color.clear)
                // Side insets, so the first letter isn't clipped at the edge.
                .listRowInsets(EdgeInsets(top: 0, leading: AndemosSpacing.xSmall, bottom: AndemosSpacing.small, trailing: AndemosSpacing.xSmall))

                AndemosChoiceChips(
                    items: Collection.allCases,
                    selection: $collection,
                    value: { $0 },
                    title: { String(localized: $0.title) },
                    tint: AndemosColors.brass
                )
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
                .accessibilityIdentifier("sources.collection")

                // Every collection at once, searchable, with the Bible,
                // the saints, the prayers, and the plans besides.
                NavigationLink {
                    LibraryView()
                } label: {
                    Label("Search them all in the Library", systemImage: "magnifyingglass")
                        .font(.andemos(.subheadline).weight(.semibold))
                        .foregroundStyle(AndemosColors.accent)
                }
                .accessibilityIdentifier("sources.library")
            }

            switch collection {
            case .councils: councils
            case .encyclicals: encyclicals
            case .fathers: fathers
            case .doctors: doctors
            case .foundations: foundations
            }
        }
        .andemosListBackground()
        .navigationTitle("Primary sources")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About primary sources", title: "About primary sources") {
                    AndemosInfoSection("What’s here", symbol: "building.columns",
                        "The councils, the popes, the Fathers and Doctors, and the documents everything else rests on.")
                    AndemosInfoSection("The Fathers", symbol: "scroll",
                        "The Vatican doesn’t publish the Fathers’ own writings online. Each opens the general audience in which Pope Benedict XVI presented that Father (2007–2008).",
                        "Many of the Fathers’ words are also read in the Office of Readings of the Liturgy of the Hours.")
                    AndemosInfoWhy(.teachingIsReviewed, "Andemos opens the Church’s own texts rather than retelling them.")
                }
            }
        }
    }

    // MARK: Collections

    @ViewBuilder
    private var councils: some View {
        Section {
            ForEach(PrimarySources.councils) { council in
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline) {
                        Text("\(council.number)")
                            .font(.andemos(.caption).monospacedDigit().weight(.semibold))
                            .foregroundStyle(AndemosColors.brass)
                            .frame(minWidth: 22, alignment: .leading)
                        Text(council.name).font(.andemos(.body).weight(.medium))
                    }
                    Text("\(council.years) · \(council.place) · \(council.popes)")
                        .font(.andemos(.caption))
                        .foregroundStyle(.secondary)
                    if let url = council.url {
                        Link(destination: url) {
                            Label(council.number <= 7 || council.number >= 20 ? "Open the council’s texts" : "Read about this council", systemImage: "arrow.up.right.square")
                                .font(.andemos(.footnote).weight(.semibold))
                        }
                    }
                    if let note = council.note {
                        Text(note).font(.andemos(.caption2)).foregroundStyle(.tertiary)
                    }
                }
                .padding(.vertical, 2)
            }
        } header: {
            Text("The twenty-one ecumenical councils")
        } footer: {
            Text("Councils and the popes who convened or confirmed them.")
        }

        Section("Second Vatican Council · 16 documents") {
            ForEach(PrimarySources.vaticanII) { sourceRow($0) }
        }
        Section("First Vatican Council") {
            ForEach(PrimarySources.vaticanI) { sourceRow($0) }
        }
    }

    @ViewBuilder
    private var encyclicals: some View {
        Section {
            ForEach(PrimarySources.encyclicalIndexes) { sourceRow($0) }
        } header: {
            Text("Every encyclical, pope by pope")
        } footer: {
            Text("Each opens the Vatican’s list of that pope’s encyclicals.")
        }
        Section("Encyclicals often returned to") {
            ForEach(PrimarySources.landmarkEncyclicals) { sourceRow($0) }
        }
    }

    private var fathers: some View {
        Section {
            ForEach(PrimarySources.fathers) { sourceRow($0) }
        } header: {
            Text("The Fathers of the Church")
        } footer: {
            Text("Each opens Pope Benedict XVI’s audience on that Father.")
        }
    }

    private var doctors: some View {
        Section {
            ForEach(DoctorsOfTheChurch.all) { sourceRow($0.source) }
        } header: {
            Text("The 38 Doctors of the Church")
        } footer: {
            Text("In the order they were proclaimed, from Saint Gregory the Great to Saint John Henry Newman in 2025.")
        }
    }

    private var foundations: some View {
        Section("Foundational documents") {
            ForEach(PrimarySources.foundations) { sourceRow($0) }
        }
    }

    private func sourceRow(_ source: PrimarySource) -> some View {
        Group {
            if let url = source.url {
                Link(destination: url) { rowLabel(source, isLinked: true) }
            } else {
                rowLabel(source, isLinked: false)
            }
        }
        .accessibilityIdentifier("source.\(source.id)")
    }

    private func rowLabel(_ source: PrimarySource, isLinked: Bool) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(source.title).foregroundStyle(.primary)
                Text(source.detail).font(.andemos(.caption)).foregroundStyle(.secondary)
                if let note = source.note {
                    Text(note).font(.andemos(.caption2)).foregroundStyle(.tertiary)
                }
            }
            Spacer()
            if isLinked {
                Image(systemName: "arrow.up.right.square")
                    .foregroundStyle(AndemosColors.accent)
                    .accessibilityHidden(true)
            }
        }
    }
}

#Preview {
    NavigationStack { PrimarySourcesView() }
}
