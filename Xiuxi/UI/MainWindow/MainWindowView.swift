import SwiftUI

struct MainWindowView: View {
    let stateMachine: StateMachine
    @Bindable var settings = SettingsStore.shared
    @State private var focusMinutesText: String = ""
    @State private var breakSecondsText: String = ""

    private var stateDebugText: String {
        switch stateMachine.currentState {
        case .focusing(let endTime):
            return "专注中 (结束: \(endTime.formatted()))"
        case .resting(let endTime):
            return "休息中 (结束: \(endTime.formatted()))"
        case .paused(_, let remaining):
            return "已暂停 (剩余: \(Int(remaining))s)"
        }
    }

    private var stateIcon: String {
        switch stateMachine.currentState {
        case .focusing:
            return "brain.head.profile"
        case .resting:
            return "cup.and.saucer.fill"
        case .paused:
            return "pause.circle.fill"
        }
    }

    private func formatRemaining(_ seconds: TimeInterval) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%02d:%02d", mins, secs)
    }

    var body: some View {
        TabView {
            generalTab
                .tabItem { Label("通用", systemImage: "gearshape") }

            displayTab
                .tabItem { Label("显示设置", systemImage: "display") }

            debugTab
                .tabItem { Label("调试信息", systemImage: "ladybug") }
        }
        .padding()
        .frame(minWidth: 480, minHeight: 380)
    }

    private var generalTab: some View {
        Form {
            Section("⏱ 专注时长") {
                HStack {
                    Slider(value: $settings.focusDuration, in: 60...3600, step: 60) {
                        Text("\(Int(settings.focusDuration / 60))").monospacedDigit() + Text(" 分钟")
                    }
                    .onChange(of: settings.focusDuration) {
                        focusMinutesText = "\(Int(settings.focusDuration / 60))"
                    }
                    TextField("", text: $focusMinutesText)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 50)
                        .onSubmit {
                            if let value = Int(focusMinutesText) {
                                let clamped = min(max(value, 1), 60)
                                settings.focusDuration = Double(clamped * 60)
                                focusMinutesText = "\(clamped)"
                            } else {
                                focusMinutesText = "\(Int(settings.focusDuration / 60))"
                            }
                        }
                    Text("分钟")
                }
            }

            Section("☕ 休息时长") {
                HStack {
                    Slider(value: $settings.breakDuration, in: 5...300, step: 5) {
                        Text("\(Int(settings.breakDuration))").monospacedDigit() + Text(" 秒")
                    }
                    .onChange(of: settings.breakDuration) {
                        breakSecondsText = "\(Int(settings.breakDuration))"
                    }
                    TextField("", text: $breakSecondsText)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 50)
                        .onSubmit {
                            if let value = Int(breakSecondsText) {
                                let clamped = min(max(value, 5), 300)
                                settings.breakDuration = Double(clamped)
                                breakSecondsText = "\(clamped)"
                            } else {
                                breakSecondsText = "\(Int(settings.breakDuration))"
                            }
                        }
                    Text("秒")
                }
            }

            Section("⚙️ 行为") {
                Toggle("保持屏幕常亮", isOn: $settings.keepAwake)
                    .onChange(of: settings.keepAwake) {
                        stateMachine.powerManager.update(keepAwake: settings.keepAwake)
                    }

                Toggle("休息结束提示音", isOn: $settings.soundEnabled)
            }
        }
        .formStyle(.grouped)
        .onAppear {
            focusMinutesText = "\(Int(settings.focusDuration / 60))"
            breakSecondsText = "\(Int(settings.breakDuration))"
        }
    }

    private var displayTab: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("动画效果")
                .font(.headline)
            Text("即将推出…")
                .foregroundColor(.secondary)
            Spacer()
        }
    }

    private var debugTab: some View {
        TimelineView(.periodic(from: .now, by: 1)) { _ in
            let remaining = stateMachine.timerEngine.remainingTime(for: stateMachine.currentState)

            Form {
                Section("状态") {
                    HStack(spacing: 6) {
                        Image(systemName: stateIcon)
                            .foregroundColor(.accentColor)
                        Text(stateDebugText)
                    }
                    LabeledContent("剩余时间") {
                        Text(formatRemaining(remaining))
                            .monospacedDigit()
                    }
                }

                Section("系统") {
                    LabeledContent("屏幕数量") {
                        Text("\(NSScreen.screens.count)")
                    }
                    LabeledContent("保持常亮") {
                        Text(settings.keepAwake ? "是" : "否")
                    }
                    LabeledContent("声音") {
                        Text(settings.soundEnabled ? "开" : "关")
                    }
                }
            }
            .formStyle(.grouped)
        }
    }
}
