//
//  ExamenReminderViews.swift
//  Andemos
//
//  The optional reminder for the nightly Examen, set like a reminder rather
//  than an alarm: the reader picks the time — Andemos suggests none — and it
//  arrives quietly. It is the same reminder as in Prayer reminders.
//

import SwiftUI

/// A row in Practice: "Remind me" until a time is set, then the time with a
/// switch to pause it.
struct ExamenReminderRow: View {
    @State private var time: PrayerTime? = PrayerReminders.time(for: .examen)
    @State private var isEditing = false
    @State private var isDenied = false

    var body: some View {
        Group {
            if let time {
                HStack(spacing: AndemosSpacing.medium) {
                    Button {
                        isEditing = true
                    } label: {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Examen reminder")
                                .font(.andemos(.body).weight(.medium))
                                .foregroundStyle(.primary)
                            Text("\(time.repeatDescription) · \(Self.timeText(minutes: time.minutes))")
                                .font(.andemos(.footnote))
                                .foregroundStyle(.secondary)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(Text("Change the time"))

                    Toggle("Examen reminder", isOn: Binding(
                        get: { time.isOn },
                        set: { isOn in
                            PrayerReminders.setOn(isOn, for: .examen)
                            refresh()
                        }
                    ))
                    .labelsHidden()
                    .accessibilityIdentifier("examen.reminder.toggle")
                }
            } else {
                Button {
                    isEditing = true
                } label: {
                    Label("Remind me to pray the Examen", systemImage: "bell")
                }
                .accessibilityIdentifier("examen.reminder.add")
            }

            if isDenied {
                Label("Notifications are off for Andemos. Turn them on in the Settings app.", systemImage: "bell.slash")
                    .font(.andemos(.footnote))
                    .foregroundStyle(AndemosColors.warning)
            }
        }
        .sheet(isPresented: $isEditing) {
            ExamenReminderSheet(minutes: time?.minutes) { minutes in
                PrayerReminders.setTime(for: .examen, minutes: minutes)
                refresh()
            }
            .andemosDisplayPreferences()
        }
    }

    private func refresh() {
        time = PrayerReminders.time(for: .examen)
        Task { isDenied = !(await PrayerReminders.reschedule()) }
    }

    static func timeText(minutes: Int) -> String {
        let date = Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
        return date.formatted(date: .omitted, time: .shortened)
    }
}

/// Choosing the time. It starts at the present moment, not at an hour Andemos
/// picked, and the reader sets it from there.
private struct ExamenReminderSheet: View {
    let minutes: Int?
    /// The chosen time in minutes after midnight, or nil to remove it.
    let onSave: (Int?) -> Void

    @State private var date: Date
    @Environment(\.dismiss) private var dismiss

    init(minutes: Int?, onSave: @escaping (Int?) -> Void) {
        self.minutes = minutes
        self.onSave = onSave
        let start = minutes.flatMap {
            Calendar.current.date(bySettingHour: $0 / 60, minute: $0 % 60, second: 0, of: .now)
        } ?? .now
        _date = State(initialValue: start)
    }

    var body: some View {
        NavigationStack {
            AndemosForm {
                Section {
                    DatePicker("Time", selection: $date, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.wheel)
                        .frame(maxWidth: .infinity)
                } footer: {
                    Text("Choose a time that fits your day. It arrives quietly in Notification Center, never with a sound. Change its days in Prayer reminders.")
                }

                if minutes != nil {
                    Section {
                        Button("Remove reminder", role: .destructive) {
                            onSave(nil)
                            dismiss()
                        }
                    }
                }
            }
            .andemosListBackground()
            .navigationTitle("Examen reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let parts = Calendar.current.dateComponents([.hour, .minute], from: date)
                        onSave((parts.hour ?? 0) * 60 + (parts.minute ?? 0))
                        dismiss()
                    }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
