# 修复 Overlay 闪烁 + 合并设置页 + 应用图标 Spec

## Why
休息阶段进入时 Overlay 频繁闪烁，根本原因是 `updateRemainingTime()` 每秒替换整个 `NSHostingView`，破坏 SwiftUI 视图层级；同时主窗口设置页分散且时长仅支持 Slider 无法直接输入；应用缺少正式图标。

## What Changes
- **修复 Overlay 闪烁**：OverlayView 改为接收 `StateMachine` 引用，内部通过 `TimelineView` 自行计算剩余时间，移除 `updateRemainingTime()` 的整视图替换机制
- **合并设置页**：将"时间配置"与"行为设置"合并为一个"通用"标签页，时长支持 Slider + TextField 直接输入
- **添加应用图标**：使用 SwiftUI 代码生成应用图标 PNG 并配置到 AppIcon.appiconset

## Impact
- Affected code:
  - `OverlayView.swift` — 重构为接收 StateMachine，内部用 TimelineView 驱动倒计时
  - `OverlayManager.swift` — 移除 `updateRemainingTime()`，简化 show/hide 逻辑
  - `OverlayWindow.swift` — 适配新的 OverlayView 接口
  - `MenuBarController.swift` — 移除 `updateOverlayTime()` 调用
  - `MainWindowView.swift` — 合并标签页，时长支持直接输入
  - `AppIcon.appiconset/Contents.json` — 配置图标文件引用

## ADDED Requirements

### Requirement: Overlay 不闪烁
OverlayView SHALL 通过 SwiftUI 响应式机制自行获取剩余时间，而非由外部每秒替换整个 contentView。

#### Scenario: 进入休息阶段
- **WHEN** 状态从 focusing 切换到 resting
- **THEN** Overlay 平滑 fade-in 出现，无闪烁

#### Scenario: 休息倒计时更新
- **WHEN** 休息阶段每秒倒计时更新
- **THEN** Overlay 内部时间文本更新，视图不被重建，无闪烁

#### Scenario: 休息阶段自动结束
- **WHEN** 休息时间到期自动切换到 focusing
- **THEN** Overlay 平滑 fade-out 消失

### Requirement: 设置页合并
"时间配置"与"行为设置" SHALL 合并为一个"通用"标签页，时长配置 SHALL 同时支持 Slider 和 TextField 直接输入数值。

#### Scenario: 用户通过 TextField 修改专注时长
- **WHEN** 用户在专注时长 TextField 中输入 "25" 并确认
- **THEN** 专注时长被设置为 25 分钟（1500 秒）

#### Scenario: 用户通过 Slider 修改休息时长
- **WHEN** 用户拖动休息时长 Slider
- **THEN** 对应 TextField 同步更新显示

#### Scenario: 输入超出范围
- **WHEN** 用户在专注时长 TextField 中输入 "0" 或 "100"
- **THEN** 值被钳制到有效范围（1~60 分钟 / 5~300 秒）

### Requirement: 应用图标
应用 SHALL 拥有正式的 AppIcon，在 Dock 和 Finder 中显示。

#### Scenario: 应用在 Dock 中显示
- **WHEN** 主窗口打开，应用出现在 Dock
- **THEN** Dock 图标显示为应用的自定义图标

## MODIFIED Requirements

### Requirement: OverlayView 接口变更
**BREAKING**: OverlayView 从接收 `remainingTime: TimeInterval` 改为接收 `stateMachine: StateMachine`，内部通过 `TimelineView` + `TimerEngine` 自行计算剩余时间。`onSkip` 和 `onHide` 回调保留，`animateIn` 保留。

### Requirement: OverlayManager.updateRemainingTime 移除
`OverlayManager.updateRemainingTime()` 方法 SHALL 被移除，OverlayView 自行管理时间更新。

### Requirement: MainWindowView 标签页结构
MainWindowView 从 4 个标签页（时间配置/行为设置/显示设置/调试信息）改为 3 个标签页（通用/显示设置/调试信息），"通用"标签页包含原"时间配置"和"行为设置"的全部内容。

## REMOVED Requirements

### Requirement: OverlayManager.updateRemainingTime
**Reason**: 每秒替换整个 NSHostingView 导致 SwiftUI 视图层级被破坏，是闪烁的根本原因。改用 SwiftUI 响应式更新。
**Migration**: OverlayView 内部通过 TimelineView 自行获取 StateMachine 的最新状态计算剩余时间。
