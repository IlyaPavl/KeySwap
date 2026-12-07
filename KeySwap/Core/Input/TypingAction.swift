//
//  TypingAction.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Как нажатие меняет набранный текст.
enum TypingAction: Equatable, Sendable {
    /// Добавлены символы.
    case insert(String)
    /// Удалён последний символ.
    case deleteBackward
    /// Курсор мог уйти: набранное больше не известно.
    case reset
    /// Текст не изменился.
    case ignore
}
