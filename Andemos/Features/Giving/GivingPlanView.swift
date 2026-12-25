//
//  GivingPlanView.swift
//  Andemos
//
//  A private giving plan: how much, where, quiet reminders, and Lent.
//  Stored on this device only; nothing here moves money (Charter, "Money").
//

import SwiftUI

/// Binds a whole number of cents to a decimal amount for a currency field.
private func decimalBinding(_ cents: Binding<Int64>, fractionDigits: Int) -> Binding<Decimal> {
    var divisor: Decimal = 1
    for _ in 0..<fractionDigits { divisor *= 10 }
    return Binding(
        get: { Decimal(cents.wrappedValue) / divisor },
        set: { value in
            var scaled = max(0, value) * divisor
            var rounded = Decimal()
            NSDecimalRound(&rounded, &scaled, 0, .plain)
            cents.wrappedValue = NSDecimalNumber(decimal: rounded).int64Value
        }
    )
}

struct GivingPlanView: View {
    @State private var plan = GivingStore.plan()
    @State private var reminders = GivingStore.reminders()
    @State private var editingReminder: GivingReminder?
    @State private var isAddingReminder = false
    @State private var isDenied = false
    @State private var isConfirmingDelete = false

    private var digits: Int { MoneyFormatter.fractionDigits(for: plan.currencyCode) }

    private func money(_ cents: Int64) -> String {
        MoneyFormatter.string(cents: cents, currencyCode: plan.currencyCode)
    }

