//
//  LayoutPairResolver.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Выбирает пару раскладок: сохранённую пользователем или подходящую по умолчанию.
struct LayoutPairResolver {
    /// Пара из включённых раскладок.
    ///
    /// Сохранённые идентификаторы используются, если раскладки всё ещё включены.
    /// Иначе основная — первая латинская, вторая — первая нелатинская
    /// (или просто следующая, если нелатинских нет).
    func resolve(
        enabledLayouts: [KeyboardLayout],
        preferredPrimaryID: String?,
        preferredSecondaryID: String?
    ) -> LayoutPair? {
        let primary = layout(withID: preferredPrimaryID, in: enabledLayouts)
            ?? enabledLayouts.first(where: \.isASCIICapable)
            ?? enabledLayouts.first

        guard let primary else {
            return nil
        }

        let candidates = enabledLayouts.filter { $0 != primary }
        let secondary = layout(withID: preferredSecondaryID, in: candidates)
            ?? candidates.first(where: { !$0.isASCIICapable })
            ?? candidates.first

        guard let secondary else {
            return nil
        }
        return LayoutPair(primary: primary, secondary: secondary)
    }

    /// Раскладка с идентификатором из списка.
    private func layout(withID id: String?, in layouts: [KeyboardLayout]) -> KeyboardLayout? {
        guard let id else {
            return nil
        }
        return layouts.first { $0.id == id }
    }
}
