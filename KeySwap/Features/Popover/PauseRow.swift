//
//  PauseRow.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Строка паузы: меню длительности или время возобновления.
struct PauseRow: View {
    /// Пауза.
    @Environment(PauseController.self) private var pauseController

    var body: some View {
        let state = pauseController.state
        PanelRow(title: .pauseTitle, symbol: "pause.circle", tint: state.isPaused ? .orange : .secondary) {
            switch state {
            case .running:
                PauseMenu()
            case .paused(let date):
                PauseResumeControl(label: Text(.pauseUntil(date.formatted(date: .omitted, time: .shortened))))
            case .pausedUntilRelaunch:
                PauseResumeControl(label: Text(.pauseUntilRelaunch))
            }
        }
    }
}
