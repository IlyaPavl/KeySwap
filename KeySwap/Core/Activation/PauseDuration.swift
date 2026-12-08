//
//  PauseDuration.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation

/// На сколько приостановить KeySwap.
enum PauseDuration: CaseIterable, Identifiable, Sendable {
    case fifteenMinutes
    case oneHour
    case untilRelaunch

    var id: Self { self }

    /// Длительность паузы; `nil` — до перезапуска приложения.
    var interval: Duration? {
        switch self {
        case .fifteenMinutes:
            .seconds(15 * 60)
        case .oneHour:
            .seconds(60 * 60)
        case .untilRelaunch:
            nil
        }
    }

    /// Название для меню.
    var title: LocalizedStringResource {
        switch self {
        case .fifteenMinutes:
            .pauseFifteenMinutes
        case .oneHour:
            .pauseOneHour
        case .untilRelaunch:
            .pauseUntilRelaunch
        }
    }
}
