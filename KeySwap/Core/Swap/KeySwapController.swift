//
//  KeySwapController.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation

/// Связывает перехват ввода, сочетание клавиш и исправление текста.
final class KeySwapController {
    /// Как часто пробовать запустить перехват, пока нет разрешения.
    private static let eventTapRetryInterval: Duration = .seconds(2)

    /// Перехват клавиатуры и мыши.
    private let eventTap: KeyboardEventTap
    /// Сочетание исправления.
    private let shortcutMonitor: ActivationShortcutMonitor
    /// Включение сохранённого сочетания.
    private let shortcutController: ShortcutController
    /// Исправление текста.
    private let swapper: TextSwapper
    /// Когда KeySwap активен.
    private let policy: ActivationPolicy
    /// Активное приложение.
    private let frontmostApplication: FrontmostApplicationObserver

    /// Повторные попытки запустить перехват.
    private var eventTapRetryTask: Task<Void, Never>?

    init(
        eventTap: KeyboardEventTap,
        shortcutMonitor: ActivationShortcutMonitor,
        shortcutController: ShortcutController,
        swapper: TextSwapper,
        policy: ActivationPolicy,
        frontmostApplication: FrontmostApplicationObserver
    ) {
        self.eventTap = eventTap
        self.shortcutMonitor = shortcutMonitor
        self.shortcutController = shortcutController
        self.swapper = swapper
        self.policy = policy
        self.frontmostApplication = frontmostApplication
    }

    /// Запускает KeySwap.
    func start() {
        eventTap.onEvent = { [weak self] event in
            self?.handle(event)
        }
        shortcutMonitor.onTrigger = { [weak self] in
            self?.handleShortcut()
        }
        frontmostApplication.onChange = { [weak self] in
            self?.swapper.reset()
        }
        shortcutController.resume()
        startEventTap()
    }

    /// Запускает перехват; пока разрешения нет, повторяет попытки.
    private func startEventTap() {
        guard !eventTap.start() else {
            return
        }
        eventTapRetryTask = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: Self.eventTapRetryInterval)
                guard let self, !self.eventTap.start() else {
                    return
                }
            }
        }
    }

    /// Разбирает событие перехвата.
    private func handle(_ event: KeyboardEvent) {
        guard isActive else {
            swapper.reset()
            return
        }
        let date = Date.now
        let isShortcutPress = shortcutMonitor.handle(event, at: date)
        guard !isShortcutPress else {
            return
        }
        swapper.record(event, at: date)
    }

    /// Исправляет текст по сочетанию.
    private func handleShortcut() {
        guard isActive else {
            return
        }
        Task {
            await swapper.swap()
        }
    }

    /// Должен ли KeySwap сейчас реагировать на ввод.
    private var isActive: Bool {
        policy.isActive(in: frontmostApplication.bundleIdentifier)
    }
}
