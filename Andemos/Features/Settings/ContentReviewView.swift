//
//  ContentReviewView.swift
//  Andemos
//
//  Settings › Review the teaching: for the priest or theologian reviewing
//  Andemos's study content. Each area gets a verdict and notes; the record is
//  exported to Andemos's team, who apply it in the content (ContentReview.swift).
//

import SwiftUI

struct ContentReviewView: View {
    @AppStorage(PersonalData.Key.reviewerName) private var reviewerName = ""
    @AppStorage(PersonalData.Key.reviewerCredentials) private var credentials = ""
    @State private var revision = 0
    @State private var reviewing: ReviewArea?
    @State private var isConfirmingDelete = false

    var body: some View {
        let _ = revision
        AndemosList {
            Section {
                TextField("Your name", text: $reviewerName)
                    .textContentType(.name)
                // Short enough to show in full: a placeholder never wraps.
                TextField("Office or credentials", text: $credentials, axis: .vertical)
            } header: {
                Text("Reviewer")
            } footer: {
                // The areas stay dimmed until a name is entered; say so.
                Text("Add your name to begin.")
            }

            Section("Areas") {
                ForEach(ReviewArea.allCases) { area in
                    Button {
                        reviewing = area
                    } label: {
                        HStack(alignment: .top, spacing: AndemosSpacing.medium) {
                            let latest = ContentReviewRecords.latest(for: area)
                            Image(systemName: symbol(for: latest?.verdict))
                                .foregroundStyle(color(for: latest?.verdict))
                                .frame(width: 24)
                                .accessibilityHidden(true)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(area.title).foregroundStyle(.primary)
                                Text(latest.map { "\($0.verdict.title) · \($0.date.formatted(date: .abbreviated, time: .omitted))" } ?? String(localized: "Not reviewed yet"))
                                    .font(.andemos(.caption))
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                    .disabled(reviewerName.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }

            Section {
                ShareLink(
                    item: ContentReviewRecords.export(),
                    subject: Text("Andemos theological review"),
                    preview: SharePreview("Andemos theological review")
                ) {
                    Label("Send the review to Andemos’s team", systemImage: "square.and.arrow.up")
                }
                .disabled(ContentReviewRecords.all().isEmpty)

                Button("Clear this review", systemImage: "trash", role: .destructive) {
                    isConfirmingDelete = true
                }
                .disabled(ContentReviewRecords.all().isEmpty)
            } footer: {
                Text("\(ContentReviewRecords.all().count) verdicts recorded on this device.")
            }
        }
        .andemosListBackground()
        .navigationTitle("Review the teaching")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About the review", title: "How the review works") {
                    AndemosInfoSection("Steps", symbol: "list.number") {
                        AndemosInfoList(
                            "Add your name, and your office or credentials.",
                            "Read each area in the app.",
                            "Record your verdict for it.",
                            "Send the review to Andemos’s team."
                        )
                    }
                    AndemosInfoSection("What happens next", symbol: "arrow.triangle.2.circlepath",
                        "Andemos’s team applies your review. Nothing changes in the app on this device alone.")
                }
            }
        }
        .sheet(item: $reviewing, onDismiss: { revision += 1 }) { area in
            ReviewVerdictSheet(area: area, reviewerName: reviewerName, credentials: credentials)
                .andemosDisplayPreferences()
        }
        .confirmationDialog("Clear every verdict?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("Clear the review", role: .destructive) {
                ContentReviewRecords.deleteAll()
                revision += 1
            }
        } message: {
            Text("Send it to Andemos’s team first if you need it.")
        }
    }

    private func symbol(for verdict: ReviewRecord.Verdict?) -> String {
        switch verdict {
        case .approved: "checkmark.seal.fill"
        case .changesRequested: "pencil.circle.fill"
        case nil: "circle.dashed"
        }
    }

    private func color(for verdict: ReviewRecord.Verdict?) -> Color {
        switch verdict {
        case .approved: AndemosColors.success
        case .changesRequested: AndemosColors.warning
        case nil: .secondary
        }
    }
}

private struct ReviewVerdictSheet: View {
    let area: ReviewArea
    let reviewerName: String
    let credentials: String

    @Environment(\.dismiss) private var dismiss
    @State private var verdict: ReviewRecord.Verdict = .approved
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            AndemosForm {
                Section {
                    Text(area.title).font(.andemos(.headline))
                }
                Section("Verdict") {
                    Picker("Verdict", selection: $verdict) {
                        ForEach(ReviewRecord.Verdict.allCases, id: \.self) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                }
                Section {
                    TextField(verdict == .approved ? "Notes (optional)" : "What should change, and where", text: $notes, axis: .vertical)
                        .lineLimit(3...10)
                } header: {
                    Text("Notes")
                }
            }
            .andemosListBackground()
            .navigationTitle("Review")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Record") {
                        ContentReviewRecords.record(ReviewRecord(
                            area: area, reviewerName: reviewerName, credentials: credentials,
                            verdict: verdict, notes: notes, date: Date()
                        ))
                        dismiss()
                    }
                    .disabled(verdict == .changesRequested && notes.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
