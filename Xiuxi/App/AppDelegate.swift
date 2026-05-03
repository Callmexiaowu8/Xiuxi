import AppKit
import SwiftUI

class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate {
    let stateMachine = StateMachine()
    let menuBarController = MenuBarController()
    var mainWindow: NSWindow?

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)

        stateMachine.overlayManager.setStateMachine(stateMachine)
        menuBarController.setStateMachine(stateMachine)
        menuBarController.setup()

        setupNotifications()

        let settings = SettingsStore.shared
        if !settings.hasLaunchedBefore {
            settings.hasLaunchedBefore = true
            showMainWindow()
        }
    }

    func applicationWillTerminate(_ notification: Notification) {
        stateMachine.powerManager.disableKeepAwake()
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
            self?.stateMachine.overlayManager.handleScreenChange()
        }

        NotificationCenter.default.addObserver(
            forName: .openMainWindow,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.showMainWindow()
        }
    }

    func showMainWindow() {
        if let window = mainWindow {
            NSApp.setActivationPolicy(.regular)
            Logger.uiEvent("Activation policy changed: accessory → regular")
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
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
        window.contentView = NSHostingView(rootView: MainWindowView(stateMachine: stateMachine))
        window.delegate = self

        NotificationCenter.default.addObserver(
            forName: NSWindow.willCloseNotification,
            object: window,
            queue: .main
        ) { [weak self] _ in
            NSApp.setActivationPolicy(.accessory)
            Logger.uiEvent("Activation policy changed: regular → accessory")
            self?.mainWindow = nil
        }

        self.mainWindow = window
        NSApp.setActivationPolicy(.regular)
        Logger.uiEvent("Activation policy changed: accessory → regular")
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        Logger.uiEvent("Activation policy changed: regular → accessory")
        mainWindow = nil
    }
}
