//
//  ReadingPlansView.swift
//  Andemos
//
//  Reading plans: today's reading, a check when it's read, and how far along
//  the plan is. The Old Testament plans and the Compendium are free. A missed day costs nothing — the plan simply
//  waits at the next unread day.
//

import SwiftUI

/// Learn › Reading plans.
struct ReadingPlansView: View {
    let environment: AppEnvironment

    private var tier: MembershipTier { environment.membershipStore.currentTier }

    var body: some View {
        FormationPage(title: "Reading plans") {
            VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                Text("Read the whole of it, a day at a time.")
                    .font(.andemosSerif(.title2))
                    .fixedSize(horizontal: false, vertical: true)
                AndemosInfoLine("Miss a day and the plan waits for you.", label: "About reading plans", title: "About reading plans") {
                    AndemosInfoSection("Each day", symbol: "link",
                        "Each day links to the text itself.")
                    AndemosInfoSection("No catching up", symbol: "calendar",
                        "Miss a day and the plan waits for you. There is no catching up to do.")
                    AndemosInfoWhy(.graceIsNotAScore, "Reading is for prayer, not a streak to keep, so a missed day costs nothing.")
                }
            }

            ForEach(ReadingPlan.allCases) { plan in
                if tier.includes(plan) {
                    NavigationLink {
                        ReadingPlanDetailView(environment: environment, plan: plan)
                    } label: {
                        planCard(plan, isIncluded: true)
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("plan.\(plan.rawValue)")
                } else if !environment.isQuietModeEnabled {
                    // Quiet Mode hides what a plan would add (Charter, Quiet Mode).
                    NavigationLink {
                        MembershipView(environment: environment)
                    } label: {
                        planCard(plan, isIncluded: false)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func planCard(_ plan: ReadingPlan, isIncluded: Bool) -> some View {
        let progress = environment.memberStore.progress(in: plan)
        return VStack(alignment: .leading, spacing: AndemosSpacing.small) {
            HStack(alignment: .firstTextBaseline) {
                Image(systemName: plan.symbolName)
                    .font(.andemos(.title3))
                    .foregroundStyle(AndemosColors.brass)
                    .accessibilityHidden(true)
                // The title gets the whole row and wraps; the plan label sits
                // on its own line rather than squeezing the title to "…".
                Text(plan.title)
                    .font(.andemosSerif(.title3))
                    .fixedSize(horizontal: false, vertical: true)
            }
            if plan.library == .free {
                Text("Free for everyone")
                    .font(.andemos(.caption).weight(.semibold))
                    .foregroundStyle(AndemosColors.brass)
            } else if !isIncluded {
                Label("With \(plan.requiredTier.title)", systemImage: "lock")
                    .font(.andemos(.caption).weight(.semibold))
                    .foregroundStyle(.secondary)
            }
            Text(plan.summary).font(.andemos(.subheadline)).foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
            Label("Often suits: \(FaithStage.suggestedStart(for: plan).title)",
                  systemImage: "figure.and.child.holdinghands")
                .font(.andemos(.caption))
                .foregroundStyle(.secondary)
            if isIncluded {
                ProgressView(value: progress)
                    .tint(AndemosColors.accent)
                Text(environment.memberStore.nextDay(in: plan).map { String(localized: "Day \($0) of \(plan.dayCount)") } ?? String(localized: "Finished — thanks be to God"))
                    .font(.andemos(.caption))
                    .foregroundStyle(.secondary)
            } else {
                Text("Included in \(plan.requiredTier.title) and the plans above it.")
                    .font(.andemos(.caption))
                    .foregroundStyle(.secondary)
            }
        }
        .padding(AndemosSpacing.large)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AndemosColors.surface, in: RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.xLarge, style: .continuous).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

/// One plan: today's reading, and the days around it.
struct ReadingPlanDetailView: View {
    let environment: AppEnvironment
    let plan: ReadingPlan

    @State private var isConfirmingRestart = false
    @Environment(\.andemosReduceMotion) private var reduceMotion

    private var members: MemberStore { environment.memberStore }

    var body: some View {
        AndemosList {
            if let day = members.nextDay(in: plan), let reading = plan.assignment(forDay: day) {
                Section {
                    VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                        Text("Day \(day) of \(plan.dayCount)").andemosEyebrow()
                        Text(reading.title).font(.andemosSerif(.title))
                        Text(reading.detail).font(.andemos(.subheadline)).foregroundStyle(.secondary)
                    }
                    .padding(.vertical, AndemosSpacing.xSmall)
                    if let url = reading.url {
                        Link(destination: url) {
                            Label("Read it", systemImage: "book")
                        }
                    }
                    if let catechism = reading.catechism {
                        CitationLabel(text: catechism)
                    }
                    if let question = reading.question {
                        Label(question, systemImage: "questionmark.circle")
                            .font(.andemos(.subheadline))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Button {
                        andemosAnimated(reduceMotion: reduceMotion) {
                            members.setComplete(true, plan: plan, day: day)
                        }
                    } label: {
                        Label("Mark as read", systemImage: "checkmark.circle")
                    }
                    .accessibilityIdentifier("plan.markRead")
                } header: {
                    Text("Today")
                }
            } else {
                Section {
                    Label(String(localized: "You’ve finished this plan.", comment: "Shown on a reading plan once every day is read."), systemImage: "checkmark.seal")
                }
            }

            Section {
                ProgressView(value: members.progress(in: plan)) {
                    Text("\(Int((members.progress(in: plan) * 100).rounded()))% read")
                        .font(.andemos(.caption))
                }
                .tint(AndemosColors.accent)
                ForEach(upcomingDays, id: \.self) { day in
                    if let reading = plan.assignment(forDay: day) {
                        Button {
                            andemosAnimated(reduceMotion: reduceMotion) {
                                members.setComplete(!members.isComplete(plan, day: day), plan: plan, day: day)
                            }
                        } label: {
                            HStack {
                                Image(systemName: members.isComplete(plan, day: day) ? "checkmark.circle.fill" : "circle")
                                    .foregroundStyle(members.isComplete(plan, day: day) ? AndemosColors.success : AndemosColors.mutedInk)
                                    .accessibilityHidden(true)
                                Text("Day \(day)").font(.andemos(.caption).monospacedDigit()).foregroundStyle(.secondary)
                                Text(reading.title).foregroundStyle(.primary)
                            }
                        }
                        .accessibilityValue(members.isComplete(plan, day: day)
                            ? String(localized: "status.read", defaultValue: "Read", comment: "Accessibility status of a reading-plan day: already read (past participle, not the verb).")
                            : String(localized: "Not read", comment: "Accessibility status of a reading: not yet read (past participle)."))
                    }
                }
            } header: {
                Text("Around today")
            } footer: {
                Text("Tap a day to mark it read or unread. A missed day costs nothing.")
            }

            Section {
                Button("Start over", systemImage: "arrow.counterclockwise", role: .destructive) {
                    isConfirmingRestart = true
                }
            }
        }
        .andemosListBackground()
        .navigationTitle(plan.title)
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(Text("Start this plan over?", comment: "Confirmation title before resetting a reading plan; the plan's name is shown below."), isPresented: $isConfirmingRestart, titleVisibility: .visible) {
            Button("Start over", role: .destructive) { members.restart(plan) }
        } message: {
            Text(plan.title)
        }
    }

    /// A week either side of the next unread day.
    private var upcomingDays: [Int] {
        let center = members.nextDay(in: plan) ?? plan.dayCount
        return Array(max(1, center - 3)...min(plan.dayCount, center + 7))
    }
}
