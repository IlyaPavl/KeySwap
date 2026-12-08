//
//  SettingsView.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Окно настроек.
struct SettingsView: View {
    /// Настройки приложения.
    @Environment(AppSettings.self) private var settings
    /// Сочетание клавиш.
    @Environment(ShortcutController.self) private var shortcutController
    /// Модель автозапуска.
    @Environment(LaunchAtLoginViewModel.self) private var launchAtLogin

    var body: some View {
        @Bindable var settings = settings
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
                Text(.shortcutTitle)
            } footer: {
                Text(.shortcutFooter)
                    .foregroundStyle(.secondary)
            }

            LayoutPairSection()
            ExcludedAppsSection()

            Section {
                Toggle(.settingsShowInMenuBar, isOn: $settings.isMenuBarIconVisible)
                Toggle(.settingsLaunchAtLogin, isOn: $launchAtLogin.isToggleOn)
                if let errorMessage = launchAtLogin.errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            } header: {
                Text(.settingsGeneral)
            } footer: {
                Text(.settingsShowInMenuBarFooter)
                    .foregroundStyle(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 440)
        .fixedSize(horizontal: false, vertical: true)
        .onAppear(perform: launchAtLogin.reloadStatus)
    }
}
