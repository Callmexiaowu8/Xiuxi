import Foundation

/// 管理屏幕常亮功能，通过 ProcessInfo activity 机制防止系统休眠
class PowerManager {
    private var activityToken: (any NSObjectProtocol)?

    /// 启用屏幕常亮
    func enableKeepAwake() {
        guard activityToken == nil else { return }
        activityToken = ProcessInfo.processInfo.beginActivity(
            options: [.idleSystemSleepDisabled, .idleDisplaySleepDisabled],
            reason: "Focus Mode"
        )
        Logger.log("Keep awake enabled")
    }

    /// 禁用屏幕常亮
    func disableKeepAwake() {
        guard let token = activityToken else { return }
        ProcessInfo.processInfo.endActivity(token)
        activityToken = nil
        Logger.log("Keep awake disabled")
    }

    /// 根据设置更新屏幕常亮状态
    func update(keepAwake: Bool) {
        if keepAwake {
            enableKeepAwake()
        } else {
            disableKeepAwake()
        }
    }
}
