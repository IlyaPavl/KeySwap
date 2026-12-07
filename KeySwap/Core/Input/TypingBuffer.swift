//
//  TypingBuffer.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation

/// Текст, набранный с последнего перемещения курсора. Живёт только в памяти.
struct TypingBuffer {
    /// Сколько последних символов помнить.
    static let capacity = 300
    /// Через сколько секунд без набора текст считается устаревшим.
    static let idleTimeout: TimeInterval = 10

    /// Набранный текст.
    private(set) var text = ""
    /// Время последнего изменения.
    private var lastChange: Date?

    /// Набранный текст, если он не устарел.
    func content(at date: Date) -> String {
        isExpired(at: date) ? "" : text
    }

    /// Применяет действие пользователя.
    mutating func apply(_ action: TypingAction, at date: Date) {
        if isExpired(at: date) {
            reset()
        }
        switch action {
        case .insert(let characters):
            append(characters, at: date)
        case .deleteBackward:
            deleteLastCharacter(at: date)
        case .reset:
            reset()
        case .ignore:
            break
        }
    }

    /// Заменяет текст целиком: после того как KeySwap сам перепечатал набранное.
    mutating func replace(with newText: String, at date: Date) {
        text = String(newText.suffix(Self.capacity))
        lastChange = date
    }

    /// Забывает набранное.
    mutating func reset() {
        text = ""
        lastChange = nil
    }

    /// Добавляет символы, удерживая размер в пределах `capacity`.
    private mutating func append(_ characters: String, at date: Date) {
        text = String((text + characters).suffix(Self.capacity))
        lastChange = date
    }

    /// Удаляет последний символ.
    private mutating func deleteLastCharacter(at date: Date) {
        guard !text.isEmpty else {
            return
        }
        text.removeLast()
        lastChange = date
    }

    /// Прошло ли слишком много времени с последнего изменения.
    private func isExpired(at date: Date) -> Bool {
        guard let lastChange else {
            return false
        }
        return date.timeIntervalSince(lastChange) > Self.idleTimeout
    }
}
