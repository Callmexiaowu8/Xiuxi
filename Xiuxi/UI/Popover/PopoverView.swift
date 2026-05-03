import SwiftUI

struct PopoverView: View {
    let stateMachine: StateMachine

    private var remainingText: String {
        let remaining = stateMachine.timerEngine.remainingTime(for: stateMachine.currentState)
        let minutes = Int(remaining) / 60
        let seconds = Int(remaining) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private var stateLabel: String {
        switch stateMachine.currentState {
        case .focusing: return "🍅 专注中"
        case .resting: return "☕ 休息中"
        case .paused: return "⏸ 已暂停"
        }
    }

    var body: some View {
        VStack(spacing: 12) {
            Text(stateLabel)
                .font(.title3.bold())

            TimelineView(.periodic(from: .now, by: 1)) { _ in
                Text(remainingText)
                    .font(.system(size: 40, weight: .thin, design: .monospaced))
                    .padding(.vertical, 8)
                    .padding(.horizontal, 20)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
            }

            Divider()

            if stateMachine.currentState.isPaused {
                HStack(spacing: 10) {
                    Button("继续") {
                        stateMachine.resume()
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)

                    Button("立刻休息") {
                        stateMachine.triggerBreakNow()
                    }
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity)
                }
            } else if stateMachine.currentState.isFocusing {
                HStack(spacing: 10) {
                    Button("暂停") {
                        stateMachine.pause()
                    }
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity)

                    Button("立刻休息") {
                        stateMachine.triggerBreakNow()
                    }
                    .buttonStyle(.bordered)
                    .frame(maxWidth: .infinity)
                }
            } else {
                Button("暂停") {
                    stateMachine.pause()
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)
            }

            Toggle("屏幕常亮", isOn: Binding(
                get: { SettingsStore.shared.keepAwake },
                set: { newValue in
                    SettingsStore.shared.keepAwake = newValue
                    stateMachine.powerManager.update(keepAwake: newValue)
                }
            ))

            Divider()

            HStack(spacing: 10) {
                Button("打开主窗口") {
                    NotificationCenter.default.post(name: .openMainWindow, object: nil)
                }
                .buttonStyle(.bordered)
                .frame(maxWidth: .infinity)

                Button("退出") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.bordered)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity)
            }
        }
        .padding()
        .frame(width: 280)
    }
}

extension Notification.Name {
    static let openMainWindow = Notification.Name("openMainWindow")
}
