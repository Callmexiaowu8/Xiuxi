import Foundation

@Observable
class SettingsStore {
    static let shared = SettingsStore()

    private let defaults = UserDefaults.standard

    private enum Keys {
        static let focusDuration = "focusDuration"
        static let breakDuration = "breakDuration"
        static let keepAwake = "keepAwake"
        static let soundEnabled = "soundEnabled"
        static let hasLaunchedBefore = "hasLaunchedBefore"
    }

    var focusDuration: TimeInterval {
        didSet {
            defaults.set(focusDuration, forKey: Keys.focusDuration)
        }
    }

    var breakDuration: TimeInterval {
        didSet {
            defaults.set(breakDuration, forKey: Keys.breakDuration)
        }
    }

    var keepAwake: Bool {
        didSet {
            defaults.set(keepAwake, forKey: Keys.keepAwake)
        }
    }

    var soundEnabled: Bool {
        didSet {
            defaults.set(soundEnabled, forKey: Keys.soundEnabled)
        }
    }

    var hasLaunchedBefore: Bool {
        didSet {
            defaults.set(hasLaunchedBefore, forKey: Keys.hasLaunchedBefore)
        }
    }

    private init() {
        self.focusDuration = defaults.object(forKey: Keys.focusDuration) as? TimeInterval ?? 20 * 60
        self.breakDuration = defaults.object(forKey: Keys.breakDuration) as? TimeInterval ?? 30
        self.keepAwake = defaults.object(forKey: Keys.keepAwake) as? Bool ?? true
        self.soundEnabled = defaults.object(forKey: Keys.soundEnabled) as? Bool ?? true
        self.hasLaunchedBefore = defaults.bool(forKey: Keys.hasLaunchedBefore)
    }
}
