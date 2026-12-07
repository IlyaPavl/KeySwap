//
//  ApplicationRelaunching.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Перезапуск KeySwap.
protocol ApplicationRelaunching {
    /// Запускает новый экземпляр приложения и завершает текущий.
    func relaunch() async throws
}
