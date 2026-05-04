# Popover 界面优化 Spec

## Why

Popover 界面存在多个交互和视觉问题：保持常亮开关不够直观、按钮文案不准确、按钮大小不统一、暂停状态文字位置不合理、底部操作按钮不够醒目、核实菜单栏与 Popover 时间是否存在误差。

## What Changes

* "保持常亮" Toggle 开关改为图标按钮

* "进入主窗口"改为"设置"

* 统一"设置"和"退出应用"按钮大小

* "已暂停"、“保持关注”文字移入倒计时圆环内，在时间文字下方

* 底部"暂停/继续"和"休息"按钮增大、更醒目

* 核实菜单栏与 Popover 时间同步机制

## Impact

* Affected code:

  * `PopoverView.swift` — 布局和交互调整

  * `CountdownRingView.swift` — 支持在圆环内显示状态文字

## ADDED Requirements

### Requirement: 保持常亮改为图标按钮

"保持常亮" Toggle 开关 SHALL 改为图标按钮，使用 `sun.max`（常亮开启）和 `sun.min`（常亮关闭）图标，点击切换状态。

#### Scenario: 切换保持常亮

* **WHEN** 用户点击常亮图标按钮

* **THEN** 切换保持常亮状态，图标在 sun.max 和 sun.min 之间切换

### Requirement: "进入主窗口"改为"设置"

"进入主窗口"按钮 SHALL 改为"设置"按钮，使用 `gearshape` 图标。

#### Scenario: 点击设置按钮

* **WHEN** 用户点击"设置"按钮

* **THEN** 打开主窗口

### Requirement: 按钮大小统一

"设置"和"退出应用"两个按钮 SHALL 大小统一，使用相同的图标尺寸和布局。

#### Scenario: 按钮大小一致

* **WHEN** 用户查看 Popover 顶部

* **THEN** "设置"和"退出应用"按钮图标大小一致

### Requirement: 暂停状态文字在圆环内

"已暂停"状态文字 SHALL 显示在倒计时圆环内部，位于时间文字下方，而非圆环外部。

#### Scenario: 暂停状态显示

* **WHEN** 应用处于暂停状态

* **THEN** 圆环内显示时间文字，时间文字下方显示"已暂停"

### Requirement: 底部操作按钮更醒目

底部"暂停/继续"和"休息"按钮 SHALL 更大更醒目，使用 `.large` 控件尺寸和 `.borderedProminent` 样式，并增加高度。

#### Scenario: 底部按钮视觉效果

* **WHEN** 用户查看 Popover 底部

* **THEN** 操作按钮明显、易于点击

## MODIFIED Requirements

### Requirement: CountdownRingView 支持状态文字

CountdownRingView SHALL 新增可选的 `subtitle` 参数，当提供时在时间文字下方显示副标题文字（如"已暂停"）。

### Requirement: PopoverView 顶部工具栏

顶部工具栏 SHALL 包含：左侧常亮图标按钮 + 右侧"设置"和"退出应用"图标按钮（统一大小）。

## REMOVED Requirements

无
