//
//  PermissionRow.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Строка недостающего разрешения с пояснением.
struct PermissionRow: View {
    /// Разрешение.
    let permission: Permission
    /// Показывать ли разделитель сверху.
    let showsDivider: Bool

    /// Разрешения.
    @Environment(PermissionsViewModel.self) private var permissions

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            if showsDivider {
                Divider()
            }
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                    .frame(width: 18)
                    .accessibilityHidden(true)
                Text(permission.title)
                Spacer(minLength: 12)
                if permissions.isAwaitingRelaunch(permission) {
                    Button(.permissionsRelaunch, action: permissions.relaunch)
                        .controlSize(.small)
                        .help(Text(.permissionsRelaunchHelp))
                } else {
                    Button(.permissionsGrant) {
                        permissions.grant(permission)
                    }
                    .controlSize(.small)
                }
            }
            Text(permission.purpose)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.leading, 26)
        }
        .padding(.vertical, 8)
    }
}
