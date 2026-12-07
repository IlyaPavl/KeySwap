//
//  CharacterMap.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Посимвольное соответствие «что напечаталось в раскладке A → что было бы в раскладке B».
struct CharacterMap: Sendable {
    /// Соответствие символов.
    private let mapping: [Character: Character]

    /// Строит соответствие по одинаковым физическим нажатиям двух раскладок.
    init(from source: KeyCharacterTable, to target: KeyCharacterTable) {
        var mapping: [Character: Character] = [:]
        for character in source.allCharacters {
            guard let stroke = source.keyStroke(for: character),
                  let converted = target.characters[stroke] else {
                continue
            }
            mapping[character] = converted
        }
        self.mapping = mapping
    }

    /// Переводит строку; символы вне таблицы (пробелы, эмодзи) остаются как есть.
    func convert<Text: StringProtocol>(_ text: Text) -> String {
        String(text.map { mapping[$0] ?? $0 })
    }
}
