//
//  ContentView.swift
//  AndemosWatch Watch App
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink {
                    WatchRosaryView(mysterySet: .suggested(for: Date()))
                } label: {
                    Label {
                        VStack(alignment: .leading) {
                            Text("Pray the Rosary")
                            Text(WatchMysterySet.suggested(for: Date()).title)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: "circle.grid.cross")
                    }
                }
                NavigationLink {
                    WatchMysteryPicker()
                } label: {
                    Label("Other mysteries", systemImage: "list.bullet")
                }
                NavigationLink {
                    WatchRemindersView()
                } label: {
                    Label("Reminders", systemImage: "bell")
                }
            }
            .navigationTitle("Andemos")
        }
    }
}

private struct WatchMysteryPicker: View {
    var body: some View {
        List(WatchMysterySet.allCases) { set in
            NavigationLink(set.title) { WatchRosaryView(mysterySet: set) }
        }
        .navigationTitle("Mysteries")
    }
}

#Preview {
    ContentView()
}
