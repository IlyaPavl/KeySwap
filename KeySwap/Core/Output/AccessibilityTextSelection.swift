//
//  AccessibilityTextSelection.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import ApplicationServices

/// Выделенный текст через Accessibility. Буфер обмена не используется.
///
/// Нативные поля (TextEdit, Notes, Safari) отдают выделение, многие Electron-приложения — нет.
struct AccessibilityTextSelection: TextSelectionAccess {
    func selectedText() -> String? {
        guard let element = focusedElement() else {
            return nil
        }
        var value: CFTypeRef?
        let status = AXUIElementCopyAttributeValue(element, kAXSelectedTextAttribute as CFString, &value)
        guard status == .success, let text = value as? String, !text.isEmpty else {
            return nil
        }
        return text
    }

    func replaceSelectedText(with text: String) -> Bool {
        guard let element = focusedElement() else {
            return false
        }
        let status = AXUIElementSetAttributeValue(element, kAXSelectedTextAttribute as CFString, text as CFString)
        return status == .success
    }

    /// Элемент интерфейса с фокусом ввода.
    private func focusedElement() -> AXUIElement? {
        let systemWide = AXUIElementCreateSystemWide()
        var value: CFTypeRef?
        let status = AXUIElementCopyAttributeValue(systemWide, kAXFocusedUIElementAttribute as CFString, &value)
        guard status == .success, let value, CFGetTypeID(value) == AXUIElementGetTypeID() else {
            return nil
        }
        return unsafeDowncast(value, to: AXUIElement.self)
    }
}
