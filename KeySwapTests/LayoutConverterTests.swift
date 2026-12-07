//
//  LayoutConverterTests.swift
//  KeySwapTests
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Testing
@testable import KeySwap

struct LayoutConverterTests {
    private let converter = LayoutConverter(
        mapping: LayoutFixtures.mapping,
        wordValidator: WordListValidator(words: ["привет", "как", "дела", "делаю", "люблю", "обед", "hello"])
    )

    @Test("Фраза переводится целиком, знаки препинания на краях сохраняются")
    func convertsPhrase() {
        let conversion = converter.convert("ghbdtn. rfr ltkf?")

        #expect(conversion?.text == "привет. как дела?")
        #expect(conversion?.targetLayout == LayoutFixtures.russian)
    }

    @Test("Русские буквы переводятся в латиницу")
    func convertsBackToEnglish() {
        let conversion = converter.convert("руддщ")

        #expect(conversion?.text == "hello")
        #expect(conversion?.targetLayout == LayoutFixtures.english)
    }

    @Test("Регистр сохраняется", arguments: [("Ghbdtn", "Привет"), ("GHBDTN", "ПРИВЕТ")])
    func keepsCase(input: String, expected: String) {
        #expect(converter.convert(input)?.text == expected)
    }

    @Test("Знак внутри слова всегда становится буквой")
    func convertsInnerPunctuation() {
        #expect(converter.convert("j,tl")?.text == "обед")
    }

    @Test("Знак на краю становится буквой, если без неё слова нет")
    func convertsEdgeWhenWordNeedsIt() {
        #expect(converter.convert("k.,k.")?.text == "люблю")
    }

    @Test("Знак на краю остаётся, если слово валидно и без него")
    func keepsEdgeWhenAmbiguous() {
        #expect(converter.convert("ltkf.")?.text == "дела.")
    }

    @Test("Текст без букв не переводится")
    func ignoresTextWithoutLetters() {
        #expect(converter.convert("123 ...") == nil)
    }
}
