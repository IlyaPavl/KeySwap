//
//  KeyStroke.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Физическое нажатие: клавиша и зажат ли Shift. Адрес символа в любой раскладке.
struct KeyStroke: Hashable, Sendable {
    /// Виртуальный код клавиши (`kVK_ANSI_A` и т.д.).
    let keyCode: UInt16
    /// Зажат ли Shift.
    let isShifted: Bool
}
