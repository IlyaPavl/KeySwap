//
//  ExcludedAppsSection.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import SwiftUI
import UniformTypeIdentifiers

/// Список исключённых приложений с добавлением и удалением.
struct ExcludedAppsSection: View {
    /// Список исключений.
    @Environment(ExcludedAppsViewModel.self) private var viewModel
    /// Показан ли выбор приложения.
    @State private var isImporterPresented = false

    var body: some View {
        Section {
            ForEach(viewModel.applications) { application in
                ExcludedAppRow(application: application)
            }
            Button("Add App…", systemImage: "plus") {
                isImporterPresented = true
            }
            if let errorMessage = viewModel.errorMessage {
                Text(errorMessage)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        } header: {
            Text("Excluded apps")
        } footer: {
            Text("KeySwap ignores all typing in these apps.")
                .foregroundStyle(.secondary)
        }
        .fileImporter(isPresented: $isImporterPresented, allowedContentTypes: [.application]) { result in
            if case .success(let url) = result {
                viewModel.addApplication(at: url)
            }
        }
        .fileDialogDefaultDirectory(URL(filePath: "/Applications"))
    }
}
