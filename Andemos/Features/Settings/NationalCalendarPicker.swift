//
//  NationalCalendarPicker.swift
//  Andemos
//
//  Choosing a country's calendar: the United States and its neighbors first,
//  then every country in the world by name. A country whose conference
//  calendar Andemos doesn't have yet follows the General Roman Calendar, and the
//  row says so.
//

import SwiftUI

struct NationalCalendarPicker: View {
    let title: LocalizedStringResource
    @Binding var selection: String
    var onChoose: () -> Void = {}

    @State private var query = ""
    @Environment(\.dismiss) private var dismiss

    /// Every country, by its name in the reader's language.
    private static let countries: [(region: String, name: String)] = Locale.Region.isoRegions
        .map(\.identifier)
        .filter { $0.count == 2 && $0.allSatisfy(\.isLetter) }
        .compactMap { code in Locale.current.localizedString(forRegionCode: code).map { (code, $0) } }
        .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }

    private static let regionalCalendars: [NationalCalendar] = NationalCalendar.all.filter { calendar in
        calendar.id != NationalCalendar.general.id
            && !countries.contains { NationalCalendar.calendar(forRegion: $0.region).id == calendar.id }
    }

    private var matches: [(region: String, name: String)] {
        let text = query.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return Self.countries }
        return Self.countries.filter {
            $0.name.localizedCaseInsensitiveContains(text)
                || NationalCalendar.calendar(forRegion: $0.region).name.localizedCaseInsensitiveContains(text)
        }
    }

    var body: some View {
        AndemosList {
            if query.isEmpty {
                Section("Nearby") {
                    ForEach(["US", "CA", "MX"], id: \.self) { id in
                        row(calendar: NationalCalendar.calendar(id: id), label: NationalCalendar.calendar(id: id).name)
                    }
                }
                Section {
                    row(calendar: .general, label: NationalCalendar.general.name)
                } footer: {
                    Text("The calendar of the whole Church, without any country’s own days.")
                }
            }

            // Calendars no single country leads to, such as Scotland and Wales
            // beside England.
            let regional = Self.regionalCalendars.filter {
                query.isEmpty || $0.name.localizedCaseInsensitiveContains(query)
            }
            if !regional.isEmpty {
                Section("Within a country") {
                    ForEach(regional) { calendar in
                        row(calendar: calendar, label: calendar.name)
                    }
                }
            }

            Section("Every country") {
                ForEach(matches, id: \.region) { country in
                    row(calendar: NationalCalendar.calendar(forRegion: country.region), label: country.name, region: country.region)
                }
            }
        }
        .andemosListBackground()
        // Pinned: finding a country is what the page is for.
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always), prompt: "Country")
        .navigationTitle(Text(title))
        .navigationBarTitleDisplayMode(.inline)
    }

    /// `region` is set for a row in the list of every country; it shows as
    /// chosen only for the calendar's own first country, so choosing the
    /// General Roman Calendar doesn't check a hundred rows.
    private func row(calendar: NationalCalendar, label: String, region: String? = nil) -> some View {
        let isSelected = calendar.id == selection && (region == nil || calendar.regions.first == region)
        return Button {
            selection = calendar.id
            onChoose()
            dismiss()
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(label).foregroundStyle(.primary)
                    if calendar.name != label {
                        Text(calendar.id == NationalCalendar.general.id
                             ? String(localized: "General Roman Calendar")
                             : String(localized: "\(calendar.name)’s calendar"))
                            .font(.andemos(.caption))
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundStyle(AndemosColors.accent)
                        .accessibilityHidden(true)
                }
            }
        }
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
