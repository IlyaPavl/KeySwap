//
//  TextSwapperTests.swift
//  KeySwapTests
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation
import Testing
@testable import KeySwap

struct TextSwapperTests {
    private let output = RecordingTextOutput()
    private let selection = StubTextSelection()
    private let inputSource = StubInputSourceSelector(currentID: LayoutFixtures.english.id)
    private let swapper: TextSwapper

    init() throws {
        let defaults = try #require(UserDefaults(suiteName: "KeySwapTests.\(UUID().uuidString)"))
        let conversionService = LayoutConversionService(
            catalog: FixtureLayoutCatalog(),
            resolver: LayoutPairResolver(),
            wordValidator: WordListValidator(words: ["привет"]),
            settings: AppSettings(defaults: defaults)
        )
        swapper = TextSwapper(
            conversionService: conversionService,
            textOutput: output,
            selectionAccess: selection,
            inputSourceSelector: inputSource,
            classifier: KeyPressClassifier()
        )
    }

    /// Имитирует набор текста.
    private func type(_ text: String) {
        output.userTyped(text)
        for character in text {
            let keyPress = KeyPress(keyCode: 0, characters: String(character), modifiers: [])
            swapper.record(.keyDown(keyPress), at: .now)
        }
    }

    @Test("Набранное слово исправляется, раскладка переключается")
    func convertsTypedText() async {
        type("ghbdtn")
        await swapper.swap()

        #expect(output.fieldText == "привет")
        #expect(inputSource.currentID == LayoutFixtures.russian.id)
    }

    @Test("Повторное нажатие откатывает исправление")
    func undoesLastSwap() async {
        type("ghbdtn")
        await swapper.swap()
        await swapper.swap()

        #expect(output.fieldText == "ghbdtn")
        #expect(inputSource.currentID == LayoutFixtures.english.id)
    }

    @Test("Ввод после исправления отменяет возможность отката")
    func typingAfterSwapPreventsUndo() async {
        type("ghbdtn")
        await swapper.swap()
        type(" ")
        await swapper.swap()

        #expect(output.fieldText == "ghbdtn ")
        #expect(inputSource.currentID == LayoutFixtures.english.id)
    }

    @Test("Переключение приложения во время исправления отменяет возможность отката")
    func resetDuringSwapPreventsUndo() async {
        type("ghbdtn")
        output.onType = { [swapper] in swapper.reset() }
        await swapper.swap()
        output.onType = nil
        await swapper.swap()

        #expect(output.fieldText == "привет")
        #expect(inputSource.currentID == LayoutFixtures.russian.id)
    }

    @Test("Выделение исправляется через Accessibility")
    func convertsSelection() async {
        output.userTyped("ghbdtn")
        selection.selection = "ghbdtn"
        await swapper.swap()

        #expect(selection.replacement == "привет")
        #expect(output.fieldText == "ghbdtn")
    }
}
