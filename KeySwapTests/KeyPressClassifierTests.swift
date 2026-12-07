//
//  KeyPressClassifierTests.swift
//  KeySwapTests
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Carbon.HIToolbox
import Testing
@testable import KeySwap

struct KeyPressClassifierTests {
    private let classifier = KeyPressClassifier()

    private func press(_ keyCode: Int, _ characters: String = "", _ modifiers: ModifierKeys = []) -> KeyPress {
        KeyPress(keyCode: UInt16(keyCode), characters: characters, modifiers: modifiers)
    }

    @Test("Печатный символ добавляется", arguments: [("g", ModifierKeys()), ("G", .shift)])
    func insertsPrintableCharacter(characters: String, modifiers: ModifierKeys) {
        #expect(classifier.action(for: press(kVK_ANSI_G, characters, modifiers)) == .insert(characters))
    }

    @Test("Backspace удаляет символ, ⌥Backspace сбрасывает набор")
    func handlesDelete() {
        #expect(classifier.action(for: press(kVK_Delete, "\u{7F}")) == .deleteBackward)
        #expect(classifier.action(for: press(kVK_Delete, "\u{7F}", .option)) == .reset)
    }

    @Test("Сочетания с ⌘ и ⌃ сбрасывают набор", arguments: [ModifierKeys.command, .control])
    func resetsOnCommandShortcuts(modifiers: ModifierKeys) {
        #expect(classifier.action(for: press(kVK_ANSI_V, "v", modifiers)) == .reset)
    }

    @Test("Перемещение курсора сбрасывает набор", arguments: [kVK_LeftArrow, kVK_Return, kVK_Tab, kVK_Escape])
    func resetsOnCursorMovement(keyCode: Int) {
        #expect(classifier.action(for: press(keyCode)) == .reset)
    }

    @Test("Клавиша без символа не меняет набор")
    func ignoresNonPrintableKeys() {
        #expect(classifier.action(for: press(kVK_F5, "\u{F708}")) == .ignore)
    }
}
