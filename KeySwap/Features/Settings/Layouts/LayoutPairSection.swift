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
                Text(.layoutsMissingSecondHint)
                    .foregroundStyle(.secondary)
            } else {
                Picker(.layoutsFirst, selection: $layoutPair.primaryLayoutID) {
                    ForEach(layoutPair.layouts) { layout in
                        Text(verbatim: layout.name).tag(Optional(layout.id))
                    }
                }
                Picker(.layoutsSecond, selection: $layoutPair.secondaryLayoutID) {
                    ForEach(layoutPair.secondaryCandidates) { layout in
                        Text(verbatim: layout.name).tag(Optional(layout.id))
                    }
                }
            }
        } header: {
            Text(.layoutsTitle)
        } footer: {
            Text(.layoutsFooter)
                .foregroundStyle(.secondary)
        }
        .onAppear(perform: layoutPair.reload)
    }
}
