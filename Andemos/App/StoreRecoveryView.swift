//
//  StoreRecoveryView.swift
//  Andemos
//
//  Shown when the store can't open — a full disk, or a damaged file —
//  instead of crashing in front of the reader.
//

import SwiftUI

struct StoreRecoveryView: View {
    let message: String
    let launcher: AndemosLauncher

    @State private var isConfirmingReset = false

    var body: some View {
        VStack(alignment: .leading, spacing: AndemosSpacing.large) {
            Spacer()
            Image(systemName: "externaldrive.badge.exclamationmark")
                .font(.system(size: 52))
                .foregroundStyle(AndemosColors.warning)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: AndemosSpacing.small) {
                Text("Andemos couldn’t open your data").andemosDisplay()
                Text("This can happen when the device is almost out of space. Free some space and try again. If it keeps happening, you can start fresh.")
                    .andemosSupporting()
                Text(message)
                    .font(.andemos(.caption).monospaced())
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
            }
            Spacer()
            AndemosPrimaryButton(title: String(localized: "Try again"), systemImage: "arrow.clockwise") {
                launcher.retry()
            }
            Button("Start fresh…", role: .destructive) { isConfirmingReset = true }
                .frame(maxWidth: .infinity)
        }
        .padding(AndemosSpacing.large)
        .andemosScreenBackground()
        .confirmationDialog(
            "Start fresh?",
            isPresented: $isConfirmingReset,
            titleVisibility: .visible
        ) {
            Button("Delete my data and start fresh", role: .destructive) {
                launcher.resetAndOpen()
            }
        } message: {
            Text("Your practices, journal, intentions, and parish choices on this device will be deleted. This cannot be undone.")
        }
    }
}
