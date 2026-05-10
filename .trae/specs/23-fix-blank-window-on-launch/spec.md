# 修复启动时空白窗口问题 Spec

## Why
项目启动时会出现一个空白窗口，而该应用设计为菜单栏辅助应用（`NSApp.setActivationPolicy(.accessory)`），正常启动时不应显示任何窗口。空白窗口破坏了用户体验，让应用看起来像是未正确加载。

## What Changes
- 在 `AppDelegate.applicationDidFinishLaunching` 中关闭 SwiftUI `WindowGroup` 自动创建的空白窗口
- 确保 `windowWillClose` delegate 方法不会被 SwiftUI 窗口触发而误重置 `mainWindow` 和激活策略

## Impact
- Affected code: `FocusApp.swift`、`AppDelegate.swift`
- 无 **BREAKING** 变更

## 根本原因分析

### 问题定位过程

1. **现象**：应用启动后出现一个空白窗口，窗口内有标题栏但无内容

2. **入口点分析**：`FocusApp.swift` 使用 `WindowGroup { EmptyView().frame(width: 0, height: 0) }` 作为 SwiftUI App 协议要求的 Scene

3. **关键发现**：SwiftUI 的 `WindowGroup` 在应用启动时会**自动创建并显示一个窗口**，即使内容是 `EmptyView()` 且 frame 设为 0x0

4. **验证**：
   - `EmptyView()` + `.frame(width: 0, height: 0)` 仅控制视图内容尺寸，**不影响窗口本身的创建**
   - 窗口的标题栏、边框等由 `WindowGroup` 自动管理，仍然会正常显示
   - 这是在 P1-8 修复中将 `Settings { EmptyView() }` 替换为 `WindowGroup` 时引入的副作用

5. **设计意图**：
   - 应用是菜单栏辅助应用，启动时不应显示窗口
   - 主窗口（"Xiuxi 设置"）由 `AppDelegate.showMainWindow()` 手动创建和管理
   - `WindowGroup` 仅用于满足 SwiftUI `App` 协议的语法要求

### 根本原因

SwiftUI `WindowGroup` 自动创建窗口的行为与菜单栏辅助应用的设计意图冲突。`WindowGroup` 在 app 启动时无条件创建窗口，而应用需要在启动时保持无窗口状态。

## ADDED Requirements

### Requirement: 启动时关闭 SwiftUI 自动创建的窗口
系统 SHALL 在 `applicationDidFinishLaunching` 中关闭 SwiftUI `WindowGroup` 自动创建的窗口，确保应用启动时无空白窗口。

#### Scenario: 正常启动（非首次启动）
- **WHEN** 应用启动且 `hasLaunchedBefore == true`
- **THEN** 不显示任何窗口，仅显示菜单栏图标

#### Scenario: 首次启动
- **WHEN** 应用启动且 `hasLaunchedBefore == false`
- **THEN** 显示"Xiuxi 设置"主窗口（由 `showMainWindow()` 创建），无空白窗口

#### Scenario: 手动打开设置窗口
- **WHEN** 用户通过 Popover 点击齿轮图标
- **THEN** 显示"Xiuxi 设置"主窗口，无空白窗口

### Requirement: windowWillClose 不被 SwiftUI 窗口触发
系统 SHALL 确保 `windowWillClose` delegate 方法仅对手动创建的主窗口生效，不被 SwiftUI 自动创建的窗口关闭事件误触发。

#### Scenario: SwiftUI 窗口关闭
- **WHEN** SwiftUI 自动创建的窗口被关闭
- **THEN** 不触发激活策略切换，不重置 `mainWindow`

#### Scenario: 手动创建的主窗口关闭
- **WHEN** 用户关闭"Xiuxi 设置"主窗口
- **THEN** 激活策略切换回 `.accessory`，`mainWindow` 被重置为 nil
