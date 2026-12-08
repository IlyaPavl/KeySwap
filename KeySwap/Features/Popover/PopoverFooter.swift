//
//  PopoverFooter.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import AppKit
import SwiftUI

/// Нижняя панель окна: настройки и выход.
struct PopoverFooter: View {
    /// Расстояние между кнопками.
    private static let buttonSpacing: CGFloat = 8

    /// Окно настроек.
    @Environment(SettingsWindowController.self) private var settingsWindow

    var body: some View {
        GlassEffectContainer(spacing: Self.buttonSpacing) {
            HStack(spacing: Self.buttonSpacing) {
                Spacer()
                Button(.popoverSettings, systemImage: "gearshape", action: settingsWindow.show)
                    .help(Text(.popoverSettings))
                Button(.popoverQuit, systemImage: "power") {
                    NSApplication.shared.terminate(nil)
                }
                .help(Text(.popoverQuit))
            }
            .buttonStyle(GlassIconButtonStyle())
        }
    }
}
