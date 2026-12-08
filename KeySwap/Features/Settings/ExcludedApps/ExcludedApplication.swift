//
//  ExcludedApplication.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import AppKit

/// Приложение из списка исключений.
struct ExcludedApplication: Identifiable {
    /// Bundle ID.
    let id: String
    /// Название; bundle ID, если приложение не установлено.
    let name: String
    /// Значок; `nil`, если приложение не установлено.
    let icon: NSImage?
}
