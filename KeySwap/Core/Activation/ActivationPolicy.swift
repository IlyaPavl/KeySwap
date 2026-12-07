//
//  ActivationPolicy.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Решает, должен ли KeySwap сейчас реагировать на ввод.
struct ActivationPolicy {
    /// Настройки: общий переключатель и исключения.
    let settings: AppSettings
    /// Пауза из меню.
    let pauseController: PauseController

    /// Работает ли KeySwap в приложении с указанным bundle ID.
    func isActive(in bundleIdentifier: String?) -> Bool {
        guard settings.isEnabled, !pauseController.state.isPaused else {
            return false
        }
        guard let bundleIdentifier else {
            return true
        }
        return !settings.excludedBundleIDs.contains(bundleIdentifier)
    }
}
