//
//  JournalViews.swift
//  Andemos
//
//  The private journal, prayer intentions, and suggestions drawn from
//  Formation. Everything here stays on the device (Charter, Principle 5).
//

import SwiftUI

// MARK: - Journal

struct JournalView: View {
    let environment: AppEnvironment

    @State private var isWriting = false
    @State private var draft = ""

    private var reflections: [Reflection] {
        (try? environment.practiceEngine.reflections()) ?? []
    }

    var body: some View {
        AndemosList {
            Section {
                HStack(spacing: AndemosSpacing.medium) {
                    Image(systemName: "lock.fill")
                        .font(.andemos(.title3))
                        .foregroundStyle(AndemosColors.success)
                    Text("Only you can read your journal.")
                        .andemosSupporting()
                }
            }

            if reflections.isEmpty {
                Section {
                    ContentUnavailableView(
                        "No reflections yet",
                        systemImage: "book.closed",
                        description: Text("Write after Mass, after the Examen, or from a saint’s page in Learn.")
                    )
                }
            } else {
                ForEach(groupedByMonth, id: \.title) { group in
                    Section(group.title) {
                        ForEach(group.entries) { entry in
                            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                                Text(entry.createdAt.formatted(.dateTime.weekday(.wide).day().hour().minute()))
                                    .font(.andemos(.caption).weight(.semibold))
                                    .foregroundStyle(AndemosColors.mutedText)
                                Text(entry.body)
                                    .font(.andemosSerif(.body))
                                    .fixedSize(horizontal: false, vertical: true)
                                    .textSelection(.enabled)
                            }
                            .padding(.vertical, AndemosSpacing.xSmall)
                            .swipeActions {
                                Button("Delete", systemImage: "trash", role: .destructive) {
                                    environment.perform {
                                        try environment.practiceEngine.deleteReflection(entry.id)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        .andemosListBackground()
        .navigationTitle("Journal")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Write", systemImage: "square.and.pencil") { isWriting = true }
            }
        }
        .sheet(isPresented: $isWriting) {
            NavigationStack {
                AndemosForm {
                    Section {
                        TextField("What do you want to remember?", text: $draft, axis: .vertical)
                            .lineLimit(6...16)
                    } footer: {
                        Text("Only you can read it.")
                    }
                }
                .andemosListBackground()
                .navigationTitle("New reflection")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { closeSheet() }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            environment.perform {
                                try environment.practiceEngine.saveReflection(draft, on: Date())
                            }
                            closeSheet()
                        }
                        .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }
                }
            }
            .presentationDetents([.medium, .large])
            .andemosDisplayPreferences()
        }
    }

    private var groupedByMonth: [(title: String, entries: [Reflection])] {
        var order: [String] = []
        var groups: [String: [Reflection]] = [:]
        for entry in reflections {
            let key = entry.createdAt.formatted(.dateTime.month(.wide).year())
            if groups[key] == nil { order.append(key) }
            groups[key, default: []].append(entry)
        }
        return order.map { ($0, groups[$0] ?? []) }
    }

    private func closeSheet() {
        draft = ""
        isWriting = false
    }
}

// MARK: - Intentions

struct IntentionsView: View {
    let environment: AppEnvironment

    private static let isUITesting = CommandLine.arguments.contains("-AndemosUITesting")

    @State private var draft = ""
    @FocusState private var isAdding: Bool

    private var intentions: [PrayerIntention] {
        (try? environment.practiceEngine.intentions()) ?? []
    }

    var body: some View {
        let open = intentions.filter { !$0.isAnswered }
        let answered = intentions.filter(\.isAnswered)

        AndemosList {
            Section {
                HStack {
                    TextField("Pray for…", text: $draft)
                        .focused($isAdding)
                        .submitLabel(.done)
                        .onSubmit(add)
                    Button("Add", systemImage: "plus.circle.fill", action: add)
                        .labelStyle(.iconOnly)
                        .font(.andemos(.title2))
                        .tint(FormationTheme.charity.tint)
                        // Borderless, so only the icon is the button. Without
                        // it the whole row becomes the (disabled) Add button
                        // and taps never reach the text field.
                        .buttonStyle(.borderless)
                        .disabled(draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        .accessibilityIdentifier("intentions.add")
                }
            } footer: {
                Text("Tap an intention when the prayer is answered.")
            }

            Section(open.isEmpty ? "Praying for" : "Praying for · \(open.count)") {
                if open.isEmpty {
                    Text("Nothing here yet. Add a person or a need above.").andemosSupporting()
                }
                ForEach(open) { intention in
                    row(intention)
                }
            }

            if !answered.isEmpty {
                Section("Giving thanks · \(answered.count)") {
                    ForEach(answered) { intention in
                        row(intention)
                    }
                }
            }

            if let prayer = PrayerLibrary.prayer(id: "prayer.memorare") {
                Section("A prayer of intercession") {
                    NavigationLink {
                        PrayerDetailView(prayer: prayer)
                    } label: {
                        Label(prayer.title, systemImage: "star")
                    }
                }
            }
        }
        .andemosListBackground()
        .navigationTitle("Intentions")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About intentions", title: "About prayer intentions") {
                    AndemosInfoSection("A candle for each", symbol: "flame",
                        "A candle burns for each person or need you’re praying for.")
                    AndemosInfoSection("Giving thanks", symbol: "heart",
                        "Tap an intention when the prayer is answered: its candle becomes a heart of thanksgiving. Tap it again to reopen it.")
                    AndemosInfoSection("Removing one", symbol: "hand.draw",
                        "Swipe an intention to delete it.")
                    AndemosInfoSection("Private", symbol: "lock",
                        "Your intentions are kept on this device and in your own device backup. Andemos never receives them.")
                    AndemosInfoWhy(.innerLifeIsYours, "What you pray for is between you and God. It is never sent to a parish or an AI service.")
                }
            }
        }
    }

