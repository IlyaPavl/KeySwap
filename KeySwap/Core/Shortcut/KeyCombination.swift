//
//  KeyCombination.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Сочетание обычной клавиши с модификаторами, например `⌥Space`.
struct KeyCombination: Codable, Equatable, Sendable {
    /// Виртуальный код клавиши.
    let keyCode: UInt16
    /// Модификаторы.
    let modifiers: ModifierKeys
    /// Название клавиши для показа: `Space`, `F5`, `K`.
    let keyName: String

    /// Текст сочетания, как в меню macOS.
    var displayText: String {
        modifiers.symbols + keyName
    }

    /// Совпадает ли нажатие с сочетанием.
    func matches(_ keyPress: KeyPress) -> Bool {
        keyPress.keyCode == keyCode && keyPress.modifiers == modifiers
    }
}
