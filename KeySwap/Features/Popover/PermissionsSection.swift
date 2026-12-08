//
//  PermissionsSection.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Карточка недостающих разрешений.
struct PermissionsSection: View {
    /// Разрешения.
    @Environment(PermissionsViewModel.self) private var permissions

    var body: some View {
        let missingPermissions = permissions.missingPermissions
        PanelSection(title: .permissionsTitle) {
            ForEach(missingPermissions) { permission in
                PermissionRow(permission: permission, showsDivider: permission != missingPermissions.first)
            }
        }
    }
}
