//
//  PopoverView.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Окно, открывающееся по клику на значок.
struct PopoverView: View {
    /// Ширина окна.
    private static let width: CGFloat = 320
    /// Внешний отступ.
    private static let contentInset: CGFloat = 12
    /// Расстояние между карточками.
    private static let sectionSpacing: CGFloat = 12

    /// Разрешения.
    @Environment(PermissionsViewModel.self) private var permissions
    /// Пара раскладок.
    @Environment(LayoutPairViewModel.self) private var layoutPair

    var body: some View {
        VStack(alignment: .leading, spacing: Self.sectionSpacing) {
            PopoverHeader()
            GlassEffectContainer(spacing: Self.sectionSpacing) {
                VStack(spacing: Self.sectionSpacing) {
                    if !permissions.areAllGranted {
                        PermissionsSection()
                    }
                    StatusSection()
                }
            }
            PopoverFooter()
        }
        .padding(Self.contentInset)
        .frame(width: Self.width)
        .onAppear {
            permissions.refresh()
            layoutPair.reload()
        }
    }
}
