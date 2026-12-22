//
//  WatchReminders.swift
//  AndemosWatch Watch App
//
//  The Angelus at 6 AM, noon, and 6 PM, and the Examen in the evening. Every
//  reminder is off until the reader turns it on, and none ever repeats or
//  asks again when one is missed.
//

import SwiftUI
import UserNotifications

struct WatchRemindersView: View {
    @AppStorage("reminders.angelus") private var angelus = false
    @AppStorage("reminders.examen") private var examen = false
    @State private var isDenied = false

    var body: some View {
        List {
            Section {
                Toggle("The Angelus", isOn: $angelus)
                Toggle("Evening Examen", isOn: $examen)
            } footer: {
                Text(isDenied
                     ? "Notifications are off for Andemos. Turn them on in the Watch app on iPhone."
                     : "The Angelus at 6 AM, noon, and 6 PM; the Examen at 9 PM. Off unless you choose them.")
            }
        }
        .navigationTitle("Reminders")
        .onChange(of: angelus) { Task { await reschedule() } }
        .onChange(of: examen) { Task { await reschedule() } }
    }

    private func reschedule() async {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()
        guard angelus || examen else { return }
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        isDenied = !granted
        guard granted else { return }

        var times: [(id: String, hour: Int, title: String, body: String)] = []
        if angelus {
            for hour in [6, 12, 18] {
                times.append(("angelus.\(hour)", hour,
                              String(localized: "The Angelus"),
                              String(localized: "The angel of the Lord declared unto Mary…")))
            }
        }
        if examen {
            times.append(("examen", 21,
                          String(localized: "Evening Examen"),
                          String(localized: "A few quiet minutes to look back on the day with God.")))
        }
        for time in times {
            let content = UNMutableNotificationContent()
            content.title = time.title
            content.body = time.body
            content.interruptionLevel = .passive
            let trigger = UNCalendarNotificationTrigger(dateMatching: DateComponents(hour: time.hour, minute: 0), repeats: true)
            try? await center.add(UNNotificationRequest(identifier: time.id, content: content, trigger: trigger))
        }
    }
}
