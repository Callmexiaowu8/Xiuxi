# Tasks

- [x] Task 1: 重构 OverlayView — 接收 StateMachine 引用，内部 TimelineView 驱动倒计时
  - [x] 1.1: OverlayView — 将 `remainingTime: TimeInterval` 参数替换为 `stateMachine: StateMachine`
  - [x] 1.2: OverlayView — 添加 TimelineView(.periodic(from:by:)) 包裹倒计时文本，内部调用 `stateMachine.timerEngine.remainingTime(for: stateMachine.currentState)` 获取实时剩余时间
  - [x] 1.3: OverlayView — 保留 `onSkip`、`onHide`、`animateIn` 参数和 `@State isVisible` 动画逻辑不变
  - [x] 1.4: OverlayView — 时间格式改为 `%02d:%02d`（MM:SS 含前导零，与菜单栏一致）

- [x] Task 2: 重构 OverlayManager — 移除 updateRemainingTime，简化接口
  - [x] 2.1: OverlayManager — 移除 `updateRemainingTime()` 方法
  - [x] 2.2: OverlayManager — `show()` 中 OverlayView 传入 `stateMachine` 引用（替代 `remainingTime`）
  - [x] 2.3: OverlayManager — `hideAnimated()` 保持不变
  - [x] 2.4: OverlayManager — `handleScreenChange()` 中 OverlayView 传入 `stateMachine` 引用

- [x] Task 3: 适配 OverlayWindow — 更新 init 接口
  - [x] 3.1: OverlayWindow — `init(screen:overlayView:)` 签名不变，但 OverlayView 内部参数已变，确认兼容

- [x] Task 4: 修复 MenuBarController — 移除 updateOverlayTime 调用
  - [x] 4.1: MenuBarController — 移除 `updateOverlayTime()` 方法
  - [x] 4.2: MenuBarController — 在 `startUpdateTimer` 中移除 `self?.updateOverlayTime()` 调用

- [x] Task 5: 合并 MainWindowView 设置页 + 支持直接输入
  - [x] 5.1: MainWindowView — 将"时间配置"和"行为设置"合并为"通用"标签页
  - [x] 5.2: 专注时长 — Slider + TextField 并排，TextField 显示分钟数，输入后转换为秒存储（范围 1~60 分钟）
  - [x] 5.3: 休息时长 — Slider + TextField 并排，TextField 显示秒数（范围 5~300 秒）
  - [x] 5.4: TextField — 使用 `onSubmit` 或 `onChange` 钳制值到有效范围
  - [x] 5.5: 移除独立的"行为设置"标签页，Toggle 控件移入"通用"标签页

- [x] Task 6: 生成应用图标
  - [x] 6.1: 编写 Swift 脚本生成图标 PNG（使用 SwiftUI 渲染一个简洁的番茄钟图标到 1024x1024 PNG）
  - [x] 6.2: 运行脚本生成图标文件到 Resources 目录
  - [x] 6.3: 更新 AppIcon.appiconset/Contents.json 引用图标文件
  - [x] 6.4: 在 MenuBarController 中设置 statusItem.button 的 image（小图标）

- [x] Task 7: 构建验证
  - [x] 7.1: `xcodebuild` 编译零错误
  - [x] 7.2: 确认 OverlayView 不再接收 `remainingTime` 参数
  - [x] 7.3: 确认 `updateRemainingTime` 方法已移除
  - [x] 7.4: 确认 MainWindowView 只有 3 个标签页

# Task Dependencies
- Task 1 → Task 2 → Task 3 → Task 4（Overlay 重构链式依赖）
- Task 5 独立，可与 Task 1-4 并行
- Task 6 独立，可与 Task 1-5 并行
- Task 7 依赖所有其他任务完成
