//
//  AppDelegate.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import AppKit

/// События жизненного цикла приложения.
final class AppDelegate: NSObject, NSApplicationDelegate {
    /// Зависимости приложения.
    let container = AppContainer(defaults: .standard, workspace: .shared)

    func applicationDidFinishLaunching(_ notification: Notification) {
        container.start()
    }

    /// Повторный запуск уже работающего KeySwap открывает настройки:
    /// так до них можно добраться, даже когда значок в меню-баре скрыт.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        container.settingsWindow.show()
        return false
    }
}
