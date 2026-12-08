//
//  LayoutPairLabel.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI

/// Пара раскладок: «U.S. ⇄ Russian».
struct LayoutPairLabel: View {
    /// Пара раскладок.
    @Environment(LayoutPairViewModel.self) private var layoutPair

    var body: some View {
        if let pair = layoutPair.pair {
            Text(verbatim: "\(pair.primary.name) ⇄ \(pair.secondary.name)")
                .truncationMode(.middle)
        } else {
            Text(.layoutsMissingSecond)
                .foregroundStyle(.orange)
        }
    }
}
