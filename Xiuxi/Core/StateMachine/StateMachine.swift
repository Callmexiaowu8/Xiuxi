import Foundation

@Observable
class StateMachine {
    private(set) var currentState: AppState

    let timerEngine = TimerEngine()
    let overlayManager = OverlayManager()
    let soundManager = SoundManager()
    let powerManager = PowerManager()
    let settings = SettingsStore.shared

    init() {
        let endTime = Date.now + settings.focusDuration
        self.currentState = .focusing(endTime: endTime)
        Logger.stateTransition("init", "focusing")

        if settings.keepAwake {
            powerManager.enableKeepAwake()
        }
    }

    func transition(to newState: AppState) {
        let oldState = currentState
        Logger.stateTransition(String(describing: oldState), String(describing: newState))

        currentState = newState

        switch newState {
        case .focusing:
            overlayManager.hide()
            soundManager.resetPlaybackFlag()
            powerManager.update(keepAwake: settings.keepAwake)
        case .resting:
            overlayManager.show()
            soundManager.resetPlaybackFlag()
            powerManager.update(keepAwake: settings.keepAwake)
        case .paused:
            overlayManager.hide()
            powerManager.disableKeepAwake()
        }
    }

    func pause() {
        guard !currentState.isPaused else { return }
        let remaining = timerEngine.remainingTime(for: currentState)
        Logger.userAction("pause")
        transition(to: .paused(previousState: currentState, remaining: remaining))
    }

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
            transition(to: .focusing(endTime: Date.now + settings.focusDuration))
        }
    }

    func triggerBreakNow() {
        guard currentState.isFocusing || currentState.isPaused else { return }
        Logger.userAction("triggerBreakNow")
        transition(to: .resting(endTime: Date.now + settings.breakDuration))
    }

    func skipBreak() {
        guard currentState.isResting else { return }
        Logger.userAction("skipBreak")
        transition(to: .focusing(endTime: Date.now + settings.focusDuration))
    }

    func checkAutoTransition() {
        guard !currentState.isPaused else { return }
        guard timerEngine.isExpired(for: currentState) else { return }

        switch currentState {
        case .focusing:
            transition(to: .resting(endTime: Date.now + settings.breakDuration))
        case .resting:
            soundManager.playBreakEndSound()
            transition(to: .focusing(endTime: Date.now + settings.focusDuration))
        case .paused:
            break
        }
    }

    func handleSleep() {
        guard !currentState.isPaused else { return }
        Logger.systemEvent("sleep")
        pause()
    }

    func handleWake() {
        guard currentState.isPaused else { return }
        Logger.systemEvent("wake")
        resume()
    }
}
