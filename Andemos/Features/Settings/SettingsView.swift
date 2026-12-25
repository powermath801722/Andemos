//
//  SettingsView.swift
//  Andemos
//
//  Settings: everything a reader can configure, grouped by what it touches.
//  The panes are described once in `SettingsPane` (Domain/Settings.swift).
//

import SwiftUI

struct SettingsView: View {
    @Bindable var environment: AppEnvironment

    @State private var query = ""

    /// Pushed from the More tab, which owns the navigation stack.
    var body: some View {
        AndemosList {
            if query.trimmingCharacters(in: .whitespaces).isEmpty {
                ForEach(SettingsSection.allCases) { section in
                    let panes = section.panes.filter(isAvailable)
                    if !panes.isEmpty {
                        Section(section.title) {
                            ForEach(panes) { pane in
                                paneLink(pane)
                            }
                        }
                    }
                }
            } else {
                let results = SettingsPane.search(query).filter(isAvailable)
                if results.isEmpty {
                    ContentUnavailableView.search(text: query)
                } else {
                    ForEach(results) { pane in
                        paneLink(pane)
                    }
                }
            }
        }
        .andemosListBackground()
        // At the top, so the floating tab bar never covers the field; it
        // scrolls away with the bar, since the panes, not the search, are
        // the page.
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "Search settings")
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Panes

    /// Tester tools appear only in development and TestFlight builds.
    private func isAvailable(_ pane: SettingsPane) -> Bool {
        pane.isAvailable(showsTesterTools: environment.distribution.showsTesterTools)
    }

    private func paneLink(_ pane: SettingsPane) -> some View {
        NavigationLink {
            destination(for: pane)
        } label: {
            // A title alone, as in iOS Settings; search still matches the
            // subtitle and keywords.
            SettingsRowLabel(title: .verbatim(pane.title), symbol: pane.symbolName, tint: tint(for: pane))
        }
    }

    private func tint(for pane: SettingsPane) -> Color {
        switch pane {
        case .account: AndemosColors.accent
        case .language: FormationTheme.mission.tint
        case .display: AndemosColors.brass
        case .practice: FormationTheme.virtue.tint
        case .worship: FormationTheme.prayer.tint
        case .calendar: FormationTheme.scripture.tint
        case .privacy: AndemosColors.success
        case .testing: AndemosColors.terracotta
        case .review: AndemosColors.brass
        case .about: AndemosColors.mutedInk
        }
    }

    @ViewBuilder
    private func destination(for pane: SettingsPane) -> some View {
        switch pane {
        case .account: AccountSettingsView(environment: environment)
        case .language: LanguageSettingsView()
        case .display: DisplaySettingsView()
        case .practice: PracticeSettingsView(environment: environment)
        case .worship: WorshipSettingsView(environment: environment)
        case .calendar: CalendarSettingsView(environment: environment)
        case .privacy: PrivacySettingsView(environment: environment)
        case .testing: PrototypeTestingView(environment: environment)
        case .review: ContentReviewView()
        case .about: AboutSettingsView()
        }
    }
}

// MARK: - Practice and reflection

struct PracticeSettingsView: View {
    let environment: AppEnvironment

    private var preferences: ReflectionPreferences {
        (try? environment.parishStore.reflectionPreferences()) ?? .default
    }

    var body: some View {
        AndemosList {
            Section {
                Toggle("Count Virtue Points", isOn: binding(\.recordsVirtuePoints))
                    .tint(AndemosColors.accent)
                if preferences.recordsVirtuePoints {
                    Toggle("Show streaks", isOn: binding(\.showsStreaks))
                        .tint(AndemosColors.accent)
                }
            } header: {
                Text("Reflection")
            } footer: {
                // A footer, not a row of its own, so it never looks tappable.
                Text("A point for each practice, prayer, or study you finish.")
            }

            PrayerRemindersSection()
        }
        .andemosListBackground()
        .navigationTitle("Practice and reflection")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About Virtue Points", title: "About Virtue Points") {
                    VirtuePointsInfo()
                }
            }
        }
    }

    private func binding(_ keyPath: WritableKeyPath<ReflectionPreferences, Bool>) -> Binding<Bool> {
        Binding(
            get: { preferences[keyPath: keyPath] },
            set: { value in
                var updated = preferences
                updated[keyPath: keyPath] = value
                environment.perform { try environment.parishStore.setReflectionPreferences(updated) }
            }
        )
    }
}

