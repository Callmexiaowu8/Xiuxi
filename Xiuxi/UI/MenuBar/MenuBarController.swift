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
        popover.contentSize = NSSize(width: 280, height: 420)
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
        let now = Date()
        let fractionalSeconds = now.timeIntervalSince1970.truncatingRemainder(dividingBy: 1.0)
        let delay = 1.0 - fractionalSeconds

        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            self?.updateStatusTitle()
            self?.stateMachine?.checkAutoTransition()
            self?.updateTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                self?.updateStatusTitle()
                self?.stateMachine?.checkAutoTransition()
            }
        }
    }

    private func drawRingImage(progress: CGFloat, isDarkMode: Bool) -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size)
        image.lockFocus()

        let bounds = NSRect(origin: .zero, size: size)
        let center = NSPoint(x: bounds.midX, y: bounds.midY)
        let radius = min(bounds.width, bounds.height) / 2 - 2
        let lineWidth: CGFloat = 2.5

        let trackColor = isDarkMode ? NSColor(white: 0.3, alpha: 1.0) : NSColor(white: 0.85, alpha: 1.0)
        let trackPath = NSBezierPath()
        trackPath.appendArc(withCenter: center, radius: radius, startAngle: 0, endAngle: 360)
        trackColor.setStroke()
        trackPath.lineWidth = lineWidth
        trackPath.stroke()

        let progressColor = NSColor(red: 0.365, green: 0.745, blue: 0.486, alpha: 1.0)
        let progressPath = NSBezierPath()
        let startAngle: CGFloat = 90
        let endAngle = startAngle - (360 * progress)
        progressPath.appendArc(withCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: true)
        progressColor.setStroke()
        progressPath.lineWidth = lineWidth
        progressPath.lineCapStyle = .round
        progressPath.stroke()

        image.unlockFocus()
        return image
    }

    private func updateStatusTitle() {
        guard let sm = stateMachine else { return }
        let remaining = sm.timerEngine.remainingTime(for: sm.currentState)
        let total = sm.timerEngine.duration(for: sm.currentState)
        let minutes = Int(remaining) / 60
        let seconds = Int(remaining) % 60
        let timeStr = String(format: "%02d:%02d", minutes, seconds)

        let appearance = NSApp.effectiveAppearance.bestMatch(from: [.darkAqua, .aqua])
        let isDarkMode = appearance == .darkAqua

        let progress = total > 0 ? CGFloat(1.0 - remaining / total) : 0
        let ringImage = drawRingImage(progress: progress, isDarkMode: isDarkMode)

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
    }
}
