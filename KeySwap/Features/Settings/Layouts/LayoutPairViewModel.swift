//
//  LayoutPairViewModel.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Observation

/// Включённые раскладки и выбранная пара.
@Observable
final class LayoutPairViewModel {
    /// Раскладки, включённые в системе.
    private(set) var layouts: [KeyboardLayout] = []

    /// Раскладки системы.
    @ObservationIgnored private let catalog: any KeyboardLayoutCatalog
    /// Выбор пары.
    @ObservationIgnored private let resolver: LayoutPairResolver
    /// Сохранённый выбор.
    private let settings: AppSettings

    init(catalog: any KeyboardLayoutCatalog, resolver: LayoutPairResolver, settings: AppSettings) {
        self.catalog = catalog
        self.resolver = resolver
        self.settings = settings
        reload()
    }

    /// Пара, которая используется сейчас.
    var pair: LayoutPair? {
        resolver.resolve(
            enabledLayouts: layouts,
            preferredPrimaryID: settings.primaryLayoutID,
            preferredSecondaryID: settings.secondaryLayoutID
        )
    }

    /// Основная раскладка для `Picker`.
    var primaryLayoutID: String? {
        get { pair?.primary.id }
        set { settings.primaryLayoutID = newValue }
    }

    /// Вторая раскладка для `Picker`.
    var secondaryLayoutID: String? {
        get { pair?.secondary.id }
        set { settings.secondaryLayoutID = newValue }
    }

    /// Раскладки, которые можно выбрать второй: все, кроме основной.
    var secondaryCandidates: [KeyboardLayout] {
        layouts.filter { $0.id != primaryLayoutID }
    }

    /// Перечитывает включённые раскладки.
    func reload() {
        layouts = catalog.enabledLayouts()
    }
}
