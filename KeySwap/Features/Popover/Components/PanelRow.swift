//
//  PanelRow.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Строка карточки: значок, название и значение справа.
struct PanelRow<Value: View>: View {
    /// Название строки.
    let title: LocalizedStringResource
    /// SF Symbol слева.
    let symbol: String
    /// Цвет значка.
    var tint: Color = .secondary
    /// Рисовать ли разделитель над строкой.
    var showsDivider = true
    /// Значение справа.
    @ViewBuilder let value: Value

    var body: some View {
        VStack(spacing: 0) {
            if showsDivider {
                Divider()
            }
            HStack(spacing: 8) {
                Image(systemName: symbol)
                    .foregroundStyle(tint)
                    .frame(width: 18)
                    .accessibilityHidden(true)
                Text(title)
                    .foregroundStyle(.secondary)
                    .fixedSize()
                Spacer(minLength: 12)
                value
                    .lineLimit(1)
                    .multilineTextAlignment(.trailing)
            }
            .frame(minHeight: 22)
            .padding(.vertical, 8)
            .accessibilityElement(children: .combine)
        }
    }
}
