# 剩余 P1 问题修复 Spec

## Why
综合修复方案文档中标记了 12 个 P1 问题，其中 P1-10（缺少单元测试）明确排除。其余 11 个 P1 问题当前均未修复（源码处于原始状态），需要系统性修复以消除功能缺陷和架构问题。

## What Changes
- P1-1：PopoverView @State keepAwake → @Bindable 绑定 SettingsStore
- P1-2：View 直接操作核心逻辑 → 引入 FocusViewModel 统一业务调用
- P1-3：StateMachine God Object → 提取副作用到 StateMachineDelegate 协议
- P1-4：Timer 驱动 checkAutoTransition 在 UI 层 → 移入 StateMachine 内部
- P1-5：时间格式化重复 4 处 → 提取 TimeFormatter 工具
- P1-6：AppDelegate 窗口关闭双重处理 → 移除 willCloseNotification observer
- P1-7：MenuBarController 职责过重 → 提取 drawRingImage 为 MenuBarIconRenderer
- P1-8：FocusApp Settings 空壳 → 移除 Settings scene，用 WindowGroup 替代
- P1-9：OverlayView 跳过按钮延迟 → 立即调用 onSkip()
- P1-11：transition() internal → private
- P1-12：SettingsStore 验证在 UI 层 → didSet 中添加范围钳制

## Impact
- Affected code: 几乎所有核心文件和 UI 文件
- **BREAKING**: P1-2 引入 ViewModel 层后，PopoverView 和 MainWindowView 的接口变更
- **BREAKING**: P1-3 引入 delegate 后，StateMachine 的初始化和调用方式变更
- **BREAKING**: P1-4 Timer 移入 StateMachine 后，MenuBarController 的 Timer 逻辑变更

## ADDED Requirements

### Requirement: P1-1 PopoverView keepAwake 同步
系统 SHALL 移除 PopoverView 中的 `@State private var keepAwake`，改用 `@Bindable var settings = SettingsStore.shared`，直接绑定 `settings.keepAwake`。

#### Scenario: 反向同步
- **WHEN** 用户通过 MainWindowView 修改 keepAwake
- **THEN** PopoverView 中的太阳图标立即更新

### Requirement: P1-2 引入 FocusViewModel
系统 SHALL 创建 FocusViewModel 类，封装 StateMachine 的业务方法调用和 SettingsStore/PowerManager 的协调逻辑。View 只通过 FocusViewModel 间接操作核心逻辑。

#### Scenario: View 不直接操作核心逻辑
- **WHEN** PopoverView 需要切换 keepAwake
- **THEN** 调用 `viewModel.toggleKeepAwake()`，而非直接修改 SettingsStore 和 PowerManager

#### Scenario: View 不直接调用 StateMachine 方法
- **WHEN** PopoverView 需要暂停/继续/触发休息
- **THEN** 调用 `viewModel.pause()`/`viewModel.resume()`/`viewModel.triggerBreakNow()`

### Requirement: P1-3 StateMachine 副作用分离
系统 SHALL 将 StateMachine.transition() 中的副作用（overlay 显示/隐藏、声音播放、电源管理）提取到独立的 StateMachineSideEffects 类中，通过 delegate 模式解耦。

#### Scenario: StateMachine 不直接持有子模块
- **WHEN** StateMachine 执行状态转换
- **THEN** 通过 delegate 通知副作用处理器，而非直接调用 overlayManager/soundManager/powerManager

### Requirement: P1-4 Timer 移入核心层
系统 SHALL 将 checkAutoTransition() 的 Timer 驱动从 MenuBarController 移入 StateMachine 内部。StateMachine 在 init 时启动内部 Timer。

#### Scenario: 核心逻辑不依赖 UI 层
- **WHEN** MenuBarController 未初始化
- **THEN** 状态自动转换仍正常工作

### Requirement: P1-5 TimeFormatter 统一
系统 SHALL 提取共享的 TimeFormatter 工具，将 4 处重复的 MM:SS 格式化逻辑统一。

### Requirement: P1-6 AppDelegate 去重
系统 SHALL 移除 AppDelegate 中的 willCloseNotification observer，仅保留 windowWillClose delegate。

### Requirement: P1-7 MenuBarIconRenderer 提取
系统 SHALL 将 MenuBarController.drawRingImage() 提取为独立的 MenuBarIconRenderer 结构体。

### Requirement: P1-8 FocusApp Settings 移除
系统 SHALL 移除 Settings { EmptyView() } scene，替换为不生成"设置…"菜单项的 WindowGroup。

### Requirement: P1-9 OverlayView 跳过按钮立即触发
系统 SHALL 在 OverlayView 跳过按钮点击时立即调用 onSkip()，动画仅用于视觉淡出。

### Requirement: P1-11 transition() private
系统 SHALL 将 StateMachine.transition(to:) 改为 private。

### Requirement: P1-12 SettingsStore didSet 验证
系统 SHALL 在 SettingsStore.focusDuration 和 breakDuration 的 didSet 中添加范围钳制。

## MODIFIED Requirements

### Requirement: PopoverView 接口
PopoverView SHALL 接受 FocusViewModel 而非直接接受 StateMachine。

### Requirement: MainWindowView 接口
MainWindowView SHALL 接受 FocusViewModel 而非直接接受 StateMachine。

### Requirement: StateMachine 初始化
StateMachine SHALL 不再持有 overlayManager/soundManager/powerManager 实例，改为通过 delegate 模式通知副作用。

## REMOVED Requirements

### Requirement: @State keepAwake 本地副本
**Reason**: @State 与 SettingsStore 不同步
**Migration**: 使用 @Bindable 直接绑定

### Requirement: StateMachine 直接持有子模块
**Reason**: God Object 倾向，职责过重
**Migration**: 通过 delegate 模式解耦
