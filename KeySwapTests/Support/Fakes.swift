//
//  Fakes.swift
//  KeySwapTests
//
//  Created by Ilya Pavlov on 08.12.2026.
//

@testable import KeySwap

/// Словарь из фиксированного списка слов.
struct WordListValidator: WordValidator {
    let words: Set<String>

    func isValidWord(_ word: String, languageCode: String?) -> Bool {
        words.contains(word.lowercased())
    }
}

/// Каталог из двух тестовых раскладок.
struct FixtureLayoutCatalog: KeyboardLayoutCatalog {
    func enabledLayouts() -> [KeyboardLayout] {
        [LayoutFixtures.english, LayoutFixtures.russian]
    }

    func characterTable(for layout: KeyboardLayout) -> KeyCharacterTable? {
        layout == LayoutFixtures.english ? LayoutFixtures.englishTable : LayoutFixtures.russianTable
    }
}

/// Записывает, что было бы напечатано.
final class RecordingTextOutput: TextOutput {
    /// Текст в поле ввода после всех операций.
    private(set) var fieldText = ""
    /// Вызывается после каждой печати, пока исправление ещё идёт.
    var onType: (() -> Void)?

    /// Текст, который пользователь набрал сам.
    func userTyped(_ text: String) {
        fieldText += text
    }

    func waitForModifiersRelease() async {}

    func deleteBackward(count: Int) async {
        fieldText.removeLast(min(count, fieldText.count))
    }

    func type(_ text: String) async {
        fieldText += text
        onType?()
    }
}

/// Выделение, которое задаёт тест.
final class StubTextSelection: TextSelectionAccess {
    var selection: String?
    private(set) var replacement: String?

    func selectedText() -> String? {
        selection
    }

    func replaceSelectedText(with text: String) -> Bool {
        replacement = text
        return true
    }
}

/// Раскладка системы в памяти.
final class StubInputSourceSelector: InputSourceSelecting {
    private(set) var currentID: String?

    init(currentID: String?) {
        self.currentID = currentID
    }

    func currentLayoutID() -> String? {
        currentID
    }

    func selectLayout(withID id: String) {
        currentID = id
    }
}
