//
//  LayoutPair.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Две раскладки, между которыми переводится текст.
struct LayoutPair: Equatable, Sendable {
    /// Основная раскладка, обычно латинская.
    let primary: KeyboardLayout
    /// Вторая раскладка, обычно национальная.
    let secondary: KeyboardLayout

    /// Раскладка, в которую переводится текст в заданном направлении.
    func target(of direction: ConversionDirection) -> KeyboardLayout {
        switch direction {
        case .primaryToSecondary:
            secondary
        case .secondaryToPrimary:
            primary
        }
    }
}
