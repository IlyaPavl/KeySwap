//
//  ActivationShortcutMonitor.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation

/// Следит за сочетанием исправления любого вида.
///
/// Сочетание из одних модификаторов распознаётся по событиям перехвата,
/// сочетание с обычной клавишей — через Carbon.
final class ActivationShortcutMonitor {
    /// Вызывается при срабатывании сочетания.
    var onTrigger: (() -> Void)?

    /// Сочетания с обычной клавишей.
    private let carbonHotKey: CarbonHotKey
    /// Распознавание сочетания из модификаторов; `nil`, если оно не используется.
    private var modifierDetector: ModifierShortcutDetector?
    /// Сочетание с обычной клавишей; `nil`, если оно не используется.
    private var keyCombination: KeyCombination?

    init(carbonHotKey: CarbonHotKey) {
        self.carbonHotKey = carbonHotKey
        carbonHotKey.onPress = { [weak self] in
            self?.onTrigger?()
        }
    }

    /// Начинает следить за сочетанием вместо предыдущего.
    func activate(_ shortcut: Shortcut) throws {
        deactivate()
        switch shortcut {
        case .modifiers(let modifiers):
            modifierDetector = ModifierShortcutDetector(target: modifiers)
        case .keyCombination(let combination):
            try carbonHotKey.register(combination)
            keyCombination = combination
        }
    }

    /// Перестаёт следить за сочетанием.
    func deactivate() {
        carbonHotKey.unregister()
        modifierDetector = nil
        keyCombination = nil
    }

    /// Разбирает событие перехвата.
    ///
    /// - Returns: `true`, если событие — нажатие самого сочетания и не должно считаться набором текста.
    func handle(_ event: KeyboardEvent, at date: Date) -> Bool {
        if modifierDetector?.handle(event, at: date) == true {
            onTrigger?()
        }
        return isKeyCombinationPress(event)
    }

    /// Является ли событие нажатием сочетания с обычной клавишей.
    private func isKeyCombinationPress(_ event: KeyboardEvent) -> Bool {
        guard let keyCombination, case .keyDown(let keyPress) = event else {
            return false
        }
        return keyCombination.matches(keyPress)
    }
}
