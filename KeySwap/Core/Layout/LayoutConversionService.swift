//
//  LayoutConversionService.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Переводит текст в выбранной паре раскладок, читая актуальные раскладки системы.
///
/// Таблицы строятся заново при каждом переводе: это ~200 вызовов `UCKeyTranslate`,
/// зато не нужно следить за включением и выключением раскладок.
struct LayoutConversionService {
    /// Раскладки системы.
    let catalog: any KeyboardLayoutCatalog
    /// Выбор пары раскладок.
    let resolver: LayoutPairResolver
    /// Словарь для неоднозначных краёв слов.
    let wordValidator: any WordValidator
    /// Сохранённый выбор пары.
    let settings: AppSettings

    /// Переводит текст. `nil`, если пару не собрать или переводить нечего.
    func convert(_ text: String) -> LayoutConversion? {
        guard let mapping = currentMapping() else {
            return nil
        }
        let converter = LayoutConverter(mapping: mapping, wordValidator: wordValidator)
        return converter.convert(text)
    }

    /// Таблицы для текущей пары раскладок.
    private func currentMapping() -> LayoutPairMapping? {
        let pair = resolver.resolve(
            enabledLayouts: catalog.enabledLayouts(),
            preferredPrimaryID: settings.primaryLayoutID,
            preferredSecondaryID: settings.secondaryLayoutID
        )
        guard let pair,
              let primaryTable = catalog.characterTable(for: pair.primary),
              let secondaryTable = catalog.characterTable(for: pair.secondary) else {
            return nil
        }
        return LayoutPairMapping(pair: pair, primaryTable: primaryTable, secondaryTable: secondaryTable)
    }
}
