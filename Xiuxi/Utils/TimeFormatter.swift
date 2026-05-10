import Foundation

/// 时间格式化工具
struct TimeFormatter {
    /// 将秒数格式化为 MM:SS 字符串
    static func formatRemaining(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        let seconds = Int(seconds) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
