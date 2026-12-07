//
//  SpellCheckerWordValidator.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import AppKit

/// Проверка слов системным орфографическим словарём. Работает локально, без сети.
struct SpellCheckerWordValidator: WordValidator {
    /// Системная проверка орфографии.
    let spellChecker: NSSpellChecker

    func isValidWord(_ word: String, languageCode: String?) -> Bool {
        guard !word.isEmpty else {
            return false
        }
        let misspelledRange = spellChecker.checkSpelling(
            of: word,
            startingAt: 0,
            language: languageCode,
            wrap: false,
            inSpellDocumentWithTag: 0,
            wordCount: nil
        )
        return misspelledRange.location == NSNotFound
    }
}
