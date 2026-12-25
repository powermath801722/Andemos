//
//  RememberedFeastViews.swift
//  Andemos
//
//  Remembering someone's feast day: the button on a saint's or a feast's
//  page, the sheet that names the person and, if asked, sets a quiet yearly
//  reminder, and the rows the Calendar shows for them.
//

import ContactsUI
import SwiftUI

/// Apple's contact picker, for filling in whose feast day it is. The picker
/// runs outside the app and hands back only the one name chosen, so Andemos
/// never asks to see Contacts. It must be presented modally from UIKit (it
/// shows blank inside a SwiftUI sheet), so this invisible host presents it.
private struct ContactNamePicker: UIViewControllerRepresentable {
    @Binding var isPresented: Bool
    let onPick: (String) -> Void

    func makeCoordinator() -> Coordinator { Coordinator(parent: self) }

    func makeUIViewController(context: Context) -> UIViewController { UIViewController() }

    func updateUIViewController(_ host: UIViewController, context: Context) {
        context.coordinator.parent = self
        guard isPresented, host.presentedViewController == nil else { return }
        let picker = CNContactPickerViewController()
        picker.delegate = context.coordinator
        picker.displayedPropertyKeys = [CNContactGivenNameKey, CNContactFamilyNameKey]
        DispatchQueue.main.async { host.present(picker, animated: true) }
    }

    final class Coordinator: NSObject, CNContactPickerDelegate {
        var parent: ContactNamePicker
        init(parent: ContactNamePicker) { self.parent = parent }

        func contactPicker(_ picker: CNContactPickerViewController, didSelect contact: CNContact) {
            let name = CNContactFormatter.string(from: contact, style: .fullName)
                ?? [contact.givenName, contact.familyName].filter { !$0.isEmpty }.joined(separator: " ")
            if !name.isEmpty { parent.onPick(name) }
            parent.isPresented = false
        }

        func contactPickerDidCancel(_ picker: CNContactPickerViewController) {
            parent.isPresented = false
        }
    }
}

/// "Remember someone’s feast day", for a saint or feast on a fixed date.
struct RememberFeastButton: View {
    let feastTitle: String
    let celebrationID: String?
    /// The dates it is kept on; more than one when countries differ.
    let dates: [MonthDay]
    var tint: Color = AndemosColors.accent

    @State private var isAdding = false

    var body: some View {
        if let first = dates.first {
            Button {
                isAdding = true
            } label: {
                Label("Remember someone’s feast day", systemImage: "person.crop.circle.badge.plus")
                    .font(.andemos(.body).weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, AndemosSpacing.small)
            }
            .buttonStyle(.bordered)
            .tint(tint)
            .sheet(isPresented: $isAdding) {
                RememberFeastSheet(
                    feast: RememberedFeast(person: "", feastTitle: feastTitle, month: first.month, day: first.day, celebrationID: celebrationID),
                    dates: dates,
                    isNew: true
                )
                .andemosDisplayPreferences()
            }
        }
    }
}

/// Add or edit one remembered feast day.
struct RememberFeastSheet: View {
    let original: RememberedFeast
    var dates: [MonthDay] = []
    var isNew = false

    @Environment(\.dismiss) private var dismiss
    @State private var person: String
    @State private var date: MonthDay
    @State private var reminds: Bool
    @State private var time: Date
    @State private var isChoosingContact = false

    init(feast: RememberedFeast, dates: [MonthDay] = [], isNew: Bool = false) {
        original = feast
        self.dates = dates
        self.isNew = isNew
        _person = State(initialValue: feast.person)
        _date = State(initialValue: feast.monthDay)
        _reminds = State(initialValue: feast.reminderMinutes != nil)
        let minutes = feast.reminderMinutes ?? RememberedFeasts.suggestedReminderMinutes
        _time = State(initialValue: Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: Date()) ?? Date())
    }

    private var trimmedName: String { person.trimmingCharacters(in: .whitespacesAndNewlines) }

    var body: some View {
        NavigationStack {
            AndemosForm {
                Section {
                    HStack {
                        TextField("Name", text: $person)
                            .textContentType(.name)
                            .textInputAutocapitalization(.words)
                        Button {
                            isChoosingContact = true
                        } label: {
                            Image(systemName: "person.crop.circle")
                                .font(.title3)
                        }
                        .buttonStyle(.borderless)
                        .tint(AndemosColors.accent)
                        .accessibilityLabel("Choose from Contacts")
                        .accessibilityIdentifier("rememberFeast.contacts")
                    }
                    .background {
                        ContactNamePicker(isPresented: $isChoosingContact) { name in
                            person = name
                        }
                    }
                } header: {
                    Text("Whose feast day?")
                }

                Section {
                    Text(original.feastTitle)
                        .fixedSize(horizontal: false, vertical: true)
                    if dates.count > 1 {
                        Picker("Date", selection: $date) {
                            ForEach(dates, id: \.self) { Text($0.title).tag($0) }
                        }
                        .pickerStyle(.menu)
                    } else {
                        LabeledContent("Date", value: date.title)
                    }
                } header: {
                    Text("Feast")
                }

                Section {
                    Toggle("Remind me each year", isOn: $reminds.animation())
                        .tint(AndemosColors.accent)
                    if reminds {
                        DatePicker("Time", selection: $time, displayedComponents: .hourAndMinute)
                    }
                } footer: {
                    if reminds {
                        Text("Arrives quietly in Notification Center on the day.")
                    }
                }

                if !isNew {
                    Section {
                        Button("Delete", role: .destructive) {
                            RememberedFeasts.shared.delete(original.id)
                            dismiss()
                        }
                    }
                }
            }
            .andemosListBackground()
            .navigationTitle(isNew ? "Remember a feast day" : "Feast day")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isNew ? "Add" : "Done") { save() }
                        .disabled(trimmedName.isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func save() {
        var feast = original
        feast.person = trimmedName
        feast.month = date.month
        feast.day = date.day
        if reminds {
            let parts = Calendar.current.dateComponents([.hour, .minute], from: time)
            feast.reminderMinutes = (parts.hour ?? 0) * 60 + (parts.minute ?? 0)
        } else {
            feast.reminderMinutes = nil
        }
        RememberedFeasts.shared.save(feast)
        dismiss()
    }
}

/// One remembered feast day: "Maria’s feast day", the saint, and the reminder.
struct RememberedFeastRow: View {
    let feast: RememberedFeast
    /// Shows the date, for the list of every remembered feast.
    var showsDate = false

    var body: some View {
        HStack(alignment: .top, spacing: AndemosSpacing.medium) {
            Image(systemName: "heart.circle.fill")
                .font(.andemos(.title3))
                .foregroundStyle(AndemosColors.brass)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(feast.title)
                    .font(.andemos(.subheadline).weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Text(showsDate ? "\(feast.monthDay.title) · \(feast.feastTitle)" : feast.feastTitle)
                    .font(.andemos(.footnote))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                if let minutes = feast.reminderMinutes {
                    Label("Reminder at \(Self.clock(minutes))", systemImage: "bell")
                        .font(.andemos(.caption).weight(.semibold))
                        .foregroundStyle(AndemosColors.brass)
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
        .overlay {
            RoundedRectangle(cornerRadius: AndemosRadius.medium).strokeBorder(AndemosColors.hairline, lineWidth: 1)
        }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Edits this feast day")
    }

    static func clock(_ minutes: Int) -> String {
        let date = Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: Date()) ?? Date()
        return date.formatted(date: .omitted, time: .shortened)
    }
}
