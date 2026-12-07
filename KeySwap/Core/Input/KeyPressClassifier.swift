//
//  KeyPressClassifier.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Carbon.HIToolbox

/// Определяет, как нажатие меняет набранный текст.
struct KeyPressClassifier {
    /// Клавиши, после которых курсор может оказаться в другом месте.
    private static let cursorMovingKeyCodes: Set<Int> = [
        kVK_LeftArrow, kVK_RightArrow, kVK_UpArrow, kVK_DownArrow,
        kVK_Home, kVK_End, kVK_PageUp, kVK_PageDown,
        kVK_Return, kVK_ANSI_KeypadEnter, kVK_Tab, kVK_Escape, kVK_ForwardDelete,
    ]

    /// Действие для нажатия.
    func action(for keyPress: KeyPress) -> TypingAction {
        let keyCode = Int(keyPress.keyCode)

        if keyPress.modifiers.contains(.command) || keyPress.modifiers.contains(.control) {
            return .reset
        }
        if keyCode == kVK_Delete {
            return keyPress.modifiers.contains(.option) ? .reset : .deleteBackward
        }
        if Self.cursorMovingKeyCodes.contains(keyCode) {
            return .reset
        }

        let printable = keyPress.characters.filter(Self.isPrintable)
        return printable.isEmpty ? .ignore : .insert(printable)
    }

    /// Печатный ли символ: не управляющий код и не символ функциональной клавиши.
    private static func isPrintable(_ character: Character) -> Bool {
        character.unicodeScalars.allSatisfy { scalar in
            let category = scalar.properties.generalCategory
            return category != .control && category != .privateUse
        }
    }
}
