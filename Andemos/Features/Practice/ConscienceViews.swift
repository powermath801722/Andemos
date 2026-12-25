//
//  ConscienceViews.swift
//  Andemos
//
//  The examination of conscience, by state of life. It opens with God's
//  mercy, lets the reader privately mark a question, and leads into the
//  confession guide. Marks stay on this device, are never counted, and are
//  cleared after confession with one button (Charter, Principle 5).
//

import SwiftUI

struct ExaminationOfConscienceView: View {
    var store: ConscienceStore = .onDevice

    @AppStorage(PersonalData.Key.stateOfLife) private var stateRaw = StateOfLife.single.rawValue
    @State private var record = ConscienceRecord()
    @State private var isConfirmingClear = false
    @State private var clearings = 0
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.andemosReduceMotion) private var reduceMotion

    private let tint = FormationTheme.sacramentalLife.tint

    private var state: StateOfLife { StateOfLife(rawValue: stateRaw) ?? .single }
    private var examination: ConscienceExamination { ConscienceGuide.examination(for: state) }

    var body: some View {
        AndemosList {
            mercySection
            stateSection
            marksSection

            ForEach(ExaminationPart.allCases) { part in
                let sections = examination.sections(in: part)
                ForEach(Array(sections.enumerated()), id: \.element.id) { offset, section in
                    Section {
                        ForEach(section.questions) { question in
                            questionRow(question)
                        }
                        CitationLabel(text: section.citation)
                    } header: {
                        VStack(alignment: .leading, spacing: AndemosSpacing.xSmall) {
                            if offset == 0 {
                                Text(part.title)
                                    .andemosEyebrow()
                                    .padding(.top, AndemosSpacing.small)
                            }
                            Text(section.title)
                                .font(.andemos(.subheadline).weight(.semibold))
                                .foregroundStyle(.primary)
                                .textCase(nil)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                }
            }

            confessionSection
        }
        .andemosListBackground()
        .navigationTitle("Examination of conscience")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About the examination", title: "About the examination") {
                    AndemosInfoSection("Begin with mercy", symbol: "heart",
                        "Every question here is asked in the light of God’s love. You are not being graded.")
                    AndemosInfoSection("Without fear", symbol: "leaf",
                        .verbatim(ConscienceGuide.peace[0]), .verbatim(ConscienceGuide.peace[1]))
                    AndemosInfoSection("Where the questions come from", symbol: "books.vertical",
                        .verbatim(String(localized: "Written for Andemos after \(examination.sourceTitle), and the Catechism for each commandment.")),
                        "They have not yet been reviewed by a priest or theologian.")
                    AndemosInfoSection("Private", symbol: "lock",
                        "Marks stay in one protected file on this device. They are never synced, backed up, sent, or counted.",
                        "Clear after confession deletes them. You can also let them clear on their own.")
                    AndemosInfoWhy(.innerLifeIsYours, "An examination of conscience belongs to you and your confessor alone.")
                }
            }
        }
        .confirmationDialog("Clear your marks?", isPresented: $isConfirmingClear, titleVisibility: .visible) {
            Button("Clear after confession", role: .destructive) { clear() }
        } message: {
            Text("Every mark on this device is deleted. Go in peace.")
        }
        .andemosHaptic(.success, trigger: clearings) { old, new in new > old }
        .onAppear { record = store.load() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { record = store.load() }
        }
    }

    // MARK: Sections

    private var mercySection: some View {
        Section {
            VStack(alignment: .leading, spacing: AndemosSpacing.medium) {
                HStack(spacing: AndemosSpacing.small) {
                    SacredMark(.cross, size: 20, relativeTo: .headline)
                        .foregroundStyle(tint)
                    Text("Begin with mercy")
                        .font(.andemosSerif(.headline))
                        .accessibilityAddTraits(.isHeader)
                }
                ForEach(ConscienceGuide.mercy, id: \.self) { paragraph in
                    Text(paragraph)
                        .font(.andemosSerif(.body))
                        .fixedSize(horizontal: false, vertical: true)
                }
                CitationLabel(text: ConscienceGuide.mercyCitation)
            }
            .padding(.vertical, AndemosSpacing.small)
        } footer: {
            Text("Not a checklist. Skip what doesn’t fit your life.")
        }
    }

    private var stateSection: some View {
        Section {
            Picker(selection: $stateRaw) {
                ForEach(StateOfLife.allCases) { state in
                    Label(state.title, systemImage: state.symbolName)
                        .tag(state.rawValue)
                }
            } label: {
                Text("Your state of life")
            }
            .pickerStyle(.navigationLink)
            .accessibilityIdentifier("conscience.state")
        } footer: {
            Text(state.subtitle)
        }
    }

    private var marksSection: some View {
        Section {
            Button(role: .destructive) {
                isConfirmingClear = true
            } label: {
                Label("Clear after confession", systemImage: "trash")
            }
            .disabled(!record.hasMarks)
            .accessibilityIdentifier("conscience.clear")

            Picker("Clear on their own", selection: Binding(
                get: { record.autoClear },
                set: { value in
                    store.setAutoClear(value)
                    record = store.load()
                }
            )) {
                ForEach(ConscienceAutoClear.allCases) { option in
                    Text(option.title).tag(option)
                }
            }
            .pickerStyle(.menu)
        } header: {
            Text("Your marks")
        } footer: {
            Text("Tap a question to mark it privately. Marks stay on this device — never synced, backed up, sent, or counted.")
        }
    }

    private var confessionSection: some View {
        Section {
            NavigationLink {
                ConfessionGuideView()
            } label: {
                rowLabel("How to go to confession", detail: "The rite, step by step", symbol: "arrow.uturn.backward.circle")
            }
            if let contrition = PrayerLibrary.prayer(id: "prayer.act-of-contrition") {
                NavigationLink {
                    PrayerDetailView(prayer: contrition)
                } label: {
                    rowLabel(.verbatim(contrition.title), detail: "A prayer of sorrow before absolution", symbol: "heart.text.square")
                }
            }
            Link(destination: ConscienceGuide.usccbExaminations) {
                rowLabel("More examinations from the USCCB", detail: "For every age and state of life", symbol: "safari")
            }
        } header: {
            Text("Then go to confession")
        } footer: {
            Text("If it has been many years, simply say so. The priest will help you.")
        }
    }

    // MARK: Rows

    private func questionRow(_ question: ExaminationQuestion) -> some View {
        let isMarked = record.isMarked(question)
        return Button {
            andemosAnimated(reduceMotion: reduceMotion) {
                record = store.toggle(question)
            }
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.medium) {
                Image(systemName: isMarked ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(isMarked ? tint : Color.secondary)
                    .accessibilityHidden(true)
                Text(question.text)
                    .foregroundStyle(.primary)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(question.text))
        .accessibilityAddTraits(isMarked ? .isSelected : [])
        .accessibilityHint(Text("Marks this privately, on this device only"))
    }

    private func rowLabel(_ title: LocalizedStringResource, detail: LocalizedStringResource, symbol: String) -> some View {
        HStack(spacing: AndemosSpacing.medium) {
            Image(systemName: symbol)
                .foregroundStyle(tint)
                .frame(width: 32, height: 32)
                .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.andemos(.body).weight(.medium)).foregroundStyle(.primary)
                Text(detail).font(.andemos(.footnote)).foregroundStyle(.secondary)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    // MARK: Actions

    private func clear() {
        store.clearAfterConfession()
        andemosAnimated(reduceMotion: reduceMotion) {
            record = store.load()
        }
        clearings += 1
    }
}
