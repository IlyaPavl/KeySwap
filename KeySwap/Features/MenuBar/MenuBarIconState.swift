//
//  MenuBarIconState.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Вид значка в меню-баре.
enum MenuBarIconState: Equatable {
    /// KeySwap работает.
    case active
    /// Выключен или на паузе.
    case inactive
    /// Не хватает системных разрешений.
    case needsPermissions

    init(isEnabled: Bool, isPaused: Bool, areAllPermissionsGranted: Bool) {
        if !areAllPermissionsGranted {
            self = .needsPermissions
        } else if !isEnabled || isPaused {
            self = .inactive
        } else {
            self = .active
        }
    }

    /// SF Symbol значка.
    var symbolName: String {
        switch self {
        case .active:
            "globe.desk.fill"
        case .inactive:
            "globe.desk"
        case .needsPermissions:
            "exclamationmark.triangle"
        }
    }

    /// Непрозрачность значка.
    var opacity: Double {
        self == .inactive ? 0.5 : 1
    }
}
