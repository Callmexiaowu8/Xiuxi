import Foundation

/// UI 层与核心逻辑之间的 ViewModel，封装用户操作意图
@Observable
class FocusViewModel {
    /// 关联的状态机
    let stateMachine: StateMachine
    /// 关联的副作用处理器
    let sideEffects: AppSideEffects
    /// 应用设置
    let settings = SettingsStore.shared

    init(stateMachine: StateMachine, sideEffects: AppSideEffects) {
        self.stateMachine = stateMachine
        self.sideEffects = sideEffects
    }

    /// 暂停当前状态
    func pause() {
        stateMachine.pause()
    }

    /// 从暂停恢复
    func resume() {
        stateMachine.resume()
    }

    /// 立即触发休息
    func triggerBreakNow() {
        stateMachine.triggerBreakNow()
    }

    /// 切换屏幕常亮开关
    func toggleKeepAwake() {
        settings.keepAwake.toggle()
        sideEffects.powerManager.update(keepAwake: settings.keepAwake)
    }

    /// 更新屏幕常亮设置
    func updateKeepAwake(_ value: Bool) {
        settings.keepAwake = value
        sideEffects.powerManager.update(keepAwake: value)
    }
}
