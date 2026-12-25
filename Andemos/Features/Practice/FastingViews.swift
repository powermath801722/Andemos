//
//  FastingViews.swift
//  Andemos
//
//  Fasting and abstinence as the reader's bishops' conference asks it:
//  today, the days ahead, the norms with their sources, the fast before
//  Communion, and who is excused. Nothing is recorded or counted.
//

import SwiftUI

extension PenanceAge {
    /// Where the reader's optional age band is kept, on this device (and in its backup).
    static let storageKey = "practice.fasting.age"
}

/// Fasting and abstinence, for the conference whose calendar Andemos follows.
struct FastingView: View {
    let conference: PenanceConference
    let liturgicalCalendar: LiturgicalCalendar
    var today: Date = AndemosClock.now

    @AppStorage(PenanceAge.storageKey) private var ageRaw = PenanceAge.unspecified.rawValue

    private let tint = FormationTheme.virtue.tint

    private var age: PenanceAge { PenanceAge(rawValue: ageRaw) ?? .unspecified }

    private var todayDay: PenanceDay {
        FastingRules.day(for: today, conference: conference, liturgicalCalendar: liturgicalCalendar)
    }

    private var comingDays: [PenanceDay] {
        guard let tomorrow = Calendar.liturgical.date(byAdding: .day, value: 1, to: today) else { return [] }
        return FastingRules.upcoming(from: tomorrow, days: 21, conference: conference, liturgicalCalendar: liturgicalCalendar)
    }

    var body: some View {
        AndemosList {
            Section {
                FastingTodaySummary(day: todayDay, age: age, tint: tint)
                    .padding(.vertical, AndemosSpacing.small)
            } header: {
                Text(today.formatted(.dateTime.weekday(.wide).month(.wide).day()))
            }

            Section {
                Picker("Your age", selection: $ageRaw) {
                    ForEach(PenanceAge.allCases) { band in
                        Text(band.title).tag(band.rawValue)
                    }
                }
                .pickerStyle(.menu)
                .accessibilityIdentifier("fasting.age")
            } footer: {
                Text("Optional. It’s kept on this device and in its backup, never sent to Andemos, and only adds a line for you above.")
            }

            Section {
                if comingDays.isEmpty {
                    Text("Nothing is asked in the next three weeks.")
                        .andemosSupporting()
                }
                ForEach(comingDays) { day in
                    VStack(alignment: .leading, spacing: 2) {
                        Text(day.date.formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                        Text(day.title ?? "")
                            .font(.andemos(.body).weight(.medium))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .accessibilityElement(children: .combine)
                }
            } header: {
                Text("The next three weeks")
            }

            Section {
                ForEach(conference.rules, id: \.self) { rule in
                    Label {
                        Text(rule).fixedSize(horizontal: false, vertical: true)
                    } icon: {
                        Image(systemName: "circle.fill")
                            .font(.system(size: 6))
                            .foregroundStyle(tint)
                    }
                }
                if let source = conference.source {
                    Link(destination: source.url) {
                        Label(source.title, systemImage: "safari")
                    }
                }
                if let source = conference.secondarySource {
                    Link(destination: source.url) {
                        Label(source.title, systemImage: "safari")
                    }
                }
            } header: {
                Text(conference.name)
            } footer: {
                if conference.isCheckedAgainstConference {
                    Text("Checked against what the conference publishes. Andemos follows your calendar’s conference, set in Settings.")
                } else {
                    Text("Your bishops’ conference may add details — ask your parish. Andemos shows the universal law until it has checked your conference’s norms.")
                }
            }

            Section {
                ForEach(FastingRules.eucharisticFast, id: \.self) { line in
                    Text(line).fixedSize(horizontal: false, vertical: true)
                }
                CitationLabel(text: FastingRules.eucharisticFastCitation)
            } header: {
                Text("The fast before Communion")
            }

            Section {
                ForEach(FastingRules.exemptions, id: \.self) { line in
                    Text(line).fixedSize(horizontal: false, vertical: true)
                }
                CitationLabel(text: FastingRules.citation)
            } header: {
                Text("If you can’t")
            } footer: {
                Text("Andemos describes the Church’s discipline. It isn’t medical advice. Speak with your pastor or a doctor about your own situation.")
            }
        }
        .andemosListBackground()
        .navigationTitle("Fasting and abstinence")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About fasting and abstinence", title: "About fasting and abstinence") {
                    AndemosInfoSection("What the words mean", symbol: "fork.knife",
                        "Abstinence means no meat. Fasting means eating less: one full meal, and two smaller meals that together aren’t equal to it.")
                    AndemosInfoSection("Why the Church asks it", symbol: "heart",
                        "Fasting, prayer, and almsgiving turn the heart back to God and open it to others. Penance is an offering, not a test.")
                    AndemosInfoSection("Whose rules", symbol: "building.columns",
                        "The universal law sets the days and ages (canons 1249–1253). Each bishops’ conference fills in the details. Andemos shows the conference of the calendar you follow.")
                    AndemosInfoSection("Private", symbol: "lock",
                        "Andemos never records whether you fasted. Your age range, if you give it, is kept on this device and in its backup, and never sent to Andemos.")
                    AndemosInfoWhy(.graceIsNotAScore, "Fasting is an offering to God, so Andemos never records it, counts it, or mentions a day you missed.")
                }
            }
        }
    }
}

/// Today's fasting status: the headline, what it asks, and the reader's own
/// line when they've given their age.
struct FastingTodaySummary: View {
    let day: PenanceDay
    let age: PenanceAge
    var tint: Color = FormationTheme.virtue.tint

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.small) {
                SacredMark(.cross, size: 18, relativeTo: .headline)
                    .foregroundStyle(tint)
                Text(day.todayHeadline ?? String(localized: "No fast or abstinence today"))
                    .font(.andemosSerif(.headline))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let detail = day.detail {
                Text(detail)
                    .fixedSize(horizontal: false, vertical: true)
            } else if day.occasion == .weekdayOfLent {
                Text("Lent is a season of penance. Nothing more is required today.")
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let note = day.personalNote(for: age) {
                Text(note)
                    .font(.andemos(.callout).weight(.semibold))
                    .foregroundStyle(tint)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
