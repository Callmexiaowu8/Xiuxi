import SwiftUI
import AppKit

class MenuBarController {
    private var statusItem: NSStatusItem!
    private var popover: NSPopover!
    private var updateTimer: Timer?
    private weak var stateMachine: StateMachine?
    private var globalMonitor: Any?

    func setStateMachine(_ sm: StateMachine) {
        self.stateMachine = sm
    }

    func setup() {
        statusItem = NSStatusBar.system.statusItem(withLength: 80)

        let button = statusItem.button!
        button.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)
        button.action = #selector(togglePopover)
        button.target = self

        popover = NSPopover()
        popover.contentSize = NSSize(width: 280, height: 330)
        popover.behavior = .transient

        if let sm = stateMachine {
            popover.contentViewController = NSHostingController(
                rootView: PopoverView(stateMachine: sm)
            )
        }

        startUpdateTimer()
    }

    @objc private func togglePopover() {
        if popover.isShown {
            popover.performClose(nil)
            removeGlobalMonitor()
            Logger.uiEvent("popover hidden")
        } else {
            if let button = statusItem.button {
                popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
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
        updateTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateStatusTitle()
            self?.stateMachine?.checkAutoTransition()
        }
    }

    private func updateStatusTitle() {
        guard let sm = stateMachine else { return }
        let remaining = sm.timerEngine.remainingTime(for: sm.currentState)
        let minutes = Int(remaining) / 60
        let seconds = Int(remaining) % 60
        let timeStr = String(format: "%02d:%02d", minutes, seconds)

        switch sm.currentState {
        case .focusing:
            statusItem.button?.title = "🍅 \(timeStr)"
        case .resting:
            statusItem.button?.title = "☕ \(timeStr)"
        case .paused:
            statusItem.button?.title = "⏸ 暂停"
        }
    }

    func deactivate() {
        updateTimer?.invalidate()
        updateTimer = nil
        removeGlobalMonitor()
    }
}
