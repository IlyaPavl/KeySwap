//
//  PauseController.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation
import Observation

/// Временная приостановка KeySwap из меню. Состояние не сохраняется между запусками.
@Observable
final class PauseController {
    /// Текущее состояние.
    private(set) var state = PauseState.running

    /// Задача автоматического возобновления.
    @ObservationIgnored private var resumeTask: Task<Void, Never>?

    /// Приостанавливает KeySwap.
    func pause(for duration: PauseDuration) {
        resumeTask?.cancel()
        guard let interval = duration.interval else {
            state = .pausedUntilRelaunch
            return
        }
        state = .paused(until: .now.addingTimeInterval(interval.timeInterval))
        resumeTask = Task { [weak self] in
            try? await Task.sleep(for: interval)
            guard !Task.isCancelled else {
                return
            }
            self?.resume()
        }
    }

    /// Возобновляет работу.
    func resume() {
        resumeTask?.cancel()
        resumeTask = nil
        state = .running
    }
}

private extension Duration {
    /// Длительность в секундах.
    var timeInterval: TimeInterval {
        TimeInterval(components.seconds) + TimeInterval(components.attoseconds) / 1e18
    }
}
