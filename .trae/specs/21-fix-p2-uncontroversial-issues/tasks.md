# Tasks

- [x] Task 1: 代码清理 — 删除死代码和冗余逻辑（P2-1, P2-3, P2-21）
  - [x] SubTask 1.1: 删除 MenuBarView.swift 文件（P2-1）
  - [x] SubTask 1.2: 移除 OverlayView onHide 闭包中的重复 orderOut 调用，改为空操作或移除（P2-3）
  - [x] SubTask 1.3: 删除 CountdownRingView 中未使用的 textCenter 变量（第 102-105 行）（P2-21）

- [x] Task 2: 代码规范 — 简化逻辑表达式和统一风格（P2-4, P2-9, P2-12）
  - [x] SubTask 2.1: 将 PopoverView 中 `.disabled(!isFocusing && !isPaused)` 替换为 `.disabled(isResting)`，两处均需修改（第 104 行和第 127 行）（P2-4）
  - [x] SubTask 2.2: 将 SettingsStore hasLaunchedBefore 初始化从 `defaults.bool(forKey:)` 改为 `defaults.object(forKey:) as? Bool ?? false`（P2-9）
  - [x] SubTask 2.3: 在 StateMachine.resume() 的 paused 嵌套 paused 分支添加 `assertionFailure("Nested paused state should not occur")`（P2-12）

- [x] Task 3: 模块化 — 迁移 Color 扩展和提取可复用组件（P2-7, P2-8, P2-20, P2-25）
  - [x] SubTask 3.1: 新建 Utils/Color+Hex.swift，将 Color.init(hex:) 扩展从 CountdownRingView.swift 移入（P2-7）
  - [x] SubTask 3.2: 增强 Color.init(hex:) 添加 3 位 hex 支持和非法输入 assertionFailure（P2-8）
  - [x] SubTask 3.3: 提取 MainWindowView 中 Slider+TextField 为 DurationSettingSection 可复用组件（P2-20）
  - [x] SubTask 3.4: 将 SoundManager 硬编码 "Glass" 提取为初始化参数（P2-25）

- [x] Task 4: 代码质量 — 消除魔法数字和重复逻辑（P2-5, P2-10, P2-11）
  - [x] SubTask 4.1: 将 MenuBarController 中 `statusItem(withLength: 80)` 替换为 `NSStatusItem.variableLength`（P2-5）
  - [x] SubTask 4.2: 提取 AppDelegate showMainWindow 中重复的激活逻辑为 `activateAndShowWindow(_:)` 方法（P2-10）
  - [x] SubTask 4.3: 将 PopoverView paused 状态下"休息"按钮标签改为"立即休息"（P2-11）

- [x] Task 5: 类型改进和注释补充（P2-13, P2-15, P2-16, P2-23, P2-24）
  - [x] SubTask 5.1: 在 OverlayManager.hide() 添加注释说明 orderOut 复用意图（P2-13）
  - [x] SubTask 5.2: PowerManager activityToken 类型保持 `(any NSObjectProtocol)?`（P2-15，ProcessInfo.Activity/ActivityToken 在当前 SDK 不可用，已验证）
  - [x] SubTask 5.3: 在 OverlayManager.show() 添加注释说明 isVisible 重建是期望行为（P2-16）
  - [x] SubTask 5.4: 在 MenuBarController.setup() 添加注释说明 contentViewController 只设置一次的设计选择（P2-23）
  - [x] SubTask 5.5: 在 StateMachine.init() 添加注释说明 settings 引用和 endTime 不更新的设计选择（P2-24）

- [x] Task 6: 日志增强（P2-18, P2-19）
  - [x] SubTask 6.1: 在 SettingsStore 各属性 didSet 中添加 Logger.log 记录变更（P2-18）
  - [x] SubTask 6.2: 在 StateMachine.checkAutoTransition() 中添加自动转换原因日志（P2-19）

- [x] Task 7: 文档注释（P2-17）
  - [x] SubTask 7.1: 为 StateMachine 公共方法添加文档注释
  - [x] SubTask 7.2: 为 AppState 添加文档注释
  - [x] SubTask 7.3: 为 SettingsStore 属性添加文档注释
  - [x] SubTask 7.4: 为 TimerEngine 方法添加文档注释

- [x] Task 8: Dark mode 实时响应（P2-26）
  - [x] SubTask 8.1: 在 MenuBarController 中添加 effectiveAppearance 变更监听，实时更新 Ring 图标颜色

- [x] Task 9: 编译验证与回归测试
  - [x] SubTask 9.1: 编译项目确保无错误
  - [x] SubTask 9.2: 在综合修复方案文档中标记已修复的 P2 问题

# Task Dependencies
- Task 3.1 和 3.2 有依赖：3.2 依赖 3.1（先迁移再增强）
- Task 3.3 依赖理解 MainWindowView 现有结构
- Task 7 依赖 Task 1-6 完成（避免注释后代码又被修改）
- Task 9 依赖 Task 1-8 全部完成
