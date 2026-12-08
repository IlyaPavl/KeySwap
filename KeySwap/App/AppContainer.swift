//
//  AppContainer.swift
//  KeySwap
//
//  Created by Ilya Pavlov on 08.12.2026.
//

import AppKit
import SwiftUI

/// Корень композиции: создаёт и связывает все зависимости приложения.
final class AppContainer {
    /// Настройки.
    let settings: AppSettings
    /// Пауза.
    let pauseController: PauseController
    /// Сочетание клавиш.
    let shortcutController: ShortcutController
    /// Разрешения.
    let permissions: PermissionsViewModel
    /// Пара раскладок.
    let layoutPair: LayoutPairViewModel
    /// Исключённые приложения.
    let excludedApps: ExcludedAppsViewModel
    /// Автозапуск.
    let launchAtLogin: LaunchAtLoginViewModel
    /// Окно настроек.
    let settingsWindow: SettingsWindowController

    /// Связка перехвата, сочетания и исправления.
    private let keySwapController: KeySwapController

    init(defaults: UserDefaults, workspace: NSWorkspace) {
        let settings = AppSettings(defaults: defaults)
        let pauseController = PauseController()
        let layoutService = SystemKeyboardLayoutService()
        let resolver = LayoutPairResolver()
        let marker = SyntheticEventMarker.random()

        let shortcutMonitor = ActivationShortcutMonitor(carbonHotKey: CarbonHotKey())
        let shortcutController = ShortcutController(settings: settings, monitor: shortcutMonitor)

        let conversionService = LayoutConversionService(
            catalog: layoutService,
            resolver: resolver,
            wordValidator: SpellCheckerWordValidator(spellChecker: .shared),
            settings: settings
        )
        let swapper = TextSwapper(
            conversionService: conversionService,
            textOutput: SyntheticKeyboard(marker: marker),
            selectionAccess: AccessibilityTextSelection(workspace: workspace),
            inputSourceSelector: layoutService,
            classifier: KeyPressClassifier()
        )

        keySwapController = KeySwapController(
            eventTap: KeyboardEventTap(marker: marker),
            shortcutMonitor: shortcutMonitor,
            shortcutController: shortcutController,
            swapper: swapper,
            policy: ActivationPolicy(settings: settings, pauseController: pauseController),
            frontmostApplication: FrontmostApplicationObserver(workspace: workspace)
        )

        self.settings = settings
        self.pauseController = pauseController
        self.shortcutController = shortcutController
        permissions = PermissionsViewModel(
            permissions: SystemPermissions(),
            workspace: workspace,
            relauncher: WorkspaceApplicationRelauncher(workspace: workspace, bundleURL: Bundle.main.bundleURL)
        )
        layoutPair = LayoutPairViewModel(catalog: layoutService, resolver: resolver, settings: settings)
        excludedApps = ExcludedAppsViewModel(settings: settings, workspace: workspace)
        launchAtLogin = LaunchAtLoginViewModel(service: MainAppLaunchAtLoginService())
        settingsWindow = SettingsWindowController(
            title: .settingsWindowTitle,
            content: SettingsView()
                .environment(settings)
                .environment(shortcutController)
                .environment(layoutPair)
                .environment(excludedApps)
                .environment(launchAtLogin)
        )
    }

    /// Запускает перехват и сочетание клавиш.
    func start() {
        keySwapController.start()
        permissions.startMonitoring()
    }
}
