import SwiftUI

struct PopoverView: View {
    let viewModel: FocusViewModel

    @Bindable var settings = SettingsStore.shared

    private var remainingText: String {
        TimeFormatter.formatRemaining(viewModel.stateMachine.timerEngine.remainingTime(for: viewModel.stateMachine.currentState))
    }

    private var subtitleText: String? {
        switch viewModel.stateMachine.currentState {
        case .focusing: return "保持专注"
        case .resting: return "休息中"
        case .paused: return "已暂停"
        }
    }

    private var ringProgress: Double {
        let remaining = viewModel.stateMachine.timerEngine.remainingTime(for: viewModel.stateMachine.currentState)
        let total = viewModel.stateMachine.timerEngine.duration(for: viewModel.stateMachine.currentState)
        guard total > 0 else { return 0 }
        return max(0, min(1, remaining / total))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        viewModel.toggleKeepAwake()
                    }
                } label: {
                    Image(systemName: settings.keepAwake ? "sun.max" : "sun.min")
                        .font(.system(size: 16))
                        .foregroundColor(settings.keepAwake ? .white : .secondary)
                        .frame(width: 32, height: 32)
                        .background(
                            Circle()
                                .fill(settings.keepAwake ? Color.accentColor : Color.clear)
                        )
                        .overlay(
                            Circle()
                                .strokeBorder(settings.keepAwake ? Color.clear : Color.secondary.opacity(0.3), lineWidth: 1)
                        )
                }
                .buttonStyle(.plain)
                .scaleEffect(settings.keepAwake ? 1.0 : 0.9)
                .animation(.easeInOut(duration: 0.15), value: settings.keepAwake)

                Spacer()

                HStack(spacing: 12) {
                    Button {
                        NotificationCenter.default.post(name: .openMainWindow, object: nil)
                    } label: {
                        Image(systemName: "gearshape")
                            .font(.system(size: 18))
                            .foregroundColor(.primary)
                            .frame(width: 32, height: 32)
                    }
                    .buttonStyle(.plain)

                    Button {
                        NSApplication.shared.terminate(nil)
                    } label: {
                        Image(systemName: "power")
                            .font(.system(size: 18))
                            .foregroundColor(.red.opacity(0.7))
                            .frame(width: 32, height: 32)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 8)

            VStack(spacing: 4) {
                TimelineView(.periodic(from: .now, by: 1)) { _ in
                    CountdownRingView(progress: ringProgress, timeText: remainingText, subtitle: subtitleText, isPaused: viewModel.stateMachine.currentState.isPaused)
                        .frame(width: 200, height: 200)
                }
            }
            .padding(.vertical, 8)

            HStack(spacing: 12) {
                if viewModel.stateMachine.currentState.isPaused {
                    Button {
                        viewModel.resume()
                    } label: {
                        Label("继续", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    .controlSize(.large)
                    .frame(height: 48)

                    Button {
                        viewModel.triggerBreakNow()
                    } label: {
                        Label("休息", systemImage: "cup.and.saucer.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .controlSize(.large)
                    .frame(height: 48)
                    .disabled(viewModel.stateMachine.currentState.isResting)
                } else {
                    Button {
                        viewModel.pause()
                    } label: {
                        Label("暂停", systemImage: "pause.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .controlSize(.large)
                    .frame(height: 48)

                    Button {
                        viewModel.triggerBreakNow()
                    } label: {
                        Label("休息", systemImage: "cup.and.saucer.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .controlSize(.large)
                    .frame(height: 48)
                    .disabled(viewModel.stateMachine.currentState.isResting)
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 16)
        }
        .frame(width: 280)
    }
}

extension Notification.Name {
    static let openMainWindow = Notification.Name("openMainWindow")
}
