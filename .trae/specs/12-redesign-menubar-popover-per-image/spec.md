# 重新设计顶部菜单栏和 Popover 页面 Spec

## Why
当前 Popover 和菜单栏的 UI 设计与用户提供的参考图效果存在差距。参考图展示了一个更简洁、现代的设计：顶部左侧是「屏幕常亮」Toggle 开关，右侧是图标按钮（进入主窗口、退出应用），中间是倒计时圆环 + 大字体时间 + 状态文字，底部是操作按钮。需要按照参考图重新设计，并支持亮色/暗色模式。

## What Changes
- **重新设计 PopoverView**：
  - 顶部工具栏：左侧「屏幕常亮」Toggle，右侧「进入主窗口」和「退出应用」图标按钮
  - 中间区域：倒计时圆环（CountdownRingView）+ 大号时间显示 + 状态文字
  - 底部操作区：「暂停/继续」和「☕ 休息」按钮
  - 整体宽度保持 280pt，支持亮色/暗色模式自适应
- **重新设计菜单栏图标**：
  - 使用简洁的图标替代 emoji，支持亮色/暗色模式
- **CountdownRingView 调整**：
  - 圆环颜色改为绿色渐变（与参考图一致）
  - 移除中心时钟图标，改为在圆环下方/旁边显示时间

## Impact
- Affected specs: UI 设计规范
- Affected code:
  - `Xiuxi/UI/Popover/PopoverView.swift` — 完全重写布局
  - `Xiuxi/UI/Popover/CountdownRingView.swift` — 调整颜色和移除中心图标
  - `Xiuxi/UI/MenuBar/MenuBarController.swift` — 调整菜单栏图标

## ADDED Requirements

### Requirement: Popover 顶部工具栏
Popover SHALL 在顶部显示工具栏，具体布局：
- 左侧：「屏幕常亮」Toggle 开关（带绿色开关样式）
- 右侧：两个图标按钮
  - 「进入主窗口」按钮：使用 SF Symbol `arrow.up.forward.app` 或类似图标，下方带文字说明
  - 「退出应用」按钮：使用 SF Symbol `power` 或类似图标，下方带文字说明
- 工具栏与下方内容区域保持适当间距

#### Scenario: 顶部工具栏显示
- **WHEN** 用户打开 Popover
- **THEN** 顶部显示「屏幕常亮」Toggle 在左，两个图标按钮在右

#### Scenario: 点击图标按钮
- **WHEN** 用户点击「进入主窗口」图标
- **THEN** 打开应用主窗口
- **WHEN** 用户点击「退出应用」图标
- **THEN** 应用正常退出

### Requirement: Popover 中间倒计时区域
Popover SHALL 在中间区域显示倒计时，具体布局：
- 上方：大号时间显示（如 "24:39"），使用等宽字体，约 48pt
- 中间：CountdownRingView 倒计时圆环，尺寸约 200x200pt
- 圆环下方：状态文字（如「保持专注」），使用 secondary 色
- 圆环颜色：绿色渐变（与参考图一致）

#### Scenario: 倒计时区域显示
- **WHEN** 用户打开 Popover 查看倒计时
- **THEN** 显示大号时间、绿色圆环、状态文字

### Requirement: Popover 底部操作区
Popover SHALL 在底部显示操作按钮：
- 两个并排的按钮
  - 左侧：「暂停 / 继续」按钮，使用 bordered 样式
  - 右侧：「☕ 休息」按钮，使用 bordered 样式，带咖啡 emoji
- 按钮宽度均分，间距 12pt

#### Scenario: 操作按钮显示
- **WHEN** 用户打开 Popover
- **THEN** 底部显示两个操作按钮，根据状态显示「暂停」或「继续」

### Requirement: 亮色/暗色模式支持
Popover SHALL 完整支持 macOS 系统的亮色/暗色模式切换：
- 背景色自动适应
- 文字颜色自动反转
- 圆环颜色在两种模式下均清晰可见
- 按钮样式自动适配

#### Scenario: 模式切换
- **WHEN** 用户在系统设置中切换亮色/暗色模式
- **THEN** Popover 所有元素自动适配当前模式

## MODIFIED Requirements

### Requirement: PopoverView.swift
PopoverView.swift SHALL 完全重写，采用新的三段式布局：顶部工具栏、中间倒计时区、底部操作区。

### Requirement: CountdownRingView.swift
CountdownRingView.swift SHALL 调整圆环颜色为绿色渐变，移除中心时钟图标。

## REMOVED Requirements

### Requirement: 原有四段式布局
**原因**: 用户要求按照参考图重新设计，新的布局更简洁
**迁移**: 移除原有的蓝点状态区、独立时间显示区，将时间整合到圆环区域
