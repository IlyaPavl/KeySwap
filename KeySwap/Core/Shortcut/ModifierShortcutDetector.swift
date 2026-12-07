//
//  ModifierShortcutDetector.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation

/// Распознаёт сочетание из одних модификаторов, например ⌃⌥.
///
/// Срабатывает при отпускании, если между нажатием и отпусканием не было
/// других клавиш, кликов и лишних модификаторов, а удержание было коротким.
/// Так ⌃⌥← и другие системные сочетания не вызывают исправление.
struct ModifierShortcutDetector {
    /// Максимальная длительность удержания.
    static let maximumHoldDuration: TimeInterval = 1

    /// Ожидаемые модификаторы.
    let target: ModifierKeys

    /// Зажатые сейчас модификаторы.
    private var heldModifiers = ModifierKeys()
    /// Когда были зажаты все ожидаемые модификаторы.
    private var pressDate: Date?
    /// Было ли нажатие испорчено другой клавишей или модификатором.
    private var isCancelled = false

    init(target: ModifierKeys) {
        self.target = target
    }

    /// Обрабатывает событие. `true`, если сочетание сработало.
    mutating func handle(_ event: KeyboardEvent, at date: Date) -> Bool {
        switch event {
        case .keyDown, .pointerDown:
            cancelIfModifiersHeld()
            return false
        case .modifiersChanged(let modifiers):
            return handleModifiers(modifiers, at: date)
        }
    }

    /// Обрабатывает изменение зажатых модификаторов.
    private mutating func handleModifiers(_ modifiers: ModifierKeys, at date: Date) -> Bool {
        heldModifiers = modifiers
        if modifiers.isEmpty {
            let didTrigger = isCompletedPress(at: date)
            pressDate = nil
            isCancelled = false
            return didTrigger
        }
        if !target.isSuperset(of: modifiers) {
            isCancelled = true
        } else if modifiers == target, pressDate == nil {
            pressDate = date
        }
        return false
    }

    /// Отменяет нажатие, если клавиша или клик пришлись на удержание модификаторов.
    /// Обычный набор текста до сочетания его не портит.
    private mutating func cancelIfModifiersHeld() {
        if !heldModifiers.isEmpty {
            isCancelled = true
        }
    }

    /// Было ли нажатие чистым и коротким.
    private func isCompletedPress(at date: Date) -> Bool {
        guard let pressDate, !isCancelled else {
            return false
        }
        return date.timeIntervalSince(pressDate) <= Self.maximumHoldDuration
    }
}
