# 重新设计 App Icon 和 Popover UI Spec

## Why
当前应用的 UI 设计与目标效果图存在较大差距，需要重新设计 App Icon 和 Popover 界面，使其符合现代 macOS 设计规范，支持亮色/暗色模式，并将倒计时秒表更换为倒计时圆环，确保整体视觉风格统一。

## What Changes
- 重新设计 App Icon：白色/浅灰圆角方形背景 + 蓝色渐变圆环 + 中心简洁时钟图标
- 重新设计 PopoverView：
  - 支持亮色/暗色模式自适应
  - 采用四段式布局：状态区、时间显示区、倒计时圆环区、操作/设置区
  - 将原有秒表样式替换为蓝色倒计时圆环（与 App Icon 风格统一）
  - 状态文字使用中文标签（专注中/休息中/已暂停）+ 蓝点指示器
  - 暂停按钮使用蓝色强调色（.borderedProminent）
  - 整体宽度调整为 280pt
- 更新菜单栏显示：使用时钟图标 + 时间格式

## Impact
- Affected specs: UI 设计规范、图标资源
- Affected code:
  - `Xiuxi/UI/Popover/PopoverView.swift` — 完全重写布局和样式
  - `Xiuxi/UI/MenuBar/MenuBarController.swift` — 更新菜单栏图标和文字
  - `AppIcon.iconset/` — 替换所有尺寸图标
  - `AppIcon.icns` — 生成新图标文件

## ADDED Requirements

### Requirement: 新 App Icon 设计
应用图标 SHALL 为 macOS 原生风格圆角方形，具体要求：
- 背景：白色到浅灰的微妙渐变（#F5F7FA → #E8ECF0）
- 圆环：蓝色渐变（#4A90E2 → #357ABD），占据图标主要区域，呈现约 270° 的弧形
- 中心元素：简洁的时钟图标（黑色线条风格），位于圆环内部
- 视觉效果：极简现代，无边缘留白，内容填满整个圆角区域

#### Scenario: 图标视觉效果
- **WHEN** 用户在 Dock 或 Launchpad 中查看应用图标
- **THEN** 图标呈现白色背景、蓝色圆环、中心时钟图标的统一设计，极简现代

#### Scenario: 小尺寸清晰度
- **WHEN** 图标在 16x16 至 512x512 尺寸下显示
- **THEN** 圆环和时钟图标清晰可识别，保持视觉一致性

### Requirement: Popover 倒计时圆环组件
Popover SHALL 包含一个自定义倒计时圆环视图（CountdownRingView），具体要求：
- 使用 SwiftUI Canvas 绘制圆形进度条
- 圆环颜色：蓝色渐变（#4A90E2 → #357ABD），与应用图标统一
- 背景轨道：浅灰色（适配亮色/暗色模式）
- 线宽：8-10pt，圆角端点
- 中心显示简洁时钟图标（与 App Icon 风格一致）
- 进度根据剩余时间动态更新，顺时针方向
- 支持动画过渡（平滑进度变化）

#### Scenario: 倒计时圆环显示
- **WHEN** 用户打开 Popover 查看倒计时
- **THEN** 显示蓝色圆环进度条，剩余时间越多圆环越长，中心有时钟图标

#### Scenario: 倒计时进行中
- **WHEN** 倒计时正在运行
- **THEN** 圆环平滑递减，每秒更新一次，动画流畅

### Requirement: Popover 四段式布局
Popover SHALL 采用四段式垂直布局结构：

**第一段 - 状态区**：
- 左侧：蓝色圆点指示器（直径 8pt）
- 右侧：状态文字（"专注中"、"休息中"、"已暂停"）
- 字体：.title3.bold()
- 颜色：状态文字使用 primary 色，蓝点使用 accentColor

**第二段 - 时间显示区**：
- 大号等宽字体显示时间（如 "01:39"）
- 字体：.system(size: 48, weight: .thin, design: .monospaced)
- 居中对齐，垂直 padding 12pt

**第三段 - 倒计时圆环区**：
- 自定义 CountdownRingView 组件
- 尺寸：120x120pt
- 居中显示

**第四段 - 操作与设置区**：
- 操作按钮行：暂停/继续（.borderedProminent 蓝色）+ 休息（.bordered 次要）
- Toggle 开关："屏幕常亮"
- Divider 分隔线
- 菜单项："主窗口"、"退出"（secondary 色）

#### Scenario: Popover 完整布局
- **WHEN** 用户点击菜单栏图标打开 Popover
- **THEN** 显示完整的四段式布局，状态→时间→圆环→操作，层次分明

### Requirement: 亮色/暗色模式支持
Popover 和菜单栏 SHALL 完整支持 macOS 系统的亮色/暗色模式切换：
- 使用系统自适应颜色（.primary, .secondary, .quaternary 等）
- 背景色自动适应（亮色：白/浅灰，暗色：深灰/黑）
- 文字颜色自动反转
- 圆环背景轨道颜色适配当前模式
- 所有 UI 元素在两种模式下均可读且美观

#### Scenario: 切换到暗色模式
- **WHEN** 用户在系统设置中切换到暗色模式
- **THEN** Popover 自动变为深色背景，文字变浅，所有元素保持良好可读性

#### Scenario: 切换到亮色模式
- **WHEN** 用户在系统设置中切换到亮色模式
- **THEN** Popover 自动恢复为浅色背景，所有元素正常显示

### Requirement: 菜单栏显示优化
菜单栏 SHALL 显示时钟图标和时间，具体格式：
- 格式："⏱ 01:39"（时钟 emoji + 空格 + 时间）
- 字体：等宽字体（monospaced），14pt
- 固定宽度：80pt
- 根据状态可调整图标或颜色（可选）

#### Scenario: 菜单栏正常显示
- **WHEN** 应用运行中
- **THEN** 菜单栏显示 "⏱ 01:39"，时间每秒更新，不被其他图标遮挡

## MODIFIED Requirements

### Requirement: PopoverView.swift
PopoverView.swift SHALL 完全重写，采用新的四段式布局，集成 CountdownRingView 组件，支持亮色/暗色模式。

### Requirement: MenuBarController.swift
MenuBarController.swift SHALL 更新 updateStatusTitle() 方法，使用新的图标和时间格式。

### Requirement: AppIcon 资源
AppIcon.iconset/ 中所有尺寸图标 SHALL 替换为新设计，并重新生成 AppIcon.icns。

## REMOVED Requirements

### Requirement: 原有秒表样式
**原因**: 用户明确要求将秒表更换为倒计时圆环，以与应用图标风格统一
**迁移**: 移除原有的 TimelineView + Text 时间显示方式，替换为 CountdownRingView 自定义组件
