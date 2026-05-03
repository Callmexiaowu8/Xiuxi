# FocusApp (Xiuxi) 实施计划

## 项目现状

- 全新 Xcode 项目，仅有 `XiuxiApp.swift` 和 `ContentView.swift`
- 使用 `PBXFileSystemSynchronizedRootGroup`，文件系统自动同步到构建，**无需手动编辑 pbxproj**
- 启用了 App Sandbox、Swift 6 严格并发（`SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`）
- 支持系统版本为macOS15、macOS26

## 目录结构映射

用户指定的 `FocusApp/` 根目录映射到现有 `Xiuxi/` 目录：

```
Xiuxi/
├── App/
│   ├── FocusApp.swift          (替换 XiuxiApp.swift)
│   ├── AppDelegate.swift
├── Core/
│   ├── StateMachine/
│   │   ├── AppState.swift
│   │   ├── StateMachine.swift
│   ├── Timer/
│   │   ├── TimerEngine.swift
│   ├── Overlay/
│   │   ├── OverlayManager.swift
│   │   ├── OverlayWindow.swift
│   ├── Power/
│   │   ├── PowerManager.swift
│   ├── Sound/
│   │   ├── SoundManager.swift
│   ├── Persistence/
│   │   ├── SettingsStore.swift
├── UI/
│   ├── MenuBar/
│   │   ├── MenuBarController.swift
│   │   ├── MenuBarView.swift
│   ├── Popover/
│   │   ├── PopoverView.swift
│   ├── MainWindow/
│   │   ├── MainWindowView.swift
│   ├── Overlay/
│   │   ├── OverlayView.swift
├── Utils/
│   ├── Logger.swift
└── Resources/
    (Assets.xcassets 保留原位)
```

## 实施步骤

### 第 1 步：项目配置调整

1. 删除 `XiuxiApp.swift` 和 `ContentView.swift`（将被新文件替代）
2. 修改 `project.pbxproj`：
   - `MACOSX_DEPLOYMENT_TARGET` 从 `26.2` 改为 `15.0`（Debug 和 Release 两处）
   - `INFOPLIST_KEY_LSUIElement` 添加 `YES`（菜单栏应用，不显示 Dock 图标）
3. 创建目录结构（所有子文件夹）

### 第 2 步：Utils - Logger

创建 `Utils/Logger.swift`：

- 统一日志类，使用 `os.Logger`（macOS 11+ 可用）
- `static func log(_ message: String)` 方法
- 记录分类：状态切换、用户操作、系统事件

### 第 3 步：Core/Persistence - SettingsStore

创建 `Core/Persistence/SettingsStore.swift`：

- `@Observable class SettingsStore`
- 属性：`focusDuration`（默认 20min）、`breakDuration`（默认 30sec）、`keepAwake`（默认 true）、`soundEnabled`（默认 true）
- 使用 `UserDefaults` 持久化，修改即保存
- 单例 `static let shared`

### 第 4 步：Core/StateMachine - AppState

创建 `Core/StateMachine/AppState.swift`：

- `enum AppState`：
  - `focusing(endTime: Date)`
  - `resting(endTime: Date)`
  - `paused(previousState: AppState, remaining: TimeInterval)`
- 辅助计算属性：`isFocusing`、`isResting`、`isPaused`
- `Equatable` 实现（注意递归关联值）

### 第 5 步：Core/StateMachine - StateMachine

创建 `Core/StateMachine/StateMachine.swift`：

- `@Observable class StateMachine`
- `private(set) var currentState: AppState`
- `func transition(to newState: AppState)` — 统一状态切换入口
- 在 `transition` 中处理：
  - 日志记录
  - Overlay show/hide 调用
  - 声音播放调用
  - 电源管理调用
- 依赖注入：`OverlayManager`、`SoundManager`、`PowerManager`
- 初始状态：`focusing(endTime: Date.now + focusDuration)`

### 第 6 步：Core/Timer - TimerEngine

创建 `Core/Timer/TimerEngine.swift`：

- `class TimerEngine`
- `func remainingTime(for state: AppState) -> TimeInterval`
  - `focusing/resting`：`max(0, endTime.timeIntervalSinceNow)`
  - `paused`：`remaining`
- `func isExpired(for state: AppState) -> Bool`
- **不使用 Timer 作为时间来源**，仅基于 `Date` 计算
- SwiftUI 视图使用 `TimelineView(.periodic(from:by:))` 驱动 UI 刷新

### 第 7 步：Core/Power - PowerManager

创建 `Core/Power/PowerManager.swift`：

- `class PowerManager`
- `private var activityToken: Any?`
- `func enableKeepAwake()` — 调用 `ProcessInfo.processInfo.beginActivity`
- `func disableKeepAwake()` — 调用 `endActivity()`
- 根据 `SettingsStore.keepAwake` 自动管理

### 第 8 步：Core/Sound - SoundManager

创建 `Core/Sound/SoundManager.swift`：

- `class SoundManager`
- `func playBreakEndSound()` — 使用 `NSSound` 播放系统音
- 只播放一次（防重复触发）
- 受 `SettingsStore.soundEnabled` 控制

### 第 9 步：Core/Overlay - OverlayWindow

创建 `Core/Overlay/OverlayWindow.swift`：

- `class OverlayWindow: NSWindow`
- 配置：
  - `level = .screenSaver`
  - `collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]`
  - `ignoresMouseEvents = false`
  - `backgroundColor = .black`
  - `isOpaque = false`
  - `hasShadow = false`
  - 无标题栏、无边框
