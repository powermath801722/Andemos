//
//  LanguageSettingsView.swift
//  Andemos
//
//  Choose the language Andemos speaks, independent of the device's language.
//
//  iOS reads an app's language once, at launch, from its `AppleLanguages`
//  preference, so a choice here takes effect the next time Andemos opens. The
//  same choice is available in iOS Settings › Apps › Andemos › Language, which
//  this pane also opens.
//

import SwiftUI
import UIKit

struct LanguageSettingsView: View {
    @State private var chosen: String? = LanguagePreference.chosen
    @Environment(\.openURL) private var openURL

    var body: some View {
        AndemosList {
            Section {
                languageRow(nil, title: "Same as my device", detail: LanguagePreference.deviceLanguageName)
                ForEach(LanguagePreference.available, id: \.self) { code in
                    languageRow(code, title: LanguagePreference.nativeName(of: code),
                                detail: LanguagePreference.displayName(of: code))
                }
            } footer: {
                Text("Takes effect the next time Andemos opens.")
            }

            if chosen != LanguagePreference.chosenAtLaunch {
                Section {
                    Label("Close and reopen Andemos to finish changing the language.", systemImage: "arrow.clockwise")
                        .foregroundStyle(AndemosColors.accent)
                }
            }

            Section {
                Button("Open Andemos in iOS Settings", systemImage: "gearshape") {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            } footer: {
                Text("iOS Settings offers the same choice under Apps › Andemos › Language.")
            }
        }
        .andemosListBackground()
        .navigationTitle("Language")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                AndemosInfoButton("About languages", title: "About languages") {
                    AndemosInfoSection("Changing the language", symbol: "globe",
                        "Andemos switches to the language you choose the next time it opens.",
                        "iOS Settings offers the same choice under Apps › Andemos › Language.")
                    AndemosInfoSection("What stays in English", symbol: "text.book.closed",
                        "Saints’ stories, prayers, and study notes are written in English. They appear in English until they are translated and reviewed.")
                }
            }
        }
    }

    private func languageRow(_ code: String?, title: String, detail: String) -> some View {
        Button {
            chosen = code
            LanguagePreference.choose(code)
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: title).foregroundStyle(.primary)
                    Text(verbatim: detail).font(.andemos(.caption)).foregroundStyle(.secondary)
                }
                Spacer()
                if chosen == code {
                    Image(systemName: "checkmark")
                        .fontWeight(.semibold)
                        .foregroundStyle(AndemosColors.accent)
                }
            }
        }
        .accessibilityAddTraits(chosen == code ? .isSelected : [])
    }
}

/// The reader's language choice for Andemos alone.
nonisolated enum LanguagePreference {
    private static let key = "AppleLanguages"
    private static let chosenKey = "language.chosen"

    /// Every language Andemos ships, in the order of the String Catalog.
    static var available: [String] {
        Bundle.main.localizations.filter { $0 != "Base" }.sorted { nativeName(of: $0) < nativeName(of: $1) }
    }

    /// The language chosen in Andemos, or nil to follow the device.
    static var chosen: String? { UserDefaults.standard.string(forKey: chosenKey) }

    /// The choice this launch read, which iOS applies until Andemos reopens.
    static let chosenAtLaunch: String? = UserDefaults.standard.string(forKey: chosenKey)

    static func choose(_ code: String?) {
        if let code {
            UserDefaults.standard.set([code], forKey: key)
            UserDefaults.standard.set(code, forKey: chosenKey)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
            UserDefaults.standard.removeObject(forKey: chosenKey)
        }
    }

    /// "Español" for es — each language named in itself.
    static func nativeName(of code: String) -> String {
        Locale(identifier: code).localizedString(forIdentifier: code)?.localizedCapitalized ?? code
    }

    /// "Spanish" for es, in the language Andemos is running in now.
    static func displayName(of code: String) -> String {
        Locale.current.localizedString(forIdentifier: code) ?? code
    }

    static var deviceLanguageName: String {
        let code = Locale.preferredLanguages.first ?? "en"
        return Locale.current.localizedString(forIdentifier: code) ?? code
    }
}
