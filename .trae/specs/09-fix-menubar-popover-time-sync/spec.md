# 修复菜单栏与 Popover 时间同步误差 Spec

## Why
菜单栏使用 `Timer.scheduledTimer` 更新时间，Popover 使用 `TimelineView(.periodic)` 更新时间，两个独立定时器启动时刻不同导致相位差，最坏情况下产生约 1 秒的视觉差异。

## What Changes
- 将菜单栏的 `Timer` 替换为 `TimelineView(.periodic)`，与 Popover 使用相同的 SwiftUI 时间驱动机制
- 菜单栏按钮内容改为 SwiftUI `View`，由 `TimelineView` 驱动刷新，消除两个定时器之间的相位差

## Impact
- Affected code:
  - `MenuBarController.swift` — 移除 `Timer`，改用 SwiftUI `TimelineView` 驱动菜单栏按钮
  - 新增 `MenuBarStatusView.swift` — 菜单栏状态视图（TimelineView 驱动）

## ADDED Requirements

### Requirement: 菜单栏与 Popover 时间同步
菜单栏和 Popover 的时间显示 SHALL 使用相同的时间驱动机制，消除独立定时器之间的相位差。

#### Scenario: 时间显示一致
- **WHEN** 用户同时查看菜单栏时间和 Popover 时间
- **THEN** 两者显示的倒计时完全一致，无视觉差异

#### Scenario: 时间精确更新
- **WHEN** 倒计时从 04:10 变为 04:09
- **THEN** 菜单栏和 Popover 在同一帧内同步更新

## MODIFIED Requirements

### Requirement: MenuBarController 时间更新机制
MenuBarController SHALL 使用 SwiftUI `TimelineView(.periodic(from: .now, by: 1))` 替代 `Timer.scheduledTimer` 来驱动菜单栏按钮内容更新。`NSStatusItem.button` 的 `contentView` 设置为包含 `TimelineView` 的 SwiftUI 视图，确保与 Popover 的 `TimelineView` 同步刷新。

移除以下代码：
- `updateTimer` 属性
- `startUpdateTimer()` 方法
- `updateStatusTitle()` 方法

替换为：
- 创建 `MenuBarStatusView` SwiftUI 视图，使用 `TimelineView(.periodic(from: .now, by: 1))` 驱动
- 在 `setup()` 中将 `statusItem.button` 的内容设置为 `MenuBarStatusView`

### Requirement: checkAutoTransition 触发时机
`checkAutoTransition()` SHALL 由 `TimelineView` 的更新回调触发，而非由独立的 `Timer` 触发。在 `MenuBarStatusView` 的 `TimelineView` 更新时，同时调用 `stateMachine.checkAutoTransition()`。

## REMOVED Requirements

无
