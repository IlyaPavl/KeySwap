//
//  PauseState.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation

/// Состояние паузы.
enum PauseState: Equatable, Sendable {
    /// KeySwap работает.
    case running
    /// Пауза до указанного момента.
    case paused(until: Date)
    /// Пауза до перезапуска приложения.
    case pausedUntilRelaunch

    /// Приостановлен ли KeySwap.
    var isPaused: Bool {
        self != .running
    }
}
