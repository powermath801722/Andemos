//
//  CoursesView.swift
//  Andemos
//
//  Learn › Courses and retreats: Sunday preparation, free for everyone, and
//  the study content of the paid plans. Each course shows the plan that
//  includes it; a session opens its passage and
//  Catechism paragraphs in the sources themselves, with questions for prayer
//  and one practice. Progress stays on the device.
//

import SwiftUI

/// Sessions the reader has finished, as "courseID/sessionTitle".
private enum CourseProgress {
    static let key = PersonalData.Key.completedCourseSessions

    static func decode(_ raw: String) -> Set<String> {
        Set(raw.split(separator: "\n").map(String.init))
    }

    static func encode(_ set: Set<String>) -> String {
        set.sorted().joined(separator: "\n")
    }

    static func id(_ course: FormationCourse, _ session: CourseSession) -> String {
        "\(course.id)/\(session.title)"
    }
}

struct CoursesView: View {
    let environment: AppEnvironment

    @AppStorage(CourseProgress.key) private var completedRaw = ""

    private var tier: MembershipTier { environment.membershipStore.currentTier }

    var body: some View {
        FormationPage(title: "Courses") {
            HStack(alignment: .firstTextBaseline) {
                Text("Study and retreats")
                    .font(.andemosSerif(.title2))
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: AndemosSpacing.small)
                AndemosInfoButton("About courses", title: "How a session works") {
                    AndemosInfoSection("Each session", symbol: "book.pages") {
                        AndemosInfoList(
                            "A passage of Scripture",
                            "The Catechism on it",
                            "For the Church’s documents, the document itself",
                            "Questions to pray with",
                            "One practice to try",
                            "For classes, groups, and pathways, notes for the leader"
                        )
                    }
                    AndemosInfoWhy(.teachingIsReviewed, "Every session sends you to the Church’s own texts, so the sources, not Andemos, have the last word.")
                }
                .labelStyle(.iconOnly)
                .foregroundStyle(AndemosColors.accent)
            }

            sundayCard

            ForEach(FormationCourse.Kind.allCases, id: \.self) { kind in
                let courses = CourseLibrary.courses(of: kind)
                if !courses.isEmpty {
                    StudyBlock(eyebrow: .verbatim(courses.count == 1 ? String(localized: "1 to choose from") : String(localized: "\(courses.count) to choose from")), title: .verbatim(kind.title), tint: FormationTheme.prayer.tint) {
                        VStack(spacing: AndemosSpacing.small) {
                            ForEach(courses) { course in
                                courseLink(course)
                            }
                        }
                    }
                }
            }

            Text("Your progress is kept on this device and in its backup.").andemosDisclosure()
        }
        .environment(\.formationTopic, .prayer)
    }

    // MARK: Sunday

    /// Free for everyone: praying the Sunday readings is prayer, and prayer
    /// is never behind a subscription (`MembershipPolicy.neverGated`).
    @ViewBuilder
    private var sundayCard: some View {
        let sunday = SundayPreparation.nextSunday(after: Date())
        VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
            HStack(alignment: .firstTextBaseline) {
                Label("Prepare for Sunday", systemImage: "book.pages")
                    .font(.andemos(.headline))
                Spacer()
                Text(sunday.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                    .font(.andemos(.subheadline))
                    .foregroundStyle(.secondary)
            }
            ForEach(Array(SundayPreparation.steps.enumerated()), id: \.offset) { offset, step in
                Label(step, systemImage: "\(offset + 1).circle")
                    .font(.andemos(.subheadline))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if let url = SundayPreparation.readingsURL(for: sunday) {
                Link(destination: url) {
                    Label("Open Sunday’s readings", systemImage: "arrow.up.right")
                        .font(.andemos(.body).weight(.semibold))
                }
            }
        }
        .padding(AndemosSpacing.standard)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(FormationTheme.scripture.tint.opacity(0.08), in: RoundedRectangle(cornerRadius: AndemosRadius.large))
    }

    // MARK: Courses

    @ViewBuilder
    private func courseLink(_ course: FormationCourse) -> some View {
        let done = CourseProgress.decode(completedRaw)
        let finished = course.sessions.count { done.contains(CourseProgress.id(course, $0)) }
        let isIncluded = tier.includes(course)

        NavigationLink {
            // Everyone can look inside a course; only a plan opens its sessions.
            CourseDetailView(course: course, isIncluded: isIncluded)
        } label: {
            HStack(alignment: .top, spacing: AndemosSpacing.medium) {
                Image(systemName: course.symbolName)
                    .font(.andemos(.title3))
                    .foregroundStyle(FormationTheme.prayer.tint)
                    .frame(width: 32)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(course.title)
                        .font(.andemos(.body).weight(.semibold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                    Text(course.summary)
                        .font(.andemos(.footnote))
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if isIncluded {
                        Text(course.kind.progress(finished: finished, total: course.sessions.count, note: course.note))
                            .font(.andemos(.caption).weight(.semibold))
                            .foregroundStyle(FormationTheme.prayer.tint)
                    } else {
                        Label("With \(course.requiredTier.title)", systemImage: "lock")
                            .font(.andemos(.caption).weight(.semibold))
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right")
                    .font(.andemos(.footnote).weight(.semibold))
                    .foregroundStyle(.tertiary)
                    .accessibilityHidden(true)
            }
            .padding(AndemosSpacing.medium)
            .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
            .overlay { RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint("Opens the course")
    }
}

// MARK: - A course

struct CourseDetailView: View {
    let course: FormationCourse
    var isIncluded = true

    @AppStorage(CourseProgress.key) private var completedRaw = ""
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    var body: some View {
        let done = CourseProgress.decode(completedRaw)
        FormationPage(title: course.title) {
            FormationDetailHeader(
                theme: .prayer,
                eyebrow: course.kind.title,
                title: course.title,
                subtitle: course.summary,
                symbol: course.symbolName
            )
            Label(course.note, systemImage: "calendar")
                .font(.andemos(.subheadline))
                .foregroundStyle(.secondary)

            if isIncluded {
                ProgressView(
                    value: Double(course.sessions.count { done.contains(CourseProgress.id(course, $0)) }),
                    total: Double(course.sessions.count)
                )
                .tint(FormationTheme.prayer.tint)
            } else if let appEnvironment {
                // A preview: every session is listed, and the plan opens them.
                NavigationLink {
                    MembershipView(environment: appEnvironment)
                } label: {
                    Label("Included with \(course.requiredTier.title) — see the plans", systemImage: "lock")
                        .font(.andemos(.subheadline).weight(.semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(AndemosSpacing.medium)
                        .background(FormationTheme.prayer.tint.opacity(0.08), in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                }
                .buttonStyle(.plain)
            }

            VStack(spacing: AndemosSpacing.small) {
                ForEach(Array(course.sessions.enumerated()), id: \.element.id) { offset, session in
                    let isDone = done.contains(CourseProgress.id(course, session))
                    NavigationLink {
                        CourseSessionView(course: course, session: session, number: offset + 1)
                    } label: {
                        HStack(spacing: AndemosSpacing.medium) {
                            Image(systemName: !isIncluded ? "lock" : (isDone ? "checkmark.circle.fill" : "\(offset + 1).circle"))
                                .font(.andemos(.title3))
                                .foregroundStyle(isDone ? AndemosColors.success : FormationTheme.prayer.tint)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(course.kind.sessionName) \(offset + 1): \(session.title)")
                                    .font(.andemos(.body).weight(.medium))
                                    .foregroundStyle(.primary)
                                    .multilineTextAlignment(.leading)
                                Text("\(session.scripture) · \(session.catechism)")
                                    .font(.andemos(.caption))
                                    .foregroundStyle(.secondary)
                            }
                            Spacer(minLength: 0)
                            Image(systemName: "chevron.right")
                                .font(.andemos(.footnote).weight(.semibold))
                                .foregroundStyle(.tertiary)
                                .accessibilityHidden(true)
                        }
                        .padding(AndemosSpacing.medium)
                        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.medium))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!isIncluded)
                    .accessibilityValue(isIncluded ? (isDone ? "Finished" : "Not finished") : "Included with a plan")
                }
            }
        }
        .environment(\.formationTopic, .prayer)
    }
}

// MARK: - A session

struct CourseSessionView: View {
    let course: FormationCourse
    let session: CourseSession
    let number: Int

    @AppStorage(CourseProgress.key) private var completedRaw = ""
    @Environment(AppEnvironment.self) private var appEnvironment: AppEnvironment?

    private var isDone: Bool {
        CourseProgress.decode(completedRaw).contains(CourseProgress.id(course, session))
    }

    var body: some View {
        FormationPage(title: session.title) {
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text("\(course.kind.sessionName) \(number) of \(course.sessions.count)").andemosEyebrow()
                Text(session.title).andemosDisplay()
            }

            // A session on a Church document reads the document first.
            let offset = session.source == nil ? 0 : 1
            if let source = session.source {
                StudyBlock(eyebrow: "1 · Read the source", title: .verbatim(source.title), tint: AndemosColors.brass) {
                    Text(source.detail).andemosSupporting()
                    if let url = source.url {
                        Link(destination: url) {
                            Label("Open it", systemImage: "arrow.up.right.square")
                                .font(.andemos(.body).weight(.semibold))
                        }
                    }
                }
            }

            StudyBlock(eyebrow: .verbatim(String(localized: "\(1 + offset) · Read")), title: "Scripture", tint: FormationTheme.scripture.tint) {
                Text("Read the passage slowly, twice.").andemosSupporting()
                CitationLabel(text: session.scripture)
            }

            StudyBlock(eyebrow: .verbatim(String(localized: "\(2 + offset) · Learn")), title: "The Catechism", tint: FormationTheme.prayer.tint) {
                Text("Read what the Church teaches on it, in the Catechism itself.").andemosSupporting()
                CitationLabel(text: session.catechism)
            }

            StudyBlock(eyebrow: .verbatim(String(localized: "\(3 + offset) · Pray")), title: "Questions for prayer", tint: FormationTheme.prayer.tint) {
                StudyBulletList(items: session.questions, tint: FormationTheme.prayer.tint, symbol: "questionmark.circle", symbolScale: .caption)
            }

            StudyBlock(eyebrow: .verbatim(String(localized: "\(4 + offset) · Live")), title: "This week’s practice", tint: FormationTheme.virtue.tint) {
                SuggestedPracticeList(practices: [session.practice], tint: FormationTheme.virtue.tint)
            }

            // Classroom units, parish groups, and pathways: how to lead it.
            if !session.leaderNotes.isEmpty {
                StudyBlock(eyebrow: "For the leader", title: "Leader’s notes", tint: AndemosColors.brass) {
                    StudyBulletList(items: session.leaderNotes, tint: AndemosColors.brass, symbol: "checklist", symbolScale: .caption)
                }
            }

            Button {
                toggleDone()
            } label: {
                Label(isDone ? String(localized: "Finished — tap to undo") : course.kind.markFinishedTitle,
                      systemImage: isDone ? "checkmark.circle.fill" : "checkmark.circle")
                    .font(.andemos(.body).weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AndemosSpacing.medium)
            }
            .buttonStyle(.borderedProminent)
            .tint(isDone ? AndemosColors.success : FormationTheme.prayer.tint)
            .andemosHaptic(.success, trigger: isDone) { _, new in new }
        }
        .environment(\.formationTopic, .prayer)
    }

    private func toggleDone() {
        var done = CourseProgress.decode(completedRaw)
        let id = CourseProgress.id(course, session)
        if done.contains(id) {
            done.remove(id)
        } else {
            done.insert(id)
            // A finished session counts as study in Impact, once a day.
            appEnvironment?.perform {
                try appEnvironment?.practiceEngine.recordFormationSession(.studyCards, title: course.title)
            }
        }
        completedRaw = CourseProgress.encode(done)
    }
}
