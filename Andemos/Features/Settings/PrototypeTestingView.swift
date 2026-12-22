//
//  PrototypeTestingView.swift
//  Andemos
//
//  Settings › Prototype testing: the observer's tools for a usability round
//  (DesignProcess.md §3–4). Preview any season, read each task, record what
//  happened, watch the validation bar, and export everything as CSV.
//

import SwiftData
import SwiftUI
import UniformTypeIdentifiers

struct PrototypeTestingView: View {
    @Bindable var environment: AppEnvironment

    @State private var isConfirmingDelete = false

    private var store: PrototypeFeedbackStore { environment.feedbackStore }

    var body: some View {
        AndemosList {
            previewSection

            Section {
                ForEach(store.summaries) { summary in
                    NavigationLink {
                        PrototypeTaskView(environment: environment, area: summary.area)
                    } label: {
                        summaryRow(summary)
                    }
                }
            } header: {
                Text("Test tasks")
            } footer: {
                Text("Open a task, read it to your tester, and record how it went.")
            }

            Section {
                if store.insights.isEmpty {
                    Text("Common problems appear here once testers report them.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(store.insights) { insight in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(insight.category.title).font(.andemos(.headline))
                                Spacer()
                                Text("\(insight.count)")
                                    .font(.andemos(.headline).monospacedDigit())
                                    .foregroundStyle(AndemosColors.accent)
                            }
                            Text(insight.category.meaning).font(.andemos(.caption)).foregroundStyle(.secondary)
                            Text("In \(insight.areas.map(\.title).formatted(.list(type: .and))) · Revisit: \(insight.category.phaseToRevisit)")
                                .font(.andemos(.caption))
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
            } header: {
                Text("What testers struggled with")
            }

            Section {
                ShareLink(
                    item: PrototypeFeedbackFile(csv: store.csv),
                    preview: SharePreview("Andemos prototype feedback.csv", image: Image(systemName: "tablecells"))
                ) {
                    Label("Export feedback as CSV", systemImage: "square.and.arrow.up")
                }
                .disabled(store.responses.isEmpty)
                .accessibilityIdentifier("testing.exportCSV")

                Button("Delete all responses", systemImage: "trash", role: .destructive) {
                    isConfirmingDelete = true
                }
                .disabled(store.responses.isEmpty)
            } header: {
                Text("Responses")
            } footer: {
                Text("\(store.responses.count) saved on this device. The spreadsheet never includes testers’ names.")
            }
        }
        .andemosListBackground()
        .navigationTitle("Test with users")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About testing", title: "How testing works") {
                    AndemosInfoSection("Running a task", symbol: "person.2", "Open a task, read it to your tester, tap Start, and record how it went.")
                    AndemosInfoSection("When a task passes", symbol: "checkmark.seal",
                        "A task is marked Passed after \(PrototypeAreaSummary.minimumResponses) testers, when most finished on their own and found it easy.")
                    AndemosInfoSection("Season preview", symbol: "paintpalette",
                        "See the app dressed for any season or feast. Reopening Andemos always returns to today.")
                    AndemosInfoSection("Privacy", symbol: "hand.raised",
                        "Responses are saved on this device. The spreadsheet never includes testers’ names.")
                }
            }
        }
        .confirmationDialog(
            "Delete every response?",
            isPresented: $isConfirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete all responses", role: .destructive) { store.deleteAll() }
        } message: {
            Text("Export them first if you need them. This cannot be undone.")
        }
    }

    // MARK: - Season preview

    @ViewBuilder
    private var previewSection: some View {
        Section {
            Picker(selection: $environment.seasonPreview) {
                Text("Today").tag(LiturgicalOccasion?.none)
                ForEach(LiturgicalOccasion.Group.allCases) { group in
                    Section(group.title) {
                        ForEach(LiturgicalOccasion.allCases.filter { $0.group == group }) { occasion in
                            Text(occasion.title).tag(Optional(occasion))
                        }
                    }
                }
            } label: {
                Label("Preview", systemImage: "paintpalette")
            }
            .pickerStyle(.navigationLink)
            .accessibilityIdentifier("testing.preview")
        } header: {
            Text("Season preview")
        } footer: {
            Text("Reopening Andemos always returns to today.")
        }

        Section {
            Toggle(isOn: Binding(
                get: { environment.testDate != nil },
                set: { environment.testDate = $0 ? (environment.testDate ?? Date()) : nil }
            )) {
                Label("Test another day", systemImage: "calendar.badge.clock")
            }
            .accessibilityIdentifier("testing.testDate.toggle")

            if let testDate = environment.testDate {
                DatePicker(
                    "Day",
                    selection: Binding(get: { testDate }, set: { environment.testDate = $0 }),
                    displayedComponents: .date
                )
                .accessibilityIdentifier("testing.testDate.picker")

                // The days testers most often need, one tap away.
                ForEach(TestDateShortcut.all(around: Date(), calendar: environment.liturgicalCalendar)) { shortcut in
                    Button {
                        environment.testDate = shortcut.date
                    } label: {
                        LabeledContent(shortcut.title, value: shortcut.date.formatted(date: .abbreviated, time: .omitted))
                    }
                    .foregroundStyle(.primary)
                }
            }
        } header: {
            Text("Test date")
        } footer: {
            Text("The whole app behaves as if it were that day: the season and its colors, the saint, the prayers, devotions, novenas, fasting, and holy days. The Home Screen icon and widgets keep the real date. Reopening Andemos returns to today.")
        }
    }

    private func summaryRow(_ summary: PrototypeAreaSummary) -> some View {
        HStack(spacing: AndemosSpacing.medium) {
            SettingsIcon(symbol: summary.area.symbolName)
            VStack(alignment: .leading, spacing: 2) {
                Text(summary.area.title)
                Text(summaryDetail(summary)).font(.andemos(.caption)).foregroundStyle(.secondary)
            }
            Spacer()
            // A word as well as a color, so meaning never rests on color
            // alone. An untested area says so once, in its detail line.
            if summary.responseCount > 0 {
                Label(summary.meetsValidationBar ? "Passed" : "In progress",
                      systemImage: summary.meetsValidationBar ? "checkmark.seal.fill" : "circle.dashed")
                    .labelStyle(.titleAndIcon)
                    .font(.andemos(.caption).weight(.semibold))
                    .foregroundStyle(summary.meetsValidationBar ? AndemosColors.success : .secondary)
            }
        }
        // One element: the area's symbol (Practice's is a checkmark) must
        // never read on its own as "Selected".
        .accessibilityElement(children: .combine)
    }

    private func summaryDetail(_ summary: PrototypeAreaSummary) -> String {
        guard let rate = summary.completionRate, let ease = summary.averageEase else {
            return String(localized: "Not tested yet")
        }
        return String(localized: "\(summary.responseCount) testers · \(rate.formatted(.percent.precision(.fractionLength(0)))) on their own · ease \(ease.formatted(.number.precision(.fractionLength(1))))/5")
    }
}

