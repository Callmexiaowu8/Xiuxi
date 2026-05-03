import AppKit
import SwiftUI

class OverlayWindow: NSWindow {
    init(screen: NSScreen, overlayView: OverlayView) {
        super.init(
            contentRect: screen.frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )

        self.level = .screenSaver
        self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        self.isOpaque = false
        self.hasShadow = false
        self.backgroundColor = .clear
        self.ignoresMouseEvents = false
        self.isReleasedWhenClosed = false
        self.hidesOnDeactivate = false

        let hostingView = NSHostingView(rootView: overlayView)
        hostingView.frame = screen.frame
        self.contentView = hostingView
    }
}
