# Popover 布局优化 + Dock 图标修复 + 主窗口单位位置调整 Spec

## Why
菜单栏弹出页面按钮布局不合理（暂停状态下缺少"立刻休息"按钮），Dock 图标仍显示异常（图标文件含 alpha 通道），主窗口时间输入框与单位标签位置不符合用户习惯。

## What Changes
- 重新设计 PopoverView 按钮布局：暂停/继续状态切换、暂停时保留"立刻休息"按钮、统一按钮风格
- 移除所有 AppIcon 图标文件的 alpha 通道，确保 Dock 正确显示
- 主窗口时间输入框与单位标签互换位置（输入框在左，单位在右）

## Impact
- Affected code:
  - `PopoverView.swift` — 按钮布局重新设计
  - `AppIcon.appiconset/icon-*.png` — 移除 alpha 通道
  - `MainWindowView.swift` — 时间输入框与单位标签位置互换

## ADDED Requirements

### Requirement: Popover 暂停状态保留"立刻休息"按钮
当应用处于暂停状态时，Popover SHALL 同时显示"继续"按钮和"立刻休息"按钮，用户可在暂停状态下直接进入休息。

#### Scenario: 暂停状态下显示按钮
- **WHEN** 应用处于暂停状态
- **THEN** Popover 同时显示"继续"按钮和"立刻休息"按钮

#### Scenario: 专注状态下显示按钮
- **WHEN** 应用处于专注状态
- **THEN** Popover 显示"暂停"按钮和"立刻休息"按钮

#### Scenario: 休息状态下显示按钮
- **WHEN** 应用处于休息状态
- **THEN** Popover 仅显示"暂停"按钮

### Requirement: Popover 按钮布局优化
Popover 按钮区域 SHALL 按以下顺序排列：暂停/继续按钮、立刻休息按钮（条件显示）、屏幕常亮开关、打开主窗口按钮、退出按钮。按钮风格统一，布局紧凑美观。

#### Scenario: Popover 完整布局
- **WHEN** 用户打开 Popover
- **THEN** 按钮从上到下依次为：状态显示+倒计时 → 操作按钮区 → 屏幕常亮开关 → 打开主窗口 → 退出

### Requirement: Dock 图标正确显示
所有 AppIcon 图标文件 SHALL 不含 alpha 通道，确保在 macOS Dock 中正确显示应用图标。

#### Scenario: Dock 显示图标
- **WHEN** 应用以 `.regular` activationPolicy 运行
- **THEN** Dock 中正确显示应用图标，非空白占位符

#### Scenario: 暗色/亮色模式下显示
- **WHEN** 用户切换系统暗色/亮色模式
- **THEN** Dock 图标正常显示，无异常

### Requirement: 主窗口时间单位在输入框右侧
主窗口时间设置区域中，时间数值输入框 SHALL 在左侧，单位标签（"分钟"/"秒"）SHALL 在输入框右侧。

#### Scenario: 专注时长输入
- **WHEN** 用户查看专注时长设置
- **THEN** 输入框在左侧，"分钟"标签紧随输入框右侧

#### Scenario: 休息时长输入
- **WHEN** 用户查看休息时长设置
- **THEN** 输入框在左侧，"秒"标签紧随输入框右侧

## MODIFIED Requirements

### Requirement: PopoverView 按钮区域
PopoverView 按钮区域 SHALL 根据状态显示不同按钮组合：
- 专注中：暂停 + 立刻休息
- 休息中：暂停
- 已暂停：继续 + 立刻休息

原实现中暂停状态仅显示"继续"按钮，现修改为同时显示"继续"和"立刻休息"。

### Requirement: AppIcon 图标文件格式
所有 AppIcon 图标文件 SHALL 为不含 alpha 通道的 PNG 格式。原文件均含 alpha 通道，需批量移除。

### Requirement: MainWindowView 时间输入布局
时间输入区域 SHALL 将 TextField 放在左侧，单位标签 Text 放在 TextField 右侧。原实现中 TextField 的 placeholder 为单位文字，现改为 TextField 无 placeholder，单位以独立 Text 视图显示在右侧。

## REMOVED Requirements

无
