//
//  SyntheticEventMarker.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import CoreGraphics

/// Метка событий, которые KeySwap печатает сам, чтобы перехват их не учитывал.
///
/// Значение случайное на каждый запуск: чужая программа не сможет выдать
/// свои события за наши.
struct SyntheticEventMarker: Sendable {
    /// Значение поля `eventSourceUserData`.
    let value: Int64

    /// Новая случайная ненулевая метка (ноль стоит у обычных событий).
    static func random() -> SyntheticEventMarker {
        var value: Int64 = 0
        while value == 0 {
            value = Int64.random(in: .min ... .max)
        }
        return SyntheticEventMarker(value: value)
    }

    /// Создано ли событие KeySwap.
    nonisolated func isMarking(_ event: CGEvent) -> Bool {
        event.getIntegerValueField(.eventSourceUserData) == value
    }
}
