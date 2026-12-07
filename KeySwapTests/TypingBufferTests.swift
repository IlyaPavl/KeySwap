//
//  TypingBufferTests.swift
//  KeySwapTests
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import Foundation
import Testing
@testable import KeySwap

struct TypingBufferTests {
    private let start = Date(timeIntervalSinceReferenceDate: 0)

    @Test("Набор и удаление символов")
    func insertsAndDeletes() {
        var buffer = TypingBuffer()
        buffer.apply(.insert("ghbd"), at: start)
        buffer.apply(.deleteBackward, at: start)
        buffer.apply(.insert("dtn"), at: start)

        #expect(buffer.content(at: start) == "ghbdtn")
    }

    @Test("Сброс забывает набранное")
    func resets() {
        var buffer = TypingBuffer()
        buffer.apply(.insert("text"), at: start)
        buffer.apply(.reset, at: start)

        #expect(buffer.content(at: start).isEmpty)
    }

    @Test("Хранятся только последние символы")
    func keepsCapacity() {
        var buffer = TypingBuffer()
        let longText = String(repeating: "a", count: TypingBuffer.capacity) + "end"
        buffer.apply(.insert(longText), at: start)

        let content = buffer.content(at: start)
        #expect(content.count == TypingBuffer.capacity)
        #expect(content.hasSuffix("end"))
    }

    @Test("Набранное устаревает после паузы")
    func expiresAfterIdleTimeout() {
        var buffer = TypingBuffer()
        buffer.apply(.insert("text"), at: start)
        let later = start.addingTimeInterval(TypingBuffer.idleTimeout + 1)

        #expect(buffer.content(at: later).isEmpty)
    }

    @Test("Замена текста после исправления")
    func replacesText() {
        var buffer = TypingBuffer()
        buffer.apply(.insert("ghbdtn"), at: start)
        buffer.replace(with: "привет", at: start)

        #expect(buffer.content(at: start) == "привет")
    }
}
