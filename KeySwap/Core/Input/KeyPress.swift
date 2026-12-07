//
//  KeyPress.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Нажатие клавиши, которое увидел перехват клавиатуры.
nonisolated struct KeyPress: Equatable, Sendable {
    /// Виртуальный код клавиши.
    let keyCode: UInt16
    /// Символы, которые нажатие напечатало в текущей раскладке.
    let characters: String
    /// Зажатые модификаторы.
    let modifiers: ModifierKeys
}
