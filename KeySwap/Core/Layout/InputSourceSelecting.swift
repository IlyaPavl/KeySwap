//
//  InputSourceSelecting.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Текущая раскладка системы и её переключение.
protocol InputSourceSelecting {
    /// Идентификатор активной раскладки.
    func currentLayoutID() -> String?
    /// Делает раскладку активной.
    func selectLayout(withID id: String)
}
