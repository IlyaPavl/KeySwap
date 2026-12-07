//
//  TextSelectionAccess.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Выделенный текст в активном поле ввода.
protocol TextSelectionAccess {
    /// Выделенный текст; `nil`, если выделения нет или приложение его не отдаёт.
    func selectedText() -> String?
    /// Заменяет выделение. `false`, если приложение отказалось.
    func replaceSelectedText(with text: String) -> Bool
}
