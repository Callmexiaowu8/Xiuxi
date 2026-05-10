import Foundation

/// 应用状态枚举，使用 indirect 支持 paused 嵌套
indirect enum AppState: Equatable {
    /// 专注状态，关联值为结束时间
    case focusing(endTime: Date)
    /// 休息状态，关联值为结束时间
    case resting(endTime: Date)
    /// 暂停状态，保存之前的状态和剩余时间
    case paused(previousState: AppState, remaining: TimeInterval)

    /// 是否处于专注状态
    var isFocusing: Bool {
        if case .focusing = self { return true }
        return false
    }

    /// 是否处于休息状态
    var isResting: Bool {
        if case .resting = self { return true }
        return false
    }

    /// 是否处于暂停状态
    var isPaused: Bool {
        if case .paused = self { return true }
        return false
    }

    static func == (lhs: AppState, rhs: AppState) -> Bool {
        switch (lhs, rhs) {
        case (.focusing(let a), .focusing(let b)):
            a == b
        case (.resting(let a), .resting(let b)):
            a == b
        case (.paused(let aPrev, let aRem), .paused(let bPrev, let bRem)):
            aRem == bRem && aPrev == bPrev
        default:
            false
        }
    }
}
