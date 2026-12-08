//
//  MenuBarLabel.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Значок в меню-баре; модели читаются здесь, чтобы обновлялся только он.
struct MenuBarLabel: View {
    /// Настройки: общий переключатель.
    let settings: AppSettings
    /// Пауза.
    let pauseController: PauseController
    /// Разрешения.
    let permissions: PermissionsViewModel

    var body: some View {
        let state = MenuBarIconState(
            isEnabled: settings.isEnabled,
            isPaused: pauseController.state.isPaused,
            areAllPermissionsGranted: permissions.areAllGranted
        )
        Image(systemName: state.symbolName)
            .opacity(state.opacity)
            .accessibilityLabel(Text(verbatim: "KeySwap"))
    }
}
