# 修复程序坞图标 + 音效触发逻辑 Spec

## Why
应用图标在 Dock 中显示为空白占位符，未正确展示 AppIcon；专注时间结束时不应播放音效，音效应仅在休息时间自然结束时触发。

## What Changes
- 修复 AppIcon.appiconset 的 Contents.json 配置，补全 macOS 所需的全部图标尺寸条目
- 从 1024x1024 源图生成各尺寸图标文件，移除 alpha 通道
- 移除专注时间结束时的音效播放，仅保留休息时间自然结束时的音效

## Impact
- Affected code:
  - `AppIcon.appiconset/Contents.json` — 补全图标尺寸条目
  - `AppIcon.appiconset/` — 新增多尺寸图标文件
  - `StateMachine.swift` — `checkAutoTransition()` 中移除 focusing 分支的音效调用

## ADDED Requirements

### Requirement: 程序坞正确显示应用图标
应用图标 SHALL 在 macOS Dock 中正确显示，而非空白占位符。

#### Scenario: Dock 显示图标
- **WHEN** 应用启动并在 Dock 中显示
- **THEN** Dock 中展示正确的应用图标（天蓝色基调时钟图案）

### Requirement: 音效仅在休息时间自然结束时播放
音效 SHALL 仅在休息时间自然到期时播放，专注时间结束时不得播放音效。

#### Scenario: 专注时间自然结束
- **WHEN** 专注倒计时到期，状态从 focusing 切换到 resting
- **THEN** 不播放任何音效

#### Scenario: 休息时间自然结束
- **WHEN** 休息倒计时到期，状态从 resting 切换到 focusing
- **THEN** 播放音效

#### Scenario: 用户手动跳过休息
- **WHEN** 用户点击"跳过休息"按钮
- **THEN** 不播放音效

## MODIFIED Requirements

### Requirement: StateMachine.checkAutoTransition 音效逻辑
`checkAutoTransition()` 中 SHALL 仅在 `case .resting` 分支调用 `soundManager.playBreakEndSound()`，`case .focusing` 分支不得调用音效。

### Requirement: AppIcon.appiconset 图标配置
Contents.json SHALL 包含 macOS 所需的全部图标尺寸条目（16x16、32x32、128x128、256x256、512x512 的 1x 和 2x），图标文件 SHALL 不含 alpha 通道。

## REMOVED Requirements

无
