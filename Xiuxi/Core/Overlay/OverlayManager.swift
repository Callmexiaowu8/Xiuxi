import AppKit
import SwiftUI

class OverlayManager {
    private var windows: [String: OverlayWindow] = [:]
    private weak var stateMachine: StateMachine?

    func setStateMachine(_ sm: StateMachine) {
        self.stateMachine = sm
    }

    func show() {
        let screens = NSScreen.screens
        for screen in screens {
            let screenId = screenIdentifier(screen)
            let overlayView = OverlayView(
                stateMachine: stateMachine!,
                onSkip: { [weak self] in
                    self?.stateMachine?.skipBreak()
                },
                onHide: { [weak self] in
                    self?.windows[screenId]?.orderOut(nil)
                },
                animateIn: true
            )

            if let existingWindow = windows[screenId] {
                existingWindow.contentView = NSHostingView(rootView: overlayView)
                existingWindow.makeKeyAndOrderFront(nil)
            } else {
                let window = OverlayWindow(screen: screen, overlayView: overlayView)
                windows[screenId] = window
                window.makeKeyAndOrderFront(nil)
            }
        }
        Logger.uiEvent("Overlay shown on \(screens.count) screen(s)")
    }

    func hide() {
        for (_, window) in windows {
            window.orderOut(nil)
        }
        Logger.uiEvent("Overlay hidden")
    }

    func handleScreenChange() {
        Logger.systemEvent("screen configuration changed")
        let currentScreenIds = Set(NSScreen.screens.map { screenIdentifier($0) })

        for (id, window) in windows {
            if !currentScreenIds.contains(id) {
                window.close()
                windows.removeValue(forKey: id)
            }
        }

        if stateMachine?.currentState.isResting == true {
            show()
        }
    }

    private func screenIdentifier(_ screen: NSScreen) -> String {
        if let screenNumber = screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber {
            return "screen-\(screenNumber.intValue)"
        }
        return "screen-\(screen.frame.origin.x)-\(screen.frame.origin.y)"
    }
}
