# P2 等级无争议问题修复 Spec

## Why

综合修复方案文档中标记了 27 个 P2 等级问题，其中 22 个经四份审计文档一致确认、无任何争议。这些优化项虽不影响核心功能，但涉及死代码清理、代码规范统一、可维护性提升和用户体验微调，需在后续迭代中逐步修复。

## What Changes

* 删除死代码文件 MenuBarView\.swift（P2-1）

* 移除 OverlayView onHide 重复调用（P2-3）

* 简化 PopoverView disabled 双重否定逻辑（P2-4）

* 替换 NSStatusItem 固定宽度 80 为 variableLength（P2-5）

* 将 Color.init(hex:) 扩展从 CountdownRingView\.swift 移至 Utils/Color+Hex.swift（P2-7）

* 增强 Color.init(hex:) 非法输入处理，添加 3 位 hex 支持和 assertionFailure（P2-8）

* 统一 SettingsStore hasLaunchedBefore 读写风格（P2-9）

* 提取 AppDelegate showMainWindow 重复激活逻辑为独立方法（P2-10）

* 将 PopoverView "休息"按钮标签改为"立即休息"（P2-11）

* 为 resume() 中不可达的 paused 嵌套分支添加 assertionFailure（P2-12）

* 为 OverlayManager.hide() 添加注释说明复用意图（P2-13）

* 将 PowerManager activityToken 类型改为 ProcessInfo.Activity?（P2-15）

* 为 OverlayManager.show() 中 isVisible 重建行为添加注释说明（P2-16）

* 为公共 API 添加文档注释（P2-17）

* 为 SettingsStore 属性变更添加日志（P2-18）

* 为 checkAutoTransition 添加自动转换原因日志（P2-19）

* 提取 MainWindowView Slider+TextField 为可复用 DurationSettingSection 组件（P2-20）

* 删除 CountdownRingView yOffset 冗余计算（P2-21）

* 为 MenuBarController popover contentViewController 只设置一次添加注释说明（P2-23）

* 为 StateMachine.init() 中 settings 直接引用 shared 添加注释说明（P2-24）

* 将 SoundManager 声音名称提取为可配置参数（P2-25）

* 为 Ring 颜色添加 dark mode 实时响应（P2-26）

## Impact

* Affected specs: 17-comprehensive-fix-proposal

* Affected code:

  * Xiuxi/UI/MenuBar/MenuBarView\.swift（删除）

  * Xiuxi/UI/MenuBar/MenuBarController.swift

  * Xiuxi/Core/Overlay/OverlayManager.swift

  * Xiuxi/UI/Overlay/OverlayView\.swift

  * Xiuxi/UI/Popover/PopoverView\.swift

  * Xiuxi/UI/Popover/CountdownRingView\.swift

  * Xiuxi/Core/Persistence/SettingsStore.swift

  * Xiuxi/App/AppDelegate.swift

  * Xiuxi/Core/StateMachine/StateMachine.swift

  * Xiuxi/Core/Power/PowerManager.swift

  * Xiuxi/Core/Sound/SoundManager.swift

  * Xiuxi/UI/MainWindow/MainWindowView\.swift

  * Xiuxi/Utils/Logger.swift

  * 新建 Xiuxi/Utils/Color+Hex.swift

## ADDED Requirements

### Requirement: 死代码清理（P2-1）

系统 SHALL 删除 MenuBarView\.swift 文件，因为该 View 从未被实例化或引用。

#### Scenario: 删除死代码

* **WHEN** 删除 MenuBarView\.swift

* **THEN** 项目编译通过，功能无变化

### Requirement: 移除重复调用（P2-3）

系统 SHALL 移除 OverlayView 的 onHide 闭包中对 window 的重复 orderOut 调用，因为 overlayManager.hide() 已负责隐藏所有 overlay。

#### Scenario: 跳过休息后 overlay 正常消失

* **WHEN** 用户点击"跳过休息"

* **THEN** overlay 正常消失，无闪烁

