//
//  LayoutFixtures.swift
//  KeySwapTests
//
//  Created by Ilya Pavlov on 08.12.2026.
//

@testable import KeySwap

/// Таблицы U.S. и «Русская – ПК» для тестов без обращения к системе.
enum LayoutFixtures {
    static let english = KeyboardLayout(
        id: "com.apple.keylayout.US",
        name: "U.S.",
        languageCode: "en",
        isASCIICapable: true
    )

    static let russian = KeyboardLayout(
        id: "com.apple.keylayout.RussianWin",
        name: "Russian – PC",
        languageCode: "ru",
        isASCIICapable: false
    )

    static let pair = LayoutPair(primary: english, secondary: russian)

    /// Коды клавиш буквенного блока в порядке строк клавиатуры.
    private static let keyCodes: [UInt16] = [
        12, 13, 14, 15, 17, 16, 32, 34, 31, 35, 33, 30,
        0, 1, 2, 3, 5, 4, 38, 40, 37, 41, 39,
        6, 7, 8, 9, 11, 45, 46, 43, 47, 44, 50,
    ]

    static let englishTable = makeTable(
        unshifted: "qwertyuiop[]asdfghjkl;'zxcvbnm,./`",
        shifted: "QWERTYUIOP{}ASDFGHJKL:\"ZXCVBNM<>?~"
    )

    static let russianTable = makeTable(
        unshifted: "йцукенгшщзхъфывапролджэячсмитьбю.ё",
        shifted: "ЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ,Ё"
    )

    static let mapping = LayoutPairMapping(pair: pair, primaryTable: englishTable, secondaryTable: russianTable)

    /// Собирает таблицу из символов без Shift и с Shift.
    private static func makeTable(unshifted: String, shifted: String) -> KeyCharacterTable {
        var characters: [KeyStroke: Character] = [:]
        let rows = zip(keyCodes, zip(unshifted, shifted))
        for (keyCode, (plain, upper)) in rows {
            characters[KeyStroke(keyCode: keyCode, isShifted: false)] = plain
            characters[KeyStroke(keyCode: keyCode, isShifted: true)] = upper
        }
        return KeyCharacterTable(characters: characters)
    }
}
