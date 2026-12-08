//
//  AppSettings.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation
import Observation

/// Настройки приложения, сохраняемые в `UserDefaults`. Набранный текст сюда не попадает никогда.
@Observable
final class AppSettings {
    /// Ключи хранения.
    private enum Key {
        static let isEnabled = "isEnabled"
        static let shortcut = "shortcut"
        static let primaryLayoutID = "primaryLayoutID"
        static let secondaryLayoutID = "secondaryLayoutID"
        static let excludedBundleIDs = "excludedBundleIDs"
        static let isMenuBarIconVisible = "isMenuBarIconVisible"
    }

    /// Приложения, исключённые по умолчанию: менеджеры паролей.
    static let defaultExcludedBundleIDs = [
        "com.apple.Passwords",
        "com.apple.keychainaccess",
        "com.1password.1password",
    ]

    /// Включено ли исправление раскладки.
    var isEnabled: Bool {
        didSet { defaults.set(isEnabled, forKey: Key.isEnabled) }
    }

    /// Сочетание клавиш для исправления.
    var shortcut: Shortcut {
        didSet { defaults.set(try? JSONEncoder().encode(shortcut), forKey: Key.shortcut) }
    }

    /// Выбранная основная раскладка; `nil` — выбрать автоматически.
    var primaryLayoutID: String? {
        didSet { defaults.set(primaryLayoutID, forKey: Key.primaryLayoutID) }
    }

    /// Выбранная вторая раскладка; `nil` — выбрать автоматически.
    var secondaryLayoutID: String? {
        didSet { defaults.set(secondaryLayoutID, forKey: Key.secondaryLayoutID) }
    }

    /// Bundle ID приложений, в которых KeySwap полностью отключён.
    var excludedBundleIDs: [String] {
        didSet { defaults.set(excludedBundleIDs, forKey: Key.excludedBundleIDs) }
    }

    /// Показывать ли значок в меню-баре.
    var isMenuBarIconVisible: Bool {
        didSet { defaults.set(isMenuBarIconVisible, forKey: Key.isMenuBarIconVisible) }
    }

    /// Хранилище.
    @ObservationIgnored private let defaults: UserDefaults

    /// Читает сохранённые значения или берёт значения по умолчанию.
    init(defaults: UserDefaults) {
        self.defaults = defaults
        isEnabled = defaults.object(forKey: Key.isEnabled) as? Bool ?? true
        shortcut = defaults.data(forKey: Key.shortcut)
            .flatMap { try? JSONDecoder().decode(Shortcut.self, from: $0) }
            ?? .standard
        primaryLayoutID = defaults.string(forKey: Key.primaryLayoutID)
        secondaryLayoutID = defaults.string(forKey: Key.secondaryLayoutID)
        excludedBundleIDs = defaults.stringArray(forKey: Key.excludedBundleIDs) ?? Self.defaultExcludedBundleIDs
        isMenuBarIconVisible = defaults.object(forKey: Key.isMenuBarIconVisible) as? Bool ?? true
    }
}
