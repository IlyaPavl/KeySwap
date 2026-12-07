//
//  KeyboardEventTap.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import CoreGraphics
import Foundation

/// Перехват клавиатуры и мыши только на чтение.
///
/// Тап создаётся с `.listenOnly`: он видит события, но не может изменить
/// или задержать ни одно из них. Нужен доступ «Мониторинг ввода».
final class KeyboardEventTap {
    /// Получатель событий.
    var onEvent: ((KeyboardEvent) -> Void)?

    /// Метка собственных событий KeySwap.
    fileprivate let marker: SyntheticEventMarker
    /// Порт тапа.
    private var machPort: CFMachPort?
    /// Источник тапа в главном цикле.
    private var runLoopSource: CFRunLoopSource?

    /// Работает ли перехват.
    var isRunning: Bool {
        machPort != nil
    }

    init(marker: SyntheticEventMarker) {
        self.marker = marker
    }

    isolated deinit {
        stop()
    }

    /// Запускает перехват. `false`, если система не дала доступ.
    @discardableResult
    func start() -> Bool {
        guard !isRunning else {
            return true
        }
        let mask = Self.eventTypes.reduce(CGEventMask(0)) { mask, type in
            mask | (CGEventMask(1) << type.rawValue)
        }
        guard let port = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .tailAppendEventTap,
            options: .listenOnly,
            eventsOfInterest: mask,
            callback: keyboardEventTapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            return false
        }
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        machPort = port
        runLoopSource = source
        return true
    }

    /// Останавливает перехват.
    func stop() {
        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }
        if let machPort {
            CFMachPortInvalidate(machPort)
        }
        runLoopSource = nil
        machPort = nil
    }

    /// Типы событий, которые слушает тап.
    private static let eventTypes: [CGEventType] = [
        .keyDown, .flagsChanged, .leftMouseDown, .rightMouseDown, .otherMouseDown,
    ]

    /// Разбирает событие системы, уже переведённое в `KeyboardEvent`.
    fileprivate func handle(_ type: CGEventType, keyboardEvent: KeyboardEvent?) {
        switch type {
        case .tapDisabledByTimeout, .tapDisabledByUserInput:
            if let machPort {
                CGEvent.tapEnable(tap: machPort, enable: true)
            }
        default:
            if let keyboardEvent {
                onEvent?(keyboardEvent)
            }
        }
    }
}

/// Функция обратного вызова тапа. Тап добавлен в главный цикл, поэтому вызов приходит на главном потоке.
private nonisolated func keyboardEventTapCallback(
    proxy: CGEventTapProxy,
    type: CGEventType,
    event: CGEvent,
    userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    guard let userInfo else {
        return Unmanaged.passUnretained(event)
    }
    let tap = Unmanaged<KeyboardEventTap>.fromOpaque(userInfo).takeUnretainedValue()
    // `CGEvent` нельзя передавать между изоляциями, поэтому событие разбирается здесь.
    let keyboardEvent = tap.marker.isMarking(event) ? nil : KeyboardEvent(event, of: type)
    MainActor.assumeIsolated {
        tap.handle(type, keyboardEvent: keyboardEvent)
    }
    return Unmanaged.passUnretained(event)
}

nonisolated private extension KeyboardEvent {
    /// Максимальная длина строки, которую печатает одно нажатие.
    static let maxCharactersPerKeyPress = 8

    /// Событие KeySwap из события Quartz; `nil` для неинтересных типов.
    init?(_ event: CGEvent, of type: CGEventType) {
        switch type {
        case .keyDown:
            let keyPress = KeyPress(
                keyCode: UInt16(event.getIntegerValueField(.keyboardEventKeycode)),
                characters: Self.characters(of: event),
                modifiers: ModifierKeys(cgFlags: event.flags)
            )
            self = .keyDown(keyPress)
        case .flagsChanged:
            self = .modifiersChanged(ModifierKeys(cgFlags: event.flags))
        case .leftMouseDown, .rightMouseDown, .otherMouseDown:
            self = .pointerDown
        default:
            return nil
        }
    }

    /// Символы, напечатанные нажатием в текущей раскладке.
    static func characters(of event: CGEvent) -> String {
        var length = 0
        var buffer = [UniChar](repeating: 0, count: maxCharactersPerKeyPress)
        event.keyboardGetUnicodeString(
            maxStringLength: maxCharactersPerKeyPress,
            actualStringLength: &length,
            unicodeString: &buffer
        )
        return String(utf16CodeUnits: buffer, count: length)
    }
}
