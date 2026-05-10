import AppKit

struct MenuBarIconRenderer {
    static func render(progress: CGFloat, isDarkMode: Bool, isPaused: Bool = false) -> NSImage {
        let ringSize: CGFloat = 20
        let rightPadding: CGFloat = 3
        let size = NSSize(width: ringSize + rightPadding, height: ringSize)
        let image = NSImage(size: size)
        image.lockFocus()

        let center = NSPoint(x: ringSize / 2, y: ringSize / 2)
        let radius = ringSize / 2 - 2.5
        let lineWidth: CGFloat = 2.5

        let trackColor = isDarkMode ? NSColor(white: 0.3, alpha: 1.0) : NSColor(white: 0.85, alpha: 1.0)
        let trackPath = NSBezierPath()
        trackPath.appendArc(withCenter: center, radius: radius, startAngle: 0, endAngle: 360)
        trackColor.setStroke()
        trackPath.lineWidth = lineWidth
        trackPath.stroke()

        let progressColor: NSColor
        if isPaused {
            progressColor = NSColor(red: 0.95, green: 0.77, blue: 0.26, alpha: 1.0)
        } else {
            progressColor = NSColor(red: 0.365, green: 0.745, blue: 0.486, alpha: 1.0)
        }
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
}
