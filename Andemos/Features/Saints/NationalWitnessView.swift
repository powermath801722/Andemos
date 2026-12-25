//
//  NationalWitnessView.swift
//  Andemos
//
//  The saints of the nations: those only a country's own calendar keeps.
//  Andemos hasn't written their stories, so a page says only what the calendars
//  say — where, when, and at what rank — and opens their life at GCatholic
//  and, where its feast day matches, at Catholic Online.
//

import SwiftUI

nonisolated extension NationalWitness {
    /// A saint or a blessed, rather than a feast of Our Lady or a dedication.
    var honorsAPerson: Bool { Self.honorsAPerson(title) }

    static func honorsAPerson(_ title: String) -> Bool {
        ["Saint", "Saints", "Blessed", "Ss."].contains { title.hasPrefix($0) }
    }

    func plainTitle(for rank: LiturgicalRank) -> String {
        Self.plainTitle(for: rank, title: title)
    }

    /// The rank in everyday words, as `Celebration.plainRankTitle` gives it:
    /// "Saint’s day" only for a saint or a blessed.
    static func plainTitle(for rank: LiturgicalRank, title: String) -> String {
        if (rank == .memorial || rank == .optionalMemorial) && !honorsAPerson(title) {
            return String(localized: "Memorial")
        }
        return rank.plainTitle
    }

    /// Each date the witness is kept on, once.
    var dates: [MonthDay] {
        var seen: [MonthDay] = []
        for kept in kept {
            let date = MonthDay(month: kept.month, day: kept.day)
            if !seen.contains(date) { seen.append(date) }
        }
        return seen
    }
}

// MARK: - Witness page

struct NationalWitnessView: View {
    let witness: NationalWitness

    private let theme = FormationTheme.mission

    var body: some View {
        FormationPage(title: witness.name) {
            header

            StudyBlock(eyebrow: "Where and when", title: "Kept in", tint: theme.tint) {
                VStack(spacing: 0) {
                    ForEach(Array(witness.kept.enumerated()), id: \.offset) { offset, kept in
                        HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.medium) {
                            Text(kept.calendarName)
                                .font(.andemos(.subheadline).weight(.semibold))
                                .fixedSize(horizontal: false, vertical: true)
                            Spacer(minLength: AndemosSpacing.small)
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(MonthDay(month: kept.month, day: kept.day).title)
                                    .font(.andemos(.subheadline))
                                Text(witness.plainTitle(for: kept.rank))
                                    .font(.andemos(.caption).weight(.semibold))
                                    .foregroundStyle(theme.tint)
                            }
                            .multilineTextAlignment(.trailing)
                        }
                        .padding(.vertical, AndemosSpacing.small)
                        .accessibilityElement(children: .combine)
                        if offset < witness.kept.count - 1 { Divider() }
                    }
                }
                .padding(.horizontal, AndemosSpacing.standard)
                .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                .overlay {
                    RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
                }
            }

            let passages = WitnessSources.passages(for: witness.celebrationIDs)
            WitnessSourcesBlock(passages: passages, tint: theme.tint)

            StudyBlock(eyebrow: "Read", title: witness.honorsAPerson ? (passages.isEmpty ? "The life" : "Read further") : "More", tint: theme.tint) {
                if passages.isEmpty {
                    Text(witness.honorsAPerson
                         ? "Andemos hasn’t written this story yet."
                         : "Andemos hasn’t written about this feast yet.")
                        .andemosSupporting()
                }
                if let url = witness.gcatholicURL {
                    Link(destination: url) {
                        FormationLinkRow(
                            title: witness.honorsAPerson ? "Read the life at GCatholic" : "Read more at GCatholic",
                            symbol: "safari",
                            tint: theme.tint
                        )
                    }
                    .buttonStyle(.plain)
                }
                if let url = witness.catholicOnlineURL {
                    Link(destination: url) {
                        FormationLinkRow(title: "Read more at Catholic Online", symbol: "safari", tint: theme.tint)
                    }
                    .buttonStyle(.plain)
                }
            }

            if let first = witness.dates.first {
                FeastDayActions(
                    invitation: FeastDayInvitation(title: witness.name, monthDay: first, passage: passages.first),
                    tint: theme.tint
                )
            }

