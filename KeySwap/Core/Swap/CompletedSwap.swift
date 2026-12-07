//
//  CompletedSwap.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Последнее исправление набранного текста; нужно для отката повторным нажатием.
struct CompletedSwap: Sendable {
    /// Текст до исправления.
    let originalText: String
    /// Текст после исправления.
    let replacementText: String
    /// Раскладка, которая была активна до исправления.
    let previousLayoutID: String?
}
