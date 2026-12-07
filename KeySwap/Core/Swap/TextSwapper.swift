//
//  TextSwapper.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation

/// Исправляет текст, набранный не в той раскладке.
///
/// По нажатию сочетания:
/// 1. сразу после исправления — откатывает его;
/// 2. если есть выделение — переводит его;
/// 3. иначе переводит набранную фразу.
final class TextSwapper {
    /// Перевод текста между раскладками.
    private let conversionService: LayoutConversionService
    /// Печать в активное приложение.
    private let textOutput: any TextOutput
    /// Доступ к выделению.
    private let selectionAccess: any TextSelectionAccess
    /// Переключение раскладки системы.
    private let inputSourceSelector: any InputSourceSelecting
    /// Распознавание нажатий.
    private let classifier: KeyPressClassifier

    /// Набранный текст.
    private var buffer = TypingBuffer()
    /// Последнее исправление, которое ещё можно откатить.
    private var lastSwap: CompletedSwap?
    /// Идёт ли сейчас исправление.
    private var isSwapping = false
    /// Нажимал ли пользователь клавиши во время исправления.
    private var wasInterrupted = false

    init(
        conversionService: LayoutConversionService,
        textOutput: any TextOutput,
        selectionAccess: any TextSelectionAccess,
        inputSourceSelector: any InputSourceSelecting,
        classifier: KeyPressClassifier
    ) {
        self.conversionService = conversionService
        self.textOutput = textOutput
        self.selectionAccess = selectionAccess
        self.inputSourceSelector = inputSourceSelector
        self.classifier = classifier
    }

    /// Учитывает действие пользователя.
    func record(_ event: KeyboardEvent, at date: Date) {
        let action = typingAction(for: event)
        guard action != .ignore else {
            return
        }
        guard !isSwapping else {
            wasInterrupted = true
            return
        }
        buffer.apply(action, at: date)
        lastSwap = nil
    }

    /// Забывает набранный текст. Во время исправления сбрасывает и его результат.
    func reset() {
        if isSwapping {
            wasInterrupted = true
        }
        buffer.reset()
        lastSwap = nil
    }

    /// Выполняет исправление по нажатию сочетания.
    func swap() async {
        guard !isSwapping else {
            return
        }
        isSwapping = true
        wasInterrupted = false
        defer { isSwapping = false }

        await textOutput.waitForModifiersRelease()

        if let lastSwap {
            await undo(lastSwap)
        } else if let selectedText = selectionAccess.selectedText() {
            await convertSelection(selectedText)
        } else {
            await convertTypedText()
        }

        if wasInterrupted {
            reset()
        }
    }

    // MARK: - Actions

    /// Возвращает текст и раскладку, какими они были до исправления.
    private func undo(_ swap: CompletedSwap) async {
        await retype(swap.replacementText, with: swap.originalText)
        if let previousLayoutID = swap.previousLayoutID {
            inputSourceSelector.selectLayout(withID: previousLayoutID)
        }
        buffer.replace(with: swap.originalText, at: .now)
        lastSwap = nil
    }

    /// Переводит выделенный текст.
    private func convertSelection(_ selectedText: String) async {
        guard let conversion = conversionService.convert(selectedText) else {
            return
        }
        if !selectionAccess.replaceSelectedText(with: conversion.text) {
            await textOutput.type(conversion.text)
        }
        inputSourceSelector.selectLayout(withID: conversion.targetLayout.id)
        buffer.reset()
        lastSwap = nil
    }

    /// Переводит набранную фразу.
    private func convertTypedText() async {
        let typedText = buffer.content(at: .now)
        guard !typedText.isEmpty, let conversion = conversionService.convert(typedText) else {
            return
        }
        let previousLayoutID = inputSourceSelector.currentLayoutID()

        await retype(typedText, with: conversion.text)
        inputSourceSelector.selectLayout(withID: conversion.targetLayout.id)

        buffer.replace(with: conversion.text, at: .now)
        lastSwap = CompletedSwap(
            originalText: typedText,
            replacementText: conversion.text,
            previousLayoutID: previousLayoutID
        )
    }

    // MARK: - Helpers

    /// Стирает текст перед курсором и печатает новый.
    private func retype(_ oldText: String, with newText: String) async {
        await textOutput.deleteBackward(count: oldText.count)
        await textOutput.type(newText)
    }

    /// Как событие меняет набранный текст.
    private func typingAction(for event: KeyboardEvent) -> TypingAction {
        switch event {
        case .keyDown(let keyPress):
            classifier.action(for: keyPress)
        case .pointerDown:
            .reset
        case .modifiersChanged:
            .ignore
        }
    }
}
