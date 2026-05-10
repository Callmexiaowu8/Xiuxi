import Foundation

/// 状态机副作用协议，定义状态转换时需执行的副作用
protocol StateMachineSideEffects: AnyObject {
    /// 进入专注状态时的副作用
    func onEnterFocusing()
    /// 进入休息状态时的副作用
    func onEnterResting()
    /// 进入暂停状态时的副作用
    func onEnterPaused()
    /// 播放休息结束提示音
    func playBreakEndSound()
}
