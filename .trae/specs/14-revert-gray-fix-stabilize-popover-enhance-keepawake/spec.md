# Popover 灰暗回退 + 位移修复 + 常亮按钮反馈 Spec

## Why
Popover 首次打开灰暗的修复代码需回退（实际问题可能是失焦时变暗）；Popover 位置随倒计时变化轻微位移；保持常亮按钮点击后视觉反馈不明显。

## What Changes
- 回退 `needsLayout` + `layoutSubtreeIfNeeded()` 代码
- 核实 Popover 失焦时是否变暗，如是则设置 popover 窗口 `appearsDisabled = false`
- 修复 Popover 位置位移：使用固定宽度 `NSStatusItem` 替代 `variableLength`，避免内容变化导致按钮位置变化从而影响 popover 定位
- 增强保持常亮按钮的视觉反馈：添加背景圆形 + 动画效果

## Impact
- Affected code:
  - `MenuBarController.swift` — 回退 layout 代码，修复 popover 位移
  - `PopoverView.swift` — 增强常亮按钮视觉反馈

## ADDED Requirements

### Requirement: Popover 失焦不变暗
Popover 在失焦时 SHALL 保持正常颜色，不应变暗。

#### Scenario: Popover 失焦
- **WHEN** Popover 打开后用户点击其他窗口
- **THEN** Popover 内容保持正常颜色（但 popover 会因 `.transient` 行为自动关闭）

### Requirement: Popover 位置稳定
Popover 位置 SHALL 不随倒计时数字变化而发生位移。当菜单栏按钮内容变化时，popover 的锚点位置应保持稳定。

#### Scenario: 倒计时更新时位置不变
- **WHEN** 倒计时数字从 04:10 变为 04:09
- **THEN** Popover 位置不发生可见位移

### Requirement: 保持常亮按钮视觉反馈明显
保持常亮按钮点击后 SHALL 有明显的视觉反馈，不仅仅是颜色变化。

#### Scenario: 点击常亮按钮
- **WHEN** 用户点击保持常亮按钮
- **THEN** 按钮有明显视觉变化（背景色 + 图标切换 + 缩放动画）

## MODIFIED Requirements

### Requirement: MenuBarController togglePopover
移除 `needsLayout` 和 `layoutSubtreeIfNeeded()` 代码行。

### Requirement: MenuBarController statusItem 宽度
使用固定宽度替代 `NSStatusItem.variableLength`，确保按钮宽度不随内容变化，从而稳定 popover 锚点。

### Requirement: PopoverView 常亮按钮
常亮按钮 SHALL 添加圆形背景，开启时背景为蓝色半透明，关闭时背景为透明。点击时添加缩放动画。

## REMOVED Requirements

无