### Requirement: 简化双重否定逻辑（P2-4）

系统 SHALL 将 `.disabled(!stateMachine.currentState.isFocusing && !stateMachine.currentState.isPaused)` 替换为 `.disabled(stateMachine.currentState.isResting)`。

#### Scenario: 按钮禁用行为不变

* **WHEN** 状态为 resting

* **THEN** 按钮被禁用

* **WHEN** 状态为 focusing 或 paused

* **THEN** 按钮可用

### Requirement: 替换固定宽度（P2-5）

系统 SHALL 将 `NSStatusBar.system.statusItem(withLength: 80)` 替换为 `NSStatusItem.variableLength`，消除魔法数字。

#### Scenario: 状态栏显示正常

* **WHEN** 不同时间格式下

* **THEN** 状态栏显示正常，无截断或过多留白

### Requirement: 迁移 Color 扩展（P2-7）

系统 SHALL 将 Color.init(hex:) 扩展从 CountdownRingView\.swift 移至新建的 Utils/Color+Hex.swift 文件。

#### Scenario: 编译通过

* **WHEN** 迁移完成后

* **THEN** 项目编译通过，CountdownRingView 中仍可使用 Color(hex:)

### Requirement: 增强 hex 输入处理（P2-8）

系统 SHALL 为 Color.init(hex:) 添加 3 位 hex 支持（如 #RGB → #RRGGBB），并在非法输入时添加 assertionFailure。

#### Scenario: 3 位 hex 输入

* **WHEN** 传入 "#FFF"

* **THEN** 等价于 "#FFFFFF"

#### Scenario: 非法输入

* **WHEN** 传入非法字符串

* **THEN** Debug 模式下触发 assertionFailure，Release 模式下返回黑色

### Requirement: 统一读写风格（P2-9）

系统 SHALL 将 `hasLaunchedBefore` 的初始化从 `defaults.bool(forKey:)` 改为 `defaults.object(forKey:) as? Bool ?? false`，与其他属性风格一致。

#### Scenario: 首次启动和后续启动行为不变

* **WHEN** 首次启动

* **THEN** hasLaunchedBefore 为 false

* **WHEN** 后续启动

* **THEN** hasLaunchedBefore 为 true

### Requirement: 提取重复激活逻辑（P2-10）

系统 SHALL 提取 `activateAndShowWindow(_ window: NSWindow)` 方法，统一 showMainWindow 中两个路径的重复激活逻辑。

#### Scenario: 窗口打开/关闭/重新打开功能正常

* **WHEN** 打开、关闭、重新打开 MainWindow

* **THEN** 功能正常

### Requirement: 优化按钮标签语义（P2-11）

系统 SHALL 将 PopoverView 中 paused 状态下的"休息"按钮标签改为"立即休息"。

#### Scenario: paused 状态下按钮标签清晰

* **WHEN** 状态为 paused

* **THEN** 按钮标签显示"立即休息"

### Requirement: 添加不可达分支断言（P2-12）

系统 SHALL 在 resume() 中 paused 嵌套 paused 的不可达分支添加 `assertionFailure("Nested paused state should not occur")`。

#### Scenario: 正常使用不触发断言

* **WHEN** 正常使用应用

* **THEN** 不会触发 assertionFailure

### Requirement: 添加复用意图注释（P2-13）

系统 SHALL 在 OverlayManager.hide() 方法中添加注释，说明 orderOut 而非 close 是为了复用 window 的设计选择。

#### Scenario: 代码意图清晰

* **WHEN** 开发者阅读 hide() 方法

* **THEN** 可理解 window 复用的设计意图

### Requirement: 收窄 activityToken 类型（P2-15）

系统 SHALL 将 PowerManager 的 activityToken 类型从 `(any NSObjectProtocol)?` 改为 `ProcessInfo.Activity?`。

#### Scenario: 编译通过

* **WHEN** 修改类型后

* **THEN** 项目编译通过，keepAwake 功能正常

