//
//  PopoverHeader.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Заголовок окна с текущим сочетанием клавиш.
struct PopoverHeader: View {
    /// Сочетание клавиш.
    @Environment(ShortcutController.self) private var shortcutController

    var body: some View {
        HStack {
            Text(verbatim: "KeySwap")
                .font(.headline)
            Spacer()
            Text(verbatim: shortcutController.shortcut.displayText)
                .font(.caption.weight(.medium))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .glassEffect(.regular, in: .capsule)
                .help(Text(.shortcutTitle))
        }
        .padding(.horizontal, 4)
    }
}
