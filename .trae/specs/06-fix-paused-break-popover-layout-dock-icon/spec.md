# 暂停支持立刻休息 + Popover 按钮同行 + Dock 图标修复 Spec

## Why
暂停状态下"立刻休息"按钮无法正常触发（`triggerBreakNow()` 有 `isFocusing` 守卫）；Popover 中"打开主窗口"和"退出"按钮分两行占用空间；Dock 图标因 `LSUIElement=YES` 构建设置始终无法显示。

## What Changes
- 修改 `triggerBreakNow()` 支持从暂停状态触发立刻休息，休息结束后自动开始新的专注循环
- Popover 中"打开主窗口"和"退出"按钮合并到同一行
- 将项目构建设置 `INFOPLIST_KEY_LSUIElement` 从 `YES` 改为 `NO`，修复 Dock 图标显示

## Impact
- Affected code:
  - `StateMachine.swift` — `triggerBreakNow()` 移除 `isFocusing` 守卫，支持暂停状态
  - `PopoverView.swift` — "打开主窗口"和"退出"按钮改为 HStack 同行排列
  - `project.pbxproj` — `INFOPLIST_KEY_LSUIElement` 改为 `NO`

## ADDED Requirements

### Requirement: 暂停状态下支持立刻休息
用户在暂停状态下点击"立刻休息"按钮 SHALL 能够直接进入休息阶段，休息结束后自动开始新的专注循环。

#### Scenario: 暂停状态下点击立刻休息
- **WHEN** 应用处于暂停状态，用户点击"立刻休息"
- **THEN** 应用从暂停状态直接进入休息阶段，休息倒计时开始

#### Scenario: 暂停状态下立刻休息后休息结束
- **WHEN** 从暂停状态进入休息，休息时间自然结束
- **THEN** 自动开始新的专注循环（focusing），非恢复暂停前的状态

### Requirement: Popover 底部按钮同行排列
"打开主窗口"和"退出"按钮 SHALL 在同一行并排显示，节省垂直空间。

#### Scenario: Popover 底部布局
- **WHEN** 用户打开 Popover
- **THEN** "打开主窗口"和"退出"按钮在同一行并排显示

### Requirement: Dock 图标正确显示
应用 SHALL 在 Dock 中正确显示应用图标，不受 `LSUIElement` Info.plist 键的干扰。

#### Scenario: 主窗口打开时 Dock 显示图标
- **WHEN** 主窗口打开，`setActivationPolicy(.regular)` 被调用
- **THEN** Dock 中正确显示应用图标

#### Scenario: 主窗口关闭时 Dock 隐藏图标
- **WHEN** 主窗口关闭，`setActivationPolicy(.accessory)` 被调用
- **THEN** Dock 中不再显示应用图标

## MODIFIED Requirements

### Requirement: StateMachine.triggerBreakNow
`triggerBreakNow()` SHALL 同时支持专注状态和暂停状态。原实现仅允许 `isFocusing` 状态调用，现修改为 `isFocusing || isPaused` 均可调用。从暂停状态触发时，直接进入休息阶段，休息结束后开始新的专注循环。

### Requirement: PopoverView 底部按钮布局
"打开主窗口"和"退出"按钮 SHALL 使用 HStack 并排排列，而非 VStack 垂直堆叠。

### Requirement: LSUIElement 构建设置
项目构建设置中 `INFOPLIST_KEY_LSUIElement` SHALL 为 `NO`。原设置为 `YES`，导致 macOS 始终将应用视为无 Dock 图标的辅助应用，覆盖了运行时 `setActivationPolicy` 的调用。

## REMOVED Requirements

无
