//
//  ScriptureFormationView.swift
//  Andemos
//
//  Formation 02 · Scripture — the canon, the senses of Scripture, how to begin
//  reading, key passages, a reading plan, and praying with the Word.
//

import SwiftUI

struct ScriptureFormationView: View {
    private let theme = FormationTheme.scripture

    var body: some View {
        FormationPage(title: theme.title) {
            FormationHero(theme: theme, tagline: "Through all the words of Scripture, God speaks one Word")
            StudyStatusNote()

            StudyBlock(eyebrow: "The Word of God", title: "Nourishment and strength", tint: theme.tint) {
                StudyParagraphs(paragraphs: ScriptureStudy.introduction, citation: ScriptureStudy.introductionCitation)
            }

            statsStrip
            canonBlock

            FormationOrnament()

            sensesBlock

            StudyBlock(eyebrow: "Beginning", title: "How to start reading", tint: theme.tint) {
                VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                    ForEach(Array(ScriptureStudy.howToRead.enumerated()), id: \.offset) { offset, tip in
                        HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.medium) {
                            Text("\(offset + 1)")
                                .font(.andemosSerif(.title3).weight(.semibold))
                                .foregroundStyle(theme.tint)
                                .frame(width: 22, alignment: .leading)
                            Text(tip).andemosBody()
                        }
                    }
                }
            }

            StudyBlock(eyebrow: "A first map", title: "Twelve places to begin", tint: theme.tint) {
                ScripturePassageList(passages: ScriptureStudy.keyPassages, tint: theme.tint)
            }

            ReadingPlanBlock(theme: theme)

            StudyBlock(eyebrow: "Praying with the Word", title: "From reading to prayer", tint: theme.tint) {
                NavigationLink {
                    GuidedPrayerView(guide: .lectio, theme: theme)
                } label: {
                    FormationLinkRow(
                        title: .verbatim(GuidedPrayer.lectio.title),
                        detail: .verbatim(GuidedPrayer.lectio.subtitle),
                        symbol: GuidedPrayer.lectio.symbolName,
                        tint: theme.tint
                    )
                }
                .buttonStyle(.plain)
            }

            StudyBlock(eyebrow: "Make it yours", title: "Add to your rule of life", tint: theme.tint) {
                SuggestedPracticeList(practices: ScriptureStudy.practices, tint: theme.tint)
            }

            StudyBlock(eyebrow: "Self-review", title: "Test your understanding", tint: theme.tint) {
                StudyCardDeck(cards: ScriptureStudy.cards, tint: theme.tint)
            }

            StudyBlock(eyebrow: "Go to the source", title: "Sources", tint: theme.tint) {
                StudySourcesList(sources: ScriptureStudy.sources, tint: theme.tint)
            }
        }
    }

    // MARK: - Canon

    private var statsStrip: some View {
        let old = ScriptureStudy.bookCount(in: .old)
        let new = ScriptureStudy.bookCount(in: .new)

        return HStack(spacing: AndemosSpacing.small) {
            StatTile(value: "\(old + new)", label: "Books in the Catholic Bible", tint: theme.tint)
            StatTile(value: "\(old)", label: "Old Testament", tint: theme.tint)
            StatTile(value: "\(new)", label: "New Testament", tint: theme.tint)
        }
    }

    private var canonBlock: some View {
        StudyBlock(eyebrow: "The library of the Church", title: .verbatim(ScriptureStudy.canon.title), tint: theme.tint) {
            StudyParagraphs(paragraphs: ScriptureStudy.canon.paragraphs, citation: ScriptureStudy.canon.citation)

            ForEach([BibleBookGroup.Testament.old, .new], id: \.rawValue) { testament in
                VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                    Text(testament.rawValue)
                        .font(.andemos(.headline))
                        .foregroundStyle(theme.tint)
                        .padding(.top, AndemosSpacing.small)
                    ForEach(ScriptureStudy.bookGroups.filter { $0.testament == testament }) { group in
                        BookGroupCard(group: group, tint: theme.tint)
                    }
                }
            }

            // Each book, opened in the NABRE, a tap away.
            NavigationLink {
                LibraryView(initialSection: .scripture)
            } label: {
                FormationLinkRow(
                    title: "Open any book",
                    detail: "Every book of the Bible, in the Library",
                    symbol: "books.vertical",
                    tint: theme.tint
                )
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("scripture.library")
        }
    }

    // MARK: - Senses

    private var sensesBlock: some View {
        let symbols = ["text.alignleft", "sparkles", "figure.walk", "sun.haze"]

        return StudyBlock(eyebrow: "Interpretation", title: "The four senses of Scripture", tint: theme.tint) {
            HorizontalShelf {
                ForEach(Array(ScriptureStudy.senses.enumerated()), id: \.element.id) { offset, sense in
                    ShelfCard(width: 220, tint: theme.tint) {
                        Image(systemName: symbols[offset % symbols.count])
                            .font(.andemos(.title3))
                            .foregroundStyle(theme.tint)
                        Text(sense.title.replacingOccurrences(of: "The ", with: "").capitalized)
                            .font(.andemos(.headline))
                        Text(sense.paragraphs.first ?? "")
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                        if let citation = sense.citation {
                            CitationLabel(text: citation)
                        }
                    }
                }
            }
            Text("The literal sense is the foundation; the allegorical, moral, and anagogical senses together make up the spiritual sense.")
                .andemosSupporting()
        }
    }
}

