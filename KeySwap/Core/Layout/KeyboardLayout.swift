//
//  KeyboardLayout.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Раскладка клавиатуры, включённая в системе.
struct KeyboardLayout: Identifiable, Hashable, Sendable {
    /// Системный идентификатор источника ввода, например `com.apple.keylayout.Russian`.
    let id: String
    /// Локализованное название раскладки.
    let name: String
    /// Основной язык раскладки (`ru`, `en`); нужен для проверки слов по словарю.
    let languageCode: String?
    /// Печатает ли раскладка латиницу (US, ABC, German) или другую письменность (Russian, Greek).
    let isASCIICapable: Bool
}
