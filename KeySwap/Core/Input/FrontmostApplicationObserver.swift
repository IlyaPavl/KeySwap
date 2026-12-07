//
//  FrontmostApplicationObserver.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import AppKit

/// Следит за активным приложением.
final class FrontmostApplicationObserver {
    /// Вызывается при переключении на другое приложение.
    var onChange: (() -> Void)?

    /// Bundle ID активного приложения.
    private(set) var bundleIdentifier: String?

    /// Центр уведомлений `NSWorkspace`.
    private let notificationCenter: NotificationCenter
    /// Подписка на уведомление об активации.
    private var observation: (any NSObjectProtocol)?

    init(workspace: NSWorkspace) {
        notificationCenter = workspace.notificationCenter
        bundleIdentifier = workspace.frontmostApplication?.bundleIdentifier
        observation = notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            let application = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication
            let bundleIdentifier = application?.bundleIdentifier
            MainActor.assumeIsolated {
                self?.applicationDidActivate(bundleIdentifier)
            }
        }
    }

    isolated deinit {
        if let observation {
            notificationCenter.removeObserver(observation)
        }
    }

    /// Запоминает новое активное приложение.
    private func applicationDidActivate(_ bundleIdentifier: String?) {
        self.bundleIdentifier = bundleIdentifier
        onChange?()
    }
}
