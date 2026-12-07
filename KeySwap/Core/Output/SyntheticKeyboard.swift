//
//  SyntheticKeyboard.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Carbon.HIToolbox
import CoreGraphics

/// Печатает текст синтетическими событиями клавиатуры, не трогая буфер обмена.
///
/// Символы передаются строкой через `keyboardSetUnicodeString`, поэтому
/// результат не зависит от текущей раскладки. Нужен доступ «Универсальный доступ».
struct SyntheticKeyboard: TextOutput {
    /// Сколько символов отправлять одним событием.
    private static let charactersPerEvent = 20
    /// Пауза между событиями, чтобы приложение успело их обработать.
    private static let eventInterval: Duration = .milliseconds(2)
    /// Сколько ждать отпускания модификаторов.
    private static let modifiersReleaseTimeout: Duration = .milliseconds(600)
    /// Шаг проверки модификаторов.
    private static let modifiersPollInterval: Duration = .milliseconds(10)

    /// Метка собственных событий.
    let marker: SyntheticEventMarker

    func waitForModifiersRelease() async {
        let clock = ContinuousClock()
        let deadline = clock.now + Self.modifiersReleaseTimeout
        while clock.now < deadline, Self.areModifiersPressed() {
            try? await Task.sleep(for: Self.modifiersPollInterval)
        }
    }

    func deleteBackward(count: Int) async {
        for _ in 0..<count {
            postKey(code: CGKeyCode(kVK_Delete), unicode: [])
            try? await Task.sleep(for: Self.eventInterval)
        }
    }

    func type(_ text: String) async {
        for chunk in text.chunked(into: Self.charactersPerEvent) {
            postKey(code: 0, unicode: Array(chunk.utf16))
            try? await Task.sleep(for: Self.eventInterval)
        }
    }

    /// Отправляет нажатие и отпускание клавиши.
    private func postKey(code: CGKeyCode, unicode: [UniChar]) {
        guard let source = CGEventSource(stateID: .privateState) else {
            return
        }
        source.userData = marker.value

        for isKeyDown in [true, false] {
            guard let event = CGEvent(keyboardEventSource: source, virtualKey: code, keyDown: isKeyDown) else {
                continue
            }
            event.flags = []
            if !unicode.isEmpty {
                event.keyboardSetUnicodeString(stringLength: unicode.count, unicodeString: unicode)
            }
            event.post(tap: .cghidEventTap)
        }
    }

    /// Зажат ли сейчас хотя бы один модификатор.
    private static func areModifiersPressed() -> Bool {
        let flags = CGEventSource.flagsState(.hidSystemState)
        return !ModifierKeys(cgFlags: flags).isEmpty
    }
}

private extension String {
    /// Делит строку на куски по `size` символов, не разрывая составные символы.
    func chunked(into size: Int) -> [String] {
        stride(from: 0, to: count, by: size).map { offset in
            let start = index(startIndex, offsetBy: offset)
            let end = index(start, offsetBy: size, limitedBy: endIndex) ?? endIndex
            return String(self[start..<end])
        }
    }
}
