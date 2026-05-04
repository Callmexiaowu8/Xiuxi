# Tasks

- [x] Task 1: 菜单栏图标改为实时圆环
  - [x] 1.1: 在 MenuBarController.swift 中实现动态圆环 NSImage 绘制方法
  - [x] 1.2: 修改 updateStatusTitle() 使用圆环图标替代 emoji
  - [x] 1.3: 支持亮色/暗色模式颜色适配

- [x] Task 2: CountdownRingView 圆环方向与时间显示
  - [x] 2.1: 修改圆环绘制方向为顺时针
  - [x] 2.2: 添加时间字符串参数并在圆环中心显示
  - [x] 2.3: 实现字体大小自适应（兼容大数字）

- [x] Task 3: PopoverView 布局调整
  - [x] 3.1: 移除独立的 TimelineView 时间显示
  - [x] 3.2: 将时间传入 CountdownRingView
  - [x] 3.3: Toggle 显示「保持常亮」文字标签
  - [x] 3.4: 底部按钮变大变明显（.borderedProminent + 增大尺寸）

- [x] Task 4: 构建验证与测试
  - [x] 4.1: 运行 xcodebuild 编译项目，确保零错误零警告
  - [x] 4.2: 验证菜单栏显示圆环图标且进度实时更新
  - [x] 4.3: 验证 Popover 圆环顺时针方向
  - [x] 4.4: 验证时间显示在圆环内部中心
  - [x] 4.5: 验证大数字时间字体自适应
  - [x] 4.6: 验证「保持常亮」文字标签显示
  - [x] 4.7: 验证底部按钮变大且视觉明显
  - [x] 4.8: 验证亮色/暗色模式正常

# Task Dependencies
- Task 1 (菜单栏) 独立
- Task 2 (CountdownRingView) 必须在 Task 3 (PopoverView) 之前完成
- Task 3 (PopoverView) 依赖 Task 2
- Task 4 (验证) 依赖 Task 1-3 全部完成