// MARK: - One task

/// The task for one area, its responses, and the form to record another.
struct PrototypeTaskView: View {
    let environment: AppEnvironment
    let area: PrototypeArea

    @State private var isRecording = false

    private var store: PrototypeFeedbackStore { environment.feedbackStore }

    var body: some View {
        AndemosList {
            Section {
                Text(area.testTask)
                    .font(.andemosSerif(.title3))
                    .fixedSize(horizontal: false, vertical: true)
            } header: {
                Text("Read this to your tester")
            }

            Section {
                Text(area.expectedSteps).font(.andemos(.callout))
            } header: {
                Text("What success looks like")
            } footer: {
                Text("For you, not the tester. Don’t point or explain — just watch where they pause.")
            }

            Section {
                // Takes the tester to where the task begins, so the task is
                // something to do, not just text to read.
                Button {
                    startTask()
                } label: {
                    Label("Start: go to \(area.startingPlaceTitle)", systemImage: "play.circle.fill")
                        .font(.andemos(.body).weight(.semibold))
                }
                .accessibilityIdentifier("testing.start")

                Button("Record how it went", systemImage: "square.and.pencil") { isRecording = true }
                    .accessibilityIdentifier("testing.record")
            } footer: {
                Text("After the tester finishes, come back here with More › Settings › Test with users.")
            }

            let responses = store.responses(for: area)
            if !responses.isEmpty {
                Section("Responses") {
                    ForEach(responses.reversed()) { response in
                        responseRow(response)
                    }
                    .onDelete { offsets in
                        let reversed = Array(responses.reversed())
                        for index in offsets {
                            environment.perform { try store.delete(reversed[index].id) }
                        }
                    }
                }
            }
        }
        .andemosListBackground()
        .navigationTitle(area.title)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $isRecording) {
            PrototypeResponseForm(environment: environment, area: area)
                .andemosDisplayPreferences()
        }
    }

    private func startTask() {
        switch area {
        case .home, .seasonalColor: environment.requestedTab = .home
        case .practice: environment.requestedTab = .practice
        case .parish: environment.requestedTab = .parish
        case .give: environment.requestedTab = .give
        case .learn: environment.requestedTab = .learn
        case .settings: environment.requestedTab = .more
        }
    }

    private func responseRow(_ response: PrototypeResponse) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Label(response.completedTask ? "Finished without help" : "Needed help",
                      systemImage: response.completedTask ? "checkmark.circle" : "xmark.circle")
                    .font(.andemos(.subheadline).weight(.semibold))
                Spacer()
                Text("Ease \(response.ease)/5").font(.andemos(.caption).monospacedDigit())
            }
            Text([
                response.hesitated ? String(localized: "Hesitated") : nil,
                response.issue?.title,
                response.colorShown.title,
                response.recordedAt.formatted(date: .abbreviated, time: .shortened)
            ].compactMap(\.self).joined(separator: " · "))
                .font(.andemos(.caption))
                .foregroundStyle(.secondary)
            if !response.note.isEmpty {
                Text(response.note).font(.andemos(.callout))
            }
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Test date shortcuts