/// One group of books, expandable to show every title.
private struct BookGroupCard: View {
    let group: BibleBookGroup
    let tint: Color

    @State private var isExpanded = false
    @Environment(\.andemosReduceMotion) private var reduceMotion

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            Button {
                andemosAnimated(reduceMotion: reduceMotion) { isExpanded.toggle() }
            } label: {
                HStack {
                    Text(group.title).font(.andemos(.body).weight(.semibold)).foregroundStyle(.primary)
                    Spacer()
                    Text("\(group.books.count)")
                        .font(.andemos(.subheadline).weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(tint)
                    Image(systemName: "chevron.down")
                        .font(.andemos(.footnote).weight(.semibold))
                        .foregroundStyle(.secondary)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(group.books.count == 1 ? "\(group.title), 1 book" : "\(group.title), \(group.books.count) books")
            .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")

            if isExpanded {
                FlowLayout(spacing: AndemosSpacing.small) {
                    ForEach(group.books, id: \.self) { book in
                        FormationChip(text: .verbatim(book), tint: tint)
                    }
                }
                .transition(.opacity)
            }
        }
        .padding(AndemosSpacing.standard)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
    }
}

/// The Gospel of Mark in sixteen days. Progress stays on this device and is
/// never counted toward anything.
private struct ReadingPlanBlock: View {
    let theme: FormationTheme

    @AppStorage(PersonalData.Key.markReadingPlan) private var storedDays = ""
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?
    @State private var isShowingAll = false

    private var completed: Set<Int> {
        Set(storedDays.split(separator: ",").compactMap { Int($0) })
    }

    private var plan: [ReadingPlanDay] { ScriptureStudy.markReadingPlan }

    var body: some View {
        let done = completed
        let progress = plan.isEmpty ? 0 : Double(done.count) / Double(plan.count)
        let visible = isShowingAll ? plan : Array(plan.prefix(5))

        StudyBlock(eyebrow: "Reading plan", title: "The Gospel of Mark in sixteen days", tint: theme.tint) {
            HStack(spacing: AndemosSpacing.large) {
                ZStack {
                    Circle().stroke(theme.tint.opacity(0.15), lineWidth: 8)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(theme.tint, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(done.count)/\(plan.count)")
                        .font(.andemos(.subheadline).weight(.bold))
                        .monospacedDigit()
                }
                .frame(width: 72, height: 72)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("\(done.count) of \(plan.count) chapters read")

                Text("The shortest Gospel, a chapter a day. Tap a day once read.")
                    .andemosSupporting()
            }

            VStack(spacing: AndemosSpacing.small) {
                ForEach(visible) { day in
                    dayRow(day, isDone: done.contains(day.day))
                }
            }

            HStack {
                Button(isShowingAll ? "Show fewer" : "Show all \(plan.count) days") {
                    isShowingAll.toggle()
                }
                .font(.andemos(.subheadline).weight(.semibold))
                .tint(theme.tint)
                Spacer()
                if !done.isEmpty {
                    Button("Start over", role: .destructive) { storedDays = "" }
                        .font(.andemos(.subheadline))
                }
            }
        }
    }

    private func dayRow(_ day: ReadingPlanDay, isDone: Bool) -> some View {
        HStack(spacing: AndemosSpacing.medium) {
            Button {
                toggle(day.day)
            } label: {
                HStack(spacing: AndemosSpacing.medium) {
                    Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                        .font(.andemos(.title3))
                        .foregroundStyle(isDone ? AndemosColors.success : AndemosColors.mutedInk)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Day \(day.day) · \(day.reference)")
                            .font(.andemos(.subheadline).weight(.semibold))
                            .foregroundStyle(.primary)
                        Text(day.theme)
                            .font(.andemos(.footnote))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Day \(day.day), \(day.reference). \(day.theme)")
            .accessibilityValue(isDone
                ? String(localized: "status.read", defaultValue: "Read", comment: "Accessibility status of a reading-plan day: already read (past participle, not the verb).")
                : String(localized: "Not read", comment: "Accessibility status of a reading: not yet read (past participle)."))

            if let url = day.url {
                // A labelled, full-size button rather than a small icon.
                Link(destination: url) {
                    Text("Read")
                        .font(.andemos(.subheadline).weight(.semibold))
                        .padding(.horizontal, AndemosSpacing.medium)
                        .frame(minHeight: 36)
                        .background(theme.tint.opacity(0.12), in: Capsule())
                        .foregroundStyle(theme.tint)
                }
                .accessibilityLabel("Read \(day.reference)")
            }
        }
        .padding(AndemosSpacing.medium)
        .background(isDone ? AndemosColors.success.opacity(0.06) : AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.small))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.small).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
    }

    private func toggle(_ day: Int) {
        var days = completed
        if days.contains(day) {
            days.remove(day)
        } else {
            days.insert(day)
            appEnvironment?.perform {
                try appEnvironment?.practiceEngine.recordFormationSession(.scriptureReading, title: "Mark \(day)")
            }
        }
        storedDays = days.sorted().map(String.init).joined(separator: ",")
    }
}
