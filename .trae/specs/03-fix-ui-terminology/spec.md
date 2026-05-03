# UI 修复与术语统一 Spec

## Why
当前项目可运行但存在 5 个工程级问题：菜单栏抖动、Popover 行为异常、主窗口无 Dock 图标、Overlay 无过渡动画、术语不统一，需一次性修复以达到生产级质量。

## What Changes
- 菜单栏 StatusItem 使用固定宽度 + 等宽字体 + MM:SS 格式，消除宽度跳动
- Popover 失焦自动关闭，行为符合 macOS 原生体验
- 主窗口打开时切换 `activationPolicy` 为 `.regular`（显示 Dock 图标），关闭时恢复 `.accessory`
- Overlay 增加 fade-in/fade-out 渐变动画（2~3 秒，easeInOut，可中断）
- 统一项目术语：`immediateBreak` → `triggerBreakNow`，所有日志/UI 文本对齐术语表
- Logger 新增日志分类：popover show/hide、overlay show/hide、activationPolicy 切换

## Impact
- Affected code:
  - `MenuBarController.swift` — 固定宽度、等宽字体、Popover 行为
  - `PopoverView.swift` — 术语更新
  - `AppDelegate.swift` — activationPolicy 切换逻辑
  - `OverlayView.swift` — 渐变动画
  - `OverlayManager.swift` — 渐变动画状态传递、日志增强
  - `StateMachine.swift` — `immediateBreak` → `triggerBreakNow`、日志术语
  - `Logger.swift` — 新增日志方法
  - `MainWindowView.swift` — 术语更新

## ADDED Requirements

### Requirement: 菜单栏固定宽度
系统 SHALL 使用固定宽度的 NSStatusItem，时间显示使用等宽字体（monospaced），时间格式固定为 MM:SS（含前导零），确保菜单栏 item 不因时间变化而抖动。

#### Scenario: 时间从 10:00 变为 9:59
- **WHEN** 专注阶段剩余时间从 10:00 变为 9:59
- **THEN** 菜单栏 StatusItem 宽度不变，无视觉跳动

#### Scenario: 暂停状态
- **WHEN** 状态切换为暂停
- **THEN** 菜单栏显示 "⏸ 暂停"，宽度与计时状态一致

### Requirement: Popover 失焦自动关闭
系统 SHALL 在用户点击 Popover 外部区域时自动关闭 Popover，行为符合 macOS 原生菜单栏应用体验（类似 Wi-Fi/蓝牙菜单）。

#### Scenario: 点击 Popover 外部
- **WHEN** Popover 已打开且用户点击 Popover 外部任意区域
- **THEN** Popover 自动关闭

#### Scenario: 点击状态栏按钮切换
- **WHEN** Popover 已打开且用户点击状态栏按钮
- **THEN** Popover 关闭

### Requirement: 主窗口 Dock 图标
系统 SHALL 在主窗口打开时将应用显示在 Dock 中，关闭主窗口后从 Dock 移除。

#### Scenario: 打开主窗口
- **WHEN** 用户打开主窗口
- **THEN** `NSApp.setActivationPolicy(.regular)` 被调用，Dock 显示应用图标

#### Scenario: 关闭主窗口
- **WHEN** 用户关闭主窗口
- **THEN** `NSApp.setActivationPolicy(.accessory)` 被调用，Dock 图标消失

### Requirement: Overlay 渐变动画
系统 SHALL 在休息阶段开始时以 2~3 秒 fade-in 动画显示 Overlay，结束时以 fade-out 动画隐藏，动画曲线为 easeInOut，且动画可被用户操作中断。

#### Scenario: 进入休息阶段
- **WHEN** 状态从 focusing 切换到 resting
- **THEN** Overlay 以 2~3 秒 fade-in 渐变出现

#### Scenario: 用户在动画中点击跳过
- **WHEN** Overlay 正在 fade-in 动画中且用户点击"跳过休息"
- **THEN** 动画立即停止，Overlay 立即消失

#### Scenario: 退出休息阶段
- **WHEN** 状态从 resting 切换到 focusing
- **THEN** Overlay 以 fade-out 渐变消失

### Requirement: 术语统一
所有代码、变量名、日志、UI 文本 SHALL 使用统一术语表：

| 类别 | 术语 | 说明 |
|------|------|------|
| 状态 | focusing | 专注阶段 |
| 状态 | resting | 休息阶段 |
| 状态 | paused | 暂停 |
| 用户行为 | pause | 暂停 |
| 用户行为 | resume | 继续 |
| 用户行为 | skip | 跳过休息 |
| 用户行为 | triggerBreakNow | 立刻进入休息（替代 immediateBreak） |
| 模块 | StateMachine | 状态机 |
| 模块 | TimerEngine | 时间引擎 |
| 模块 | OverlayManager | 全屏覆盖管理 |
| 模块 | PowerManager | 电源管理 |
| 模块 | SoundManager | 声音管理 |
| 模块 | SettingsStore | 配置存储 |
| UI | MenuBar | 菜单栏 |
| UI | Popover | 弹出控制面板 |
| UI | MainWindow | 主窗口 |
| UI | Overlay | 休息全屏界面 |

#### Scenario: 代码中方法命名
- **WHEN** 查看代码中立刻进入休息的方法
- **THEN** 方法名为 `triggerBreakNow`，而非 `immediateBreak`

### Requirement: 日志增强
系统 SHALL 在以下事件发生时记录日志：
- Popover 显示/隐藏
- Overlay 显示/隐藏
- activationPolicy 切换

#### Scenario: Popover 显示
- **WHEN** Popover 弹出
- **THEN** Logger 记录 "Popover shown"

#### Scenario: activationPolicy 切换
- **WHEN** activationPolicy 从 .accessory 切换为 .regular
- **THEN** Logger 记录 "Activation policy changed: accessory → regular"

## MODIFIED Requirements

### Requirement: 菜单栏时间格式
菜单栏时间显示 SHALL 始终使用 MM:SS 格式（含前导零），例如 04:09、20:00。原实现使用 `%d:%02d` 格式（分钟无前导零），现修改为 `%02d:%02d`。

### Requirement: StateMachine.immediateBreak 重命名
`StateMachine.immediateBreak()` SHALL 重命名为 `StateMachine.triggerBreakNow()`，所有调用点同步更新。

## REMOVED Requirements
无移除项。