### Requirement: 添加 isVisible 重建行为注释（P2-16）

系统 SHALL 在 OverlayManager.show() 中添加注释，说明每次 show() 重建 OverlayView 导致 @State isVisible 重置是期望行为（入场动画重播）。

#### Scenario: 代码意图清晰

* **WHEN** 开发者阅读 show() 方法

* **THEN** 可理解 isVisible 重建是期望行为

### Requirement: 添加公共 API 文档注释（P2-17）

系统 SHALL 为以下公共 API 添加文档注释（`///`）：

* StateMachine 的所有公共方法（pause/resume/triggerBreakNow/skipBreak/checkAutoTransition/handleSleep/handleWake）

* AppState 的关联值语义

* SettingsStore 的属性

* TimerEngine 的方法

#### Scenario: Quick Help 可用

* **WHEN** 在 Xcode 中 Option+Click 公共 API

* **THEN** 显示文档注释

### Requirement: 添加设置变更日志（P2-18）

系统 SHALL 在 SettingsStore 各属性的 didSet 中添加 Logger.log 记录变更。

#### Scenario: 修改设置后可见日志

* **WHEN** 修改 focusDuration/breakDuration/keepAwake/soundEnabled

* **THEN** Console.app 中可见对应日志

### Requirement: 添加自动转换原因日志（P2-19）

系统 SHALL 在 checkAutoTransition() 中添加日志，区分自动转换和手动转换。

#### Scenario: 日志可区分转换来源

* **WHEN** 状态自动转换

* **THEN** 日志中包含"Auto transition"标识

* **WHEN** 用户手动触发转换

* **THEN** 日志中包含"User action"标识

### Requirement: 提取可复用设置组件（P2-20）

系统 SHALL 提取 MainWindowView 中 Slider+TextField 双向绑定为可复用的 DurationSettingSection 组件。

#### Scenario: 两个设置项功能不变

* **WHEN** 使用 DurationSettingSection 替换重复代码

* **THEN** focusDuration 和 breakDuration 设置功能不变

### Requirement: 删除冗余计算（P2-21）

系统 SHALL 删除 CountdownRingView 中 textCenter 变量（第 102-105 行），该变量计算后未使用。

#### Scenario: 倒计时环文字位置正确

* **WHEN** 删除冗余变量后

* **THEN** 倒计时环的文字位置显示正确

### Requirement: 添加 contentViewController 注释（P2-23）

系统 SHALL 在 MenuBarController.setup() 中添加注释，说明 contentViewController 只设置一次是因为 @Observable 机制确保 PopoverView 内部能自动响应变化。

#### Scenario: 代码意图清晰

* **WHEN** 开发者阅读 setup() 方法

* **THEN** 可理解 contentViewController 只设置一次的设计选择

### Requirement: 添加 settings 引用注释（P2-24）

系统 SHALL 在 StateMachine.init() 中添加注释，说明 settings 直接引用 shared 且当前周期 endTime 不受运行时设置变更影响是设计选择。

#### Scenario: 代码意图清晰

* **WHEN** 开发者阅读 StateMachine.init()

* **THEN** 可理解 settings 引用和 endTime 不更新的设计意图

### Requirement: 提取声音名称为配置参数（P2-25）

系统 SHALL 将 SoundManager 中硬编码的 "Glass" 声音名称提取为初始化参数，默认值仍为 "Glass"。

#### Scenario: 修改声音配置后播放对应声音

* **WHEN** 创建 SoundManager(soundName: "Basso")

* **THEN** 播放 Basso 声音

### Requirement: Ring 颜色实时响应 dark mode（P2-26）

系统 SHALL 在 MenuBarController 中通过监听 effectiveAppearance 变化实时更新 Ring 图标颜色，而非仅依赖 Timer 触发检查。

#### Scenario: 切换 dark mode 后图标颜色立即更新

* **WHEN** 用户切换系统 dark mode

* **THEN** 状态栏 Ring 图标颜色立即更新，无需等待 Timer 触发

