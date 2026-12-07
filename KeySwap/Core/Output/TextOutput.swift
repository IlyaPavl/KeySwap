//
//  TextOutput.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

/// Печать текста в активное приложение.
protocol TextOutput {
    /// Ждёт, пока пользователь отпустит модификаторы, чтобы они не смешались с печатью.
    func waitForModifiersRelease() async
    /// Стирает символы перед курсором.
    func deleteBackward(count: Int) async
    /// Печатает текст в позицию курсора; выделенный текст заменяется.
    func type(_ text: String) async
}
