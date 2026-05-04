# Tasks

- [ ] Task 1: 恢复 MenuBarController 使用 button.title + 对齐整秒定时器
  - [ ] 1.1: 恢复 `statusItem(withLength: 80)` 固定宽度
  - [ ] 1.2: 移除 NSHostingView 相关代码
  - [ ] 1.3: 恢复 `updateStatusTitle()` 方法使用 `button.title`
  - [ ] 1.4: 实现对齐整秒的定时器启动逻辑
  - [ ] 1.5: 恢复 `deactivate()` 中的 timer 清理

- [ ] Task 2: 删除 MenuBarStatusView.swift
  - [ ] 2.1: 删除 `/Users/lian/Xcode/Xiuxi/Xiuxi/UI/MenuBar/MenuBarStatusView.swift`

- [ ] Task 3: 构建验证
  - [ ] 3.1: `xcodebuild` 编译零错误
  - [ ] 3.2: 确认菜单栏完整显示时间内容

# Task Dependencies
- Task 1 和 Task 2 可并行执行
- Task 3 依赖 Task 1 和 Task 2 完成
