//
//  PracticeView.swift
//  Andemos
//
//  A personal rule of life. Completion is reversible and carries no spiritual
//  scorekeeping.
//

import SwiftUI

struct PracticeView: View {
    let environment: AppEnvironment

    @Environment(\.andemosReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    @State private var isAddingPractice = false
    @State private var newTitle = ""
    @State private var newDetail = ""
    @State private var newCategory: PracticeCategory = .prayer

    private var today: Date { AndemosClock.now }

    private var practices: [DailyPractice] {
        (try? environment.practiceEngine.dailyPractices(on: today)) ?? []
    }

    @AppStorage(PenanceAge.storageKey) private var penanceAgeRaw = PenanceAge.unspecified.rawValue

    private var penanceAge: PenanceAge { PenanceAge(rawValue: penanceAgeRaw) ?? .unspecified }

    /// The bishops' conference of the calendar Andemos follows today.
    private var penanceConference: PenanceConference {
        PenanceConference.forCalendar(id: environment.nationalCalendar.id)
    }

    private var todayPenance: PenanceDay {
        FastingRules.day(for: today, conference: penanceConference, liturgicalCalendar: environment.liturgicalCalendar)
    }

    private var fastingView: some View {
        FastingView(conference: penanceConference, liturgicalCalendar: environment.liturgicalCalendar)
    }

    private var preferences: ReflectionPreferences {
        (try? environment.parishStore.reflectionPreferences()) ?? .default
    }

    var body: some View {
        AndemosList {
            Section {
                summaryHeader
                    .listRowInsets(EdgeInsets(top: AndemosSpacing.standard, leading: AndemosSpacing.standard, bottom: AndemosSpacing.standard, trailing: AndemosSpacing.standard))
            } footer: {
                Text("A missed day costs you nothing.")
            }

            // Shown only on a day the Church asks something: fasting,
            // abstinence, a Friday of penance, or a solemnity that lifts it.
            if todayPenance.isNotable {
                Section {
                    NavigationLink {
                        fastingView
                    } label: {
                        FastingTodaySummary(day: todayPenance, age: penanceAge)
                    }
                    .accessibilityIdentifier("practice.fasting.today")
                }
            }

            Section("Today") {
                ForEach(practices) { practice in
                    PracticeRow(practice: practice) {
                        toggle(practice)
                    }
                    .swipeActions(edge: .trailing) {
                        Button("Remove", systemImage: "archivebox", role: .destructive) {
                            archive(practice)
                        }
                    }
                    .andemosPracticeActions(practice) { toggle(practice) }
                }

                if practices.isEmpty {
                    Text("Your rule of life is empty. Add a practice to begin.")
                        .andemosSupporting()
                }
            }

            Section("This week") {
                weekStrip
                    .listRowInsets(EdgeInsets(top: AndemosSpacing.medium, leading: AndemosSpacing.standard, bottom: AndemosSpacing.medium, trailing: AndemosSpacing.standard))
            }

            Section {
                ImpactSnapshotCard(environment: environment)
                    // The card draws its own chevron, and spans the row.
                    .navigationLinkIndicatorVisibility(.hidden)
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
            }

            // Every prayer opens with its full text, so the reader can pray
            // along from here without searching for the words.
            Section {
                NavigationLink {
                    RosaryView(theme: .prayer)
                } label: {
                    innerLifeRow("The Rosary", detail: .verbatim(RosaryMysterySet.suggested(for: today).title + " today"), symbol: "circle.dotted", tint: FormationTheme.prayer.tint)
                }
                // The Examen has its own place below, with its reminder.
                ForEach(GuidedPrayer.allCases.filter { $0 != .examen }) { guide in
                    NavigationLink {
                        GuidedPrayerView(guide: guide, theme: guide == .lectio ? .scripture : .prayer)
                    } label: {
                        innerLifeRow(.init(stringLiteral: guide.title), detail: .init(stringLiteral: guide.subtitle), symbol: guide.symbolName, tint: FormationTheme.prayer.tint)
                    }
                }
                NavigationLink {
                    PrayerLibraryView()
                } label: {
                    innerLifeRow("All prayers", detail: "The Our Father, Hail Mary, Angelus, and more", symbol: "books.vertical", tint: FormationTheme.prayer.tint)
                }
                NavigationLink {
                    PrayerTimesView()
                } label: {
                    innerLifeRow("Prayer reminders", detail: "Gentle reminders, when you choose", symbol: "list.bullet.circle", tint: FormationTheme.prayer.tint)
                }
            } header: {
                Text("Pray")
            }

            // A rule of life, not a habit tracker: the nightly Examen,
            // confession, and the Church's days of penance. Nothing here is
            // recorded or counted.
            Section {
                NavigationLink {
                    GuidedPrayerView(guide: .examen, theme: .prayer)
                } label: {
                    innerLifeRow("The nightly Examen", detail: "Thanksgiving, light, review, sorrow, resolve", symbol: GuidedPrayer.examen.symbolName, tint: FormationTheme.prayer.tint)
                }
                ExamenReminderRow()
                NavigationLink {
                    ExaminationOfConscienceView()
                } label: {
                    innerLifeRow("Examination of conscience", detail: "By state of life, then on to confession", symbol: "heart.text.square", tint: FormationTheme.sacramentalLife.tint)
                }
                .accessibilityIdentifier("practice.conscience")
                NavigationLink {
                    fastingView
                } label: {
                    innerLifeRow("Fasting and abstinence", detail: .verbatim(todayPenance.title ?? String(localized: "The Church’s days of penance, and the fast before Communion")), symbol: "fork.knife", tint: FormationTheme.virtue.tint)
                }
                .accessibilityIdentifier("practice.fasting")
            } header: {
                Text("Conscience and penance")
            } footer: {
                Text("Nothing here is recorded or counted.")
            }

            Section {
                NavigationLink {
                    JournalView(environment: environment)
                } label: {
                    innerLifeRow("Journal", detail: .verbatim(journalDetail), symbol: "book.closed", tint: FormationTheme.virtue.tint)
                }
                NavigationLink {
                    IntentionsView(environment: environment)
                } label: {
                    innerLifeRow("Prayer intentions", detail: .verbatim(intentionsDetail), symbol: "hands.and.sparkles", tint: FormationTheme.charity.tint)
                }
                NavigationLink {
                    PracticeSuggestionsView()
                } label: {
                    innerLifeRow("Suggestions from Learn", detail: "Practices from the study pages and the saints", symbol: "lightbulb", tint: AndemosColors.brass)
                }
            } header: {
                Text("Your inner life")
            } footer: {
                Text("Only you can see these.")
            }

            // Points appear only if the user asked for them (Charter, Principle 1).
            if preferences.recordsVirtuePoints {
                Section {
                    LabeledContent("Recorded today") {
                        Text("\(virtuePoints)").monospacedDigit()
                    }
                } header: {
                    Text("Virtue Points")
                } footer: {
                    // A point total is never shown without what it does not mean.
                    AndemosInfoLine("They don’t measure holiness, grace, or God’s favor.", label: "About Virtue Points", title: "About Virtue Points") {
                        VirtuePointsInfo()
                    }
                }
            }
        }
        .andemosListBackground()
        // A gentle confirmation when a practice is recorded.
        .andemosHaptic(.success, trigger: practices.count(where: \.isCompleted)) { old, new in new > old }
        .navigationTitle("Practice")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About Practice", title: "About your rule of life") {
                    AndemosInfoSection("Your rule of life", symbol: "checkmark.circle",
                        "The practices you chose, each day. Tap one to record it; tap again to undo.",
                        "Swipe a practice from the left to record it, or from the right to remove it. Add more with the plus button or from Suggestions from Learn.")
                    AndemosInfoSection("No scorekeeping", symbol: "heart",
                        "A missed day costs you nothing. Recording is a help to memory, not a measure of holiness.")
                    AndemosInfoSection("Private", symbol: "lock",
                        "Your practices, journal, and intentions are kept on this device and in your own device backup. Andemos never receives them.")
                    AndemosInfoWhy(.graceIsNotAScore, "A rule of life is a help to prayer, not a test. The parish drawing never changes because of what you do privately.")
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Button("Add practice", systemImage: "plus") {
                    isAddingPractice = true
                }
            }
        }
        .sheet(isPresented: $isAddingPractice) {
            addPracticeSheet
                .andemosDisplayPreferences()
        }
    }

    // MARK: - Summary

    private var summaryHeader: some View {
        let done = practices.count(where: \.isCompleted)
        let total = practices.count
        let fraction = total == 0 ? 0 : Double(done) / Double(total)
        let categories = Dictionary(grouping: practices, by: \.habit.category)

        // The ring above the words at accessibility sizes, so the date and
        // title have the full width instead of breaking mid-word.
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: AndemosSpacing.standard))
            : AnyLayout(HStackLayout(alignment: .center, spacing: AndemosSpacing.large))
        return layout {
            ZStack {
                Circle().stroke(AndemosColors.accent.opacity(0.15), lineWidth: 9)
                Circle()
                    .trim(from: 0, to: fraction)
                    .stroke(AndemosColors.accent, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                VStack(spacing: 0) {
                    Text("\(done)")
                        .font(.andemosSerif(.title).weight(.semibold))
                        .monospacedDigit()
                    Text("of \(total)")
                        .font(.andemos(.caption))
                        .foregroundStyle(.secondary)
                }
                // Capped to fit inside the ring; VoiceOver reads it in full.
                .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            }
            .frame(width: 86, height: 86)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(done) of \(total) practices recorded today")

            VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                Text(today.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                    .andemosEyebrow()
                Text(done == total && total > 0 ? "Everything you chose, recorded." : "Your rule of life today")
                    .font(.andemosSerif(.headline))
                    .fixedSize(horizontal: false, vertical: true)
                // A summary, so it reads as text — not chips that look tappable.
                Text(PracticeCategory.allCases
                    .filter { categories[$0] != nil }
                    .map { category in
                        let items = categories[category] ?? []
                        return "\(category.title) \(items.count(where: \.isCompleted))/\(items.count)"
                    }
                    .joined(separator: " · "))
                    .font(.andemos(.footnote))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                if preferences.effectivelyShowsStreaks, streak > 0 {
                    Label("\(streak)-day rhythm", systemImage: "calendar.badge.checkmark")
                        .font(.andemos(.footnote).weight(.semibold))
                        .foregroundStyle(AndemosColors.success)
                }
            }
        }
    }

    private var history: [PracticeDaySummary] {
        (try? environment.practiceEngine.history(days: 7, endingOn: today)) ?? []
    }

    private var streak: Int {
        (try? environment.practiceEngine.currentStreak(endingOn: today)) ?? 0
    }

    private var weekStrip: some View {
        HStack(alignment: .bottom, spacing: AndemosSpacing.small) {
            ForEach(history) { day in
                let isToday = Calendar.current.isDateInToday(day.date)
                VStack(spacing: AndemosSpacing.xSmall) {
                    ZStack(alignment: .bottom) {
                        Capsule().fill(AndemosColors.accent.opacity(0.1))
                        Capsule()
                            .fill(isToday ? AndemosColors.accent : AndemosColors.accent.opacity(0.55))
                            .frame(height: max(4, 60 * day.fraction))
                    }
                    .frame(width: 22, height: 60)
                    Text(day.date.formatted(.dateTime.weekday(.narrow)))
                        .font(.andemos(.caption2).weight(isToday ? .bold : .regular))
                        .foregroundStyle(isToday ? .primary : .secondary)
                    Text("\(day.recordedCount)")
                        .font(.andemos(.caption2))
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(day.date.formatted(.dateTime.weekday(.wide))): \(day.recordedCount) recorded")
            }
        }
    }

    private var journalDetail: String {
        let count = ((try? environment.practiceEngine.reflections()) ?? []).count
        return count == 0 ? "Private reflections" : "\(count) private \(count == 1 ? "reflection" : "reflections")"
    }

    private var intentionsDetail: String {
        let open = ((try? environment.practiceEngine.intentions()) ?? []).count(where: { !$0.isAnswered })
        return open == 0 ? "People and needs you pray for" : "\(open) open"
    }

    private func innerLifeRow(_ title: LocalizedStringResource, detail: LocalizedStringResource, symbol: String, tint: Color) -> some View {
        HStack(spacing: AndemosSpacing.medium) {
            Image(systemName: symbol)
                .foregroundStyle(tint)
                .frame(width: 32, height: 32)
                .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.andemos(.body).weight(.medium))
                Text(detail).font(.andemos(.footnote)).foregroundStyle(.secondary)
            }
        }
    }

    // MARK: - Add

    private var addPracticeSheet: some View {
        NavigationStack {
            AndemosForm {
                // Kind first, as a dropdown: choosing it suggests what to
                // write, and "Something else" covers anything that doesn't fit.
                Section {
                    Picker(selection: $newCategory) {
                        ForEach(PracticeCategory.allCases) { category in
                            Label(category.title, systemImage: category.symbolName)
                                .tag(category)
                        }
                    } label: {
                        // Text only: the chosen value already shows its icon.
                        Text("Kind")
                    }
                    .pickerStyle(.menu)
                    .accessibilityIdentifier("practice.new.category")
                }

                Section("Practice") {
                    TextField(newCategory.titleExample, text: $newTitle)
                    TextField("A short note to yourself (optional)", text: $newDetail, axis: .vertical)
                }
            }
            .andemosListBackground()
            .navigationTitle("New practice")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismissSheet() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { addPractice() }
                        .disabled(
                            newTitle.trimmingCharacters(in: .whitespaces).isEmpty
                        )
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    // MARK: - Actions

    private var virtuePoints: Int {
        (try? environment.practiceEngine.virtuePoints(on: today)) ?? 0
    }

    private func toggle(_ practice: DailyPractice) {
        andemosAnimated(reduceMotion: reduceMotion) {
            environment.perform {
                try environment.practiceEngine.togglePractice(
                    habitID: practice.habit.id,
                    on: today
                )
            }
        }
    }

    private func archive(_ practice: DailyPractice) {
        andemosAnimated(reduceMotion: reduceMotion) {
            environment.perform {
                try environment.practiceEngine.archiveHabit(practice.habit.id)
            }
        }
    }

    private func addPractice() {
        let title = newTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let detail = newDetail.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }

        environment.perform {
            try environment.practiceEngine.addHabit(
                title: title,
                detail: detail.isEmpty ? "At your own pace" : detail,
                category: newCategory
            )
        }
        dismissSheet()
    }

    private func dismissSheet() {
        isAddingPractice = false
        newTitle = ""
        newDetail = ""
        newCategory = .prayer
    }
}
