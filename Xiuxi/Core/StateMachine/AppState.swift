import Foundation

indirect enum AppState: Equatable {
    case focusing(endTime: Date)
    case resting(endTime: Date)
    case paused(previousState: AppState, remaining: TimeInterval)

    var isFocusing: Bool {
        if case .focusing = self { return true }
        return false
    }

    var isResting: Bool {
        if case .resting = self { return true }
        return false
    }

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
