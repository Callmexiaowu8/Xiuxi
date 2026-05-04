import SwiftUI

struct PopoverView: View {
    let stateMachine: StateMachine

    @State private var keepAwake: Bool = SettingsStore.shared.keepAwake

    private var remainingText: String {
        let remaining = stateMachine.timerEngine.remainingTime(for: stateMachine.currentState)
        let minutes = Int(remaining) / 60
        let seconds = Int(remaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private var subtitleText: String? {
        switch stateMachine.currentState {
        case .focusing: return "保持专注"
        case .resting: return "休息中"
        case .paused: return "已暂停"
        }
    }

    private var ringProgress: Double {
        let remaining = stateMachine.timerEngine.remainingTime(for: stateMachine.currentState)
        let total = stateMachine.timerEngine.duration(for: stateMachine.currentState)
        guard total > 0 else { return 0 }
        return max(0, min(1, remaining / total))
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button {
                    keepAwake.toggle()
                    SettingsStore.shared.keepAwake = keepAwake
                    stateMachine.powerManager.update(keepAwake: keepAwake)
                } label: {
                    Image(systemName: keepAwake ? "sun.max" : "sun.min")
                        .font(.system(size: 18))
                        .foregroundColor(keepAwake ? .accentColor : .secondary)
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)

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
                    CountdownRingView(progress: ringProgress, timeText: remainingText, subtitle: subtitleText)
                        .frame(width: 200, height: 200)
                }
            }
            .padding(.vertical, 8)

            HStack(spacing: 12) {
                if stateMachine.currentState.isPaused {
                    Button {
                        stateMachine.resume()
                    } label: {
                        Label("继续", systemImage: "play.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    .controlSize(.large)
                    .frame(height: 48)

                    Button {
                        stateMachine.triggerBreakNow()
                    } label: {
                        Label("休息", systemImage: "cup.and.saucer.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .controlSize(.large)
                    .frame(height: 48)
                    .disabled(!stateMachine.currentState.isFocusing && !stateMachine.currentState.isPaused)
                } else {
                    Button {
                        stateMachine.pause()
                    } label: {
                        Label("暂停", systemImage: "pause.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .controlSize(.large)
                    .frame(height: 48)

                    Button {
                        stateMachine.triggerBreakNow()
                    } label: {
                        Label("休息", systemImage: "cup.and.saucer.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.blue)
                    .controlSize(.large)
                    .frame(height: 48)
                    .disabled(!stateMachine.currentState.isFocusing && !stateMachine.currentState.isPaused)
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
