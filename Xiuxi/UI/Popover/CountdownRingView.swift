import SwiftUI

struct CountdownRingView: View {
    let progress: Double
    let timeText: String
    let subtitle: String?

    @Environment(\.colorScheme) private var colorScheme

    private let lineWidth: CGFloat = 9
    private let startAngle = Angle.degrees(-90)

    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let radius = (size - lineWidth) / 2
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)

            Canvas { context, _ in
                drawTrack(in: &context, center: center, radius: radius)
                drawProgress(in: &context, center: center, radius: radius)
                drawTimeText(in: &context, center: center, radius: radius)
            }
        }
        .aspectRatio(1, contentMode: .fit)
        .animation(.easeInOut(duration: 0.3), value: progress)
    }

    private func drawTrack(in context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        var trackPath = Path()
        trackPath.addArc(
            center: center,
            radius: radius,
            startAngle: .degrees(0),
            endAngle: .degrees(360),
            clockwise: false
        )

        context.stroke(
            trackPath,
            with: .color(trackColor),
            lineWidth: lineWidth
        )
    }

    private func drawProgress(in context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        guard progress > 0 else { return }

        let endAngle = Angle.degrees(-90 - (360 * progress))

        var progressPath = Path()
        progressPath.addArc(
            center: center,
            radius: radius,
            startAngle: startAngle,
            endAngle: endAngle,
            clockwise: false
        )

        let gradient = Gradient(colors: [
            Color(hex: "#5DBE7C"),
            Color(hex: "#4CAF50")
        ])

        context.stroke(
            progressPath,
            with: .linearGradient(
                gradient,
                startPoint: CGPoint(x: center.x, y: center.y - radius),
                endPoint: CGPoint(x: center.x, y: center.y + radius)
            ),
            lineWidth: lineWidth
        )
    }

    private func drawTimeText(in context: inout GraphicsContext, center: CGPoint, radius: CGFloat) {
        let fontSize: CGFloat
        switch timeText.count {
        case 0...5:
            fontSize = 36
        case 6:
            fontSize = 28
        default:
            fontSize = 22
        }

        let font = Font.system(size: fontSize, weight: .medium, design: .monospaced)
        var text = Text(timeText)
            .font(font)
            .foregroundColor(.primary)

        let resolvedText = context.resolve(text)
        let textSize = resolvedText.measure(in: CGSize(width: radius * 2, height: radius * 2))

        let yOffset: CGFloat
        if let subtitle = subtitle, !subtitle.isEmpty {
            yOffset = -8
        } else {
            yOffset = 0
        }

        let textCenter = CGPoint(
            x: center.x,
            y: center.y + yOffset - textSize.height / 2 + textSize.height / 2
        )
        context.draw(resolvedText, at: CGPoint(x: center.x, y: center.y + yOffset))

        if let subtitle = subtitle, !subtitle.isEmpty {
            let subtitleFont = Font.system(size: 14, weight: .regular)
            var subtitleText = Text(subtitle)
                .font(subtitleFont)
                .foregroundColor(.secondary)

            let resolvedSubtitle = context.resolve(subtitleText)
            let subtitleSize = resolvedSubtitle.measure(in: CGSize(width: radius * 2, height: radius * 2))
            let subtitleY = center.y + yOffset + textSize.height / 2 + 4
            context.draw(resolvedSubtitle, at: CGPoint(x: center.x, y: subtitleY))
        }
    }

    private var trackColor: Color {
        colorScheme == .dark ? Color(white: 0.2) : Color(white: 0.9)
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
