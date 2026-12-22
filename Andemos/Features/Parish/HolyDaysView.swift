//
//  HolyDaysView.swift
//  Andemos
//
//  The next holy days of obligation for the reader's country, with the home
//  parish's Mass times on each, and a gentle word on the obligation.
//
//  Charter Principle 1: a calendar, never a checklist. Andemos doesn't ask, and
//  doesn't record, whether anyone went to Mass.
//

import SwiftUI

/// Chooses the holy-day rule for a national calendar, with the reader's own
/// Ascension choice in the United States.
@MainActor
enum HolyDayContext {
    static func conference(for calendar: NationalCalendar, environment: AppEnvironment) -> HolyDayConference {
        let options: LiturgicalCalendarOptions = calendar.id == NationalCalendar.unitedStates.id
            ? (environment.transfersSolemnitiesToSunday ? .unitedStatesTypical : .universal)
            : calendar.options
        return .forCalendar(calendar, options: options)
    }

    static func dateText(_ date: Date) -> String {
        date.formatted(.dateTime.weekday(.wide).month(.wide).day().year())
    }
}

/// The card on the Parish page: the next few holy days, one tap from the rest.
struct ParishHolyDaysCard: View {
    let environment: AppEnvironment
    let parish: ParishReference?

    private var calendar: NationalCalendar { environment.nationalCalendar }

    var body: some View {
        let conference = HolyDayContext.conference(for: calendar, environment: environment)
        let upcoming = HolyDaysOfObligation.upcoming(from: AndemosClock.now, conference: conference, count: 3)
        NavigationLink {
            HolyDaysView(environment: environment, parish: parish)
        } label: {
            VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 2) {
                        AndemosSectionLabel(text: "Holy days of obligation")
                        Text(calendar.name)
                            .font(.andemos(.subheadline))
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right")
                        .font(.andemos(.footnote).weight(.semibold))
                        .foregroundStyle(.tertiary)
                        .accessibilityHidden(true)
                }
                ForEach(upcoming) { day in
                    HolyDayRow(day: day, compact: true)
                }
                if !conference.isConferenceSpecific {
                    Text("Your bishops’ conference may move or dispense some of these — ask your parish.")
                        .andemosDisclosure()
                }
            }
            .padding(AndemosSpacing.standard)
            .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.large))
            .overlay { RoundedRectangle(cornerRadius: AndemosRadius.large).strokeBorder(AndemosColors.hairline, lineWidth: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens holy days with Mass times")
        .accessibilityIdentifier("parish.holyDays")
    }
}

/// One holy day: its date, its name, and whether it obliges this year.
struct HolyDayRow: View {
    let day: HolyDayOfObligation
    var compact = false

