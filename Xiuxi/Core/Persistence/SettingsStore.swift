import Foundation

/// 应用设置持久化存储，基于 UserDefaults 的单例
@Observable
class SettingsStore {
    /// 全局单例实例
    static let shared = SettingsStore()

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let focusDuration = "focusDuration"
        static let breakDuration = "breakDuration"
        static let keepAwake = "keepAwake"
        static let soundEnabled = "soundEnabled"
        static let hasLaunchedBefore = "hasLaunchedBefore"
    }

    /// 专注时长（秒），范围 60-3600
    var focusDuration: TimeInterval {
        didSet {
            focusDuration = min(max(focusDuration, 60), 3600)
            defaults.set(focusDuration, forKey: Keys.focusDuration)
            Logger.log("Setting changed: focusDuration = \(focusDuration)")
        }
    }

    /// 休息时长（秒），范围 5-300
    var breakDuration: TimeInterval {
        didSet {
            breakDuration = min(max(breakDuration, 5), 300)
            defaults.set(breakDuration, forKey: Keys.breakDuration)
            Logger.log("Setting changed: breakDuration = \(breakDuration)")
        }
    }

    /// 是否保持屏幕常亮
    var keepAwake: Bool {
        didSet {
            defaults.set(keepAwake, forKey: Keys.keepAwake)
            Logger.log("Setting changed: keepAwake = \(keepAwake)")
        }
    }

    /// 是否启用休息结束提示音
    var soundEnabled: Bool {
        didSet {
            defaults.set(soundEnabled, forKey: Keys.soundEnabled)
            Logger.log("Setting changed: soundEnabled = \(soundEnabled)")
        }
    }

    /// 是否已首次启动过
    var hasLaunchedBefore: Bool {
        didSet {
            defaults.set(hasLaunchedBefore, forKey: Keys.hasLaunchedBefore)
            Logger.log("Setting changed: hasLaunchedBefore = \(hasLaunchedBefore)")
        }
    }

    private init() {
        self.focusDuration = defaults.object(forKey: Keys.focusDuration) as? TimeInterval ?? 20 * 60
        self.breakDuration = defaults.object(forKey: Keys.breakDuration) as? TimeInterval ?? 30
        self.keepAwake = defaults.object(forKey: Keys.keepAwake) as? Bool ?? true
        self.soundEnabled = defaults.object(forKey: Keys.soundEnabled) as? Bool ?? true
        self.hasLaunchedBefore = defaults.object(forKey: Keys.hasLaunchedBefore) as? Bool ?? false
    }
}
