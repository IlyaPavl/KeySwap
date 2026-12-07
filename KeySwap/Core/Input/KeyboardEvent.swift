//
//  KeyboardEvent.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Событие ввода, важное для KeySwap.
nonisolated enum KeyboardEvent: Equatable, Sendable {
    /// Нажата клавиша.
    case keyDown(KeyPress)
    /// Изменился набор зажатых модификаторов.
    case modifiersChanged(ModifierKeys)
    /// Нажата кнопка мыши или трекпада: курсор мог переместиться.
    case pointerDown
}
