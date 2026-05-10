import Foundation

/// 管理应用状态转换的核心状态机，通过语义方法控制 focusing/resting/paused 三种状态的切换
@Observable
class StateMachine {
    /// 当前应用状态，只读外部访问
    private(set) var currentState: AppState
    /// 状态转换副作用处理器
    weak var sideEffects: StateMachineSideEffects?
    private var autoTransitionTimer: Timer?

    /// 时间计算引擎
    let timerEngine = TimerEngine()
    /// 应用设置，直接引用 SettingsStore.shared
    let settings = SettingsStore.shared

    init() {
        let endTime = Date.now + settings.focusDuration
        self.currentState = .focusing(endTime: endTime)
        Logger.stateTransition("init", "focusing")
        startAutoTransitionTimer()
    }

    deinit {
        stopAutoTransitionTimer()
    }

    private func transition(to newState: AppState) {
        let oldState = currentState
        Logger.stateTransition(String(describing: oldState), String(describing: newState))

        currentState = newState

        switch newState {
        case .focusing:
            sideEffects?.onEnterFocusing()
        case .resting:
            sideEffects?.onEnterResting()
        case .paused:
            sideEffects?.onEnterPaused()
        }
    }

    /// 暂停当前状态，保存剩余时间
    func pause() {
        guard !currentState.isPaused else { return }
        let remaining = timerEngine.remainingTime(for: currentState)
        Logger.userAction("pause")
        transition(to: .paused(previousState: currentState, remaining: remaining))
    }

    /// 从暂停恢复到之前的状态
    func resume() {
        guard case .paused(let previousState, let remaining) = currentState else { return }
        Logger.userAction("resume")
        let newEndTime = Date.now + remaining
        switch previousState {
        case .focusing:
            transition(to: .focusing(endTime: newEndTime))
        case .resting:
            transition(to: .resting(endTime: newEndTime))
        case .paused:
            assertionFailure("Nested paused state should not occur")
            transition(to: .focusing(endTime: Date.now + settings.focusDuration))
        }
    }

    /// 立即触发休息，仅在 focusing 或 paused 状态下有效
    func triggerBreakNow() {
        guard currentState.isFocusing || currentState.isPaused else { return }
        Logger.userAction("triggerBreakNow")
        transition(to: .resting(endTime: Date.now + settings.breakDuration))
    }

    /// 跳过休息，仅在 resting 状态下有效
    func skipBreak() {
        guard currentState.isResting else { return }
        Logger.userAction("skipBreak")
        transition(to: .focusing(endTime: Date.now + settings.focusDuration))
    }

    /// 检查并执行自动状态转换（focusing→resting 或 resting→focusing）
    func checkAutoTransition() {
        guard !currentState.isPaused else { return }
        guard timerEngine.isExpired(for: currentState) else { return }
        Logger.systemEvent("Auto transition triggered")
        switch currentState {
        case .focusing:
            transition(to: .resting(endTime: Date.now + settings.breakDuration))
        case .resting:
            sideEffects?.playBreakEndSound()
            transition(to: .focusing(endTime: Date.now + settings.focusDuration))
        case .paused:
            break
        }
    }

    /// 系统休眠时暂停当前状态
    func handleSleep() {
        guard !currentState.isPaused else { return }
        Logger.systemEvent("sleep")
        pause()
    }

    /// 系统唤醒时恢复之前的状态
    func handleWake() {
        guard currentState.isPaused else { return }
        Logger.systemEvent("wake")
        resume()
    }

    /// 启动自动状态转换定时器
    func startAutoTransitionTimer() {
        guard autoTransitionTimer == nil else { return }
        let now = Date()
        let fractionalSeconds = now.timeIntervalSince1970.truncatingRemainder(dividingBy: 1.0)
        let delay = 1.0 - fractionalSeconds

        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            self?.checkAutoTransition()
            self?.autoTransitionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
                self?.checkAutoTransition()
            }
        }
    }

    /// 停止自动状态转换定时器
    func stopAutoTransitionTimer() {
        autoTransitionTimer?.invalidate()
        autoTransitionTimer = nil
    }
}