/// A principal day of the coming year, for testing the app on it.
struct TestDateShortcut: Identifiable {
    let title: String
    let date: Date
    var id: String { title }

    /// The next of each day testers most often check, from `date`.
    static func all(around date: Date, calendar: LiturgicalCalendar) -> [TestDateShortcut] {
        let wanted: [(String, LiturgicalOccasion)] = [
            (String(localized: "First Sunday of Advent"), .advent),
            (String(localized: "Christmas"), .christmasDay),
            (String(localized: "Ash Wednesday"), .ashWednesday),
            (String(localized: "Good Friday"), .goodFriday),
            (String(localized: "Easter Sunday"), .easterSunday),
            (String(localized: "Pentecost"), .pentecost),
            (String(localized: "All Souls"), .allSouls)
        ]
        let gregorian = Calendar.liturgical
        var found: [LiturgicalOccasion: Date] = [:]
        var day = gregorian.startOfDay(for: date)
        // A year ahead covers every one of them.
        let wantedOccasions = Set(wanted.map(\.1))
        for _ in 0..<400 where found.count < wanted.count {
            if let liturgicalDay = calendar.day(for: day) {
                let occasion = liturgicalDay.occasion
                // Advent by its first Sunday, not whichever Advent day comes first.
                let isStart = occasion != .advent || (liturgicalDay.isSunday && liturgicalDay.weekOfSeason == 1)
                if wantedOccasions.contains(occasion), isStart, found[occasion] == nil {
                    found[occasion] = day
                }
            }
            day = gregorian.date(byAdding: .day, value: 1, to: day) ?? day
        }
        return wanted.compactMap { title, occasion in
            found[occasion].map { TestDateShortcut(title: title, date: $0) }
        }
        .sorted { $0.date < $1.date }
    }
}

