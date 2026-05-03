import Foundation

class PowerManager {
    private var activityToken: (any NSObjectProtocol)?

    func enableKeepAwake() {
        guard activityToken == nil else { return }
        activityToken = ProcessInfo.processInfo.beginActivity(
            options: [.idleSystemSleepDisabled, .idleDisplaySleepDisabled],
            reason: "Focus Mode"
        )
        Logger.log("Keep awake enabled")
    }

    func disableKeepAwake() {
        guard let token = activityToken else { return }
        ProcessInfo.processInfo.endActivity(token)
        activityToken = nil
        Logger.log("Keep awake disabled")
    }

    func update(keepAwake: Bool) {
        if keepAwake {
            enableKeepAwake()
        } else {
            disableKeepAwake()
        }
    }
}
