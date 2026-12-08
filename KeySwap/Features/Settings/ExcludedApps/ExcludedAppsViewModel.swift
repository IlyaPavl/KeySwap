//
//  ExcludedAppsViewModel.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import AppKit
import Observation

/// Список приложений, в которых KeySwap полностью отключён.
@Observable
final class ExcludedAppsViewModel {
    /// Исключённые приложения с названиями и значками, по алфавиту.
    private(set) var applications: [ExcludedApplication] = []
    /// Текст ошибки добавления.
    private(set) var errorMessage: LocalizedStringResource?

    /// Настройки со списком bundle ID.
    private let settings: AppSettings
    /// Поиск приложений.
    @ObservationIgnored private let workspace: NSWorkspace

    init(settings: AppSettings, workspace: NSWorkspace) {
        self.settings = settings
        self.workspace = workspace
        reloadApplications()
    }

    /// Добавляет приложение, выбранное в Finder.
    func addApplication(at url: URL) {
        guard let bundleID = Bundle(url: url)?.bundleIdentifier else {
            errorMessage = "This file is not an app."
            return
        }
        errorMessage = nil
        guard !settings.excludedBundleIDs.contains(bundleID) else {
            return
        }
        settings.excludedBundleIDs.append(bundleID)
        reloadApplications()
    }

    /// Убирает приложение из исключений.
    func removeApplication(withID bundleID: String) {
        settings.excludedBundleIDs.removeAll { $0 == bundleID }
        reloadApplications()
    }

    /// Ищет названия и значки один раз, а не при каждой отрисовке списка.
    private func reloadApplications() {
        applications = settings.excludedBundleIDs
            .map(makeApplication)
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    /// Название и значок установленного приложения.
    private func makeApplication(bundleID: String) -> ExcludedApplication {
        guard let url = workspace.urlForApplication(withBundleIdentifier: bundleID) else {
            return ExcludedApplication(id: bundleID, name: bundleID, icon: nil)
        }
        return ExcludedApplication(
            id: bundleID,
            name: FileManager.default.displayName(atPath: url.path(percentEncoded: false)),
            icon: workspace.icon(forFile: url.path(percentEncoded: false))
        )
    }
}
