# 菜单栏圆环图标与 Popover 布局优化 Spec

## Why
当前菜单栏使用 emoji 秒表图标不够精致，Popover 页面的时间显示在圆环上方不够紧凑，圆环为逆时针方向不符合直觉，且底部按钮不够明显。需要根据用户反馈优化这些细节。

## What Changes
- **菜单栏图标**：将 ⏱ emoji 替换为实时更新进度的圆环图标（使用 NSImage 绘制）
- **Popover 圆环方向**：将倒计时圆环从逆时针改为顺时针
- **Popover 时间位置**：将时间从圆环上方移入圆环内部中心
- **Popover 时间兼容**：时间字体大小自适应，兼容大数字（如 99:99）
- **Popover 常亮标记**：左上角 Toggle 显示「保持常亮」文字标签
- **Popover 底部按钮**：暂停/继续、休息按钮变大、变明显

## Impact
- Affected specs: UI 设计规范
- Affected code:
  - `Xiuxi/UI/MenuBar/MenuBarController.swift` — 菜单栏图标改为圆环
  - `Xiuxi/UI/Popover/CountdownRingView.swift` — 圆环方向、内部时间显示
  - `Xiuxi/UI/Popover/PopoverView.swift` — 移除独立时间显示、调整 Toggle 和按钮

## ADDED Requirements

### Requirement: 菜单栏圆环图标
菜单栏 SHALL 显示一个实时更新进度的圆环图标替代现有 emoji：
- 使用 NSImage 动态绘制圆环进度
- 圆环颜色：绿色渐变（与 Popover 圆环一致）
- 尺寸适配菜单栏高度（约 16-18pt）
- 每秒随倒计时进度更新
- 支持亮色/暗色模式（菜单栏暗色模式下使用浅色圆环）

#### Scenario: 菜单栏圆环显示
- **WHEN** 应用运行中
- **THEN** 菜单栏显示绿色圆环图标，进度随倒计时实时更新

### Requirement: Popover 圆环顺时针方向
CountdownRingView SHALL 将进度绘制方向从逆时针改为顺时针：
- 起点仍为顶部（-90 度）
- 进度增加时圆环向顺时针方向延伸

#### Scenario: 圆环顺时针显示
- **WHEN** 倒计时进行中
- **THEN** 圆环从顶部开始顺时针方向递减

### Requirement: Popover 时间在圆环内
Popover SHALL 将时间显示移入圆环内部中心：
- CountdownRingView 接收时间字符串参数并在中心显示
- 字体大小根据圆环尺寸自适应（默认 36pt，数字过大时自动缩小）
- 使用等宽字体，primary 色

#### Scenario: 时间显示在圆环内
- **WHEN** 用户打开 Popover
- **THEN** 时间显示在圆环中心位置

#### Scenario: 大数字兼容
- **WHEN** 时间数字较大（如超过 60 分钟）
- **THEN** 字体自动缩小以适应圆环内部空间

### Requirement: Popover 保持常亮文字标记
Popover 左上角 Toggle SHALL 显示「保持常亮」文字标签：
- Toggle 显示文字标签（不再隐藏）
- 文字使用 caption 或 footnote 字号

#### Scenario: 文字标记显示
- **WHEN** 用户打开 Popover
- **THEN** 左上角 Toggle 旁显示「保持常亮」文字

### Requirement: Popover 底部按钮变大变明显
Popover 底部操作按钮 SHALL 变大、变明显：
- 按钮高度增加（使用 .controlSize(.large) 或自定义 frame）
- 使用 .borderedProminent 样式增强视觉权重
- 按钮文字字号适当增大

#### Scenario: 按钮视觉增强
- **WHEN** 用户打开 Popover
- **THEN** 底部按钮明显大于其他元素，易于点击

## MODIFIED Requirements

### Requirement: MenuBarController.swift
MenuBarController.swift SHALL 将 updateStatusTitle() 中的 emoji 图标替换为动态绘制的圆环 NSImage。

### Requirement: CountdownRingView.swift
CountdownRingView.swift SHALL：
1. 修改绘制方向为顺时针
2. 在圆环中心显示时间字符串
3. 支持时间字体自适应

### Requirement: PopoverView.swift
PopoverView.swift SHALL：
1. 移除独立的 TimelineView 时间显示（已整合到圆环内）
2. 调整 Toggle 显示文字标签
3. 增大底部按钮尺寸和视觉权重

## REMOVED Requirements

### Requirement: Popover 独立时间显示
**原因**: 时间已整合到圆环内部中心显示，更紧凑
**迁移**: 移除 TimelineView 包裹的独立 Text(remainingText)
