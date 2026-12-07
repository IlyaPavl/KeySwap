//
//  ModifierShortcutDetectorTests.swift
//  KeySwapTests
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation
import Testing
@testable import KeySwap

struct ModifierShortcutDetectorTests {
    private let start = Date(timeIntervalSinceReferenceDate: 0)

    /// Прогоняет события через детектор и возвращает, сработал ли он на последнем.
    private func run(_ events: [(KeyboardEvent, TimeInterval)]) -> Bool {
        var detector = ModifierShortcutDetector(target: [.control, .option])
        var didTrigger = false
        for (event, offset) in events {
            didTrigger = detector.handle(event, at: start.addingTimeInterval(offset))
        }
        return didTrigger
    }

    @Test("Нажать и отпустить ⌃⌥")
    func triggersOnCleanPress() {
        #expect(run([
            (.modifiersChanged([.control]), 0),
            (.modifiersChanged([.control, .option]), 0.05),
            (.modifiersChanged([.control]), 0.2),
            (.modifiersChanged([]), 0.25),
        ]))
    }

    @Test("Набор текста перед сочетанием не мешает срабатыванию")
    func triggersAfterTyping() {
        let keyPress = KeyPress(keyCode: 37, characters: "l", modifiers: [])
        #expect(run([
            (.keyDown(keyPress), 0),
            (.pointerDown, 0.05),
            (.modifiersChanged([.control]), 0.1),
            (.modifiersChanged([.control, .option]), 0.15),
            (.modifiersChanged([]), 0.3),
        ]))
    }

    @Test("Клавиша между нажатием и отпусканием отменяет срабатывание")
    func cancelsOnKeyDown() {
        let keyPress = KeyPress(keyCode: 8, characters: "c", modifiers: [.control, .option])
        #expect(!run([
            (.modifiersChanged([.control, .option]), 0),
            (.keyDown(keyPress), 0.1),
            (.modifiersChanged([]), 0.2),
        ]))
    }

    @Test("Долгое удержание не срабатывает")
    func ignoresLongHold() {
        #expect(!run([
            (.modifiersChanged([.control, .option]), 0),
            (.modifiersChanged([]), ModifierShortcutDetector.maximumHoldDuration + 0.5),
        ]))
    }

    @Test("Лишний модификатор отменяет срабатывание")
    func cancelsOnExtraModifier() {
        #expect(!run([
            (.modifiersChanged([.control, .option]), 0),
            (.modifiersChanged([.control, .option, .command]), 0.1),
            (.modifiersChanged([]), 0.2),
        ]))
    }
}
