//
//  WordValidator.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Проверка, что слово существует в языке.
protocol WordValidator {
    /// Есть ли слово в словаре языка.
    /// - Parameters:
    ///   - word: Слово без пробелов и знаков препинания.
    ///   - languageCode: Код языка (`ru`, `en`); `nil` — язык определит система.
    func isValidWord(_ word: String, languageCode: String?) -> Bool
}