// MARK: - Worship

/// Quiet Mode and Mass Mode, as list sections. The More tab shows them
/// directly; `WorshipSettingsView` wraps the same sections for Settings search.
struct QuietAndMassModeSections: View {
    @Bindable var environment: AppEnvironment

    var body: some View {
        Section {
            Toggle(isOn: $environment.isQuietModeEnabled) {
                SettingsRowLabel(title: "Quiet Mode", symbol: "speaker.slash", tint: FormationTheme.prayer.tint)
            }
            .tint(AndemosColors.accent)

            Button {
                environment.isMassModePresented = true
            } label: {
                SettingsRowLabel(title: "Mass Mode", symbol: "moon.stars", tint: AndemosColors.ink)
            }
        } header: {
            Text("Quiet Mode & Mass Mode")
        } footer: {
            AndemosInfoLine("Quiet Mode hides appeals. Mass Mode keeps Andemos still during Mass.", label: "About Quiet Mode and Mass Mode", title: "Quiet Mode & Mass Mode") {
                MassModeInfo()
            }
        }
    }
}

struct WorshipSettingsView: View {
    let environment: AppEnvironment

    var body: some View {
        AndemosList {
            QuietAndMassModeSections(environment: environment)
        }
        .andemosListBackground()
        .navigationTitle("Quiet Mode & Mass Mode")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Calendar

/// Following another country's calendar for a while: a trip, a holy day
/// kept abroad.
struct CalendarVisitSection: View {
    @Bindable var environment: AppEnvironment

    private var visitBinding: Binding<String> {
        Binding(
            get: { environment.visitingCalendarID ?? environment.nationalCalendarID },
            set: { id in
                environment.visitingCalendarID = id == environment.nationalCalendarID ? nil : id
                if environment.visitingUntil == nil {
                    environment.visitingUntil = Calendar.current.date(byAdding: .day, value: 7, to: Date())
                }
            }
        )
    }

    private var untilBinding: Binding<Date> {
        Binding(
            get: { environment.visitingUntil ?? Date() },
            set: { environment.visitingUntil = $0 }
        )
    }

    var body: some View {
        Section {
            NavigationLink {
                NationalCalendarPicker(title: "Visiting", selection: visitBinding)
            } label: {
                LabeledContent("Visiting", value: environment.activeVisitCalendar?.name ?? String(localized: "Not traveling"))
            }
            .accessibilityIdentifier("settings.visiting")
            if environment.activeVisitCalendar != nil {
                DatePicker("Until", selection: untilBinding, in: Date()..., displayedComponents: .date)
                Button("End the visit", role: .destructive) { environment.endCalendarVisit() }
            }
        } header: {
            Text("Traveling")
        } footer: {
            Text("Andemos follows the calendar where you’ll go to Mass.")
        }
    }
}

struct CalendarSettingsView: View {
    /// Where a calendar's days come from, in one line.
    static func sourceLine(for calendar: NationalCalendar) -> String {
        switch calendar.id {
        case NationalCalendar.unitedStates.id:
            String(localized: "Checked day by day against the USCCB’s calendar.")
        case "CA":
            String(localized: "Checked against the Canadian Missal. From GCatholic.org.")
        case NationalCalendar.general.id:
            String(localized: "The calendar of the whole Church.")
        default:
            String(localized: "From GCatholic.org, not yet checked against the bishops’ calendar.")
        }
    }

    @Bindable var environment: AppEnvironment
    @AppStorage(SeasonalArtwork.settingKey) private var showsSeasonalArtwork = true

    var body: some View {
        AndemosList {
            Section {
                NavigationLink {
                    NationalCalendarPicker(title: "Your country", selection: $environment.nationalCalendarID)
                } label: {
                    LabeledContent("Country", value: environment.homeCalendar.name)
                }
                .accessibilityIdentifier("settings.country")
                if environment.homeCalendar.id == NationalCalendar.unitedStates.id {
                    Toggle(isOn: $environment.transfersSolemnitiesToSunday) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Move solemnities to Sunday")
                            Text("Epiphany, Ascension, and Corpus Christi")
                                .font(.andemos(.caption))
                                .foregroundStyle(.secondary)
                        }
                    }
                    .tint(AndemosColors.accent)
                }
            } header: {
                Text("Your bishops’ conference")
            } footer: {
                Text(CalendarSettingsView.sourceLine(for: environment.homeCalendar))
            }

            CalendarVisitSection(environment: environment)

            Section {
                Toggle(isOn: $environment.matchesAppIconToDay) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Match the Home Screen icon to the day")
                        Text("Changes with the season")
                            .font(.andemos(.caption))
                            .foregroundStyle(.secondary)
                    }
                }
                .tint(AndemosColors.accent)
                Toggle(isOn: $showsSeasonalArtwork) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Seasonal drawings")
                        Text("A faint drawing for each season")
                            .font(.andemos(.caption))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .tint(AndemosColors.accent)
            } header: {
                Text("Appearance")
            } footer: {
                Text("iOS shows a short notice when the icon changes.")
            }
        }
        .andemosListBackground()
        .navigationTitle("Liturgical calendar")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About the calendar", title: "About the calendar") {
                    CalendarSourcesInfo()
                }
            }
        }
    }
}

