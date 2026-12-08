//
//  PauseResumeControl.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Время окончания паузы и кнопка возобновления.
struct PauseResumeControl: View {
    /// Когда закончится пауза.
    let label: Text

    /// Пауза.
    @Environment(PauseController.self) private var pauseController

    var body: some View {
        HStack(spacing: 8) {
            label
                .foregroundStyle(.secondary)
                .monospacedDigit()
            Button(.pauseResume, action: pauseController.resume)
                .controlSize(.small)
        }
    }
}
