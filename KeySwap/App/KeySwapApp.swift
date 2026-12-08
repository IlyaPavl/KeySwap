//
//  KeySwapApp.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Точка входа: значок в меню-баре и окно настроек.
@main
struct KeySwapApp: App {
    /// Зависимости приложения.
    @State private var container: AppContainer

    /// Собирает зависимости и запускает KeySwap.
    init() {
        let container = AppContainer(defaults: .standard, workspace: .shared)
        container.start()
        _container = State(initialValue: container)
    }

    var body: some Scene {
        MenuBarExtra {
            PopoverView()
                .environment(container.settings)
                .environment(container.pauseController)
                .environment(container.shortcutController)
                .environment(container.permissions)
                .environment(container.layoutPair)
        } label: {
            MenuBarLabel(
                settings: container.settings,
                pauseController: container.pauseController,
                permissions: container.permissions
            )
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
                .environment(container.shortcutController)
                .environment(container.layoutPair)
                .environment(container.excludedApps)
                .environment(container.launchAtLogin)
        }
    }
}
