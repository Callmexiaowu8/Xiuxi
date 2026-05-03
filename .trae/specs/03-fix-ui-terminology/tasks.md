# Tasks

- [x] Task 1: 修复菜单栏宽度抖动
  - [x] 1.1: MenuBarController — 将 `NSStatusItem.variableLength` 改为固定宽度（约 80pt）
  - [x] 1.2: MenuBarController — 时间格式从 `%d:%02d` 改为 `%02d:%02d`（MM:SS 含前导零）
  - [x] 1.3: MenuBarController — 使用 `button.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)` 设置等宽字体
  - [x] 1.4: 验证：时间从 10:00 → 9:59 时菜单栏无抖动

- [x] Task 2: 修复 Popover 失焦自动关闭
  - [x] 2.1: MenuBarController — 确认 `popover.behavior = .transient` 已生效
  - [x] 2.2: MenuBarController — 添加全局事件监听器，点击状态栏按钮外部时关闭 Popover
  - [x] 2.3: MenuBarController — 在 Popover 显示/隐藏时添加 Logger 日志
  - [x] 2.4: 验证：点击 Popover 外部区域时 Popover 自动关闭

- [x] Task 3: 主窗口 Dock 图标切换
  - [x] 3.1: AppDelegate — `showMainWindow()` 中添加 `NSApp.setActivationPolicy(.regular)` + Logger
  - [x] 3.2: AppDelegate — 监听主窗口关闭通知，切换回 `NSApp.setActivationPolicy(.accessory)` + Logger
  - [x] 3.3: 验证：打开主窗口时 Dock 出现图标，关闭时 Dock 图标消失

- [x] Task 4: Overlay 渐变动画
  - [x] 4.1: OverlayView — 添加 `@State var isVisible: Bool` 属性，控制 opacity 动画
  - [x] 4.2: OverlayView — 使用 `.opacity(isVisible ? 1 : 0).animation(.easeInOut(duration: 2.5), value: isVisible)` 实现渐变
  - [x] 4.3: OverlayView — 在 `onAppear` 中设置 `isVisible = true` 触发 fade-in
  - [x] 4.4: OverlayManager — 添加 `func hideAnimated()` 方法，先触发 fade-out 再 orderOut
  - [x] 4.5: OverlayManager — 修改 OverlayView 传入 `onHide` 回调以支持动画后关闭
  - [x] 4.6: StateMachine — resting→focusing 切换时使用 `hideAnimated()` 替代 `hide()`
  - [x] 4.7: 验证：进入休息阶段有 2~3 秒 fade-in，退出有 fade-out，点击跳过可中断

- [x] Task 5: 术语统一 — `immediateBreak` → `triggerBreakNow`
  - [x] 5.1: StateMachine.swift — `func immediateBreak()` 重命名为 `func triggerBreakNow()`
  - [x] 5.2: StateMachine.swift — 日志从 `"immediateBreak"` 改为 `"triggerBreakNow"`
  - [x] 5.3: PopoverView.swift — 按钮文本从 "立刻休息" 改为 "立刻进入休息"，调用 `triggerBreakNow()`
  - [x] 5.4: OverlayManager.swift — 日志从 "Overlay shown/hidden" 改为使用 Logger 新方法
  - [x] 5.5: 验证：全局搜索 `immediateBreak` 无残留

- [x] Task 6: Logger 增强
  - [x] 6.1: Logger.swift — 新增 `static func uiEvent(_ event: String)` 方法
  - [x] 6.2: 在 Popover show/hide 处添加 `Logger.uiEvent("Popover shown")` / `Logger.uiEvent("Popover hidden")`
  - [x] 6.3: 在 OverlayManager show/hide 处添加 `Logger.uiEvent("Overlay shown")` / `Logger.uiEvent("Overlay hidden")`
  - [x] 6.4: 在 activationPolicy 切换处添加 `Logger.uiEvent("Activation policy changed: ... → ...")`
  - [x] 6.5: 验证：所有新增日志点均有对应日志输出

- [x] Task 7: 构建验证
  - [x] 7.1: 执行 `xcodebuild` 编译，确保零错误零警告
  - [x] 7.2: 全局搜索确认无 `immediateBreak` 残留
  - [x] 7.3: 全局搜索确认术语一致性

# Task Dependencies
- Task 6 (Logger 增强) 应先于 Task 2/3/4/5 完成，因为后续任务依赖新日志方法
- Task 5 (术语统一) 与 Task 1/2/3/4 可并行
- Task 7 (构建验证) 依赖所有其他任务完成
