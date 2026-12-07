//
//  ModifierKeys.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import AppKit
import Carbon.HIToolbox

/// Набор зажатых клавиш-модификаторов.
nonisolated struct ModifierKeys: OptionSet, Hashable, Codable, Sendable {
    let rawValue: Int

    static let control = ModifierKeys(rawValue: 1 << 0)
    static let option = ModifierKeys(rawValue: 1 << 1)
    static let shift = ModifierKeys(rawValue: 1 << 2)
    static let command = ModifierKeys(rawValue: 1 << 3)

    /// Модификаторы в системном порядке отображения.
    private static let displayOrder: [(key: ModifierKeys, symbol: String)] = [
        (.control, "⌃"),
        (.option, "⌥"),
        (.shift, "⇧"),
        (.command, "⌘"),
    ]

    /// Символы модификаторов, как в меню macOS: `⌃⌥⇧⌘`.
    var symbols: String {
        Self.displayOrder
            .filter { contains($0.key) }
            .map(\.symbol)
            .joined()
    }

    /// Количество зажатых модификаторов.
    var count: Int {
        Self.displayOrder.count { contains($0.key) }
    }

    /// Флаги для `RegisterEventHotKey`.
    var carbonFlags: UInt32 {
        var flags = 0
        if contains(.control) { flags |= controlKey }
        if contains(.option) { flags |= optionKey }
        if contains(.shift) { flags |= shiftKey }
        if contains(.command) { flags |= cmdKey }
        return UInt32(flags)
    }

    init(rawValue: Int) {
        self.rawValue = rawValue
    }

    /// Модификаторы из флагов события Quartz.
    init(cgFlags: CGEventFlags) {
        var keys: ModifierKeys = []
        if cgFlags.contains(.maskControl) { keys.insert(.control) }
        if cgFlags.contains(.maskAlternate) { keys.insert(.option) }
        if cgFlags.contains(.maskShift) { keys.insert(.shift) }
        if cgFlags.contains(.maskCommand) { keys.insert(.command) }
        self = keys
    }

    /// Модификаторы из флагов события AppKit.
    init(eventFlags: NSEvent.ModifierFlags) {
        var keys: ModifierKeys = []
        if eventFlags.contains(.control) { keys.insert(.control) }
        if eventFlags.contains(.option) { keys.insert(.option) }
        if eventFlags.contains(.shift) { keys.insert(.shift) }
        if eventFlags.contains(.command) { keys.insert(.command) }
        self = keys
    }
}
