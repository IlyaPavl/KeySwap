//
//  PermissionsChecking.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Проверка и запрос системных разрешений.
protocol PermissionsChecking {
    /// Выдано ли разрешение.
    func isGranted(_ permission: Permission) -> Bool
    /// Показывает системный запрос разрешения.
    func request(_ permission: Permission)
}
