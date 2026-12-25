//
//  SeasonalAppIcon.swift
//  Andemos
//
//  Keeps the Home Screen icon in today's liturgical color, so it matches the
//  app's theme: violet in Advent and Lent, white through Christmas Time and
//  Easter Time, red on Palm Sunday, Good Friday, and Pentecost, rose on Gaudete
//  and Laetare, and the primary green icon through Ordinary Time.
//
//  The icon always follows *today* — never the prototype's season preview — and
//  iOS confirms each change with a short system notice, so readers can turn
//  this off in Settings › Liturgical calendar.
//

import Foundation
import OSLog
import UIKit

nonisolated enum SeasonalAppIcon {
    /// The alternate icon set for a color, or nil for the primary (green) icon.
    /// Gold is drawn as white and black as violet, the colors they stand in for.
    static func iconName(for color: LiturgicalColor) -> String? {
        switch color {
        case .green: nil
        case .violet, .black: "AppIcon-Violet"
        case .white, .gold: "AppIcon-White"
        case .red: "AppIcon-Red"
        case .rose: "AppIcon-Rose"
        }
    }

    /// Every alternate icon set the app ships in its asset catalog.
    static let alternateNames: Set<String> = ["AppIcon-Violet", "AppIcon-White", "AppIcon-Red", "AppIcon-Rose"]
}

@MainActor
enum SeasonalAppIconUpdater {
    private static let log = Logger(subsystem: "Andemos", category: "SeasonalAppIcon")

    /// Switches the Home Screen icon to match `color`, if it does not already.
    ///
    /// Does nothing in Xcode previews and unit tests, on devices without
    /// alternate icon support, or if the alternate icons were not registered in
    /// the build (see DesignProcess.md, "Seasonal Home Screen icon").
    static func apply(_ color: LiturgicalColor?) async {
        let process = ProcessInfo.processInfo.environment
        guard process["XCODE_RUNNING_FOR_PREVIEWS"] != "1",
              process["XCTestConfigurationFilePath"] == nil else { return }

        let application = UIApplication.shared
        guard application.supportsAlternateIcons else {
            log.notice("Alternate icons are not supported here")
            return
        }

        // iOS cancels the change unless the app is active ("The operation was
        // cancelled."), which is why the icon once never left green: the only
        // request came while the app was still launching.
        guard application.applicationState == .active else { return }

        let desired = color.flatMap(SeasonalAppIcon.iconName(for:))
        guard application.alternateIconName != desired else { return }
        if let desired, !registeredAlternateNames.contains(desired) {
            log.error("\(desired, privacy: .public) is not registered in Info.plist")
            return
        }

        do {
            try await application.setAlternateIconName(desired)
            log.info("Home Screen icon set to \(desired ?? "AppIcon", privacy: .public)")
        } catch {
            // Purely cosmetic: the app keeps its current icon, and the root
            // view asks again the next time the app becomes active.
            log.error("Home Screen icon change to \(desired ?? "AppIcon", privacy: .public) failed: \(error.localizedDescription, privacy: .public)")
        }
    }

    /// The alternate icons the built app actually declares.
    static var registeredAlternateNames: Set<String> {
        var names = Set<String>()
        for key in ["CFBundleIcons", "CFBundleIcons~ipad"] {
            let icons = Bundle.main.object(forInfoDictionaryKey: key) as? [String: Any]
            if let alternates = icons?["CFBundleAlternateIcons"] as? [String: Any] {
                names.formUnion(alternates.keys)
            }
        }
        return names
    }
}
