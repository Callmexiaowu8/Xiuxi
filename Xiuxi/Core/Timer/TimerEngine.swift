import Foundation

class TimerEngine {
    func remainingTime(for state: AppState) -> TimeInterval {
        switch state {
        case .focusing(let endTime), .resting(let endTime):
            return max(0, endTime.timeIntervalSinceNow)
        case .paused(_, let remaining):
            return max(0, remaining)
        }
    }

    func isExpired(for state: AppState) -> Bool {
        remainingTime(for: state) <= 0
    }
}