            RememberFeastButton(feastTitle: witness.name, celebrationID: nil, dates: witness.dates, tint: theme.tint)

            // Canada's days were checked against its Missal; the others not yet.
            let isChecked = witness.kept.allSatisfy { NationalCalendar.calendar(id: $0.calendarID).isCheckedAgainstConference }
            Text(isChecked
                 ? "Dates from GCatholic’s national calendars, checked against the conference’s own."
                 : "Dates from GCatholic’s national calendars, not yet checked against each bishops’ conference.")
                .andemosDisclosure()
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Text("Saints of the nations")
                .font(.andemos(.caption).weight(.semibold))
                .opacity(0.85)
            Text(witness.name)
                .font(.andemosSerif(.title))
                .fixedSize(horizontal: false, vertical: true)
            if witness.title != witness.name {
                Text(witness.title)
                    .font(.andemosSerif(.title3).italic())
                    .opacity(0.9)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .foregroundStyle(.white)
        .padding(AndemosSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: theme.heroColors, startPoint: .topLeading, endPoint: .bottomTrailing),
            in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous)
        )
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Saints of the nations

/// Every witness, by the country that keeps them.
struct NationalWitnessListView: View {
    @State private var query = ""

    private struct Entry: Identifiable {
        let witness: NationalWitness
        let kept: NationalWitness.Kept
        var id: String { "\(witness.id).\(kept.month).\(kept.day)" }
    }

    /// Each calendar with the witnesses it keeps, by date.
    private static let sections: [(calendar: NationalCalendar, entries: [Entry])] = {
        let entries = NationalCalendar.witnesses.flatMap { witness in witness.kept.map { Entry(witness: witness, kept: $0) } }
        let byCalendar = Dictionary(grouping: entries, by: \.kept.calendarID)
        return NationalCalendar.all.compactMap { calendar in
            guard let entries = byCalendar[calendar.id], !entries.isEmpty else { return nil }
            return (calendar, entries.sorted { ($0.kept.month, $0.kept.day) < ($1.kept.month, $1.kept.day) })
        }
    }()

    var body: some View {
        AndemosList {
            if query.trimmingCharacters(in: .whitespaces).isEmpty {
                Section {
                    Text("Saints and feasts kept in a country’s own calendar.")
                        .font(.andemos(.subheadline))
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                        .listRowBackground(Color.clear)
                }
                ForEach(Self.sections, id: \.calendar.id) { section in
                    Section(section.calendar.name) {
                        ForEach(section.entries) { entry in
                            NavigationLink {
                                NationalWitnessView(witness: entry.witness)
                            } label: {
                                NationalWitnessRow(
                                    witness: entry.witness,
                                    detail: "\(MonthDay(month: entry.kept.month, day: entry.kept.day).title) · \(entry.witness.plainTitle(for: entry.kept.rank))"
                                )
                            }
                        }
                    }
                }
            } else {
                let results = NationalWitness.search(query)
                if results.isEmpty {
                    ContentUnavailableView.search(text: query)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(results) { witness in
                        NavigationLink {
                            NationalWitnessView(witness: witness)
                        } label: {
                            NationalWitnessRow(witness: witness)
                        }
                    }
                }
            }
        }
        .andemosListBackground()
        .searchable(text: $query, prompt: "Search saints or countries")
        .navigationTitle("Saints of the nations")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// A witness's title, with where or when they are kept.
struct NationalWitnessRow: View {
    let witness: NationalWitness
    var detail: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(witness.title)
                .font(.andemos(.body).weight(.semibold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Text(detail ?? witness.kept.map(\.calendarName).uniqued().formatted(.list(type: .and)))
                .font(.andemos(.footnote))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

private extension Array where Element == String {
    func uniqued() -> [String] {
        var seen = Set<String>()
        return filter { seen.insert($0).inserted }
    }
}

#Preview("Saint Brigid") {
    NavigationStack {
        if let brigid = NationalWitness.witness(forCelebrationID: "national.ie.brigidKildare") {
            NationalWitnessView(witness: brigid)
        }
    }
}
