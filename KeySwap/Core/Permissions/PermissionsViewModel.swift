//
//  PermissionsViewModel.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import AppKit
import Observation

/// Состояние разрешений для интерфейса.
@Observable
final class PermissionsViewModel {
    /// Разрешения, которых пока нет.
    private(set) var missingPermissions: [Permission] = []
    /// Запрошенные разрешения, которые заработают только после перезапуска.
    private(set) var permissionsAwaitingRelaunch: Set<Permission> = []

    /// Проверка разрешений.
    @ObservationIgnored private let permissions: any PermissionsChecking
    /// Открытие Системных настроек.
    @ObservationIgnored private let workspace: NSWorkspace
    /// Перезапуск приложения.
    @ObservationIgnored private let relauncher: any ApplicationRelaunching
    /// Периодическая проверка, пока разрешений не хватает.
    @ObservationIgnored private var monitoringTask: Task<Void, Never>?

    /// Как часто перепроверять разрешения, пока их не хватает.
    private static let monitoringInterval: Duration = .seconds(2)

    init(permissions: any PermissionsChecking, workspace: NSWorkspace, relauncher: any ApplicationRelaunching) {
        self.permissions = permissions
        self.workspace = workspace
        self.relauncher = relauncher
        refresh()
    }

    /// Выданы ли все разрешения.
    var areAllGranted: Bool {
        missingPermissions.isEmpty
    }

    /// Перепроверяет разрешения.
    func refresh() {
        missingPermissions = Permission.allCases.filter { !permissions.isGranted($0) }
    }

    /// Перепроверяет разрешения, пока все не будут выданы: значок в меню-баре обновится сам.
    func startMonitoring() {
        guard monitoringTask == nil else {
            return
        }
        monitoringTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: Self.monitoringInterval)
                guard let self, !self.areAllGranted else {
                    return
                }
                self.refresh()
            }
        }
    }

    /// Запрашивает разрешение и открывает нужный раздел настроек.
    func grant(_ permission: Permission) {
        permissions.request(permission)
        if permission.requiresRelaunch {
            permissionsAwaitingRelaunch.insert(permission)
        }
        if let url = permission.settingsURL {
            workspace.open(url)
        }
    }

    /// Нужно ли перезапустить KeySwap, чтобы выданное разрешение заработало.
    func isAwaitingRelaunch(_ permission: Permission) -> Bool {
        permissionsAwaitingRelaunch.contains(permission)
    }

    /// Перезапускает KeySwap; при ошибке текущий экземпляр продолжает работать.
    func relaunch() {
        Task {
            try? await relauncher.relaunch()
        }
    }
}
