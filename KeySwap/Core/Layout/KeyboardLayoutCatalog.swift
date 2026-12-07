//
//  KeyboardLayoutCatalog.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Список включённых раскладок и символы на их клавишах.
protocol KeyboardLayoutCatalog {
    /// Раскладки, включённые в Системных настройках, в системном порядке.
    func enabledLayouts() -> [KeyboardLayout]
    /// Символы на клавишах раскладки; `nil`, если система не отдала данные раскладки.
    func characterTable(for layout: KeyboardLayout) -> KeyCharacterTable?
}