/// Where each calendar's days come from, and how a visit abroad works —
/// shared by Settings and the Calendar.
struct CalendarSourcesInfo: View {
    var body: some View {
        AndemosInfoSection("Where the days come from", symbol: "checkmark.seal") {
            AndemosInfoList(
                "United States: checked day by day against the USCCB’s calendar.",
                "Canada: checked against the Canadian Missal, from GCatholic.org.",
                "The whole Church: the General Roman Calendar, without any country’s own days.",
                "Other countries: from GCatholic.org, not yet checked against the bishops’ own calendar."
            )
            Text("Not sure about a day? Ask your parish.")
        }
        AndemosInfoSection("Traveling", symbol: "airplane",
            "While you’re away, Andemos follows the calendar of the country where you’ll go to Mass.",
            "It switches back to yours when the visit ends.")
        AndemosInfoSection("Moving solemnities", symbol: "arrow.right.circle",
            "In the United States, Epiphany, the Ascension, and Corpus Christi can be kept on the nearest Sunday, as most dioceses do.")
    }
}

// MARK: - Privacy and data

struct PrivacySettingsView: View {
    let environment: AppEnvironment

    @State private var isConfirmingDelete = false
    @State private var exportText: String?
    /// Off unless the reader turns it on for this export: the marks are the
    /// most private thing Andemos keeps.
    @State private var includesConscienceMarks = false

    var body: some View {
        AndemosList {
            Section {
                ForEach([
                    ("checkmark.circle", "Your rule of life and practice records"),
                    ("book.closed", "Your journal and saint reflections"),
                    ("hands.and.sparkles", "Your prayer intentions"),
                    ("gift", "Your giving plan, gift records, and the service and works of mercy you record"),
                    ("bell", "Your prayer, giving, and feast-day reminders"),
                    ("person.2", "The feast days you remember for others"),
                    ("person.crop.circle", "Your profile, if you made one"),
                    ("star", "Your patron saint, saved prayers, reading plans, and course progress"),
                    ("calendar", "Your calendar, parish, state of life, and age range choices")
                ], id: \.1) { item in
                    Label(item.1, systemImage: item.0)
                }
            } header: {
                Text("What Andemos keeps on this device")
            } footer: {
                Text("Kept on this device and in your own device backup. Andemos never receives it, and it is never shared with a parish.")
            }

            Section {
                if let exportText {
                    ShareLink(item: exportText, subject: Text("My Andemos data"), preview: SharePreview("My Andemos data")) {
                        Label("Share export", systemImage: "square.and.arrow.up")
                    }
                    Text("Ready to save or share.")
                        .font(.andemos(.caption))
                        .foregroundStyle(.secondary)
                } else {
                    Toggle(isOn: $includesConscienceMarks) {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Include examination marks")
                            Text("The questions you marked in the examination of conscience. Anyone who sees the file can read them.")
                                .font(.andemos(.caption))
                                .foregroundStyle(.secondary)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    .tint(AndemosColors.accent)
                    .accessibilityIdentifier("privacy.includeConscience")
                    Button("Export my data", systemImage: "doc.text") {
                        environment.perform {
                            exportText = try environment.exportAllData(includingConscienceMarks: includesConscienceMarks)
                        }
                    }
                }
                Button("Delete all my data", systemImage: "trash", role: .destructive) {
                    isConfirmingDelete = true
                }
            } header: {
                Text("Your data")
            } footer: {
                Text("The export is one readable file of everything listed above. Nothing is uploaded: you choose where to send it.")
            }
        }
        .andemosListBackground()
        .navigationTitle("Privacy and your data")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Delete everything Andemos has stored?",
            isPresented: $isConfirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete all my data", role: .destructive) {
                environment.deleteAllDataAndReset()
                exportText = nil
                includesConscienceMarks = false
            }
        } message: {
            Text(Self.deleteMessage(keepsTesterData: environment.deleteAllKeepsTesterData))
        }
    }

    /// What the confirmation promises, matching `AppEnvironment.deleteAllDataAndReset`.
    static func deleteMessage(keepsTesterData: Bool) -> String {
        let everything = String(localized: "Everything listed here is removed from this device — with your examination marks, reminders, settings, widget content, and the in-app browser’s website data. App Store purchases belong to your Apple Account and stay with it. This cannot be undone.")
        guard keepsTesterData else { return everything }
        return everything + " " + String(localized: "This is a test build, so usability-test answers and teaching reviews are kept for the testers; delete them in Test with users and Review the teaching.")
    }
}

