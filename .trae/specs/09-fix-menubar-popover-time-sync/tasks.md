# Tasks

- [x] Task 1: 创建 MenuBarStatusView SwiftUI 视图
  - [x] 1.1: 新建 `Xiuxi/UI/MenuBar/MenuBarStatusView.swift`
  - [x] 1.2: 使用 `TimelineView(.periodic(from: .now, by: 1))` 驱动时间显示
  - [x] 1.3: 根据状态显示不同内容（🍅 MM:SS / ☕ MM:SS / ⏸ 暂停）
  - [x] 1.4: TimelineView 更新时通过 onChange(of: remainingSeconds) 调用 checkAutoTransition()

- [x] Task 2: 修改 MenuBarController 使用 SwiftUI 视图
  - [x] 2.1: 移除 `updateTimer` 属性、`startUpdateTimer()` 方法、`updateStatusTitle()` 方法
  - [x] 2.2: 在 `setup()` 中将 `statusItem.button` 的内容设置为 `MenuBarStatusView`（使用 NSHostingView）
  - [x] 2.3: 使用 NSStatusItem.variableLength 替代固定长度 80

- [x] Task 3: 构建验证
  - [x] 3.1: `xcodebuild` 编译零错误
  - [x] 3.2: 确认菜单栏使用 TimelineView 与 Popover 同步

# Task Dependencies
- Task 1 和 Task 2 顺序执行（Task 2 依赖 Task 1）
- Task 3 依赖 Task 1 和 Task 2 完成