// MARK: - Recording

private struct PrototypeResponseForm: View {
    let environment: AppEnvironment
    let area: PrototypeArea

    @Environment(\.dismiss) private var dismiss
    @State private var completedTask = true
    @State private var hesitated = false
    @State private var ease = 4
    @State private var issue: PrototypeIssueCategory?
    @State private var note = ""

    /// The color the app is wearing right now, preview included.
    private var colorShown: LiturgicalColor {
        environment.seasonPreview?.color
            ?? environment.liturgicalCalendar.day(for: AndemosClock.now)?.themeColor
            ?? .green
    }

    var body: some View {
        NavigationStack {
            AndemosForm {
                Section {
                    Toggle("Finished without help", isOn: $completedTask)
                    Toggle("Hesitated or tapped the wrong thing", isOn: $hesitated)
                }

                Section {
                    Picker("Ease", selection: $ease) {
                        ForEach(PrototypeResponse.easeRange, id: \.self) { value in
                            Text("\(value)").tag(value)
                        }
                    }
                    .pickerStyle(.segmented)
                } header: {
                    Text("Ease")
                } footer: {
                    Text("1 is very hard, 5 is very easy — as the tester describes it.")
                }

                Section {
                    Picker("Main problem", selection: $issue) {
                        Text("None").tag(PrototypeIssueCategory?.none)
                        ForEach(PrototypeIssueCategory.allCases) { category in
                            Text(category.title).tag(Optional(category))
                        }
                    }
                } footer: {
                    Text(issue?.meaning ?? String(localized: "Choose the theme that best fits the biggest problem, if there was one."))
                }

                Section {
                    TextField("What happened, and what they said", text: $note, axis: .vertical)
                        .lineLimit(3...8)
                } header: {
                    Text("Note")
                } footer: {
                    Text("Describe what happened, not the fix. No names.")
                }

                Section {
                    LabeledContent("Color shown", value: colorShown.title)
                } footer: {
                    Text("Saved with the response.")
                }
            }
            .andemosListBackground()
            .navigationTitle("New response")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        var saved = false
                        environment.perform {
                            let response = try PrototypeResponse.make(
                                area: area, completedTask: completedTask, hesitated: hesitated,
                                ease: ease, issue: issue, colorShown: colorShown, note: note
                            )
                            try environment.feedbackStore.record(response)
                            saved = true
                        }
                        if saved { dismiss() }
                    }
                    .accessibilityIdentifier("testing.save")
                }
            }
        }
        .presentationDetents([.large])
    }
}

// MARK: - Export

/// The CSV as a file, so it opens in Numbers, Excel, or a shared drive.
struct PrototypeFeedbackFile: Transferable {
    let csv: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) { file in
            Data(file.csv.utf8)
        }
        .suggestedFileName("Andemos prototype feedback.csv")
    }
}

#Preview("Prototype testing") {
    if let container = try? ModelContainer(for: Schema(AndemosSchema.models), configurations: ModelConfiguration(isStoredInMemoryOnly: true)) {
        NavigationStack {
            PrototypeTestingView(environment: AppEnvironment(context: container.mainContext, vault: InMemoryCredentialVault()))
        }
    }
}

extension PrototypeArea {
    /// Where the Start button takes the tester.
    var startingPlaceTitle: String {
        switch self {
        case .home, .seasonalColor: String(localized: "Home")
        case .practice: String(localized: "Practice")
        case .parish: String(localized: "Parish")
        case .give: String(localized: "Give")
        case .learn: String(localized: "Learn")
        case .settings: String(localized: "More")
        }
    }
}
