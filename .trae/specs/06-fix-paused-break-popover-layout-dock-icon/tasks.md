# Tasks

- [x] Task 1: 修改 triggerBreakNow() 支持暂停状态
  - [x] 1.1: StateMachine.swift — 将守卫条件从 `guard currentState.isFocusing` 改为 `guard currentState.isFocusing || currentState.isPaused`
  - [x] 1.2: 从暂停状态触发时，直接 transition 到 resting，休息结束后 checkAutoTransition 会自动进入新的 focusing 循环
  - [x] 1.3: 验证暂停状态下"立刻休息"按钮可正常触发

- [x] Task 2: Popover 底部按钮同行排列
  - [x] 2.1: PopoverView.swift — 将"打开主窗口"和"退出"按钮从 VStack 改为 HStack 并排排列
  - [x] 2.2: 调整按钮样式确保同行布局美观，Popover 高度从 360 调整为 330

- [x] Task 3: 修复 Dock 图标显示（LSUIElement 构建设置）
  - [x] 3.1: project.pbxproj — 将 Debug 和 Release 配置中的 `INFOPLIST_KEY_LSUIElement = YES` 改为 `INFOPLIST_KEY_LSUIElement = NO`
  - [x] 3.2: 构建验证通过

- [x] Task 4: 构建验证
  - [x] 4.1: `xcodebuild` 编译零错误
  - [x] 4.2: 确认暂停状态下"立刻休息"可触发
  - [x] 4.3: 确认 Popover 底部按钮同行排列
  - [x] 4.4: 确认 LSUIElement 已改为 NO

# Task Dependencies
- Task 1、Task 2、Task 3 独立，可并行执行
- Task 4 依赖 Task 1-3 完成
