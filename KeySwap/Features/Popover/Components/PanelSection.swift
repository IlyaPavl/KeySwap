//
//  PanelSection.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Стеклянная карточка с заголовком.
struct PanelSection<Content: View>: View {
    /// Заголовок над карточкой.
    let title: LocalizedStringResource
    /// Строки карточки.
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .padding(.leading, 6)
            VStack(spacing: 0) {
                content
            }
            .padding(.horizontal, 12)
            .glassEffect(.regular, in: .rect(cornerRadius: 16))
        }
    }
}
