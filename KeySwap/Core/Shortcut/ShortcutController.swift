//
//  ShortcutController.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation
import Observation

/// Выбор сочетания клавиш: сохраняет его и держит монитор в актуальном состоянии.
@Observable
final class ShortcutController {
    /// Текст последней ошибки регистрации.
    private(set) var errorMessage: String?

    /// Настройки с сохранённым сочетанием.
    @ObservationIgnored private let settings: AppSettings
    /// Монитор сочетания.
    @ObservationIgnored private let monitor: ActivationShortcutMonitor

    init(settings: AppSettings, monitor: ActivationShortcutMonitor) {
        self.settings = settings
        self.monitor = monitor
    }

    /// Текущее сочетание.
    var shortcut: Shortcut {
        settings.shortcut
    }

    /// Стоит ли сочетание по умолчанию.
    var isStandard: Bool {
        settings.shortcut == .standard
    }

    /// Включает сохранённое сочетание.
    func resume() {
        do {
            try monitor.activate(settings.shortcut)
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Временно отключает сочетание, например на время записи нового.
    func suspend() {
        monitor.deactivate()
    }

    /// Применяет новое сочетание; если macOS его не приняла, оставляет прежнее.
    func update(_ newShortcut: Shortcut) {
        do {
            try monitor.activate(newShortcut)
            settings.shortcut = newShortcut
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
            try? monitor.activate(settings.shortcut)
        }
    }

    /// Возвращает сочетание по умолчанию.
    func resetToStandard() {
        update(.standard)
    }
}
