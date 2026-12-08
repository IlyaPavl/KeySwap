//
//  ShortcutRecorder.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Кнопка записи сочетания клавиш.
struct ShortcutRecorder: View {
    /// Сочетание клавиш.
    @Environment(ShortcutController.self) private var shortcutController
    /// Сессия записи; создаётся при первом нажатии.
    @State private var session: ShortcutRecordingSession?

    var body: some View {
        let isRecording = session?.isRecording == true
        LabeledContent("Shortcut") {
            HStack(spacing: 8) {
                if !shortcutController.isStandard, !isRecording {
                    Button("Reset", action: shortcutController.resetToStandard)
                        .buttonStyle(.link)
                }
                Button(action: toggleRecording) {
                    recorderLabel(isRecording: isRecording)
                        .monospaced()
                        .frame(minWidth: 110)
                }
                .buttonStyle(.bordered)
                .tint(isRecording ? .accentColor : nil)
                .help(isRecording ? Text("Press a shortcut, or Esc to cancel") : Text("Click to record a new shortcut"))
            }
        }
        .onDisappear {
            session?.cancel()
        }
    }

    /// Текст кнопки.
    private func recorderLabel(isRecording: Bool) -> Text {
        guard isRecording else {
            return Text(verbatim: shortcutController.shortcut.displayText)
        }
        if let hint = session?.hint {
            return Text(hint)
        }
        return Text("Type shortcut…")
    }

    /// Начинает или отменяет запись.
    private func toggleRecording() {
        if let session, session.isRecording {
            session.cancel()
            return
        }
        let newSession = session ?? ShortcutRecordingSession(shortcutController: shortcutController)
        session = newSession
        newSession.start()
    }
}
