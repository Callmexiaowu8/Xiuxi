import AppKit

/// 管理提示音播放，每个状态周期只播放一次
class SoundManager {
    /// 提示音名称
    let soundName: String
    private var hasPlayed = false

    init(soundName: String = "Glass") {
        self.soundName = soundName
    }

    /// 播放休息结束提示音，每个周期仅播放一次
    func playBreakEndSound() {
        guard SettingsStore.shared.soundEnabled else { return }
        guard !hasPlayed else { return }
        hasPlayed = true

        NSSound(named: soundName)?.play()
        Logger.log("Break end sound played")
    }

    /// 重置播放标志，在状态转换时调用
    func resetPlaybackFlag() {
        hasPlayed = false
    }
}
