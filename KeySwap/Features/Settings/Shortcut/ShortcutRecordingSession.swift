//
//  ShortcutRecordingSession.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import AppKit
import Carbon.HIToolbox
import Observation

/// Запись нового сочетания в окне настроек.
///
/// Принимает обычную клавишу с модификаторами (⌥Space) или одни модификаторы (⌃⌥):
/// их нужно зажать вместе и отпустить, не нажимая ничего другого.
/// Пока идёт запись, текущее сочетание отключено, чтобы его можно было записать снова.
@Observable
final class ShortcutRecordingSession {
    /// Минимум модификаторов в сочетании без обычной клавиши.
    private static let minimumModifierCount = 2

    /// Идёт ли запись.
    private(set) var isRecording = false
    /// Подсказка, если нажатое сочетание не подходит.
    private(set) var hint: LocalizedStringResource?

    /// Сочетание клавиш.
    @ObservationIgnored private let shortcutController: ShortcutController
    /// Локальный монитор событий окна.
    @ObservationIgnored private var monitor: Any?
    /// Наибольший набор модификаторов, зажатых одновременно.
    @ObservationIgnored private var peakModifiers: ModifierKeys = []

    init(shortcutController: ShortcutController) {
        self.shortcutController = shortcutController
    }

    isolated deinit {
        cancel()
    }

    /// Начинает запись.
    func start() {
        guard !isRecording else {
            return
        }
        isRecording = true
        hint = nil
        peakModifiers = []
        shortcutController.suspend()
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged]) { [weak self] event in
            let isHandled = MainActor.assumeIsolated {
                self?.handle(event) ?? false
            }
            return isHandled ? nil : event
        }
    }

    /// Отменяет запись и возвращает прежнее сочетание.
    func cancel() {
        guard isRecording else {
            return
        }
        stop()
        shortcutController.resume()
    }

    /// Разбирает событие окна.
    private func handle(_ event: NSEvent) -> Bool {
        switch event.type {
        case .keyDown:
            handleKeyDown(event)
            return true
        case .flagsChanged:
            handleModifiersChange(ModifierKeys(eventFlags: event.modifierFlags))
            return false
        default:
            return false
        }
    }

    /// Нажатие обычной клавиши: сочетание с модификаторами или отмена по Esc.
    private func handleKeyDown(_ event: NSEvent) {
        let modifiers = ModifierKeys(eventFlags: event.modifierFlags)
        peakModifiers = []

        if Int(event.keyCode) == kVK_Escape, modifiers.isEmpty {
            cancel()
            return
        }
        let hasRequiredModifier = !modifiers.intersection([.command, .option, .control]).isEmpty
        guard hasRequiredModifier,
              let keyName = KeyNameFormatter.name(keyCode: event.keyCode, characters: event.charactersIgnoringModifiers) else {
            hint = .shortcutHintAddModifier
            return
        }
        let combination = KeyCombination(keyCode: event.keyCode, modifiers: modifiers, keyName: keyName)
        finish(with: .keyCombination(combination))
    }

    /// Изменение модификаторов: сочетание фиксируется, когда все они отпущены.
    private func handleModifiersChange(_ modifiers: ModifierKeys) {
        guard modifiers.isEmpty else {
            peakModifiers.formUnion(modifiers)
            return
        }
        let recorded = peakModifiers
        peakModifiers = []
        guard recorded.count >= Self.minimumModifierCount else {
            if !recorded.isEmpty {
                hint = .shortcutHintTwoModifiers
            }
            return
        }
        finish(with: .modifiers(recorded))
    }

    /// Применяет записанное сочетание.
    private func finish(with shortcut: Shortcut) {
        stop()
        shortcutController.update(shortcut)
    }

    /// Снимает монитор.
    private func stop() {
        if let monitor {
            NSEvent.removeMonitor(monitor)
        }
        monitor = nil
        isRecording = false
        hint = nil
    }
}
