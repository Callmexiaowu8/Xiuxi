import AppKit

class SoundManager {
    private var hasPlayed = false

    func playBreakEndSound() {
        guard SettingsStore.shared.soundEnabled else { return }
        guard !hasPlayed else { return }
        hasPlayed = true

        NSSound(named: "Glass")?.play()
        Logger.log("Break end sound played")
    }

    func resetPlaybackFlag() {
        hasPlayed = false
    }
}