    var body: some View {
        HStack(alignment: .top, spacing: AndemosSpacing.medium) {
            Image(systemName: day.kind.symbolName)
                .font(.andemos(.body))
                .foregroundStyle(day.isObligatory ? AndemosColors.accent : AndemosColors.mutedText)
                .frame(width: 28)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(day.kind.title)
                    .font(.andemos(.body).weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(HolyDayContext.dateText(day.date))
                    .font(.andemos(.subheadline))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if !day.isObligatory {
                    Label("Not a day of obligation this year", systemImage: "info.circle")
                        .font(.andemos(.footnote).weight(.medium))
                        .foregroundStyle(AndemosColors.mutedText)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !compact, let note = day.note {
                    Text(note.text).andemosSupporting()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Every holy day for the year ahead, the parish's Mass times on each, and
/// what the obligation asks.
struct HolyDaysView: View {
    let environment: AppEnvironment
    let parish: ParishReference?

    private enum Place: String, CaseIterable, Identifiable {
        case visiting, home
        var id: String { rawValue }
    }

    @State private var place: Place = .visiting

    private var visit: NationalCalendar? { environment.activeVisitCalendar }

    private var shownCalendar: NationalCalendar {
        if let visit, place == .visiting { return visit }
        return environment.homeCalendar
    }

    private var office: ParishOffice? { parish.map(ParishOffice.office(for:)) }

    var body: some View {
        let conference = HolyDayContext.conference(for: shownCalendar, environment: environment)
        let upcoming = HolyDaysOfObligation.upcoming(from: AndemosClock.now, conference: conference, count: 12)
            .filter { $0.date < Calendar.liturgical.date(byAdding: .year, value: 1, to: AndemosClock.now) ?? .distantFuture }

        FormationPage(title: String(localized: "Holy days")) {
            FormationDetailHeader(
                theme: .sacramentalLife,
                eyebrow: String(localized: "Parish"),
                title: String(localized: "Holy days of obligation"),
                subtitle: String(localized: "Kept in \(shownCalendar.name)"),
                symbol: "calendar.badge.exclamationmark"
            )

            if let visit {
                travelNote(visit: visit)
            }

            if !conference.isConferenceSpecific {
                Label("Your bishops’ conference may move or dispense some of these — ask your parish.", systemImage: "building.columns")
                    .font(.andemos(.subheadline))
                    .foregroundStyle(AndemosColors.warning)
                    .fixedSize(horizontal: false, vertical: true)
            }

            StudyBlock(eyebrow: "The year ahead", title: "Coming up", tint: AndemosColors.accent) {
                if upcoming.isEmpty {
                    Text("No holy days in the next year besides Sundays.").andemosSupporting()
                }
                ForEach(upcoming) { day in
                    VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                        HolyDayRow(day: day)
                        if day.isObligatory {
                            massTimes
                                .padding(.leading, 28 + AndemosSpacing.medium)
                        }
                    }
                    if day.id != upcoming.last?.id { Divider() }
                }
            }

            StudyBlock(eyebrow: "Why we go", title: "The obligation", tint: AndemosColors.accent) {
                StudyParagraphs(paragraphs: [
                    String(localized: "On Sundays and holy days the Church asks us to take part in Mass, giving the day to God with the whole parish. It is a gift of time, not a test."),
                    String(localized: "Those with a serious reason — illness, caring for infants or the sick, work that cannot be left — are excused. If you can’t go, pray at home and keep the day as you can."),
                    String(localized: "A Mass on the evening before, the vigil, keeps the holy day too (canon 1248).")
                ], citation: "CCC 2180–2183 · CIC 1246–1248", collapses: false)
            }

            StudyBlock(eyebrow: "Sources", title: "Where these rules come from", tint: AndemosColors.accent) {
                ParishSourcesList(sources: HolyDaysOfObligation.sources)
            }
        }
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About holy days", title: "About holy days", summary: "How Andemos finds the holy days for your country.") {
                    AndemosInfoSection("The universal list", symbol: "globe",
                        "Canon 1246 names ten holy days for the whole Church. Each bishops’ conference may move some to Sunday or dispense from them, with Rome’s approval.")
                    AndemosInfoSection("United States", symbol: "flag",
                        "Mary, Mother of God (January 1), the Assumption (August 15), and All Saints (November 1) don’t oblige when they fall on a Saturday or a Monday. The Immaculate Conception and Christmas always do. The Ascension obliges only where it is kept on Thursday; Andemos follows your choice in Settings.")
                    AndemosInfoSection("Canada", symbol: "flag",
                        "Christmas and Mary, Mother of God, besides Sundays.")
                    AndemosInfoSection("Mass times", symbol: "clock",
                        "Holy-day times for the sample parishes are samples. For a real parish, call the office or check its bulletin.")
                    AndemosInfoWhy(.graceIsNotAScore, "Andemos shows the calendar and never asks or records whether you went to Mass.")
                }
            }
        }
    }

    // MARK: Pieces

    @ViewBuilder
    private var massTimes: some View {
        if let office, !office.holyDayMasses.isEmpty, let parish {
            VStack(alignment: .leading, spacing: 2) {
                Text("Mass at \(parish.name)")
                    .font(.andemos(.footnote).weight(.semibold))
                ForEach(office.holyDayMasses, id: \.self) { time in
                    Text(time).font(.andemos(.footnote)).fixedSize(horizontal: false, vertical: true)
                }
                if office.isSample {
                    Label("Sample times", systemImage: "testtube.2")
                        .font(.andemos(.caption).weight(.medium))
                        .foregroundStyle(AndemosColors.warning)
                }
            }
            .accessibilityElement(children: .combine)
        } else if parish != nil {
            Text("Call the parish office for holy-day Mass times.").andemosSupporting()
        } else {
            Text("Choose a home parish to see its Mass times here.").andemosSupporting()
        }
    }

    private func travelNote(visit: NationalCalendar) -> some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            Picker("Show the holy days of", selection: $place) {
                Text(visit.name).tag(Place.visiting)
                Text(environment.homeCalendar.name).tag(Place.home)
            }
            .pickerStyle(.segmented)

            Label("You’re away from home", systemImage: "suitcase.rolling")
                .font(.andemos(.subheadline).weight(.semibold))
                .foregroundStyle(AndemosColors.warning)
            Text("Travelers aren’t bound by their home country’s own holy days while away (canon 13). The simplest way: keep the holy days of \(visit.name), where you are, and ask a priest there if you’re unsure.")
                .andemosSupporting()
        }
        .padding(AndemosSpacing.standard)
        .background(AndemosColors.warning.opacity(0.08), in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
    }
}

/// Reputable sources, each opening in Andemos's browser.
struct ParishSourcesList: View {
    let sources: [ParishSourceLink]

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            ForEach(sources, id: \.self) { source in
                Link(destination: source.url) {
                    HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.small) {
                        Image(systemName: "link")
                            .font(.andemos(.footnote))
                            .accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(source.title)
                                .font(.andemos(.subheadline).weight(.medium))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                            Text(source.url.host() ?? source.url.absoluteString)
                                .font(.andemos(.caption))
                                .foregroundStyle(.secondary)
                        }
                    }
                }
                .foregroundStyle(AndemosColors.accent)
            }
        }
    }
}
