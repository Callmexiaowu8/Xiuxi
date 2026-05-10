# Tasks

- [x] Task 1: 菜单栏圆环与时间间距 + 字体
  - [x] 1.1: MenuBarIconRenderer — 图标宽度从 18 增加到 22（右侧留 4pt 空白）
  - [x] 1.2: MenuBarController — 字体从 monospacedSystemFont 改为 systemFont(ofSize: 14, weight: .medium)
  - [x] 1.3: MenuBarIconRenderer — 新增 isPaused 参数，暂停时圆环为黄色

- [x] Task 2: Popover 圆环颜色区分暂停/运行
  - [x] 2.1: CountdownRingView — 新增 `isPaused: Bool` 参数
  - [x] 2.2: drawProgress 方法 — isPaused=true 时使用黄色渐变，isPaused=false 时使用绿色渐变
  - [x] 2.3: PopoverView — 传递 `viewModel.stateMachine.currentState.isPaused` 给 CountdownRingView

- [x] Task 3: 修复 Popover 首次打开灰暗问题
  - [x] 3.1: MenuBarController — 在 togglePopover 显示 popover 后，强制刷新 needsLayout + layoutSubtreeIfNeeded

- [x] Task 4: 修复应用启动空白窗口
  - [x] 4.1: FocusApp.swift — WindowGroup 替换为 Settings scene

- [x] Task 5: 构建验证
  - [x] 5.1: `xcodebuild` 编译零错误

# Task Dependencies
- Task 1、2、3、4 独立，可并行执行
- Task 5 依赖 Task 1-4 完成
