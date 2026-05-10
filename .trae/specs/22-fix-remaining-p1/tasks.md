# Tasks

- [x] Task 1: P1-5 + P1-11 + P1-12 基础修复（无依赖，最先执行）
  - [x] SubTask 1.1: 新建 Utils/TimeFormatter.swift，提供 `static func formatRemaining(_ seconds: TimeInterval) -> String`
  - [x] SubTask 1.2: 替换 MenuBarController.swift 第 120-122 行的时间格式化代码
  - [x] SubTask 1.3: 替换 PopoverView.swift 第 8-12 行的 remainingText 计算属性
  - [x] SubTask 1.4: 替换 OverlayView.swift 第 25-28 行的时间格式化代码
  - [x] SubTask 1.5: 替换 MainWindowView.swift 第 31-35 行的 formatRemaining 函数
  - [x] SubTask 1.6: StateMachine.swift 第 23 行添加 `private` 修饰符
  - [x] SubTask 1.7: SettingsStore.swift focusDuration didSet 添加 `focusDuration = min(max(focusDuration, 60), 3600)`
  - [x] SubTask 1.8: SettingsStore.swift breakDuration didSet 添加 `breakDuration = min(max(breakDuration, 5), 300)`
  - [x] SubTask 1.9: 编译验证

- [x] Task 2: P1-3 StateMachine 副作用分离
  - [x] SubTask 2.1: 创建 StateMachineSideEffects 协议，定义 onEnterFocusing/onEnterResting/onEnterPaused 方法
  - [x] SubTask 2.2: 创建 AppSideEffects 类实现协议，持有 overlayManager/soundManager/powerManager/settings
  - [x] SubTask 2.3: StateMachine 添加 `weak var sideEffects: StateMachineSideEffects?` 属性
  - [x] SubTask 2.4: StateMachine.transition() 中的副作用改为调用 sideEffects?.onEnterXxx()
  - [x] SubTask 2.5: StateMachine 移除 overlayManager/soundManager/powerManager 属性，保留 settings 和 timerEngine
  - [x] SubTask 2.6: AppDelegate 中创建 AppSideEffects 实例并赋值给 stateMachine.sideEffects
  - [x] SubTask 2.7: OverlayManager.setStateMachine 仍保留（OverlayManager 需要调用 skipBreak）
  - [x] SubTask 2.8: 编译验证

- [x] Task 3: P1-4 Timer 移入 StateMachine
  - [x] SubTask 3.1: StateMachine 添加 `private var autoTransitionTimer: Timer?` 和 `func startAutoTransitionTimer()` / `func stopAutoTransitionTimer()`
  - [x] SubTask 3.2: StateMachine.init() 中调用 startAutoTransitionTimer()
  - [x] SubTask 3.3: Timer 每秒调用 checkAutoTransition()
  - [x] SubTask 3.4: MenuBarController.startUpdateTimer() 移除 `stateMachine?.checkAutoTransition()` 调用，仅保留 updateStatusTitle()
  - [x] SubTask 3.5: StateMachine 添加 deinit 清理 Timer
  - [x] SubTask 3.6: 编译验证

- [x] Task 4: P1-2 引入 FocusViewModel
  - [x] SubTask 4.1: 创建 Core/ViewModel/FocusViewModel.swift，持有 StateMachine 引用
  - [x] SubTask 4.2: FocusViewModel 提供语义方法：pause()/resume()/triggerBreakNow()/toggleKeepAwake()
  - [x] SubTask 4.3: toggleKeepAwake() 内部统一处理 settings.keepAwake 切换 + sideEffects 电源管理更新
  - [x] SubTask 4.4: PopoverView 改为接受 FocusViewModel，所有业务调用通过 viewModel
  - [x] SubTask 4.5: MainWindowView 改为接受 FocusViewModel，keepAwake onChange 通过 viewModel
  - [x] SubTask 4.6: MenuBarController.setup() 中创建 FocusViewModel 并传给 PopoverView
  - [x] SubTask 4.7: AppDelegate.showMainWindow() 中创建 FocusViewModel 并传给 MainWindowView
  - [x] SubTask 4.8: 编译验证

- [x] Task 5: P1-1 PopoverView keepAwake 同步
  - [x] SubTask 5.1: 移除 `@State private var keepAwake` 声明
  - [x] SubTask 5.2: 添加 `@Bindable var settings = SettingsStore.shared`
  - [x] SubTask 5.3: Button action 改为 `viewModel.toggleKeepAwake()`（与 Task 4 联动）
  - [x] SubTask 5.4: Image/foregroundColor 引用改为 `settings.keepAwake`
  - [x] SubTask 5.5: 编译验证

- [x] Task 6: P1-6 AppDelegate 窗口关闭去重
  - [x] SubTask 6.1: 删除 AppDelegate.swift 第 85-93 行的 willCloseNotification observer
  - [x] SubTask 6.2: 保留 windowWillClose(_:) delegate 方法
  - [x] SubTask 6.3: 编译验证

- [x] Task 7: P1-7 MenuBarIconRenderer 提取
  - [x] SubTask 7.1: 新建 UI/MenuBar/MenuBarIconRenderer.swift，将 drawRingImage 方法提取为静态方法
  - [x] SubTask 7.2: MenuBarController.updateStatusTitle() 改为调用 MenuBarIconRenderer.render()
  - [x] SubTask 7.3: 编译验证

- [x] Task 8: P1-8 FocusApp Settings 移除
  - [x] SubTask 8.1: 将 `Settings { EmptyView() }` 替换为 `WindowGroup { EmptyView().frame(width: 0, height: 0) }` + `.commands { CommandGroup(replacing: .newItem) { } }`
  - [x] SubTask 8.2: 编译验证

- [x] Task 9: P1-9 OverlayView 跳过按钮立即触发
  - [x] SubTask 9.1: Button action 中立即调用 onSkip()，保留动画仅用于视觉淡出
  - [x] SubTask 9.2: onHide() 仍在动画完成后调用
  - [x] SubTask 9.3: 编译验证

- [x] Task 10: P0-1 OverlayManager 安全解包（附带修复）
  - [x] SubTask 10.1: OverlayManager.show() 中 `stateMachine!` 改为 guard let 安全解包
  - [x] SubTask 10.2: nil 分支添加 Logger 日志并 return
  - [x] SubTask 10.3: 编译验证

- [x] Task 11: 回归测试与构建验证
  - [x] SubTask 11.1: 执行项目完整构建，确认无编译错误
  - [x] SubTask 11.2: 验证所有 P1 修复点
  - [x] SubTask 11.3: 在综合修复方案文档中标记已修复问题

# Task Dependencies
- Task 1 无依赖，最先执行
- Task 2 依赖 Task 1（因为 transition() 需要先改为 private）
- Task 3 依赖 Task 2（Timer 移入 StateMachine 需要先完成副作用分离）
- Task 4 依赖 Task 2 和 Task 3（ViewModel 需要使用新的 StateMachine 接口）
- Task 5 依赖 Task 4（keepAwake 同步需要 ViewModel 的 toggleKeepAwake 方法）
- Task 6 无依赖，可并行
- Task 7 无依赖，可并行
- Task 8 无依赖，可并行
- Task 9 无依赖，可并行
- Task 10 无依赖，可并行
- Task 11 依赖所有其他 Task