// MARK: - About

struct AboutSettingsView: View {
    private var appVersion: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "\(version) (\(build))"
    }

    private var allSources: [StudySource] {
        var seen = Set<String>()
        return (VirtueCatalog.sources + Sacrament.sources + PrayerStudy.sources + ScriptureStudy.sources
                + CharityStudy.sources + MissionStudy.sources + SaintLibrary.sources)
            .filter { seen.insert($0.id).inserted }
    }

    var body: some View {
        AndemosList {
            Section {
                AndemosLockup(size: 48).padding(.vertical, AndemosSpacing.small)
                LabeledContent("Version", value: appVersion)
            }

            Section {
                NavigationLink {
                    CharterView()
                } label: {
                    Label("Why Andemos works the way it does", systemImage: "text.book.closed")
                }
            }

            // The App Store's Support URL points here too. The page is public,
            // so the footer says so and asks for nothing private.
            Section {
                Link(destination: MembershipPolicy.supportURL) {
                    Label(MembershipPolicy.supportLinkTitle, systemImage: "questionmark.bubble")
                }
                Link(destination: MembershipPolicy.privacyPolicyURL) {
                    Label("Privacy Policy", systemImage: "hand.raised")
                }
                Link(destination: MembershipPolicy.termsOfUseURL) {
                    Label("Terms of Use", systemImage: "doc.text")
                }
            } header: {
                Text("Contact Andemos")
            } footer: {
                Text(MembershipPolicy.supportPrivacyNote)
            }

            Section("Primary sources") {
                ForEach(allSources) { source in
                    if let url = source.url {
                        Link(destination: url) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(source.title)
                                Text(source.detail).font(.andemos(.caption)).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
        }
        .andemosListBackground()
        .navigationTitle("About Andemos")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Prayer reminders

/// Settings › Practice: a link to the reader's prayer reminders.
struct PrayerRemindersSection: View {
    var body: some View {
        Section {
            NavigationLink {
                PrayerTimesView()
            } label: {
                Label("Prayer reminders", systemImage: "list.bullet.circle")
            }
        } footer: {
            Text("Gentle reminders, at the times and on the days you choose.")
        }
    }
}

/// The reader's reminders to pray, set like reminders rather than alarms:
/// what to pray, when, and how often — quietly, never with a sound.
struct PrayerTimesView: View {
    @State private var times: [PrayerTime] = PrayerReminders.times()
    @State private var editing: PrayerTime?
    @State private var isAdding = false
    @State private var isDenied = false

    var body: some View {
        AndemosList {
            if times.isEmpty {
                ContentUnavailableView {
                    Label("No reminders yet", systemImage: "list.bullet.circle")
                } description: {
                    Text("A quiet nudge to pray at times that fit your day.")
                } actions: {
                    Button("New reminder") { isAdding = true }
                        .buttonStyle(.borderedProminent)
                        .tint(AndemosColors.accent)
                }
                .listRowBackground(Color.clear)
            } else {
                Section {
                    ForEach($times) { $time in
                        row($time)
                    }
                    .onDelete { times.remove(atOffsets: $0) }

                    Button {
                        isAdding = true
                    } label: {
                        Label("New reminder", systemImage: "plus.circle.fill")
                            .font(.andemos(.body).weight(.semibold))
                    }
                    .accessibilityIdentifier("prayerTimes.add")
                } footer: {
                    Text("Swipe a reminder to delete it.")
                }
            }

            if isDenied {
                Label("Notifications are off for Andemos. Turn them on in the Settings app.", systemImage: "bell.slash")
                    .font(.andemos(.footnote))
                    .foregroundStyle(AndemosColors.warning)
            }
        }
        .andemosListBackground()
        .navigationTitle("Prayer reminders")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About prayer reminders", title: "About prayer reminders") {
                    AndemosInfoSection("When to use them", symbol: "clock",
                        "Before a shift, on the way home, or with a prayer of your own for someone you love.")
                    AndemosInfoSection("How they arrive", symbol: "bell.badge",
                        "Quietly, in Notification Center, never with a sound — at the times and on the days you choose.")
                    AndemosInfoSection("Changing them", symbol: "hand.draw",
                        "Tap a reminder to edit it, use its switch to pause it, or swipe it to delete it.")
                }
            }
        }
        .sheet(isPresented: $isAdding) {
            PrayerTimeEditor(time: nil) { times.append($0) }
                .andemosDisplayPreferences()
        }
        .sheet(item: $editing) { time in
            PrayerTimeEditor(time: time) { updated in
                if let index = times.firstIndex(where: { $0.id == updated.id }) { times[index] = updated }
            } onDelete: {
                times.removeAll { $0.id == time.id }
            }
            .andemosDisplayPreferences()
        }
        .onChange(of: times) { _, new in
            PrayerReminders.save(new)
            Task { isDenied = !(await PrayerReminders.reschedule()) }
        }
    }

    /// Like a row in Reminders: a soft icon, what to pray, and when.
    private func row(_ time: Binding<PrayerTime>) -> some View {
        let value = time.wrappedValue
        return HStack(spacing: AndemosSpacing.medium) {
            Button {
                editing = value
            } label: {
                HStack(spacing: AndemosSpacing.medium) {
                    Image(systemName: value.prayer.symbolName)
                        .font(.andemos(.body))
                        .foregroundStyle(value.isOn ? AndemosColors.accent : .secondary)
                        .frame(width: 34, height: 34)
                        .background((value.isOn ? AndemosColors.accent : Color.secondary).opacity(0.12), in: Circle())
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(value.title)
                            .foregroundStyle(value.isOn ? Color.primary : Color.secondary)
                            .multilineTextAlignment(.leading)
                        Text("\(value.repeatDescription) · \(Self.clock(value))")
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint("Edits this reminder")

            Toggle("Remind me", isOn: time.isOn)
                .labelsHidden()
                .tint(AndemosColors.accent)
        }
    }

    static func clock(_ time: PrayerTime) -> String {
        let date = Calendar.current.date(bySettingHour: time.hour, minute: time.minute, second: 0, of: Date()) ?? Date()
        return date.formatted(date: .omitted, time: .shortened)
    }
}

/// Add or edit one reminder: what to pray, when, and how often.
private struct PrayerTimeEditor: View {
    enum Repeat: String, CaseIterable, Identifiable {
        case everyDay, weekdays, weekends, chosenDays
        var id: String { rawValue }

        var title: String {
            switch self {
            case .everyDay: String(localized: "Every day")
            case .weekdays: String(localized: "Weekdays")
            case .weekends: String(localized: "Weekends")
            case .chosenDays: String(localized: "Choose days")
            }
        }

        init(_ days: Set<Int>) {
            switch days {
            case Set(1...7): self = .everyDay
            case Set(2...6): self = .weekdays
            case [1, 7]: self = .weekends
            default: self = .chosenDays
            }
        }
    }

    let original: PrayerTime?
    let onSave: (PrayerTime) -> Void
    var onDelete: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @State private var prayer: PrayerReminder
    @State private var note: String
    @State private var date: Date
    @State private var repeats: Repeat
    @State private var weekdays: Set<Int>

    init(time: PrayerTime?, onSave: @escaping (PrayerTime) -> Void, onDelete: (() -> Void)? = nil) {
        original = time
        self.onSave = onSave
        self.onDelete = onDelete
        _prayer = State(initialValue: time?.prayer ?? .angelus)
        _note = State(initialValue: time?.note ?? "")
        // A new reminder starts at the next whole hour, as in Reminders —
        // never at a prayer's "usual" hour, since every reader's day differs.
        let start: Date
        if let time {
            start = Calendar.current.date(bySettingHour: time.hour, minute: time.minute, second: 0, of: Date()) ?? Date()
        } else {
            let calendar = Calendar.current
            let thisHour = calendar.date(from: calendar.dateComponents([.year, .month, .day, .hour], from: Date())) ?? Date()
            start = calendar.date(byAdding: .hour, value: 1, to: thisHour) ?? Date()
        }
        _date = State(initialValue: start)
        _weekdays = State(initialValue: time?.weekdays ?? Set(1...7))
        _repeats = State(initialValue: Repeat(time?.weekdays ?? Set(1...7)))
    }

    private var days: Set<Int> {
        switch repeats {
        case .everyDay: Set(1...7)
        case .weekdays: Set(2...6)
        case .weekends: [1, 7]
        case .chosenDays: weekdays
        }
    }

    private var canSave: Bool {
        !days.isEmpty && (prayer != .ownPrayer || !note.trimmingCharacters(in: .whitespaces).isEmpty)
    }

    var body: some View {
        NavigationStack {
            AndemosForm {
                Section {
                    Picker(selection: $prayer) {
                        ForEach(PrayerReminder.allCases) { option in
                            Label(option.title, systemImage: option.symbolName).tag(option)
                        }
                    } label: {
                        // Text only: the chosen value already shows its icon.
                        Text("Pray")
                    }
                    .pickerStyle(.menu)

                    if prayer == .ownPrayer {
                        TextField("What would you like to pray for?", text: $note, axis: .vertical)
                            .lineLimit(1...3)
                    }
                }

                Section {
                    DatePicker("Time", selection: $date, displayedComponents: .hourAndMinute)

                    Picker("Repeat", selection: $repeats) {
                        ForEach(Repeat.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.menu)

                    if repeats == .chosenDays {
                        HStack(spacing: AndemosSpacing.xSmall) {
                            ForEach(1...7, id: \.self) { weekday in
                                let isOn = weekdays.contains(weekday)
                                Button {
                                    if isOn { weekdays.remove(weekday) } else { weekdays.insert(weekday) }
                                } label: {
                                    Text(Calendar.current.veryShortWeekdaySymbols[weekday - 1])
                                        .font(.andemos(.subheadline).weight(.semibold))
                                        .frame(width: 36, height: 36)
                                        .foregroundStyle(isOn ? AndemosColors.onAccent : AndemosColors.accent)
                                        .background(isOn ? AndemosColors.accent : AndemosColors.accent.opacity(0.1), in: Circle())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(Calendar.current.weekdaySymbols[weekday - 1])
                                .accessibilityAddTraits(isOn ? .isSelected : [])
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                } header: {
                    Text("When")
                }

                if let onDelete {
                    Section {
                        Button("Delete reminder", role: .destructive) {
                            onDelete()
                            dismiss()
                        }
                    }
                }
            }
            .andemosListBackground()
            .navigationTitle(original == nil ? "New reminder" : "Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(original == nil ? "Add" : "Done") {
                        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                        var time = original ?? PrayerTime(prayer: prayer, minutes: 0)
                        time.prayer = prayer
                        time.note = prayer == .ownPrayer ? note : ""
                        time.minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
                        time.weekdays = days
                        time.isOn = true
                        onSave(time)
                        dismiss()
                    }
                    .disabled(!canSave)
                    .accessibilityIdentifier("prayerTimes.save")
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
