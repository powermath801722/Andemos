//
//  AppCapabilities.swift
//  Andemos
//
//  Capabilities that depend on how the app is signed.
//
//  A free personal development team can't use Sign in with Apple, Push
//  Notifications, or iCloud, so test builds installed from Xcode leave them
//  out (see Andemos/Andemos.entitlements). Andemos needs none of the others: reminders
//  are scheduled on the device, and nothing is stored in iCloud.
//

import Foundation

nonisolated enum AppCapabilities {
    /// Shows the Sign in with Apple button.
    ///
    /// Turn on when the app is signed by an Apple Developer Program team:
    /// add the Sign in with Apple capability back in Signing & Capabilities,
    /// then set this to `true`. Email accounts work either way.
    static let signInWithApple = false
}
