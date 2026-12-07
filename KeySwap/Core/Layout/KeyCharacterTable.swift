//
//  KeyCharacterTable.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Какой символ печатает раскладка на каждой клавише.
struct KeyCharacterTable: Sendable {
    /// Символ для каждого нажатия.
    let characters: [KeyStroke: Character]

    /// Все символы, которые умеет печатать раскладка.
    var allCharacters: Set<Character> {
        Set(characters.values)
    }

    /// Нажатие, которым печатается символ.
    ///
    /// Если символ стоит на нескольких клавишах, выбирается нажатие без Shift
    /// с наименьшим кодом клавиши — так результат не зависит от порядка словаря.
    func keyStroke(for character: Character) -> KeyStroke? {
        characters
            .filter { $0.value == character }
            .map(\.key)
            .min(by: Self.isPreferred)
    }

    /// Порядок предпочтения нажатий: сначала без Shift, затем по коду клавиши.
    private static func isPreferred(_ lhs: KeyStroke, over rhs: KeyStroke) -> Bool {
        if lhs.isShifted != rhs.isShifted {
            return !lhs.isShifted
        }
        return lhs.keyCode < rhs.keyCode
    }
}
