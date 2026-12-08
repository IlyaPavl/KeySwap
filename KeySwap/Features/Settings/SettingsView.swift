//
//  SettingsView.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Окно настроек.
struct SettingsView: View {
    /// Сочетание клавиш.
    @Environment(ShortcutController.self) private var shortcutController
    /// Модель автозапуска.
    @Environment(LaunchAtLoginViewModel.self) private var launchAtLogin

    var body: some View {
        @Bindable var launchAtLogin = launchAtLogin
        Form {
            Section {
                ShortcutRecorder()
                if let errorMessage = shortcutController.errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            } header: {
                Text("Shortcut")
            } footer: {
                Text("Press after typing to fix the layout. Press again to undo. Select text to fix only the selection.")
                    .foregroundStyle(.secondary)
            }

            LayoutPairSection()
            ExcludedAppsSection()

            Section("General") {
                Toggle("Launch at login", isOn: $launchAtLogin.isToggleOn)
                if let errorMessage = launchAtLogin.errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }
        }
        .formStyle(.grouped)
        .frame(width: 440)
        .fixedSize(horizontal: false, vertical: true)
        .onAppear(perform: launchAtLogin.reloadStatus)
    }
}
