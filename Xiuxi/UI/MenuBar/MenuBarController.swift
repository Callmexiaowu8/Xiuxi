import SwiftUI
import AppKit

class MenuBarController {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var updateTimer: Timer?
    private weak var stateMachine: StateMachine?
    private var viewModel: FocusViewModel?
    private var globalMonitor: Any?
    private var appearanceObservation: NSKeyValueObservation?

    func setStateMachine(_ sm: StateMachine) {
        self.stateMachine = sm
    }

    func setViewModel(_ vm: FocusViewModel) {
        self.viewModel = vm
    }

    func setup() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        let button = statusItem.button!
        button.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .medium)
        button.action = #selector(togglePopover)
        button.target = self

        popover = NSPopover()
        popover.contentSize = NSSize(width: 280, height: 420)
        popover.behavior = .transient

        // contentViewController is set only once here. Since StateMachine is @Observable,
        // PopoverView automatically responds to state changes without needing to reset
        // the contentViewController.
        if let vm = viewModel {
            popover.contentViewController = NSHostingController(
                rootView: PopoverView(viewModel: vm)
            )
        }

        startUpdateTimer()

        appearanceObservation = NSApp.observe(\.effectiveAppearance, options: [.new]) { [weak self] _, _ in
            self?.updateStatusTitle()
        }
    }

    @objc private func togglePopover() {
        if popover.isShown {
            popover.performClose(nil)
            removeGlobalMonitor()
            Logger.uiEvent("popover hidden")
        } else {
            if let button = statusItem.button {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
                popover.contentViewController?.view.window?.makeKey()
                addGlobalMonitor()
                Logger.uiEvent("popover shown")
            }
        }
    }

    private func addGlobalMonitor() {
        guard globalMonitor == nil else { return }
        globalMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] event in
            guard let self = self, let popover = self.popover, popover.isShown else { return }
            if let popoverWindow = popover.contentViewController?.view.window,
               !popoverWindow.frame.contains(NSEvent.mouseLocation) {
                popover.performClose(nil)
                self.removeGlobalMonitor()
                Logger.uiEvent("popover dismissed by outside click")
            }
        }
    }

    private func removeGlobalMonitor() {
        if let monitor = globalMonitor {
            NSEvent.removeMonitor(monitor)
            globalMonitor = nil
        }
    }

    private func startUpdateTimer() {
        let now = Date()
        let fractionalSeconds = now.timeIntervalSince1970.truncatingRemainder(dividingBy: 1.0)
        let delay = 1.0 - fractionalSeconds

        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            self?.updateStatusTitle()
            self?.updateTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                self?.updateStatusTitle()
            }
        }
    }

    private func updateStatusTitle() {
        guard let sm = stateMachine else { return }
        let remaining = sm.timerEngine.remainingTime(for: sm.currentState)
        let total = sm.timerEngine.duration(for: sm.currentState)
        let timeStr = TimeFormatter.formatRemaining(remaining)

        let appearance = NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua])
        let isDarkMode = appearance == .darkAqua

        let progress = total > 0 ? CGFloat(1.0 - remaining / total) : 0
        let isPaused = sm.currentState.isPaused
        let ringImage = MenuBarIconRenderer.render(progress: progress, isDarkMode: isDarkMode, isPaused: isPaused)

        if let button = statusItem.button {
            button.image = ringImage
            button.imagePosition = .imageLeft
            button.title = timeStr
        }
    }

    func deactivate() {
        updateTimer?.invalidate()
        updateTimer = nil
        removeGlobalMonitor()
        appearanceObservation = nil
    }
}
