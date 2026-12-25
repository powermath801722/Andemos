//
//  GiftRecordsView.swift
//  Andemos
//
//  A private record of gifts made elsewhere — the parish envelope, a
//  charity's own site — so receipts are easy to match at tax time. Kept on
//  this device, exportable as CSV, deletable at any time. Never a total
//  shown to anyone else, never a badge.
//

import CoreTransferable
import SwiftUI
import UniformTypeIdentifiers

/// The record as a CSV file for Share.
struct GiftRecordExport: Transferable {
    let csv: String

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .commaSeparatedText) { export in
            Data(export.csv.utf8)
        }
        .suggestedFileName("Andemos gifts.csv")
    }
}

struct GiftRecordsView: View {
    @State private var records = GivingStore.records()
    @State private var editing: GiftRecord?
    @State private var isAdding = false
    @State private var isConfirmingDeleteAll = false

    private var thisYear: Int { Calendar.liturgical.component(.year, from: Date()) }

    /// This year's gifts, by currency, so mixed currencies never add up wrongly.
    private var yearTotals: [(currency: String, cents: Int64)] {
        let year = records.filter { Calendar.liturgical.component(.year, from: $0.date) == thisYear }
        return Dictionary(grouping: year, by: \.currencyCode)
            .map { ($0.key, $0.value.reduce(0) { $0 + $1.amountCents }) }
            .sorted { $0.0 < $1.0 }
    }

    var body: some View {
        AndemosList {
            if records.isEmpty {
                ContentUnavailableView {
                    Label("No gifts written down", systemImage: "doc.text")
                } description: {
                    Text("Note a gift made at Mass or on a charity’s own site, so the receipts are easy to match later.")
                } actions: {
                    Button("Add a gift") { isAdding = true }
                        .buttonStyle(.borderedProminent)
                        .tint(AndemosColors.accent)
                }
                .listRowBackground(Color.clear)
            } else {
                Section {
                    ForEach(yearTotals, id: \.currency) { total in
                        LabeledContent("Written down in \(String(thisYear))", value: MoneyFormatter.string(cents: total.cents, currencyCode: total.currency))
                    }
                } footer: {
                    Text("Only you can see this.")
                }

                Section {
                    ForEach(records) { record in
                        Button { editing = record } label: { row(record) }
                            .buttonStyle(.plain)
                            .accessibilityHint("Edits this gift")
                    }
                    .onDelete { offsets in records.remove(atOffsets: offsets) }

                    Button {
                        isAdding = true
                    } label: {
                        Label("Add a gift", systemImage: "plus.circle.fill").font(.andemos(.body).weight(.semibold))
                    }
                    .accessibilityIdentifier("giving.addGift")
                } footer: {
                    Text("Swipe a gift to delete it.")
                }

                Section {
                    ShareLink(
                        item: GiftRecordExport(csv: GiftRecordCSV.csv(records)),
                        preview: SharePreview("Andemos gifts.csv", image: Image(systemName: "tablecells"))
                    ) {
                        Label("Export as CSV", systemImage: "square.and.arrow.up")
                    }
                    Button("Delete all gifts", role: .destructive) { isConfirmingDeleteAll = true }
                } footer: {
                    Text("Kept on this device and in your own device backup; Andemos never receives it. The export opens in Numbers or any spreadsheet. Your official receipts come from the parish or charity.")
                }
            }
        }
        .andemosListBackground()
        .navigationTitle("Gifts made elsewhere")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog("Delete every gift you wrote down?", isPresented: $isConfirmingDeleteAll, titleVisibility: .visible) {
            Button("Delete all gifts", role: .destructive) { records = [] }
        } message: {
            Text("This can’t be undone. Export first if you need a copy.")
        }
        .sheet(isPresented: $isAdding) {
            GiftRecordEditor(record: nil) { new in
                records.append(new)
                records.sort { $0.date > $1.date }
            }
                .andemosDisplayPreferences()
        }
        .sheet(item: $editing) { record in
            GiftRecordEditor(record: record) { updated in
                if let index = records.firstIndex(where: { $0.id == updated.id }) { records[index] = updated }
                records.sort { $0.date > $1.date }
            }
            .andemosDisplayPreferences()
        }
        .onChange(of: records) { _, new in GivingStore.save(new) }
    }

    private func row(_ record: GiftRecord) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: AndemosSpacing.medium) {
            VStack(alignment: .leading, spacing: 2) {
                Text(record.recipient).foregroundStyle(.primary).multilineTextAlignment(.leading)
                Text(record.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.andemos(.footnote))
                    .foregroundStyle(.secondary)
                if record.hasReceipt {
                    Label("Receipt received", systemImage: "checkmark.seal")
                        .font(.andemos(.caption))
                        .foregroundStyle(AndemosColors.success)
                }
            }
            Spacer(minLength: 0)
            Text(MoneyFormatter.string(cents: record.amountCents, currencyCode: record.currencyCode))
                .monospacedDigit()
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Add or edit one gift.
private struct GiftRecordEditor: View {
    let original: GiftRecord?
    let onSave: (GiftRecord) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var record: GiftRecord
    @State private var amount: Decimal

    init(record: GiftRecord?, onSave: @escaping (GiftRecord) -> Void) {
        original = record
        self.onSave = onSave
        let start = record ?? GiftRecord(date: Date(), recipient: "", amountCents: 0)
        _record = State(initialValue: start)
        _amount = State(initialValue: Decimal(start.amountCents) / 100)
    }

    private var canSave: Bool {
        !record.recipient.trimmingCharacters(in: .whitespaces).isEmpty && amount > 0
    }

    /// Places from the plan, offered as quick choices.
    private var suggestions: [String] {
        GivingStore.plan().destinationIDs.map(GivingDestinations.title(for:))
    }

    var body: some View {
        NavigationStack {
            AndemosForm {
                Section {
                    TextField("Given to", text: $record.recipient)
                    if record.recipient.isEmpty, !suggestions.isEmpty {
                        ForEach(suggestions, id: \.self) { suggestion in
                            Button(suggestion) { record.recipient = suggestion }
                        }
                    }
                    DatePicker("Date", selection: $record.date, displayedComponents: .date)
                    LabeledContent("Amount") {
                        TextField("Amount", value: $amount, format: .currency(code: record.currencyCode))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    Toggle("Receipt received", isOn: $record.hasReceipt)
                        .tint(AndemosColors.accent)
                    TextField("Note, e.g. check number", text: $record.note, axis: .vertical)
                        .lineLimit(1...3)
                }
            }
            .andemosListBackground()
            .navigationTitle(original == nil ? "Add a gift" : "Edit gift")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        var scaled = amount * 100
                        var rounded = Decimal()
                        NSDecimalRound(&rounded, &scaled, 0, .plain)
                        record.amountCents = NSDecimalNumber(decimal: rounded).int64Value
                        record.recipient = record.recipient.trimmingCharacters(in: .whitespacesAndNewlines)
                        onSave(record)
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }
}

#Preview("Gifts made elsewhere") {
    NavigationStack { GiftRecordsView() }
}
