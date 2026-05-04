# 修复菜单栏显示异常 Spec

## Why
上一轮修改将菜单栏从 `button.title` 改为 `NSHostingView` 子视图方式，导致状态栏无法正确计算内容宽度，菜单项被其他应用图标或视窗边缘遮盖。NSHostingView 作为 NSStatusItem.button 的子视图无法正确参与状态栏的自动布局系统。

## What Changes
- 恢复使用 `button.title` 方式显示菜单栏内容（标准、可靠）
- 移除 `MenuBarStatusView.swift` 文件
- 使用对齐到整秒的 `DispatchSourceTimer` 替代原来的 `Timer.scheduledTimer`，确保与 Popover 的 `TimelineView` 在同一整秒边界触发，消除相位差
- 恢复固定宽度 `NSStatusItem(withLength: 80)`

## Impact
- Affected code:
  - `MenuBarController.swift` — 恢复 button.title 方式，使用对齐整秒的定时器
  - `MenuBarStatusView.swift` — 删除

## ADDED Requirements

### Requirement: 菜单栏使用 button.title 显示内容
菜单栏 SHALL 使用 `NSStatusItem.button.title` 显示时间，而非 NSHostingView 子视图。button.title 是状态栏的标准显示方式，能正确参与自动布局。

#### Scenario: 菜单栏正确显示
- **WHEN** 应用运行中
- **THEN** 菜单栏完整显示时间内容，不被其他图标遮盖

### Requirement: 定时器对齐到整秒边界
菜单栏的定时更新 SHALL 对齐到系统时钟的整秒边界，与 Popover 的 TimelineView 同步触发，消除相位差。

#### Scenario: 时间同步
- **WHEN** 用户同时查看菜单栏和 Popover 的时间
- **THEN** 两者显示的倒计时一致，无可见差异

## MODIFIED Requirements

### Requirement: MenuBarController 时间更新机制
MenuBarController SHALL 使用对齐到整秒的定时器驱动 `button.title` 更新。具体实现：
1. 计算当前时间到下一个整秒的延迟
2. 使用 `DispatchQueue.main.asyncAfter` 等待到整秒
3. 在整秒时刻启动 `Timer.scheduledTimer(withTimeInterval: 1.0)` 定期触发
4. 每次触发更新 `button.title` 和调用 `checkAutoTransition()`

### Requirement: MenuBarStatusView
MenuBarStatusView.swift SHALL 被删除，不再使用 NSHostingView 子视图方式。

## REMOVED Requirements

无
