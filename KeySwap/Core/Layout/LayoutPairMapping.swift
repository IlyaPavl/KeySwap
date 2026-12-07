//
//  LayoutPairMapping.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Таблицы перевода в обе стороны для пары раскладок и определение направления по тексту.
struct LayoutPairMapping: Sendable {
    /// Пара раскладок.
    let pair: LayoutPair
    /// Перевод из основной раскладки во вторую.
    private let forward: CharacterMap
    /// Перевод из второй раскладки в основную.
    private let backward: CharacterMap
    /// Буквы, которые есть только в основной раскладке.
    private let primaryOnlyLetters: Set<Character>
    /// Буквы, которые есть только во второй раскладке.
    private let secondaryOnlyLetters: Set<Character>

    /// Собирает таблицы из символов обеих раскладок.
    init(pair: LayoutPair, primaryTable: KeyCharacterTable, secondaryTable: KeyCharacterTable) {
        self.pair = pair
        forward = CharacterMap(from: primaryTable, to: secondaryTable)
        backward = CharacterMap(from: secondaryTable, to: primaryTable)

        let primaryLetters = primaryTable.allCharacters.filter(\.isLetter)
        let secondaryLetters = secondaryTable.allCharacters.filter(\.isLetter)
        primaryOnlyLetters = primaryLetters.subtracting(secondaryLetters)
        secondaryOnlyLetters = secondaryLetters.subtracting(primaryLetters)
    }

    /// Направление перевода: из той раскладки, чьих букв в тексте больше.
    /// `nil`, если в тексте нет букв ни одной из раскладок.
    func direction(for text: String) -> ConversionDirection? {
        let primaryCount = text.count(where: primaryOnlyLetters.contains)
        let secondaryCount = text.count(where: secondaryOnlyLetters.contains)

        guard primaryCount + secondaryCount > 0 else {
            return nil
        }
        return primaryCount >= secondaryCount ? .primaryToSecondary : .secondaryToPrimary
    }

    /// Таблица для направления.
    func characterMap(for direction: ConversionDirection) -> CharacterMap {
        switch direction {
        case .primaryToSecondary:
            forward
        case .secondaryToPrimary:
            backward
        }
    }
}