- 包含 SwiftUI `OverlayView` 作为 `contentView`

### 第 10 步：UI/Overlay - OverlayView

创建 `UI/Overlay/OverlayView.swift`：

- 黑屏渐变背景
- 中央提示文本（"休息时间" + 倒计时）
- "跳过休息"按钮（始终可见，底部或中央）
- 点击跳过 → 调用 `StateMachine.transition(to: .focusing(...))`

### 第 11 步：Core/Overlay - OverlayManager

创建 `Core/Overlay/OverlayManager.swift`：

- `class OverlayManager`
- `private var windows: [NSScreen: OverlayWindow] = [:]`
- `func show()` — 为每个 `NSScreen` 创建/显示 window
- `func hide()` — 隐藏所有 window（不销毁）
- 监听 `NSApplication.didChangeScreenParametersNotification` 处理屏幕变化
- window 复用策略：已存在则 show，不存在则创建

### 第 12 步：UI/MenuBar - MenuBarController

创建 `UI/MenuBar/MenuBarController.swift`：

- `class MenuBarController`
- 创建 `NSStatusItem`（固定长度）
- 创建 `NSPopover`，contentView 为 `PopoverView`
- 更新状态栏标题逻辑：
  - `focusing` → "🍅 剩余时间"
  - `resting` → "☕ 剩余时间"
  - `paused` → "⏸ 暂停"
- 使用 `Timer.publish` 驱动状态栏时间更新（仅用于 UI 显示，不用于逻辑）

### 第 13 步：UI/Popover - PopoverView

创建 `UI/Popover/PopoverView.swift`：

- 显示当前状态和剩余时间
- 按钮：
  - 暂停 / 继续
  - 立刻生效（仅 focusing 状态显示）
  - 打开主窗口
  - 退出应用

### 第 14 步：UI/MainWindow - MainWindowView

创建 `UI/MainWindow/MainWindowView.swift`：

- 单例窗口管理
- 内容分区：
  1. 时间配置（focus / rest 时长，Slider + 数字显示）
  2. 行为设置（保持常亮开关、声音开关）
  3. 显示设置（预留动画区域）
  4. 调试信息（当前状态、剩余时间、屏幕数量）

### 第 15 步：App - AppDelegate

创建 `App/AppDelegate.swift`：

- `class AppDelegate: NSObject, NSApplicationDelegate`
- 管理：
  - `MenuBarController`
  - `StateMachine`（及其依赖）
  - 主窗口（单例 `NSWindow`）
- `applicationDidFinishLaunching`：
  - 设置 `NSApp.setActivationPolicy(.accessory)`（菜单栏应用）
  - 初始化所有管理器
  - 首次启动打开主窗口 + 自动开始计时
  - 非首次启动后台运行
- 监听系统 sleep/wake（`NSWorkspace` 通知）
- 监听屏幕变化

### 第 16 步：App - FocusApp.swift

创建 `App/FocusApp.swift`（替换 XiuxiApp.swift）：

- `@main struct FocusApp: App`
- 注册 `AppDelegate`
- 不使用 `WindowGroup`（窗口由 AppDelegate 管理）
- 使用 `Settings` scene 或空 body

### 第 17 步：系统事件处理

在 AppDelegate 或 StateMachine 中：

- **Sleep**：暂停计时，保存 remaining
- **Wake**：恢复计时，重新计算 endTime
- **屏幕变化**：OverlayManager 重新布局窗口

### 第 18 步：关键交互逻辑实现

在 StateMachine 中实现：

- **立刻生效**（focusing → resting）：`endTime = Date.now`，自动触发状态切换
- **跳过休息**（resting → focusing）：`endTime = Date.now`，自动触发状态切换
- **暂停**：保存 `remainingTime` + 当前阶段到 `paused` 状态
- **恢复**：从 `paused` 恢复，`endTime = Date.now + remaining`

### 第 19 步：自动状态流转

- `focusing` 到期 → 自动 `transition(to: .resting(endTime: ...))`
- `resting` 到期 → 自动 `transition(to: .focusing(endTime: ...))`
- 使用 `TimelineView` + 检查 `isExpired` 驱动自动流转

### 第 20 步：构建验证

- 编译项目，修复所有错误
- 确认 App Sandbox 下各功能正常
- 确认菜单栏图标显示
- 确认 Overlay 全屏覆盖

## 技术要点

### 并发处理

- 项目使用 `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`，所有类型默认 MainActor
- UI 相关代码无需额外标注
- 纯逻辑类（如 TimerEngine）可考虑 `nonisolated` 但非必须

### App Sandbox 兼容性

- `NSSound`：沙盒内可用
- `NSWindow(.screenSaver)`：沙盒内可用
- `ProcessInfo.beginActivity`：沙盒内可用
- `NSStatusItem`：沙盒内可用
- 无需额外 entitlements

### 时间系统

- **所有时间逻辑基于** **`Date`** **+** **`endTime`**
- `Timer` 仅用于 UI 刷新（状态栏、Popover 倒计时显示）
- `TimelineView(.periodic(from:by:))` 用于 SwiftUI 视图自动刷新
- 状态判断：`remainingTime <= 0` → 到期 → 自动流转

### 首次启动判断

- 使用 `UserDefaults` 存储是否首次启动的标志
- `hasLaunchedBefore`：默认 false，首次启动后设为 true

