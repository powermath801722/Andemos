//
//  LiturgicalCalendarView.swift
//  Andemos
//
//  The Church's year as a month calendar, in the manner of Apple's Calendar:
//  a grid for any month, past or future, each day in its season's color, with
//  a gold-ringed secondary background on the days of saints and feasts. Below
//  the grid, the chosen day; the month's saints and feasts; the principal
//  dates of its liturgical year; and what the seasons and colors mean.
//
//  Every day is computed from the Church's norms, so the calendar has no last
//  page. Months inside `PublishedCalendars.usccb` have been checked day by day
//  against the USCCB's published calendar, and the screen says so.
//

import SwiftData
import SwiftUI

struct LiturgicalCalendarView: View {
    @Bindable var environment: AppEnvironment

    /// The first day of the month on screen.
    @State private var displayedMonth = Calendar.liturgical.startOfMonth(for: AndemosClock.now)
    @State private var selectedDate = Calendar.liturgical.startOfDay(for: AndemosClock.now)
    @State private var isChoosingMonth = false
    @State private var editingFeast: RememberedFeast?

    private var rememberedFeasts: RememberedFeasts { .shared }

    @Environment(\.andemosReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var calendar: LiturgicalCalendar { environment.liturgicalCalendar }
    private var gregorian: Calendar { .liturgical }

    var body: some View {
        let month = MonthGrid(month: displayedMonth, calendar: calendar, gregorian: gregorian)
        let selectedDay = calendar.day(for: selectedDate)

        ScrollView {
            VStack(alignment: .leading, spacing: AndemosSpacing.xLarge) {
                if let visit = environment.activeVisitCalendar {
                    visitBanner(visit)
                }
                VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                    monthHeader
                    weekdayHeader
                    monthGrid(month)
                    // The tapped day opens right under the grid, where the
                    // reader is looking, not below the legend and notes.
                    if let selectedDay {
                        // Swapped in place: a fade would stack the old
                        // and new cards for a moment.
                        dayDetail(selectedDay)
                    }
                    legend(month)
                    coverageNote
                }

                monthCelebrations(month)
                rememberedBlock
                keyDatesBlock
                seasonsBlock
                colorsBlock
            }
            .padding(AndemosSpacing.large)
            .andemosPage()
        }
        // The page takes on the chosen day: its vestment color and, on a
        // feast, the feast's halo.
        .andemosScreenBackground(
            honoring: selectedDay?.honoredCelebration,
            accent: selectedDay.map { LiturgicalTheme.resolve($0.color).accent }
        )
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.3), value: selectedDate)
        .navigationTitle("Liturgical calendar")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About this calendar", title: "About this calendar", identifier: "calendar.info") {
                    calendarInfo
                }
            }
        }
        // A month chosen from the picker opens on its first day (or today),
        // never on a day left over from another month.
        .onChange(of: displayedMonth) { _, month in
            guard !gregorian.isDate(selectedDate, equalTo: month, toGranularity: .month) else { return }
            selectedDate = gregorian.isDate(AndemosClock.now, equalTo: month, toGranularity: .month)
                ? gregorian.startOfDay(for: AndemosClock.now)
                : gregorian.startOfDay(for: month)
        }
        .sheet(isPresented: $isChoosingMonth) {
            MonthPicker(month: $displayedMonth)
                .presentationDetents([.medium])
                .andemosDisplayPreferences()
        }
        .sheet(item: $editingFeast) { feast in
            RememberFeastSheet(feast: feast)
                .andemosDisplayPreferences()
        }
    }

    // MARK: - Month header

    private var monthHeader: some View {
        // At accessibility sizes the month has a line to itself and the
        // buttons go beneath it, so "December" is never cut to "De…".
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: AndemosSpacing.small))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: AndemosSpacing.small))
        return layout {
            monthTitle
            HStack(spacing: AndemosSpacing.small) {
                Spacer(minLength: 0)
                monthControls
            }
        }
        // A steady height, so showing Today never pushes the grid down —
        // a minimum, so large text grows the row instead of being clipped.
        .frame(minHeight: 44)
    }

    private var monthTitle: some View {
        Button {
            isChoosingMonth = true
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.small) {
                // Always one line: a long month shrinks a little rather
                // than breaking as "No-vember" when Today appears.
                Text(displayedMonth.formatted(.dateTime.month(.wide)))
                    .font(.andemosSerif(.title).weight(.semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(displayedMonth.formatted(.dateTime.year()))
                    .font(.andemosSerif(.title3))
                    .foregroundStyle(AndemosColors.accent)
                    .lineLimit(1)
                    .fixedSize()
                Image(systemName: "chevron.down")
                    .font(.andemos(.footnote).weight(.bold))
                    .foregroundStyle(.secondary)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(displayedMonth.formatted(.dateTime.month(.wide).year())). Choose a month")
    }

    @ViewBuilder
    private var monthControls: some View {
        if !gregorian.isDate(displayedMonth, equalTo: AndemosClock.now, toGranularity: .month)
            || !gregorian.isDateInToday(selectedDate) {
            Button("Today") { show(AndemosClock.now, selecting: true) }
                .font(.andemos(.subheadline).weight(.semibold))
                .lineLimit(1)
                .fixedSize()
                .buttonStyle(.bordered)
                .buttonBorderShape(.capsule)
        }
        Button {
            step(by: -1)
        } label: {
            Image(systemName: "chevron.left")
                .frame(width: 22, height: 22)
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.circle)
        .controlSize(.regular)
        .accessibilityLabel("Previous month")
        Button {
            step(by: 1)
        } label: {
            Image(systemName: "chevron.right")
                .frame(width: 22, height: 22)
        }
        .buttonStyle(.bordered)
        .buttonBorderShape(.circle)
        .controlSize(.regular)
        .accessibilityLabel("Next month")
    }

    private var weekdayHeader: some View {
        HStack(spacing: 0) {
            ForEach(Array(MonthGrid.weekdaySymbols(gregorian).enumerated()), id: \.offset) { _, symbol in
                Text(symbol)
                    .font(.andemos(.caption).weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
        .accessibilityHidden(true)
    }

    // MARK: - Grid

    private func monthGrid(_ month: MonthGrid) -> some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 4), count: 7), spacing: 4) {
            ForEach(month.cells) { cell in
                if let day = cell.day {
                    Button {
                        selectedDate = day.date
                    } label: {
                        CalendarDayCell(
                            day: day,
                            isToday: gregorian.isDateInToday(day.date),
                            isSelected: gregorian.isDate(day.date, inSameDayAs: selectedDate)
                        )
                    }
                    .buttonStyle(.plain)
                } else {
                    Color.clear.frame(height: CalendarDayCell.height)
                        .accessibilityHidden(true)
                }
            }
        }
        // Swipe sideways between months, as in Calendar.
        .gesture(
            DragGesture(minimumDistance: 24)
                .onEnded { value in
                    guard abs(value.translation.width) > abs(value.translation.height),
                          abs(value.translation.width) > 50 else { return }
                    step(by: value.translation.width < 0 ? 1 : -1)
                }
        )
        .id(displayedMonth)
        .transition(.opacity)
    }

    /// The seasons and signs that appear in this month, so the colors never
    /// stand alone.
    private func legend(_ month: MonthGrid) -> some View {
        FlowLayout(spacing: AndemosSpacing.small) {
            ForEach(month.themeColors, id: \.self) { color in
                legendChip(.verbatim(color.title), color: color)
            }
            if month.hasCelebrations {
                HStack(spacing: AndemosSpacing.xSmall + 2) {
                    Circle()
                        .fill(Color.secondary)
                        .frame(width: 7, height: 7)
                    Text("Dot — a saint or feast · Star — a solemnity · Ring — optional")
                }
                .font(.andemos(.caption).weight(.semibold))
                .foregroundStyle(.secondary)
            }
        }
    }

    private func legendChip(_ title: LocalizedStringResource, color: LiturgicalColor) -> some View {
        let theme = LiturgicalTheme.resolve(color)
        return HStack(spacing: AndemosSpacing.xSmall + 2) {
            // The true vestment color, so the swatches can be told apart.
            RoundedRectangle(cornerRadius: 3)
                .fill(theme.vestment)
                .frame(width: 14, height: 14)
                .overlay {
                    RoundedRectangle(cornerRadius: 3)
                        .strokeBorder(theme.vestmentNeedsOutline ? LiturgicalTheme.haloGold : AndemosColors.hairline,
                                      lineWidth: theme.vestmentNeedsOutline ? 1 : 0.5)
                }
            Text(title)
        }
        .font(.andemos(.caption).weight(.semibold))
        .foregroundStyle(.secondary)
    }

    /// While traveling: whose calendar this is, and the way home.
    private func visitBanner(_ visit: NationalCalendar) -> some View {
        HStack(spacing: AndemosSpacing.medium) {
            Image(systemName: "airplane")
                .foregroundStyle(AndemosColors.accent)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text("Visiting \(visit.name)").font(.andemos(.subheadline).weight(.semibold))
                if let until = environment.visitingUntil {
                    Text("Until \(until.formatted(.dateTime.month(.abbreviated).day()))")
                        .font(.andemos(.caption))
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
            Button("Back to \(environment.homeCalendar.name)") { environment.endCalendarVisit() }
                .font(.andemos(.caption).weight(.semibold))
                .buttonStyle(.bordered)
        }
        .padding(AndemosSpacing.medium)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var coverageNote: some View {
        let coverage = PublishedCalendars.usccb
        if environment.nationalCalendar.id != NationalCalendar.unitedStates.id {
            Label(CalendarSettingsView.sourceLine(for: environment.nationalCalendar), systemImage: "globe")
                .font(.andemos(.caption))
                .foregroundStyle(.secondary)
        } else if coverage.contains(displayedMonth) {
            Label("Checked day by day against the \(coverage.publisher)’s calendar.", systemImage: "checkmark.seal")
                .font(.andemos(.caption))
                .foregroundStyle(.secondary)
        } else {
            // How far the published calendar reaches is in the info sheet.
            Label("Worked out from the Church’s rules.", systemImage: "function")
                .font(.andemos(.caption))
                .foregroundStyle(.secondary)
        }
    }

    private func step(by months: Int) {
        guard let next = gregorian.date(byAdding: .month, value: months, to: displayedMonth) else { return }
        show(next, selecting: false)
    }

    /// Moves to a month; selects the date itself, or the first of the month.
    private func show(_ date: Date, selecting: Bool) {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) {
            displayedMonth = gregorian.startOfMonth(for: date)
            selectedDate = gregorian.startOfDay(for: selecting ? date : displayedMonth)
        }
    }

    // MARK: - Selected day

    private func dayDetail(_ day: LiturgicalDay) -> some View {
        let theme = LiturgicalTheme.resolve(day.color)
        // When the day is a saint's day, the saint's own row below already
        // names it, so the heading doesn't repeat the name.
        let titleIsACelebration = day.celebrations.contains { $0.title == day.title }
        return VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            HStack(alignment: .firstTextBaseline) {
                // Wraps at large sizes rather than shrinking or truncating.
                Text(day.date.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                    .font(.andemos(.headline))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: AndemosSpacing.small)
                Circle()
                    .fill(theme.vestment)
                    .frame(width: 14, height: 14)
                    .overlay {
                        if theme.vestmentNeedsOutline {
                            Circle().strokeBorder(LiturgicalTheme.haloGold, lineWidth: 1)
                        }
                    }
                    .accessibilityLabel(day.color.vestmentPhrase)
            }
            if !titleIsACelebration {
                Text(day.title)
                    .font(.andemosSerif(.title3))
                    .fixedSize(horizontal: false, vertical: true)
            }
            Text("\(day.plainRankTitle) · \(day.color.vestmentPhrase) · \(day.seasonLine)")
                .font(.andemos(.footnote))
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            ForEach(day.celebrations) { celebration in
                celebrationLink(celebration, date: day.date)
            }

            if !day.optionalMemorials.isEmpty {
                Text("Also remembered").andemosEyebrow()
                ForEach(day.optionalMemorials) { celebration in
                    celebrationLink(celebration, date: day.date)
                }
            }

            let parts = gregorian.dateComponents([.month, .day], from: day.date)
            ForEach(rememberedFeasts.feasts(month: parts.month ?? 0, day: parts.day ?? 0)) { feast in
                Button {
                    editingFeast = feast
                } label: {
                    RememberedFeastRow(feast: feast)
                }
                .buttonStyle(.plain)
            }

            PenitentialObservanceNote(day: day)

            AroundTheWorldList(day: day, nation: environment.nationalCalendar)
        }
        .padding(AndemosSpacing.standard)
        .background(theme.wash, in: RoundedRectangle(cornerRadius: AndemosRadius.large, style: .continuous))
        .accessibilityElement(children: .contain)
    }

    private func celebrationLink(_ celebration: Celebration, date: Date) -> some View {
        NavigationLink {
            CelebrationDetailView(celebration: celebration, date: date)
        } label: {
            CelebrationRow(celebration: celebration, date: nil)
        }
        .buttonStyle(.plain)
    }

    // MARK: - The month's saints and feasts

    private func monthCelebrations(_ month: MonthGrid) -> some View {
        let entries = month.days.flatMap { day in
            (day.celebrations + day.optionalMemorials)
                .filter { $0.rank != .sunday }
                .map { (day: day, celebration: $0) }
        }

        return StudyBlock(
            eyebrow: .verbatim(displayedMonth.formatted(.dateTime.month(.wide).year())),
            title: "Saints and feasts this month",
            tint: AndemosColors.brass
        ) {
            if entries.isEmpty {
                Text("No memorials, feasts, or solemnities this month.").andemosSupporting()
            } else {
                LazyVStack(spacing: AndemosSpacing.small) {
                    ForEach(entries, id: \.celebration.id) { entry in
                        NavigationLink {
                            CelebrationDetailView(celebration: entry.celebration, date: entry.day.date)
                        } label: {
                            CelebrationRow(celebration: entry.celebration, date: entry.day.date)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Remembered feast days

    /// The feast days of the people the reader remembers, through the year.
    @ViewBuilder
    private var rememberedBlock: some View {
        let feasts = rememberedFeasts.byDate
        if !feasts.isEmpty {
            StudyBlock(eyebrow: "People you love", title: "Feast days you remember", tint: AndemosColors.brass) {
                VStack(spacing: AndemosSpacing.small) {
                    ForEach(feasts) { feast in
                        Button {
                            editingFeast = feast
                        } label: {
                            RememberedFeastRow(feast: feast, showsDate: true)
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button("Show in calendar", systemImage: "calendar") { show(feast) }
                            Button("Delete", systemImage: "trash", role: .destructive) {
                                rememberedFeasts.delete(feast.id)
                            }
                        }
                    }
                }
                if rememberedFeasts.isDenied {
                    Label("Notifications are off for Andemos. Turn them on in the Settings app.", systemImage: "bell.slash")
                        .font(.andemos(.footnote))
                        .foregroundStyle(AndemosColors.warning)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Text("Kept on this device and in its backup; Andemos never receives it. Add one from any saint’s or feast’s page.")
                    .andemosDisclosure()
            }
        }
    }

    /// Shows a remembered feast's next date in the grid.
    private func show(_ feast: RememberedFeast) {
        let today = gregorian.startOfDay(for: AndemosClock.now)
        let next = gregorian.nextDate(after: gregorian.date(byAdding: .day, value: -1, to: today) ?? today,
                                      matching: DateComponents(month: feast.month, day: feast.day),
                                      matchingPolicy: .strict)
        if let next { show(next, selecting: true) }
    }

    // MARK: - Year

    private var keyDatesBlock: some View {
        let today = gregorian.startOfDay(for: AndemosClock.now)

        return StudyBlock(eyebrow: "This liturgical year", title: "Principal dates", tint: AndemosColors.brass) {
            if let year = calendar.year(containing: displayedMonth) {
                let previous = LiturgicalYear(civilYear: year.civilYear - 1, options: environment.calendarOptions)
                let dates: [(String, Date?, LiturgicalColor)] = [
                    ("First Sunday of Advent", previous?.adventStart, .violet),
                    ("Gaudete Sunday", previous?.gaudeteSunday, .rose),
                    ("Christmas", previous?.christmas, .white),
                    ("Epiphany", year.epiphany, .white),
                    ("Baptism of the Lord", year.baptismOfTheLord, .white),
                    ("Ash Wednesday", year.ashWednesday, .violet),
                    ("Laetare Sunday", year.laetareSunday, .rose),
                    ("Palm Sunday", year.palmSunday, .red),
                    ("Holy Thursday", year.holyThursday, .white),
                    ("Good Friday", year.goodFriday, .red),
                    ("Easter Sunday", year.easter, .white),
                    ("Divine Mercy Sunday", year.divineMercySunday, .white),
                    ("Ascension", year.ascension, .white),
                    ("Pentecost", year.pentecost, .red),
                    ("Most Holy Trinity", year.trinitySunday, .white),
                    ("Corpus Christi", year.corpusChristi, .white),
                    ("Sacred Heart", year.sacredHeart, .white),
                    ("Christ the King", year.christTheKing, .white),
                    ("Next First Sunday of Advent", year.adventStart, .violet)
                ]

                VStack(spacing: 0) {
                    ForEach(Array(dates.enumerated()), id: \.offset) { offset, entry in
                        if let date = entry.1 {
                            let isPast = date < today
                            Button {
                                show(date, selecting: true)
                            } label: {
                                HStack(spacing: AndemosSpacing.medium) {
                                    let dotTheme = LiturgicalTheme.resolve(entry.2)
                                    Circle()
                                        .fill(dotTheme.vestment)
                                        .overlay { Circle().strokeBorder(LiturgicalTheme.haloGold, lineWidth: dotTheme.vestmentNeedsOutline ? 1 : 0) }
                                        .frame(width: 10, height: 10)
                                    Text(entry.0)
                                        .font(.andemos(.subheadline).weight(isPast ? .regular : .semibold))
                                        .foregroundStyle(.primary)
                                    Spacer()
                                    Text(date.formatted(.dateTime.month(.abbreviated).day().year()))
                                        .font(.andemos(.subheadline))
                                        .monospacedDigit()
                                        .foregroundStyle(.secondary)
                                }
                                .opacity(isPast ? 0.5 : 1)
                                .padding(.vertical, AndemosSpacing.small)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityElement(children: .combine)
                            .accessibilityValue(isPast ? "Past" : "Upcoming")
                            .accessibilityHint("Shows this day in the calendar")
                            if offset < dates.count - 1 { Divider() }
                        }
                    }
                }
                .padding(.horizontal, AndemosSpacing.standard)
                .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                .overlay {
                    RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
                }

                Text("Movable dates are reckoned from Easter.")
                    .andemosSupporting()
            }
        }
    }

    private var seasonsBlock: some View {
        let currentSeason = calendar.day(for: AndemosClock.now)?.season

        return StudyBlock(eyebrow: "The shape of the year", title: "The seasons", tint: AndemosColors.brass) {
            HorizontalShelf(spacing: AndemosSpacing.small) {
                ForEach(LiturgicalSeason.allCases, id: \.self) { season in
                    let theme = LiturgicalTheme.resolve(season.defaultColor)
                    let isCurrent = currentSeason == season
                    VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                        HStack {
                            Circle()
                                .fill(theme.vestment)
                                .overlay { Circle().strokeBorder(LiturgicalTheme.haloGold, lineWidth: theme.vestmentNeedsOutline ? 1 : 0) }
                                .frame(width: 12, height: 12)
                            Spacer()
                            if isCurrent {
                                FormationChip(text: "Now", tint: theme.accent, isSelected: true)
                            }
                        }
                        Text(season.title)
                            .font(.andemosSerif(.headline))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(season.character)
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                        // The Triduum is white but for Good Friday, which is red.
                        Text(season == .paschalTriduum ? String(localized: "White · red on Good Friday") : season.defaultColor.title)
                            .font(.andemos(.caption).weight(.semibold))
                            .foregroundStyle(theme.accent)
                    }
                    .padding(AndemosSpacing.medium)
                    .frame(maxWidth: .infinity, minHeight: 170, alignment: .topLeading)
                    .background(theme.background, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                    .overlay {
                        RoundedRectangle(cornerRadius: AndemosRadius.medium)
                            .strokeBorder(isCurrent ? theme.accent.opacity(0.5) : AndemosColors.hairline, lineWidth: 1)
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    private var colorsBlock: some View {
        StudyBlock(eyebrow: "Vestments", title: "What the colors mean", tint: AndemosColors.brass) {
            // The Missal's six colors. Gold and silver are festive vestments,
            // not a seventh color (`LiturgicalColorGuide.festiveVestments`).
            HorizontalShelf(spacing: AndemosSpacing.small) {
                ForEach(LiturgicalColorGuide.colors) { note in
                    let color = note.color
                    let theme = LiturgicalTheme.resolve(color)
                    VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(theme.vestment)
                            .frame(height: 36)
                            .overlay {
                                RoundedRectangle(cornerRadius: 6)
                                    .strokeBorder(LiturgicalTheme.haloGold, lineWidth: theme.vestmentNeedsOutline ? 1 : 0)
                            }
                            .accessibilityHidden(true)
                        Text(note.name)
                            .font(.andemos(.subheadline).weight(.semibold))
                            .fixedSize(horizontal: false, vertical: true)
                        Text(note.signifies)
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 0)
                    }
                    .padding(AndemosSpacing.small)
                    .frame(maxWidth: .infinity, minHeight: 150, alignment: .topLeading)
                    .background(theme.wash, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                    .accessibilityElement(children: .combine)
                }
            }
            NavigationLink {
                LiturgicalColorsView()
            } label: {
                FormationLinkRow(
                    title: "Why each day has its color",
                    detail: "When each color is worn",
                    symbol: "paintpalette",
                    tint: AndemosColors.brass
                )
            }
            .buttonStyle(.plain)
        }
    }

    /// Which of Epiphany, Ascension, and Corpus Christi move to Sunday.
    static func sundayLine(_ options: LiturgicalCalendarOptions) -> String {
        let moved = [
            options.epiphanyTransferredToSunday ? String(localized: "Epiphany") : nil,
            options.ascensionTransferredToSunday ? String(localized: "Ascension") : nil,
            options.corpusChristiTransferredToSunday ? String(localized: "Corpus Christi") : nil
        ].compactMap { $0 }
        switch moved.count {
        case 0: return String(localized: "Epiphany, Ascension, and Corpus Christi are kept on their own days.")
        case 3: return String(localized: "Epiphany, Ascension, and Corpus Christi are kept on Sunday.")
        default: return String(localized: "Kept on Sunday: \(moved.formatted(.list(type: .and))). The rest on their own days.")
        }
    }

    /// This calendar, where its days come from, and how its dates are
    /// worked out — in the toolbar's info sheet rather than at the foot of
    /// the page.
    @ViewBuilder
    private var calendarInfo: some View {
        let national = environment.nationalCalendar
        let coverage = PublishedCalendars.usccb
        AndemosInfoSection("Your bishops’ conference", symbol: "globe") {
            Text("Calendar: \(national.name)")
            Text(Self.sundayLine(environment.calendarOptions))
            Text(CalendarSettingsView.sourceLine(for: national))
            Text("Change it in More › Settings › Liturgical calendar.")
        }
        if national.id == NationalCalendar.unitedStates.id {
            AndemosInfoSection("Checked against the bishops", symbol: "checkmark.seal",
                "Days through the end of \(String(coverage.lastYear)) are checked one by one against the \(coverage.publisher)’s \(coverage.title).",
                "Later years are worked out from the Church’s rules until the \(coverage.publisher) publishes them.")
        }
        AndemosInfoSection("Movable dates", symbol: "moon.stars",
            "Every movable date is computed from Easter. By the Church’s reckoning, Easter falls on the first Sunday after the first full moon on or after the spring equinox.")
        CalendarSourcesInfo()
        AndemosInfoWhy(.teachingIsReviewed, "Andemos says where each day comes from and what has been checked, so a computed date is never passed off as the bishops’ own.")
    }
}

// MARK: - Month grid

/// One month laid out in weeks, with the leading blanks before the first day.
struct MonthGrid {
    struct Cell: Identifiable {
        let id: Int
        let day: LiturgicalDay?
    }

    let cells: [Cell]
    let days: [LiturgicalDay]

    init(month: Date, calendar: LiturgicalCalendar, gregorian: Calendar) {
        let start = gregorian.startOfMonth(for: month)
        let count = gregorian.range(of: .day, in: .month, for: start)?.count ?? 30
        days = calendar.days(from: start, count: count)

        let weekday = gregorian.component(.weekday, from: start)
        let leading = (weekday - gregorian.firstWeekday + 7) % 7
        cells = (0..<leading).map { Cell(id: -1 - $0, day: nil) }
            + days.enumerated().map { Cell(id: $0.offset, day: $0.element) }
    }

    /// The theme colors the month's days wear, in order of first appearance.
    var themeColors: [LiturgicalColor] {
        var seen: [LiturgicalColor] = []
        for color in days.map(\.calendarColor) where !seen.contains(color) {
            seen.append(color)
        }
        return seen
    }

    var hasCelebrations: Bool { days.contains { $0.honoredCelebration != nil } }

    /// Single-letter weekday headings, starting on the calendar's first weekday.
    static func weekdaySymbols(_ calendar: Calendar) -> [String] {
        let symbols = calendar.veryShortStandaloneWeekdaySymbols
        let first = calendar.firstWeekday - 1
        return Array(symbols[first...] + symbols[..<first])
    }
}

extension LiturgicalDay {
    /// The color a day's calendar cell is tinted with: its season's, or a
    /// principal day's own. A saint's memorial keeps the season; its own
    /// color appears in the cell's gold-ringed secondary background.
    /// The color worn at that day's Mass — red for a martyr, white for most
    /// saints and feasts, the season's color otherwise — so the grid shows
    /// what a parishioner would see in church that day.
    nonisolated var calendarColor: LiturgicalColor { color }
}

/// One day in the month grid.
struct CalendarDayCell: View {
    static let height: CGFloat = 54

    let day: LiturgicalDay
    let isToday: Bool
    let isSelected: Bool

    var body: some View {
        let season = LiturgicalTheme.resolve(day.calendarColor)
        let honored = day.honoredCelebration
        let number = Calendar.liturgical.component(.day, from: day.date)

        ZStack {
            // The season's color, as a soft wash. A feast is marked by one
            // dot in its vestment color below the date, as in Calendar —
            // not by a second box and ring in every saint's cell.
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(season.calendarFill)
                .overlay {
                    if season.vestmentNeedsOutline {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(LiturgicalTheme.haloGold.opacity(0.45), lineWidth: 1)
                    }
                }

            VStack(spacing: 2) {
                Text("\(number)")
                    .font(.system(.callout, design: .rounded).weight(isToday ? .bold : .medium))
                    .monospacedDigit()
                    .foregroundStyle(isToday ? todayText(season) : dayText(season))
                    // Two digits always show: at the largest sizes they
                    // shrink to fit rather than collapsing to "…".
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .frame(width: 28, height: 28)
                    .background {
                        if isToday { Circle().fill(todayFill(season)) }
                    }
                marker(honored: honored)
            }
        }
        .frame(height: Self.height)
        // Capped like the system Calendar's month grid: a seventh of the
        // width can't hold accessibility-size digits. VoiceOver and the
        // day detail below still read at full size.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .overlay {
            if isSelected {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .strokeBorder(Color.primary.opacity(0.8), lineWidth: 2)
            }
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }

    /// Today's circle. On a white day it is the gold that trims white
    /// vestments, not the pewter accent, which read as a gray smudge on the
    /// ivory cell; every other color keeps its own accent.
    private func todayFill(_ season: LiturgicalTheme) -> Color {
        season.color == .white ? LiturgicalTheme.haloGold : season.accent
    }

    /// Ink on the gold, which is too light for white text in either mode.
    private func todayText(_ season: LiturgicalTheme) -> Color {
        season.color == .white ? Self.inkOnIvory : season.onAccent
    }

    /// The day's number. A white day's cell is ivory in Dark Mode too, so
    /// its number stays ink rather than turning light with the page.
    private func dayText(_ season: LiturgicalTheme) -> Color {
        season.color == .white ? Self.inkOnIvory : Color.primary
    }

    private static let inkOnIvory = Color(red: 30 / 255, green: 29 / 255, blue: 26 / 255)

    /// A star for a solemnity, a dot in the celebration's color for any other
    /// feast or memorial, a hollow gold dot for an optional memorial.
    @ViewBuilder
    private func marker(honored: Celebration?) -> some View {
        if let honored, honored.rank == .solemnity {
            Image(systemName: "star.fill")
                .font(.system(size: 7))
                .foregroundStyle(LiturgicalTheme.haloGold)
        } else if let honored {
            let feast = LiturgicalTheme.resolve(honored.color)
            Circle()
                .fill(feast.vestment)
                .frame(width: 7, height: 7)
                .overlay {
                    if feast.vestmentNeedsOutline {
                        Circle().strokeBorder(LiturgicalTheme.haloGold, lineWidth: 1)
                    }
                }
        } else if !day.optionalMemorials.isEmpty {
            Circle()
                .strokeBorder(LiturgicalTheme.haloGold, lineWidth: 1)
                .frame(width: 5, height: 5)
        } else {
            Color.clear.frame(width: 5, height: 5)
        }
    }

    private var accessibilityText: String {
        var parts = [day.date.formatted(.dateTime.weekday(.wide).month(.wide).day()), day.title, day.color.title]
        if isToday { parts.insert("Today", at: 0) }
        if !day.optionalMemorials.isEmpty {
            parts.append("Optional memorial of \(day.optionalMemorials.map(\.displayTitle).formatted(.list(type: .or)))")
        }
        return parts.joined(separator: ", ")
    }
}

/// Jumps to any month of any year.
struct MonthPicker: View {
    @Binding var month: Date

    @Environment(\.dismiss) private var dismiss
    @State private var monthNumber = 1
    @State private var year = 2026

    private let gregorian = Calendar.liturgical
    /// The Gregorian calendar, on which Easter's computation rests, began in 1583.
    private let years = Array(1583...4099)

    var body: some View {
        NavigationStack {
            HStack(spacing: 0) {
                Picker("Month", selection: $monthNumber) {
                    ForEach(1...12, id: \.self) { number in
                        Text(gregorian.monthSymbols[number - 1]).tag(number)
                    }
                }
                Picker("Year", selection: $year) {
                    ForEach(years, id: \.self) { year in
                        Text(String(year)).tag(year)
                    }
                }
            }
            .pickerStyle(.wheel)
            .navigationTitle("Go to month")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Go") {
                        if let date = gregorian.date(from: DateComponents(year: year, month: monthNumber, day: 1)) {
                            month = date
                        }
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            monthNumber = gregorian.component(.month, from: month)
            year = gregorian.component(.year, from: month)
        }
    }
}

extension Calendar {
    /// Midnight at the start of the month containing a date.
    func startOfMonth(for date: Date) -> Date {
        self.date(from: dateComponents([.year, .month], from: date)) ?? startOfDay(for: date)
    }
}

// MARK: - Shared pieces

/// Today's liturgical day in its own color.
struct LiturgicalDayHero: View {
    let day: LiturgicalDay

    var body: some View {
        let theme = LiturgicalTheme.resolve(day.color)

        VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            HStack {
                Text(day.seasonLine)
                    .font(.andemos(.caption).weight(.semibold))
                    .textCase(nil)
                    .opacity(0.85)
                Spacer()
                SacredMark(day.occasion.sacredSymbol, size: 22, relativeTo: .caption)
                    .foregroundStyle(LiturgicalTheme.haloGold)
            }
            Text(day.title)
                .font(.andemosSerif(.title))
                .fixedSize(horizontal: false, vertical: true)
            if day.rank >= .memorial, day.rank != .sunday {
                Text(day.plainRankTitle)
                    .font(.andemos(.subheadline).weight(.semibold))
                    .opacity(0.9)
            }
            // The dot wears the vestment color itself — white with a gold
            // ring on a white day — rather than the card's text color, which
            // drew "Priests wear white" beside a black dot.
            Label {
                Text(day.color.vestmentPhrase)
            } icon: {
                let vestment = LiturgicalTheme.resolve(day.color)
                Circle()
                    .fill(vestment.vestment)
                    .overlay {
                        Circle().strokeBorder(LiturgicalTheme.haloGold, lineWidth: vestment.vestmentNeedsOutline ? 1 : 0)
                    }
                    .frame(width: 10, height: 10)
            }
            .font(.andemos(.footnote))
            .opacity(0.85)
            Text(day.season.character)
                .font(.andemosSerif(.subheadline).italic())
                .opacity(0.9)
                .padding(.top, AndemosSpacing.xSmall)
        }
        .foregroundStyle(theme.onEmphasisSurface)
        .padding(AndemosSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Stained glass in the day's color, its leading faint behind the
        // words; gold-edged on solemnities.
        .andemosSacredSurface(day.color, gold: day.isMarkedInGold)
        .accessibilityElement(children: .combine)
    }

}

/// One celebration, with its rank and color.
struct CelebrationRow: View {
    let celebration: Celebration
    let date: Date?

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Group {
            if dynamicTypeSize.isAccessibilitySize {
                // The date and symbols on a line of their own, so a saint's
                // name has the full width and never breaks mid-word.
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    HStack(alignment: .top, spacing: AndemosSpacing.medium) {
                        marker
                        Spacer(minLength: 0)
                        accessories
                    }
                    labels
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                HStack(alignment: .top, spacing: AndemosSpacing.medium) {
                    marker
                    labels
                    Spacer(minLength: 0)
                    accessories
                }
            }
        }
        .padding(AndemosSpacing.medium)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
    }

    private var theme: LiturgicalTheme { LiturgicalTheme.resolve(celebration.color) }

    @ViewBuilder
    private var marker: some View {
        if let date {
            VStack(spacing: 0) {
                Text(date.formatted(.dateTime.month(.abbreviated)))
                    .font(.andemos(.caption2).weight(.bold))
                    .textCase(nil)
                Text(date.formatted(.dateTime.day()))
                    .font(.andemosSerif(.title3).weight(.semibold))
            }
            .foregroundStyle(theme.onEmphasisSurface)
            // A minimum, so large text grows the badge instead of
            // clipping the day number.
            .padding(.vertical, AndemosSpacing.xSmall)
            .frame(minWidth: 46, minHeight: 50)
            .background(theme.emphasisSurface, in: RoundedRectangle(cornerRadius: AndemosRadius.small - 2))
            .overlay {
                RoundedRectangle(cornerRadius: AndemosRadius.small - 2)
                    .strokeBorder(LiturgicalTheme.haloGold, lineWidth: theme.vestmentNeedsOutline ? 1 : 0)
            }
        } else {
            Circle()
                .fill(theme.vestment)
                .overlay { Circle().strokeBorder(LiturgicalTheme.haloGold, lineWidth: theme.vestmentNeedsOutline ? 1 : 0) }
                .frame(width: 12, height: 12)
                .padding(.top, 4)
        }
    }

    private var labels: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(celebration.displayTitle)
                .font(.andemos(.subheadline).weight(.semibold))
                .foregroundStyle(.primary)
                .multilineTextAlignment(.leading)
            Text(celebration.plainRankTitle)
                .font(.andemos(.caption).weight(.semibold))
                .foregroundStyle(theme.accent)
            Text(celebration.summary)
                .font(.andemos(.footnote))
                .foregroundStyle(.secondary)
                // Always in full: each summary is one sentence, and two
                // lines cut most of them off mid-phrase.
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
        }
    }

    @ViewBuilder
    private var accessories: some View {
        let hasSaint = !SaintLibrary.profiles(forCelebrationID: celebration.id).isEmpty
        if hasSaint {
            Image(systemName: "person.crop.circle")
                .foregroundStyle(AndemosColors.brass)
                .accessibilityLabel("Has a saint story")
        }
        Image(systemName: "chevron.right")
            .font(.andemos(.footnote).weight(.semibold))
            .foregroundStyle(.tertiary)
            .accessibilityHidden(true)
    }
}

/// A single celebration, linked to the saints it remembers.
struct CelebrationDetailView: View {
    let celebration: Celebration
    let date: Date

    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    var body: some View {
        let theme = LiturgicalTheme.resolve(celebration.color)
        let saints = SaintLibrary.profiles(forCelebrationID: celebration.id)
        let nation = appEnvironment?.nationalCalendar ?? .unitedStates

        ScrollView {
            VStack(alignment: .leading, spacing: AndemosSpacing.large) {
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Text(date.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                        .font(.andemos(.caption).weight(.semibold))
                        .textCase(nil)
                        .opacity(0.85)
                    Text(celebration.title)
                        .font(.andemosSerif(.title))
                        .fixedSize(horizontal: false, vertical: true)
                    Text("\(celebration.plainRankTitle) · \(celebration.color.vestmentPhrase)")
                        .font(.andemos(.subheadline).weight(.semibold))
                        .opacity(0.9)
                }
                .foregroundStyle(theme.onEmphasisSurface)
                .padding(AndemosSpacing.large)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(theme.emphasisSurface, in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous))

                Text(celebration.summary).andemosBody()

                WitnessSourcesBlock(passages: WitnessSources.passages(for: celebration.id), tint: theme.accent)

                if let virtue = celebration.virtue {
                    Label("Held up today: \(virtue)", systemImage: "leaf")
                        .font(.andemos(.subheadline).weight(.semibold))
                        .foregroundStyle(theme.accent)
                }

                if !celebration.patronage.isEmpty {
                    StudyBlock(eyebrow: "Invoked for", title: "Patronage", tint: theme.accent) {
                        FlowLayout(spacing: AndemosSpacing.small) {
                            ForEach(celebration.patronage, id: \.self) { item in
                                FormationChip(text: .verbatim(item), tint: theme.accent)
                            }
                        }
                    }
                }

                if !saints.isEmpty {
                    StudyBlock(eyebrow: "Cloud of Witnesses", title: "Read the story", tint: theme.accent) {
                        ForEach(saints) { saint in
                            NavigationLink {
                                SaintDetailView(saint: saint)
                            } label: {
                                SaintHeroCard(saint: saint, eyebrow: "Witness · practice · reflect")
                            }
                            .buttonStyle(.plain)
                        }
                    }
                } else if let witness = NationalWitness.witness(forCelebrationID: celebration.id) {
                    StudyBlock(eyebrow: "Cloud of Witnesses", title: "Where it is kept", tint: theme.accent) {
                        NavigationLink {
                            NationalWitnessView(witness: witness)
                        } label: {
                            FormationLinkRow(
                                title: .verbatim(witness.name),
                                detail: "Kept in \(witness.kept.map(\.calendarName).formatted(.list(type: .and)))",
                                symbol: "globe",
                                tint: theme.accent
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }

                if let fixed = MonthDay.fixedDate(forCelebrationID: celebration.id, in: nation) {
                    FeastDayActions(
                        invitation: FeastDayInvitation(
                            title: celebration.displayTitle,
                            monthDay: fixed,
                            passage: WitnessSources.passages(for: celebration.id).first
                        ),
                        tint: theme.accent
                    )
                    RememberFeastButton(
                        feastTitle: saints.first?.name ?? celebration.displayTitle,
                        celebrationID: celebration.id,
                        dates: [fixed],
                        tint: theme.accent
                    )
                }

                Text(celebration.color.meaning).andemosDisclosure()
            }
            .padding(AndemosSpacing.large)
            .andemosPage()
        }
        .andemosScreenBackground(honoring: celebration.rank >= .memorial ? celebration : nil)
        .navigationTitle(celebration.displayTitle)
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Previews

#Preview("Calendar") {
    @Previewable @State var environment: AppEnvironment? = {
        let container = try? ModelContainer(
            for: Schema(AndemosSchema.models),
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        return container.map { AppEnvironment(context: $0.mainContext) }
    }()

    if let environment {
        NavigationStack {
            LiturgicalCalendarView(environment: environment)
        }
        .environment(environment)
        .liturgicalEnvironment(environment.liturgicalCalendar.day(for: AndemosClock.now))
    }
}
