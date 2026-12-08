//
//  PauseMenu.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Меню выбора длительности паузы.
struct PauseMenu: View {
    /// Пауза.
    @Environment(PauseController.self) private var pauseController

    var body: some View {
        Menu("Pause for…") {
            ForEach(PauseDuration.allCases) { duration in
                Button {
                    pauseController.pause(for: duration)
                } label: {
                    Text(duration.title)
                }
            }
        }
        .menuStyle(.button)
        .controlSize(.small)
        .fixedSize()
    }
}
