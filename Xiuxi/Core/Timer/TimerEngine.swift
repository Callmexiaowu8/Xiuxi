import Foundation

/// 时间计算引擎，基于 Date + endTime 实时计算剩余时间
class TimerEngine {
    /// 计算给定状态的剩余时间（秒）
    func remainingTime(for state: AppState) -> TimeInterval {
        switch state {
        case .focusing(let endTime), .resting(let endTime):
            return max(0, endTime.timeIntervalSinceNow)
        case .paused(_, let remaining):
            return max(0, remaining)
        }
    }

    /// 判断给定状态是否已过期
    func isExpired(for state: AppState) -> Bool {
        remainingTime(for: state) <= 0
    }

    /// 获取给定状态的总时长（秒）
    func duration(for state: AppState) -> TimeInterval {
        switch state {
        case .focusing:
            return SettingsStore.shared.focusDuration
        case .resting:
            return SettingsStore.shared.breakDuration
        case .paused(let previousState, _):
            return duration(for: previousState)
        }
    }
}
