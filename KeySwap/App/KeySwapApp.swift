//
//  KeySwapApp.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Точка входа: значок в меню-баре.
@main
struct KeySwapApp: App {
    /// Владелец зависимостей и обработчик событий приложения.
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        let container = appDelegate.container
        @Bindable var settings = container.settings

        MenuBarExtra(isInserted: $settings.isMenuBarIconVisible) {
            PopoverView()
                .environment(container.settings)
                .environment(container.pauseController)
                .environment(container.shortcutController)
                .environment(container.permissions)
                .environment(container.layoutPair)
                .environment(container.settingsWindow)
        } label: {
            MenuBarLabel(
                settings: container.settings,
                pauseController: container.pauseController,
                permissions: container.permissions
            )
        }
        .menuBarExtraStyle(.window)
    }
}
