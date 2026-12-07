//
//  ConversionDirection.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Направление перевода внутри пары раскладок.
enum ConversionDirection: Sendable {
    /// Из основной раскладки во вторую: `ghbdtn` → `привет`.
    case primaryToSecondary
    /// Из второй раскладки в основную: `руддщ` → `hello`.
    case secondaryToPrimary
}
