//
//  AccessibilityTextSelection.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import AppKit
import ApplicationServices

/// Выделенный текст через Accessibility. Буфер обмена не используется.
///
/// Поле с фокусом ищется в активном приложении: системный элемент
/// отдаёт его не всем приложениям. Electron-приложения строят дерево
/// Accessibility только по запросу `AXManualAccessibility`.
struct AccessibilityTextSelection: TextSelectionAccess {
    /// Атрибут Electron, включающий дерево Accessibility.
    private static let manualAccessibilityAttribute = "AXManualAccessibility" as CFString

    /// Активное приложение.
    let workspace: NSWorkspace

    func selectedText() -> String? {
        guard let element = focusedElement() else {
            return nil
        }
        let text = selectedTextAttribute(of: element) ?? textInSelectedRange(of: element)
        guard let text, !text.isEmpty else {
            return nil
        }
        return text
    }

    /// Выделение из атрибута `AXSelectedText`.
    private func selectedTextAttribute(of element: AXUIElement) -> String? {
        attribute(kAXSelectedTextAttribute, of: element) as? String
    }

    /// Выделение по диапазону: для полей, которые не отдают `AXSelectedText`.
    private func textInSelectedRange(of element: AXUIElement) -> String? {
        guard let range = attribute(kAXSelectedTextRangeAttribute, of: element) else {
            return nil
        }
        var value: CFTypeRef?
        let status = AXUIElementCopyParameterizedAttributeValue(
            element,
            kAXStringForRangeParameterizedAttribute as CFString,
            range,
            &value
        )
        guard status == .success else {
            return nil
        }
        return value as? String
    }

    /// Элемент интерфейса с фокусом ввода в активном приложении.
    private func focusedElement() -> AXUIElement? {
        guard let application = workspace.frontmostApplication else {
            return nil
        }
        let applicationElement = AXUIElementCreateApplication(application.processIdentifier)
        AXUIElementSetAttributeValue(applicationElement, Self.manualAccessibilityAttribute, kCFBooleanTrue)
        guard let value = attribute(kAXFocusedUIElementAttribute, of: applicationElement),
              CFGetTypeID(value) == AXUIElementGetTypeID() else {
            return nil
        }
        return unsafeDowncast(value, to: AXUIElement.self)
    }

    /// Значение атрибута; `nil`, если элемент его не отдаёт.
    private func attribute(_ name: String, of element: AXUIElement) -> CFTypeRef? {
        var value: CFTypeRef?
        let status = AXUIElementCopyAttributeValue(element, name as CFString, &value)
        guard status == .success else {
            return nil
        }
        return value
    }
}
