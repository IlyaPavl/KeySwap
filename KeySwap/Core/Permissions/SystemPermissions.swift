//
//  SystemPermissions.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import ApplicationServices
import CoreGraphics

/// Разрешения через системные API.
struct SystemPermissions: PermissionsChecking {
    func isGranted(_ permission: Permission) -> Bool {
        switch permission {
        case .inputMonitoring:
            CGPreflightListenEventAccess()
        case .accessibility:
            AXIsProcessTrusted()
        }
    }

    func request(_ permission: Permission) {
        switch permission {
        case .inputMonitoring:
            CGRequestListenEventAccess()
        case .accessibility:
            let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
            AXIsProcessTrustedWithOptions(options)
        }
    }
}