    private func row(_ intention: PrayerIntention) -> some View {
        Button {
            environment.perform { try environment.practiceEngine.toggleAnswered(intention.id) }
        } label: {
            HStack(alignment: .top, spacing: AndemosSpacing.medium) {
                // A votive candle burns for each open intention; once it is
                // answered, it becomes a heart of thanksgiving.
                Image(systemName: intention.isAnswered ? "heart.circle.fill" : "flame.fill")
                    .font(.andemos(.title3))
                    .foregroundStyle(intention.isAnswered ? FormationTheme.charity.tint : LiturgicalTheme.haloGold)
                    // Held still under UI tests, which wait for the app to idle.
                    .symbolEffect(.breathe, isActive: !intention.isAnswered && !Self.isUITesting)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 28)
                VStack(alignment: .leading, spacing: 2) {
                    Text(intention.text)
                        .foregroundStyle(.primary)
                        .strikethrough(false)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(intention.answeredAt.map { "Thanks given \($0.formatted(date: .abbreviated, time: .omitted))" }
                         ?? "Since \(intention.createdAt.formatted(date: .abbreviated, time: .omitted))")
                        .font(.andemos(.caption))
                        .foregroundStyle(.secondary)
                }
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityValue(intention.isAnswered ? "Marked as answered" : "Open")
        .accessibilityHint(intention.isAnswered ? "Reopens this intention" : "Marks this intention as answered, to give thanks")
        .swipeActions {
            Button("Delete", systemImage: "trash", role: .destructive) {
                environment.perform { try environment.practiceEngine.deleteIntention(intention.id) }
            }
        }
    }

    private func add() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        environment.perform { try environment.practiceEngine.addIntention(text) }
        draft = ""
    }
}

// MARK: - Suggestions

/// Every suggested practice in the app, gathered from Formation and the saints.
struct PracticeSuggestionsView: View {
    var body: some View {
        FormationPage(title: "Suggestions") {
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text("Practices to try")
                    .font(.andemosSerif(.title2))
                    .fixedSize(horizontal: false, vertical: true)
                Text("From the study pages and the saints. Add what fits.")
                    .andemosSupporting()
            }

            ForEach(sections, id: \.title) { section in
                StudyBlock(eyebrow: .verbatim(section.eyebrow), title: .verbatim(section.title), tint: section.tint) {
                    SuggestedPracticeList(practices: section.practices, tint: section.tint)
                }
            }
        }
    }

    private struct SuggestionSection {
        let eyebrow: String
        let title: String
        let tint: Color
        let practices: [SuggestedPractice]
    }

    private var sections: [SuggestionSection] {
        [
            SuggestionSection(eyebrow: "Talk with God", title: "Prayer", tint: FormationTheme.prayer.tint, practices: PrayerStudy.practices),
            SuggestionSection(eyebrow: "Read the Bible", title: "Scripture", tint: FormationTheme.scripture.tint, practices: ScriptureStudy.practices),
            SuggestionSection(eyebrow: "Grow in goodness", title: "Virtue", tint: FormationTheme.virtue.tint, practices: VirtueCatalog.all.compactMap(\.practice)),
            SuggestionSection(eyebrow: "Love your neighbor", title: "Charity", tint: FormationTheme.charity.tint, practices: CharityStudy.practices),
            SuggestionSection(eyebrow: "Share the faith", title: "Mission", tint: FormationTheme.mission.tint, practices: MissionStudy.practices),
            SuggestionSection(eyebrow: "Learn from their lives", title: "From the saints", tint: AndemosColors.brass, practices: SaintLibrary.all.map(\.practice))
        ]
    }
}