    var body: some View {
        AndemosForm {
            amountSection
            destinationsSection
            remindersSection
            lentSection

            Section {
                Button("Clear my plan", role: .destructive) { isConfirmingDelete = true }
            } footer: {
                Text("Your plan is kept on this device and in your own device backup. Andemos never receives it.")
            }
        }
        .andemosListBackground()
        .navigationTitle("Your giving plan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About the giving plan", title: "About the giving plan") {
                    AndemosInfoSection("Yours alone", symbol: "lock",
                        "The plan, your income, and your reminders are kept on this device and in your own device backup. Andemos never receives them.")
                    AndemosInfoSection("A share or an amount", symbol: "percent",
                        "Some families give a share of income, as with a tithe; others a set amount. Choose what you can give with a glad heart.")
                    AndemosInfoSection("Collections", symbol: "basket",
                        "The dates are the U.S. bishops’ national dates. Some dioceses move a collection, so check your bulletin.")
                    AndemosInfoWhy(.charityIsNotACompetition, "Your plan is between you and God. Andemos shows no totals to anyone, and never ranks or rewards giving.")
                }
            }
        }
        .confirmationDialog("Clear your giving plan?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
            Button("Clear plan and reminders", role: .destructive) {
                plan = .empty
                reminders = []
            }
        } message: {
            Text("Your record of gifts is kept.")
        }
        .sheet(isPresented: $isAddingReminder) {
            GivingReminderEditor(reminder: nil) { reminders.append($0) }
                .andemosDisplayPreferences()
        }
        .sheet(item: $editingReminder) { reminder in
            GivingReminderEditor(reminder: reminder) { updated in
                if let index = reminders.firstIndex(where: { $0.id == updated.id }) { reminders[index] = updated }
            } onDelete: {
                reminders.removeAll { $0.id == reminder.id }
            }
            .andemosDisplayPreferences()
        }
        .onChange(of: plan) { _, new in GivingStore.save(new) }
        .onChange(of: reminders) { _, new in
            GivingStore.save(new)
            Task { isDenied = !(await GivingStore.reschedule()) }
        }
    }

    // MARK: How much

    private var amountSection: some View {
        Section {
            Picker("Plan by", selection: $plan.basis) {
                Text("Share of income").tag(GivingPlan.Basis.percent)
                Text("Set amount").tag(GivingPlan.Basis.amount)
            }
            .pickerStyle(.segmented)

            Picker("Every", selection: $plan.period) {
                ForEach(GivingPlan.Period.allCases) { Text($0.title).tag($0) }
            }

            switch plan.basis {
            case .percent:
                Stepper(value: $plan.percentBasisPoints, in: 0...10_000, step: 50) {
                    LabeledContent("Share", value: (Double(plan.percentBasisPoints) / 10_000).formatted(.percent.precision(.fractionLength(0...1))))
                }
                LabeledContent("Income") {
                    TextField("Income", value: decimalBinding($plan.incomeCents, fractionDigits: digits), format: .currency(code: plan.currencyCode))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
            case .amount:
                LabeledContent("Amount") {
                    TextField("Amount", value: decimalBinding($plan.amountCents, fractionDigits: digits), format: .currency(code: plan.currencyCode))
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                }
            }

            if plan.amountPerPeriodCents > 0 {
                LabeledContent("Each time", value: money(plan.amountPerPeriodCents))
                    .fontWeight(.semibold)
                LabeledContent("In a year", value: money(plan.annualCents))
            }
        } header: {
            Text("How much")
        } footer: {
            Text("Give what you can with a glad heart. The widow’s two coins were more than all the rest (Mark 12:43).")
        }
    }

    // MARK: Where

    private var destinationsSection: some View {
        let split = Dictionary(uniqueKeysWithValues: plan.split().map { ($0.destinationID, $0.cents) })
        return Section {
            destinationGroup(GivingDestinations.allIDs.filter { !GivingDestinations.charities.map(\.id).contains($0) }, split: split)
            DisclosureGroup("Catholic charities") {
                destinationGroup(GivingDestinations.charities.map(\.id), split: split)
            }
        } header: {
            Text("Where")
        } footer: {
            Text("Shared evenly among the places you choose. Charities are listed so you can find them; Andemos has no partnership with them.")
        }
    }

    private func destinationGroup(_ ids: [String], split: [String: Int64]) -> some View {
        ForEach(ids, id: \.self) { id in
            let isOn = plan.destinationIDs.contains(id)
            Button {
                if isOn { plan.destinationIDs.removeAll { $0 == id } } else { plan.destinationIDs.append(id) }
            } label: {
                HStack(spacing: AndemosSpacing.medium) {
                    Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(isOn ? AndemosColors.accent : .secondary)
                        .accessibilityHidden(true)
                    Label(GivingDestinations.title(for: id), systemImage: GivingDestinations.symbol(for: id))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    if isOn, let cents = split[id], cents > 0 {
                        Text(money(cents))
                            .font(.andemos(.subheadline))
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(isOn ? .isSelected : [])
        }
    }

    // MARK: Reminders

    private var remindersSection: some View {
        Section {
            ForEach($reminders) { $reminder in
                HStack {
                    Button {
                        editingReminder = reminder
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(reminder.title).foregroundStyle(reminder.isOn ? Color.primary : Color.secondary)
                            Text(Self.describe(reminder)).font(.andemos(.footnote)).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint("Edits this reminder")
                    Toggle("Remind me", isOn: $reminder.isOn).labelsHidden().tint(AndemosColors.accent)
                }
            }
            .onDelete { reminders.remove(atOffsets: $0) }

            Button {
                isAddingReminder = true
            } label: {
                Label("New reminder", systemImage: "plus.circle.fill").font(.andemos(.body).weight(.semibold))
            }
            .accessibilityIdentifier("giving.addReminder")

            if isDenied {
                Label("Notifications are off for Andemos. Turn them on in the Settings app.", systemImage: "bell.slash")
                    .font(.andemos(.footnote))
                    .foregroundStyle(AndemosColors.warning)
            }
        } header: {
            Text("Reminders")
        } footer: {
            Text("Quiet, in Notification Center, at the times you choose — never a sound.")
        }
    }

    static func describe(_ reminder: GivingReminder) -> String {
        let date = Calendar.current.date(bySettingHour: reminder.minutes / 60, minute: reminder.minutes % 60, second: 0, of: Date()) ?? Date()
        let time = date.formatted(date: .omitted, time: .shortened)
        switch reminder.repeats {
        case .monthly:
            return String(localized: "Monthly on day \(reminder.dayOfMonth) · \(time)")
        case .weekly:
            let symbols = Calendar.current.shortWeekdaySymbols
            let days = reminder.weekdays.sorted().map { symbols[$0 - 1] }.joined(separator: ", ")
            return "\(days) · \(time)"
        }
    }

    // MARK: Lent

    private var lentSection: some View {
        let year = nextLentYear
        let days = LentenAlms.days(in: year)
        return Section {
            LabeledContent("Each day") {
                TextField("Each day", value: decimalBinding($plan.lentenDailyCents, fractionDigits: digits), format: .currency(code: plan.currencyCode))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
            if plan.lentenDailyCents > 0 {
                LabeledContent("For the forty days", value: money(plan.lentenTotalCents))
                    .fontWeight(.semibold)
            }
            if let first = days.first, let last = days.last {
                LabeledContent("Lent \(String(year))", value: "\(first.formatted(.dateTime.month(.abbreviated).day())) – \(last.formatted(.dateTime.month(.abbreviated).day()))")
            }
            Link(destination: LentenAlms.riceBowl.url) {
                Label("CRS Rice Bowl", systemImage: "arrow.up.right.square")
            }
            .tint(AndemosColors.accent)
        } header: {
            Text("Lenten almsgiving")
        } footer: {
            Text("Set aside a little each day, as with a CRS Rice Bowl, and give it at Easter. Prayer, fasting, and almsgiving go together.")
        }
    }

    /// The year of the next Lent not yet over.
    private var nextLentYear: Int {
        let calendar = Calendar.liturgical
        let year = calendar.component(.year, from: AndemosClock.now)
        if let last = LentenAlms.days(in: year).last, calendar.startOfDay(for: AndemosClock.now) <= last { return year }
        return year + 1
    }
}

/// Add or edit one giving reminder.
private struct GivingReminderEditor: View {
    let original: GivingReminder?
    let onSave: (GivingReminder) -> Void
    var onDelete: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @State private var note: String
    @State private var time: Date
    @State private var repeats: GivingReminder.Repeat
    @State private var weekdays: Set<Int>
    @State private var dayOfMonth: Int

    init(reminder: GivingReminder?, onSave: @escaping (GivingReminder) -> Void, onDelete: (() -> Void)? = nil) {
        original = reminder
        self.onSave = onSave
        self.onDelete = onDelete
        _note = State(initialValue: reminder?.note ?? "")
        let calendar = Calendar.current
        let start: Date
        if let reminder {
            start = calendar.date(bySettingHour: reminder.minutes / 60, minute: reminder.minutes % 60, second: 0, of: Date()) ?? Date()
        } else {
            // The next whole hour, as in Reminders.
            let thisHour = calendar.date(from: calendar.dateComponents([.year, .month, .day, .hour], from: Date())) ?? Date()
            start = calendar.date(byAdding: .hour, value: 1, to: thisHour) ?? Date()
        }
        _time = State(initialValue: start)
        _repeats = State(initialValue: reminder?.repeats ?? .weekly)
        _weekdays = State(initialValue: reminder?.weekdays ?? [Calendar.current.component(.weekday, from: Date())])
        _dayOfMonth = State(initialValue: reminder?.dayOfMonth ?? 1)
    }

    private var canSave: Bool { repeats == .monthly || !weekdays.isEmpty }

    var body: some View {
        NavigationStack {
            AndemosForm {
                Section {
                    TextField("What to remember, e.g. Parish envelope", text: $note, axis: .vertical)
                        .lineLimit(1...3)
                }
                Section {
                    DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                    Picker("Repeat", selection: $repeats) {
                        Text("Weekly").tag(GivingReminder.Repeat.weekly)
                        Text("Monthly").tag(GivingReminder.Repeat.monthly)
                    }
                    .pickerStyle(.segmented)
                    switch repeats {
                    case .weekly:
                        HStack(spacing: AndemosSpacing.xSmall) {
                            ForEach(1...7, id: \.self) { weekday in
                                let isOn = weekdays.contains(weekday)
                                Button {
                                    if isOn { weekdays.remove(weekday) } else { weekdays.insert(weekday) }
                                } label: {
                                    Text(Calendar.current.veryShortWeekdaySymbols[weekday - 1])
                                        .font(.andemos(.subheadline).weight(.semibold))
                                        .frame(maxWidth: .infinity, minHeight: 36)
                                        .background(isOn ? AndemosColors.accent : AndemosColors.accent.opacity(0.1), in: Circle())
                                        .foregroundStyle(isOn ? AndemosColors.onAccent : AndemosColors.accent)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel(Calendar.current.weekdaySymbols[weekday - 1])
                                .accessibilityAddTraits(isOn ? .isSelected : [])
                            }
                        }
                    case .monthly:
                        Stepper(value: $dayOfMonth, in: 1...28) {
                            LabeledContent("Day of the month", value: "\(dayOfMonth)")
                        }
                    }
                } footer: {
                    if repeats == .monthly {
                        Text("Days 1 to 28, so it comes every month.")
                    }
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
            .navigationTitle(original == nil ? "New reminder" : "Edit reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
                        var reminder = original ?? GivingReminder(minutes: 0)
                        reminder.note = note.trimmingCharacters(in: .whitespacesAndNewlines)
                        reminder.minutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
                        reminder.repeats = repeats
                        reminder.weekdays = weekdays
                        reminder.dayOfMonth = dayOfMonth
                        onSave(reminder)
                        dismiss()
                    }
                    .disabled(!canSave)
                }
            }
        }
    }
}

#Preview("Giving plan") {
    NavigationStack { GivingPlanView() }
}
