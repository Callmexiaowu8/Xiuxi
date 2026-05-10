import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    let sideEffects = AppSideEffects()
    let stateMachine = StateMachine()
    lazy var viewModel = FocusViewModel(stateMachine: stateMachine, sideEffects: sideEffects)
    let menuBarController = MenuBarController()
    var mainWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        for window in NSApp.windows {
            if !(window is OverlayWindow) {
                window.close()
            }
        }

        sideEffects.overlayManager.setStateMachine(stateMachine)
        stateMachine.sideEffects = sideEffects
        if sideEffects.settings.keepAwake {
            sideEffects.powerManager.enableKeepAwake()
        }
        menuBarController.setStateMachine(stateMachine)
        menuBarController.setViewModel(viewModel)
        menuBarController.setup()

        setupNotifications()

        let settings = SettingsStore.shared
        if !settings.hasLaunchedBefore {
            settings.hasLaunchedBefore = true
            showMainWindow()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        sideEffects.powerManager.disableKeepAwake()
        menuBarController.deactivate()
    }

    private func setupNotifications() {
        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.willSleepNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.stateMachine.handleSleep()
        }

        NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didWakeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.stateMachine.handleWake()
        }

        NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.sideEffects.overlayManager.handleScreenChange()
        }

        NotificationCenter.default.addObserver(
            forName: .openMainWindow,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.showMainWindow()
        }
    }

    private func activateAndShowWindow(_ window: NSWindow) {
        NSApp.setActivationPolicy(.regular)
        Logger.uiEvent("Activation policy changed: accessory → regular")
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func showMainWindow() {
        if let window = mainWindow {
            activateAndShowWindow(window)
            return
        }

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 500, height: 400),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: false
        )
        window.title = "Xiuxi 设置"
        window.center()
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: MainWindowView(viewModel: viewModel))
        window.delegate = self

        self.mainWindow = window
        activateAndShowWindow(window)
    }

    func windowWillClose(_ notification: Notification) {
        guard let closingWindow = notification.object as? NSWindow,
              closingWindow === mainWindow else { return }
        NSApp.setActivationPolicy(.accessory)
        Logger.uiEvent("Activation policy changed: regular → accessory")
        mainWindow = nil
    }
}
