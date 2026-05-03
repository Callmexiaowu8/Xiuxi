# 图标重设计 + UI 美化 + Overlay 即时消失 Spec

## Why
应用图标在 Dock 不显示且当前红橙色调不美观需改为天蓝色基调；主窗口和 Popover 排版粗糙需美化；Popover 缺少"屏幕常亮"开关；休息结束后 Overlay 渐变消失期间会露出专注倒计时，应立即消失。

## What Changes
- 重新生成天蓝色基调应用图标，修复 Dock 不显示问题
- 主窗口排版美化：统一间距、视觉层次、控件对齐
- Popover 排版美化：更紧凑的布局、图标增强、统一按钮风格
- Popover 新增"屏幕常亮"Toggle
- 休息结束后 Overlay 立即消失（移除 `hideAnimated()`，改为 `hide()`）

## Impact
- Affected code:
  - `AppIcon.appiconset/AppIcon.png` — 重新生成天蓝色图标
  - `MainWindowView.swift` — 排版美化
  - `PopoverView.swift` — 排版美化 + 新增屏幕常亮开关
  - `StateMachine.swift` — resting→focusing 切换时使用 `hide()` 替代 `hideAnimated()`
  - `OverlayManager.swift` — 可移除 `hideAnimated()` 方法

## ADDED Requirements

### Requirement: 天蓝色应用图标
应用图标 SHALL 使用天蓝色（sky blue）基调，在 Dock 和 Finder 中正确显示。

#### Scenario: Dock 显示图标
- **WHEN** 主窗口打开，应用出现在 Dock
- **THEN** Dock 显示天蓝色基调的应用图标

### Requirement: Popover 屏幕常亮开关
Popover 弹出面板 SHALL 包含"屏幕常亮"Toggle 开关，与 SettingsStore.keepAwake 双向绑定。

#### Scenario: 用户在 Popover 中切换屏幕常亮
- **WHEN** 用户在 Popover 中关闭"屏幕常亮"开关
- **THEN** PowerManager 立即停止防休眠，SettingsStore.keepAwake 更新为 false

### Requirement: 休息结束 Overlay 立即消失
休息阶段结束后 Overlay SHALL 立即消失，不播放渐变动画，避免露出专注阶段倒计时。

#### Scenario: 休息时间自然结束
- **WHEN** 休息时间到期，状态从 resting 切换到 focusing
- **THEN** Overlay 立即消失（无渐变动画）

#### Scenario: 用户手动跳过休息
- **WHEN** 用户点击"跳过休息"按钮
- **THEN** Overlay 可以有短暂淡出（0.3 秒），但不应露出专注倒计时

## MODIFIED Requirements

### Requirement: StateMachine resting→focusing 切换
resting→focusing 切换时 SHALL 使用 `overlayManager.hide()`（立即隐藏）替代 `overlayManager.hideAnimated()`（2.5 秒渐变隐藏）。

### Requirement: PopoverView 布局
PopoverView SHALL 进行排版美化：更紧凑的间距、状态图标、统一按钮风格、新增屏幕常亮 Toggle。

### Requirement: MainWindowView 布局
MainWindowView SHALL 进行排版美化：统一间距、视觉层次、控件对齐。

## REMOVED Requirements

### Requirement: OverlayManager.hideAnimated
**Reason**: 休息结束后渐变消失会露出专注倒计时，用户要求立即消失。`hideAnimated()` 不再需要。
**Migration**: 所有调用 `hideAnimated()` 的地方改为 `hide()`。OverlayView 内部的跳过按钮仍保留 0.3 秒短淡出（用户主动操作，不会露出专注倒计时）。
