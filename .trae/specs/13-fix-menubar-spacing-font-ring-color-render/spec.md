# 菜单栏间距/字体 + Popover 圆环颜色/渲染修复 + 空白窗口 Spec

## Why
菜单栏圆环与时间文字过于紧凑、字体不符合系统风格；Popover 圆环颜色不区分暂停/运行状态；Popover 首次打开时灰暗需二次点击才渲染颜色；应用启动时出现空白窗口。

## What Changes
- 菜单栏圆环图标与时间文字之间增加间距
- 菜单栏时间字体改为系统默认字体（与 macOS 日期/天气组件一致）
- Popover 圆环进度颜色：运行=绿色，暂停=黄色
- 修复 Popover 首次打开灰暗问题（NSPopover + SwiftUI 渲染时序问题）
- 修复应用启动时空白窗口问题

## Impact
- Affected code:
  - `MenuBarIconRenderer.swift` — 图标尺寸调整，增加右侧间距
  - `MenuBarController.swift` — 字体改为系统默认，按钮间距调整
  - `CountdownRingView.swift` — 新增 `isPaused` 参数，暂停时进度颜色为黄色
  - `PopoverView.swift` — 传递 `isPaused` 参数给 CountdownRingView
  - `FocusApp.swift` — 移除 WindowGroup 或设置窗口不可见

## ADDED Requirements

### Requirement: 菜单栏圆环与时间文字间距
菜单栏状态项中圆环图标与时间文字之间 SHALL 有适当间距（约 4-6pt），避免过于紧凑。

#### Scenario: 菜单栏显示
- **WHEN** 用户查看菜单栏
- **THEN** 圆环图标和时间文字之间有明显间距

### Requirement: 菜单栏字体匹配系统风格
菜单栏时间数字 SHALL 使用 macOS 系统默认字体（`.system` design），与系统日期/天气组件视觉风格一致。

#### Scenario: 字体风格
- **WHEN** 用户查看菜单栏时间
- **THEN** 字体风格与系统日期/天气组件一致

### Requirement: 圆环颜色区分暂停/运行状态
Popover 倒计时圆环进度颜色 SHALL 根据状态切换：运行中为绿色，暂停时为黄色。

#### Scenario: 运行状态圆环
- **WHEN** 倒计时运行中（focusing/resting）
- **THEN** 圆环进度颜色为绿色

#### Scenario: 暂停状态圆环
- **WHEN** 倒计时暂停
- **THEN** 圆环进度颜色为黄色

### Requirement: Popover 首次打开正确渲染
Popover 首次打开时 SHALL 立即正确渲染颜色，不需要二次点击。

#### Scenario: 首次打开 Popover
- **WHEN** 用户首次点击菜单栏打开 Popover
- **THEN** Popover 内容立即正确渲染，颜色正常

### Requirement: 应用启动不出现空白窗口
应用启动时 SHALL 不出现空白窗口。

#### Scenario: 启动应用
- **WHEN** 用户启动应用
- **THEN** 仅显示菜单栏图标，无空白窗口

## MODIFIED Requirements

### Requirement: CountdownRingView 进度颜色
CountdownRingView SHALL 新增 `isPaused: Bool` 参数。当 `isPaused` 为 true 时，进度颜色为黄色渐变；为 false 时，进度颜色为绿色渐变（当前默认）。

### Requirement: MenuBarIconRenderer 图标间距
MenuBarIconRenderer 渲染的图标 SHALL 在右侧留出 4pt 空白间距，使圆环与时间文字之间有适当间隔。

### Requirement: FocusApp 启动窗口
FocusApp 的 WindowGroup SHALL 设置为不可见或使用 `NSWindow` 的 `isReleasedWhenClosed` + `canHide` 属性避免启动时出现空白窗口。

## REMOVED Requirements

无
