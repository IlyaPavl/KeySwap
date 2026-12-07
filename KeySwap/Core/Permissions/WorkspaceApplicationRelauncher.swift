//
//  WorkspaceApplicationRelauncher.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import AppKit

/// Перезапуск через `NSWorkspace`.
struct WorkspaceApplicationRelauncher: ApplicationRelaunching {
    /// Запуск приложений.
    let workspace: NSWorkspace
    /// Пакет KeySwap.
    let bundleURL: URL

    func relaunch() async throws {
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.createsNewApplicationInstance = true
        try await workspace.openApplication(at: bundleURL, configuration: configuration)
        NSApplication.shared.terminate(nil)
    }
}
