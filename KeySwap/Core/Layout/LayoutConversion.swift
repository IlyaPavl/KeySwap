//
//  LayoutConversion.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Результат перевода текста в другую раскладку.
struct LayoutConversion: Equatable, Sendable {
    /// Переведённый текст.
    let text: String
    /// Раскладка, в которой этот текст печатается.
    let targetLayout: KeyboardLayout
}
