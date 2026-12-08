//
//  LayoutPairSection.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Выбор пары раскладок.
struct LayoutPairSection: View {
    /// Пара раскладок.
    @Environment(LayoutPairViewModel.self) private var layoutPair

    var body: some View {
        @Bindable var layoutPair = layoutPair
        Section {
            if layoutPair.layouts.count < 2 {
                Text("Add a second keyboard layout in System Settings › Keyboard › Input Sources.")
                    .foregroundStyle(.secondary)
            } else {
                Picker("First layout", selection: $layoutPair.primaryLayoutID) {
                    ForEach(layoutPair.layouts) { layout in
                        Text(verbatim: layout.name).tag(Optional(layout.id))
                    }
                }
                Picker("Second layout", selection: $layoutPair.secondaryLayoutID) {
                    ForEach(layoutPair.secondaryCandidates) { layout in
                        Text(verbatim: layout.name).tag(Optional(layout.id))
                    }
                }
            }
        } header: {
            Text("Layouts")
        } footer: {
            Text("Text typed in one layout is retyped in the other.")
                .foregroundStyle(.secondary)
        }
        .onAppear(perform: layoutPair.reload)
    }
}
