# Popover 底部按钮样式优化 Spec

## Why
Popover 底部操作按钮视觉区分度不足，所有按钮使用相同的 `.borderedProminent` 样式和系统蓝色，无法直观区分"暂停"、"继续"、"休息"等不同操作。需要通过颜色和布局区分不同操作类型。

## What Changes
- "继续"按钮使用绿色（代表恢复/积极操作）
- "暂停"按钮使用橙色（代表暂停/警告）
- "休息"按钮使用蓝色（代表切换/休息）
- 按钮增加图标，提升视觉辨识度
- 优化按钮布局，更美观大方

## Impact
- Affected code:
  - `PopoverView.swift` — 底部按钮区域样式和布局调整

## ADDED Requirements

### Requirement: 按钮颜色区分
底部操作按钮 SHALL 使用不同颜色区分操作类型：
- "继续"：绿色（代表恢复/积极）
- "暂停"：橙色（代表暂停/警告）
- "休息"：蓝色（代表切换/休息）

#### Scenario: 专注状态下按钮颜色
- **WHEN** 应用处于专注状态
- **THEN** "暂停"按钮为橙色，"休息"按钮为蓝色

#### Scenario: 暂停状态下按钮颜色
- **WHEN** 应用处于暂停状态
- **THEN** "继续"按钮为绿色，"休息"按钮为蓝色

### Requirement: 按钮增加图标
每个操作按钮 SHALL 包含 SF Symbol 图标，提升视觉辨识度。

#### Scenario: 按钮图标
- **WHEN** 用户查看底部按钮
- **THEN** 每个按钮包含图标和文字

## MODIFIED Requirements

### Requirement: PopoverView 底部按钮布局
底部按钮区域 SHALL 使用更大的按钮尺寸、圆角、图标+文字组合，布局美观大方。按钮高度从 44pt 增加到 48pt，使用自定义 tint 颜色。

## REMOVED Requirements

无
