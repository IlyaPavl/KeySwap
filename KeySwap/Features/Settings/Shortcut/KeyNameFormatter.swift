//
//  KeyNameFormatter.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Carbon.HIToolbox

/// Название клавиши для показа в сочетании.
enum KeyNameFormatter {
    /// Клавиши, у которых нет печатного символа.
    private static let specialKeyNames: [Int: String] = [
        kVK_Space: "Space",
        kVK_Return: "↩",
        kVK_Tab: "⇥",
        kVK_Delete: "⌫",
        kVK_ForwardDelete: "⌦",
        kVK_Escape: "⎋",
        kVK_LeftArrow: "←",
        kVK_RightArrow: "→",
        kVK_UpArrow: "↑",
        kVK_DownArrow: "↓",
        kVK_Home: "↖",
        kVK_End: "↘",
        kVK_PageUp: "⇞",
        kVK_PageDown: "⇟",
        kVK_F1: "F1", kVK_F2: "F2", kVK_F3: "F3", kVK_F4: "F4",
        kVK_F5: "F5", kVK_F6: "F6", kVK_F7: "F7", kVK_F8: "F8",
        kVK_F9: "F9", kVK_F10: "F10", kVK_F11: "F11", kVK_F12: "F12",
    ]

    /// Название клавиши: специальное имя или символ без модификаторов.
    static func name(keyCode: UInt16, characters: String?) -> String? {
        if let specialName = specialKeyNames[Int(keyCode)] {
            return specialName
        }
        guard let characters, !characters.isEmpty else {
            return nil
        }
        return characters.uppercased()
    }
}
