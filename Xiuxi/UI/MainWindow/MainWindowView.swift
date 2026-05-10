import SwiftUI

struct DurationSettingSection: View {
    let title: String
    @Binding var duration: TimeInterval
    let sliderRange: ClosedRange<Double>
    let sliderStep: Double
    let unitLabel: String
    let displayValueFromDuration: (TimeInterval) -> Int
    let durationFromDisplayValue: (Int) -> TimeInterval
    let clampDisplayValue: (Int) -> Int
    @State private var textInput: String = ""

    var body: some View {
        Section(title) {
            HStack {
                Slider(value: $duration, in: sliderRange, step: sliderStep) {
                    Text("\(displayValueFromDuration(duration))").monospacedDigit() + Text(" \(unitLabel)")
                }
                .onChange(of: duration) {
                    textInput = "\(displayValueFromDuration(duration))"
                }
                TextField("", text: $textInput)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 50)
                    .onSubmit {
                        if let value = Int(textInput) {
                            let clamped = clampDisplayValue(value)
                            duration = durationFromDisplayValue(clamped)
                            textInput = "\(clamped)"
                        } else {
                            textInput = "\(displayValueFromDuration(duration))"
                        }
                    }
                Text(unitLabel)
            }
        }
        .onAppear {
            textInput = "\(displayValueFromDuration(duration))"
        }
    }
}

struct MainWindowView: View {
    let viewModel: FocusViewModel
    @Bindable var settings = SettingsStore.shared

    private var stateDebugText: String {
        switch viewModel.stateMachine.currentState {
        case .focusing(let endTime):
            return "专注中 (结束: \(endTime.formatted()))"
        case .resting(let endTime):
            return "休息中 (结束: \(endTime.formatted()))"
        case .paused(_, let remaining):
            return "已暂停 (剩余: \(Int(remaining))s)"
        }
    }

    private var stateIcon: String {
        switch viewModel.stateMachine.currentState {
        case .focusing:
            return "brain.head.profile"
        case .resting:
            return "cup.and.saucer.fill"
        case .paused:
            return "pause.circle.fill"
        }
    }

    private func formatRemaining(_ seconds: TimeInterval) -> String {
        TimeFormatter.formatRemaining(seconds)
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
            DurationSettingSection(
                title: "⏱ 专注时长",
                duration: $settings.focusDuration,
                sliderRange: 60...3600,
                sliderStep: 60,
                unitLabel: "分钟",
                displayValueFromDuration: { Int($0 / 60) },
                durationFromDisplayValue: { Double($0 * 60) },
                clampDisplayValue: { min(max($0, 1), 60) }
            )

            DurationSettingSection(
                title: "☕ 休息时长",
                duration: $settings.breakDuration,
                sliderRange: 5...300,
                sliderStep: 5,
                unitLabel: "秒",
                displayValueFromDuration: { Int($0) },
                durationFromDisplayValue: { Double($0) },
                clampDisplayValue: { min(max($0, 5), 300) }
            )

            Section("⚙️ 行为") {
                Toggle("保持屏幕常亮", isOn: $settings.keepAwake)
                    .onChange(of: settings.keepAwake) {
                        viewModel.updateKeepAwake(settings.keepAwake)
                    }

                Toggle("休息结束提示音", isOn: $settings.soundEnabled)
            }
        }
        .formStyle(.grouped)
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
            let remaining = viewModel.stateMachine.timerEngine.remainingTime(for: viewModel.stateMachine.currentState)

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
