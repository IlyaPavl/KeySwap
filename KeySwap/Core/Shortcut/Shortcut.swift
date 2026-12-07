//
//  Shortcut.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Сочетание клавиш, по которому исправляется раскладка.
enum Shortcut: Codable, Equatable, Sendable {
    /// Только модификаторы: срабатывает, когда их отпускают, не нажав ничего другого.
    case modifiers(ModifierKeys)
    /// Обычная клавиша с модификаторами.
    case keyCombination(KeyCombination)

    /// Сочетание по умолчанию: ⌃⌥.
    static let standard = Shortcut.modifiers([.control, .option])

    /// Текст сочетания, как в меню macOS.
    var displayText: String {
        switch self {
        case .modifiers(let modifiers):
            modifiers.symbols
        case .keyCombination(let combination):
            combination.displayText
        }
    }
}
