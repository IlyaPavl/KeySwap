//
//  StatusSection.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Карточка состояния: переключатель, пара раскладок и пауза.
struct StatusSection: View {
    /// Настройки.
    @Environment(AppSettings.self) private var settings

    var body: some View {
        @Bindable var settings = settings
        PanelSection(title: "Status") {
            PanelRow(title: "Enabled", symbol: "power", tint: settings.isEnabled ? .green : .secondary, showsDivider: false) {
                Toggle("Enabled", isOn: $settings.isEnabled)
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .labelsHidden()
            }
            PanelRow(title: "Layouts", symbol: "globe") {
                LayoutPairLabel()
            }
            PauseRow()
        }
    }
}
