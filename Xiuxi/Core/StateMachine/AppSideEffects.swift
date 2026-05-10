import Foundation

/// 应用层副作用实现，管理 overlay/声音/电源等副作用
class AppSideEffects: StateMachineSideEffects {
    /// 覆盖层管理器
    let overlayManager = OverlayManager()
    /// 提示音管理器
    let soundManager = SoundManager()
    /// 电源管理器
    let powerManager = PowerManager()
    /// 应用设置
    let settings = SettingsStore.shared

    func onEnterFocusing() {
        overlayManager.hide()
        soundManager.resetPlaybackFlag()
        powerManager.update(keepAwake: settings.keepAwake)
    }

    func onEnterResting() {
        overlayManager.show()
        soundManager.resetPlaybackFlag()
        powerManager.update(keepAwake: settings.keepAwake)
    }

    func onEnterPaused() {
        overlayManager.hide()
        powerManager.disableKeepAwake()
    }

    func playBreakEndSound() {
        soundManager.playBreakEndSound()
    }
}
