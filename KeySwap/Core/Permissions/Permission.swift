//
//  Permission.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation

/// Системное разрешение, без которого KeySwap не работает.
enum Permission: CaseIterable, Identifiable, Sendable {
    /// «Мониторинг ввода»: чтение нажатий.
    case inputMonitoring
    /// «Универсальный доступ»: печать и чтение выделения.
    case accessibility

    var id: Self { self }

    /// Название разрешения, как в Системных настройках.
    var title: LocalizedStringResource {
        switch self {
        case .inputMonitoring:
            "Input Monitoring"
        case .accessibility:
            "Accessibility"
        }
    }

    /// Зачем разрешение нужно.
    var purpose: LocalizedStringResource {
        switch self {
        case .inputMonitoring:
            "Reads keystrokes to know what you typed. Nothing leaves memory."
        case .accessibility:
            "Retypes the text and reads the selection."
        }
    }

    /// Начинает действовать только после перезапуска: macOS не выдаёт его работающему процессу.
    var requiresRelaunch: Bool {
        switch self {
        case .inputMonitoring:
            true
        case .accessibility:
            false
        }
    }

    /// Раздел Системных настроек.
    var settingsURL: URL? {
        switch self {
        case .inputMonitoring:
            URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")
        case .accessibility:
            URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")
        }
    }
}
