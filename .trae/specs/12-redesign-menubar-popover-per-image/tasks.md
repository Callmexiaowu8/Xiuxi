# Tasks

- [x] Task 1: 重写 PopoverView.swift 为三段式布局
  - [x] 1.1: 实现顶部工具栏（屏幕常亮 Toggle + 进入主窗口/退出应用图标按钮）
  - [x] 1.2: 实现中间倒计时区域（大号时间 + CountdownRingView + 状态文字）
  - [x] 1.3: 实现底部操作区（暂停/继续按钮 + ☕ 休息按钮）
  - [x] 1.4: 调整整体样式、padding、间距，宽度 280pt
  - [x] 1.5: 支持亮色/暗色模式自适应

- [x] Task 2: 调整 CountdownRingView.swift
  - [x] 2.1: 将圆环颜色改为绿色渐变
  - [x] 2.2: 移除中心时钟图标
  - [x] 2.3: 确保在亮色/暗色模式下均清晰可见

- [x] Task 3: 调整 MenuBarController.swift
  - [x] 3.1: 更新菜单栏图标样式
  - [x] 3.2: 确保时间显示格式正确

- [x] Task 4: 构建验证与测试
  - [x] 4.1: 运行 xcodebuild 编译项目，确保零错误零警告
  - [x] 4.2: 验证 Popover 三段式布局完整显示
  - [x] 4.3: 验证倒计时圆环显示绿色渐变
  - [x] 4.4: 验证亮色模式下所有 UI 元素正常显示
  - [x] 4.5: 验证暗色模式下所有 UI 元素自适应且可读
  - [x] 4.6: 验证顶部工具栏按钮功能正常
  - [x] 4.7: 验证底部操作按钮功能正常

# Task Dependencies
- Task 1 (PopoverView) 和 Task 2 (CountdownRingView) 可并行
- Task 3 (MenuBar) 独立，可与 Task 1/2 并行
- Task 4 (验证) 依赖 Task 1-3 全部完成
