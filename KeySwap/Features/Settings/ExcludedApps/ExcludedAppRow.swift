//
//  ExcludedAppRow.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Строка исключённого приложения.
struct ExcludedAppRow: View {
    /// Размер значка приложения.
    private static let iconSize: CGFloat = 20

    /// Приложение.
    let application: ExcludedApplication

    /// Список исключений.
    @Environment(ExcludedAppsViewModel.self) private var viewModel

    var body: some View {
        HStack(spacing: 8) {
            if let icon = application.icon {
                Image(nsImage: icon)
                    .resizable()
                    .frame(width: Self.iconSize, height: Self.iconSize)
            } else {
                Image(systemName: "app.dashed")
                    .frame(width: Self.iconSize, height: Self.iconSize)
                    .foregroundStyle(.secondary)
            }
            Text(verbatim: application.name)
            Spacer()
            Button(.excludedAppsRemove, systemImage: "minus.circle") {
                viewModel.removeApplication(withID: application.id)
            }
            .labelStyle(.iconOnly)
            .buttonStyle(.borderless)
            .help(Text(.excludedAppsRemove))
        }
    }
}
