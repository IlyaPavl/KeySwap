//
//  CarbonHotKey.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Carbon.HIToolbox
import Foundation

/// Глобальное сочетание клавиш через `RegisterEventHotKey`.
///
/// Система сама забирает нажатие у активного приложения, поэтому
/// сочетание вроде ⌥Space не напечатает пробел.
final class CarbonHotKey {
    /// Ошибка регистрации.
    enum RegistrationError: LocalizedError {
        /// Сочетание уже занято macOS или другим приложением.
        case unavailable

        var errorDescription: String? {
            String(localized: "This shortcut is already used by macOS or another app.")
        }
    }

    /// Подпись сочетаний KeySwap: `KSWP`.
    private static let signature = OSType(0x4B53_5750)

    /// Вызывается при нажатии сочетания.
    var onPress: (() -> Void)?

    /// Зарегистрированное сочетание.
    private var hotKeyRef: EventHotKeyRef?
    /// Обработчик событий Carbon.
    private var handlerRef: EventHandlerRef?

    isolated deinit {
        unregister()
        if let handlerRef {
            RemoveEventHandler(handlerRef)
        }
    }

    /// Регистрирует сочетание вместо предыдущего.
    func register(_ combination: KeyCombination) throws {
        unregister()
        installHandlerIfNeeded()

        let identifier = EventHotKeyID(signature: Self.signature, id: 1)
        let status = RegisterEventHotKey(
            UInt32(combination.keyCode),
            combination.modifiers.carbonFlags,
            identifier,
            GetApplicationEventTarget(),
            0,
            &hotKeyRef
        )
        guard status == noErr else {
            hotKeyRef = nil
            throw RegistrationError.unavailable
        }
    }

    /// Снимает сочетание.
    func unregister() {
        guard let hotKeyRef else {
            return
        }
        UnregisterEventHotKey(hotKeyRef)
        self.hotKeyRef = nil
    }

    /// Устанавливает обработчик нажатий один раз.
    private func installHandlerIfNeeded() {
        guard handlerRef == nil else {
            return
        }
        var eventType = EventTypeSpec(
            eventClass: OSType(kEventClassKeyboard),
            eventKind: UInt32(kEventHotKeyPressed)
        )
        InstallEventHandler(
            GetApplicationEventTarget(),
            carbonHotKeyHandler,
            1,
            &eventType,
            Unmanaged.passUnretained(self).toOpaque(),
            &handlerRef
        )
    }

    /// Передаёт нажатие получателю.
    fileprivate func handlePress() {
        onPress?()
    }
}

/// Обработчик Carbon. События приложения приходят на главном потоке.
private nonisolated func carbonHotKeyHandler(
    _ handler: EventHandlerCallRef?,
    _ event: EventRef?,
    _ userData: UnsafeMutableRawPointer?
) -> OSStatus {
    guard let userData else {
        return OSStatus(eventNotHandledErr)
    }
    let hotKey = Unmanaged<CarbonHotKey>.fromOpaque(userData).takeUnretainedValue()
    MainActor.assumeIsolated {
        hotKey.handlePress()
    }
    return noErr
}
