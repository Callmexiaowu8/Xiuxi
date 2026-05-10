import SwiftUI

struct OverlayView: View {
    let stateMachine: StateMachine
    let onSkip: () -> Void
    let animateIn: Bool
    @State private var isVisible = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.black.opacity(0.95), Color.black.opacity(0.85)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("☕ 休息时间")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundColor(.white)

                TimelineView(.periodic(from: .now, by: 1)) { _ in
                    let remaining = stateMachine.timerEngine.remainingTime(for: stateMachine.currentState)
                    Text(TimeFormatter.formatRemaining(remaining))
                        .font(.system(size: 72, weight: .thin, design: .monospaced))
                        .foregroundColor(.white.opacity(0.9))
                }

                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isVisible = false
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                        onSkip()
                    }
                }) {
                    Text("跳过休息")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white)
                        .padding(.horizontal, 32)
                        .padding(.vertical, 12)
                        .background(Color.white.opacity(0.2))
                        .cornerRadius(12)
                }
                .buttonStyle(.plain)
                .padding(.top, 16)
            }
        }
        .opacity(isVisible ? 1 : 0)
        .animation(.easeInOut(duration: 2.5), value: isVisible)
        .onAppear {
            if animateIn {
                isVisible = true
            } else {
                withAnimation(.none) {
                    isVisible = true
                }
            }
        }
    }
}
