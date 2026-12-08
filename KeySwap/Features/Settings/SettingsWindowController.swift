//
//  SettingsWindowController.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import AppKit
import SwiftUI

/// Окно настроек.
///
/// Живёт в AppKit, а не в сцене SwiftUI: его нужно открывать из делегата
/// приложения, когда ни одного SwiftUI-представления на экране нет.
@Observable
final class SettingsWindowController {
    /// Заголовок окна.
    @ObservationIgnored private let title: LocalizedStringResource
    /// Содержимое окна.
    @ObservationIgnored private let contentViewController: NSViewController
    /// Окно; создаётся при первом показе.
    @ObservationIgnored private var window: NSWindow?

    init(title: LocalizedStringResource, content: some View) {
        self.title = title
        contentViewController = NSHostingController(rootView: content)
    }

    /// Выводит приложение на передний план и показывает окно.
    func show() {
        let window = window ?? makeWindow()
        self.window = window
        NSApplication.shared.activate()
        window.makeKeyAndOrderFront(nil)
    }

    /// Создаёт окно по центру экрана.
    private func makeWindow() -> NSWindow {
        let window = NSWindow(contentViewController: contentViewController)
        window.title = String(localized: title)
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.center()
        return window
    }
}
