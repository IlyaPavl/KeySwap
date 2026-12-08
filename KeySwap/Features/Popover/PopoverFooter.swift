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

    /// Открывает окно настроек.
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        GlassEffectContainer(spacing: Self.buttonSpacing) {
            HStack(spacing: Self.buttonSpacing) {
                Spacer()
                Button(.popoverSettings, systemImage: "gearshape", action: showSettingsWindow)
                    .help(Text(.popoverSettings))
                Button(.popoverQuit, systemImage: "power") {
                    NSApplication.shared.terminate(nil)
                }
                .help(Text(.popoverQuit))
            }
            .buttonStyle(GlassIconButtonStyle())
        }
    }

    /// Выводит приложение на передний план и открывает настройки.
    private func showSettingsWindow() {
        NSApplication.shared.activate()
        openSettings()
    }
}
