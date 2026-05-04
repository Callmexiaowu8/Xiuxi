# 全量工程审计 Spec

## Why
对该 macOS SwiftUI + AppKit 项目进行全面的工程审计，识别架构问题、逻辑隐患、反模式，输出具体到文件/类/方法的可操作重构建议。

## What Changes
- 本次为审计任务，不直接修改代码
- 输出完整的审计报告文件（Markdown），包含项目结构、架构分析、问题清单、重构建议

## Impact
- Affected specs: 无（审计任务）
- Affected code: 全部源文件（只读分析）

---

## 审计范围

### 项目源码文件清单（共 16 个 Swift 文件）

```
Xiuxi/
├── App/
│   ├── AppDelegate.swift        # NSApplicationDelegate + 生命周期管理
│   └── FocusApp.swift           # @main App 入口
├── Core/
│   ├── Overlay/
│   │   ├── OverlayManager.swift  # 多屏 overlay 窗口管理
│   │   └── OverlayWindow.swift   # 全屏 overlay NSWindow 子类
│   ├── Persistence/
│   │   └── SettingsStore.swift   # @Observable UserDefaults 封装
│   ├── Power/
│   │   └── PowerManager.swift    # 电源管理 (PreventSleep)
│   ├── Sound/
│   │   └── SoundManager.swift    # 声音播放管理
│   ├── StateMachine/
│   │   ├── AppState.swift        # 状态枚举定义
│   │   └── StateMachine.swift    # @Observable 状态机
│   └── Timer/
│       └── TimerEngine.swift     # 时间计算引擎
├── UI/
│   ├── MainWindow/
│   │   └── MainWindowView.swift  # 主设置窗口
│   ├── MenuBar/
│   │   ├── MenuBarController.swift # MenuBar 控制器
│   │   └── MenuBarView.swift       # MenuBar 视图（未使用）
│   ├── Overlay/
│   │   └── OverlayView.swift       # 休息 overlay 视图
│   └── Popover/
│       ├── CountdownRingView.swift # 倒计时环形视图
│       └── PopoverView.swift       # Popover 主视图
└── Utils/
    └── Logger.swift              # 统一日志封装
```

### 架构总览图

```
┌─────────────────────────────────────────────────────────┐
│                     FocusApp (@main)                     │
│                   SwiftUI App Scene                      │
├─────────────────────────────────────────────────────────┤
│                    AppDelegate                           │
│  ┌──────────────────────────────────────────────────┐   │
│  │                 StateMachine (@Observable)        │   │
│  │  ┌──────────┐ ┌───────────┐ ┌───────────────┐   │   │
│  │  │TimerEngine│ │AppState   │ │PowerManager   │   │   │
│  │  │(纯计算)   │ │(enum)     │ │               │   │   │
│  │  └──────────┘ └───────────┘ └───────────────┘   │   │
│  │  ┌──────────┐ ┌───────────┐ ┌───────────────┐   │   │
│  │  │OverlayMgr│ │SoundMgr   │ │SettingsStore  │   │   │
│  │  │          │ │           │ │(@Observable)  │   │   │
│  │  └──────────┘ └───────────┘ └───────────────┘   │   │
│  └──────────────────────────────────────────────────┘   │
│                                                         │
│  ┌────────────────────┐  ┌─────────────────────────┐    │
│  │ MenuBarController  │  │    NSWindow (main)       │    │
│  │ (NSStatusItem)     │  │  ┌───────────────────┐  │    │
│  │  ├─ PopoverView    │  │  │ MainWindowView    │  │    │
│  │  └─ NSPopover      │  │  └───────────────────┘  │    │
│  └────────────────────┘  └─────────────────────────┘    │
└─────────────────────────────────────────────────────────┘
```

---

## 一、项目结构与模块分析

### 模块划分与职责

| 模块 | 文件 | 职责 | 职责清晰度 |
|------|------|------|------------|
| App 入口 | `FocusApp.swift`, `AppDelegate.swift` | 应用启动、生命周期、通知路由 | ⚠️ AppDelegate 职责过重 |
| 状态机 | `AppState.swift`, `StateMachine.swift` | 状态定义、状态转换、协调各子系统 | ✅ 单一入口 |
| 计时引擎 | `TimerEngine.swift` | 剩余时间计算、到期判断 | ✅ 纯函数 |
| Overlay | `OverlayManager.swift`, `OverlayWindow.swift` | 多屏全屏休息窗口管理 | ✅ |
| Overlay UI | `OverlayView.swift` | 休息界面渲染 | ⚠️ 含业务回调 |
| 电源管理 | `PowerManager.swift` | 防止系统休眠 | ✅ |
| 声音管理 | `SoundManager.swift` | 休息结束提示音 | ✅ |
| 持久化 | `SettingsStore.swift` | UserDefaults 读写 | ✅ |
| MenuBar | `MenuBarController.swift` | 状态栏图标、点击交互、Popover 管理 | ⚠️ 职责过多 |
| Popover | `PopoverView.swift`, `CountdownRingView.swift` | 弹出面板 UI | ⚠️ 直接修改状态 |
| 主窗口 | `MainWindowView.swift` | 设置面板 | ✅ |
| 日志 | `Logger.swift` | 统一日志 | ✅ |

### 职责混乱点识别

1. **AppDelegate** 承担了事件路由、Window 管理、MenuBar 初始化等多种职责
2. **MenuBarController** 同时管理 statusItem、popover、全局鼠标监听、Timer、Ring 图像绘制——这是该文件最严重的问题
3. **PopoverView** 直接修改 `SettingsStore.shared.keepAwake` 和调用 `stateMachine.powerManager.update()`，View 层直接操作业务逻辑
4. **MainWindowView** 同样通过 `settings.keepAwake` 绑定直接修改持久化，再手动调用 `powerManager.update()`

### 架构类型判断

**当前更接近：MVVM（变体）**

- StateMachine 充当 ViewModel 角色（@Observable），各 View 通过它读取状态
- 但缺少严格的单向数据流：
  - View 直接调用 `stateMachine.pause()`、`stateMachine.resume()` 等方法
  - View 直接修改 `SettingsStore.shared` 属性
  - 没有 UseCase/Service 中间层
- 实际上更接近「ViewModel + 直接操作」的混合模式

---

## 二、状态机与核心逻辑审计

### 状态管理方式分析

**1. 统一 AppState：** ✅ 存在，定义在 `AppState.swift` 中：
```swift
indirect enum AppState: Equatable {
    case focusing(endTime: Date)
    case resting(endTime: Date)
    case paused(previousState: AppState, remaining: TimeInterval)
}
```

**2. 状态是否集中管理：** ✅ `StateMachine.currentState` 是唯一的状态持有者（`private(set)`），外部只能通过 `transition(to:)` 修改。

**3. 是否存在多处修改状态：** ⚠️ 存在隐患

- `StateMachine.transition(to:)` 是唯一的内部状态修改入口（✅）
- 但 `OverlayManager` 通过 `forceUnwrap` (`stateMachine!`) 回调间接触发状态变更：
  - `OverlayView` 的 `onSkip` 回调 → `OverlayManager.show()` 中的 closure → `stateMachine?.skipBreak()`
  - 这种链式回调增加了调试难度

### 状态流正确性验证

**focusing → resting → focusing 循环：** ✅ 正确
- `checkAutoTransition()` 在 Timer 回调中每秒调用，到期后自动切换

**pause → resume：** ✅ 正确
- 保存 `previousState` 和 `remaining` 时间
- resume 时重新计算 `endTime = Date.now + remaining`

**skip → focusing：** ✅ 正确
- `skipBreak()` 直接 transition 到 focusing

**triggerBreakNow → resting：** ✅ 正确
- 允许从 focusing 或 paused 状态触发

### 风险检查

**1. 手动直接修改 state：** ✅ 无此问题。`currentState` 为 `private(set)`，外部无法直接赋值。

**2. 多处 if 判断状态（不是状态驱动）：** ⚠️ 存在

| 位置 | 代码 | 问题 |
|------|------|------|
| `PopoverView.swift:L82` | `if stateMachine.currentState.isPaused` | View 内 if-else 分支判断状态来显示不同按钮 |
| `PopoverView.swift:L127` | `.disabled(!stateMachine.currentState.isFocusing && !stateMachine.currentState.isPaused)` | 重复的状态判断逻辑 |
| `OverlayManager.swift:L57` | `if stateMachine?.currentState.isResting == true` | 在 screen change 时手动判断是否要重绘 overlay |
| `StateMachine.swift:L66` | `guard currentState.isFocusing \|\| currentState.isPaused` | guard 中的状态判断 |

这些 if-else 判断是 SwiftUI 中不可避免的模式，但 `PopoverView` 中存在重复的判断逻辑（L82 和 L127 都判断了相同条件），可优化。

**3. 状态与 UI 不同步：** ⚠️ 存在潜在风险

- `PopoverView` 使用了 `TimelineView(.periodic(from: .now, by: 1))` 来驱动 UI 刷新
- `MenuBarController` 有自己的 `updateTimer`（同样每秒触发）
- 两个 Timer 独立运行，可能出现微小的不同步
- `MenuBarController.updateStatusTitle()` 中直接计算时间而非通过 SwiftUI 绑定，导致 MenuBar 的时间显示与 Popover 可能差 1 秒

---

## 三、时间系统审计

### 时间实现方式

**✅ 正确使用 Date + endTime 模式**

```swift
case focusing(endTime: Date)
case resting(endTime: Date)
```

时间计算在 `TimerEngine.remainingTime()` 中：
```swift
return max(0, endTime.timeIntervalSinceNow)
```

这是正确做法：使用系统时钟作为真值源，而非 Timer 计数。

### Sleep/Wake 处理

`sleep → pause()`：保存 remaining time
`wake → resume()`：重新计算 `endTime = Date.now + remaining`

**✅ 正确。** 因为保存的是 `remaining`（绝对值），sleep 期间不会丢失时间。

### Pause/Resume 处理

同样保存 `remaining`，resume 时重新计算 `endTime`。

**✅ 正确。**

### 时间漂移风险

**⚠️ 存在一个细微问题：**

`checkAutoTransition()` 由 `MenuBarController.startUpdateTimer()` 中的 Timer 每秒触发。这个 Timer 被设计为在整秒对齐启动：
```swift
let delay = 1.0 - fractionalSeconds
DispatchQueue.main.asyncAfter(deadline: .now() + delay) { ... }
```

但这个 Timer 的检查频率是 1 秒，意味着状态切换最大有 **1 秒延迟**。对于时间敏感的 Pomodoro 应用，这可以接受，但应文档化。

### 可能导致时间错乱的代码位置

1. **`StateMachine.swift:L62`** - paused 状态嵌套了 `case .paused` 时回退到 focusing（已用默认 duration 兜底，安全但语义略怪）

---

## 四、Overlay 系统审计

### Window 管理

**✅ 每个 NSScreen 一个 OverlayWindow**

`OverlayManager.show()` 遍历 `NSScreen.screens`，为每个屏幕创建/复用 window。

**Window 复用逻辑：**
```swift
if let existingWindow = windows[screenId] {
    existingWindow.contentView = NSHostingView(rootView: overlayView)
    existingWindow.makeKeyAndOrderFront(nil)
} else {
    let window = OverlayWindow(screen: screen, overlayView: overlayView)
    windows[screenId] = window
}
```

**⚠️ 潜在问题：** 每次 `show()` 都会创建新的 `NSHostingView` 替换 `contentView`，旧的 hostingView 及其 SwiftUI 视图树在替换时可能不会被立即释放（取决于 retain cycle）。

### 层级与行为

**✅ `window.level = .screenSaver`** - 正确，覆盖绝大多数窗口

**✅ `collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]`** - 正确，跨所有 Space

**⚠️ `ignoresMouseEvents = false`** - 允许点击事件穿透到 OverlayView 的 Button（正确），但空白区域也会响应。目前有 `skipBreak` 按钮处理，但 ZStack 背景没有添加点击事件处理，导致背景区域点击会穿透到下层窗口。

### 生命周期

**show/hide 管理：**
- `show()` 由 `transition(to: .resting)` 触发（统一入口 ✅）
- `hide()` 由 `transition(to: .focusing)` 或 `transition(to: .paused)` 触发（统一入口 ✅）

**⚠️ Window 残留风险：**
- `handleScreenChange()` 中移除了不存在的屏幕的 window
- 但 `hide()` 只是 `orderOut(nil)`，window 对象仍在 `windows` 字典中
- 如果用户断开外接显示器后，对应的 window 会被 `handleScreenChange()` 清理
- 但如果用户在 resting 状态下拔掉显示器，window 会被移除但不会重建（因为 resting 已经结束才能触发 screenChange）
- **实际上**：`handleScreenChange()` 在 `screenChange` 通知时触发，如果当前状态是 resting，会调用 `show()` 重建 window。逻辑正确 ✅

---

## 五、UI 架构审计

### MenuBar

**✅ 使用 NSStatusItem**
**⚠️ 宽度抖动问题**

```swift
statusItem = NSStatusBar.system.statusItem(withLength: 80)
```

固定宽度 80 可以避免部分抖动，但 `statusItem.button!.font = .monospacedSystemFont` 后，时间文本变化时（如 `13:37` → `12:59`）仍可能有亚像素宽度差异。

**✅ 使用 monospaced 字体**

### Ring 图像绘制

`drawRingImage(progress:isDarkMode:)` 在 `MenuBarController` 中（L85-114），使用 AppKit `NSImage.lockFocus()` 绘制。每秒钟重绘一次。

**⚠️ 问题：** 
- Ring 绘制代码 36 行在 MenuBarController 内，职责不单一
- 没有对 dark mode 变化做响应式处理（appearance 在 `updateStatusTitle` 中获取，但如果用户切换 dark mode，只在下一秒 Timer 触发时才更新）
- 可以通过 `NSApp.effectiveAppearance` 的 KVO 来实时响应

### Popover

**✅ behavior = .transient** - 点击外部关闭

**⚠️ 额外添加了 globalMouseMonitor**（L50-61）：
- transient 本身已支持点击外部关闭
- 这个额外的 monitor 是冗余的（但添加了日志输出，有调试价值）
- 如果 transient popover 的关闭与 global monitor 的关闭发生竞态，可能导致 popover 被关闭两次

**⚠️ 状态实时同步：**
- `PopoverView` 使用 `TimelineView(.periodic(from: .now, by: 1))` 每秒刷新
- 但 `@State private var keepAwake` 只在按钮点击时更新，与 `SettingsStore.shared.keepAwake` 可能不同步

### 主窗口

**✅ 单实例**（`var mainWindow: NSWindow?`）

**✅ activationPolicy 切换**（accessory ↔ regular）

**⚠️ 问题：**
- `showMainWindow()` 中存在代码重复（L64-71 和 L96-100 都执行了 activationPolicy 切换和 window 显示）
- `NotificationCenter` 添加了 `willCloseNotification` 观察者（L85-93），但 `windowWillClose` delegate 方法（L102-106）也做了同样的清理——**双重清理，可能导致 `mainWindow = nil` 被执行两次，虽然第二次是 nil 赋值，无害但不够干净**

### UI 反模式

**1. SwiftUI View 内直接写业务逻辑：**

| 位置 | 代码 | 问题 |
|------|------|------|
| `PopoverView.swift:L34-35` | `keepAwake.toggle(); SettingsStore.shared.keepAwake = keepAwake; stateMachine.powerManager.update(keepAwake: keepAwake)` | View 直接操作 Settings 和 PowerManager |
| `PopoverView.swift:L84` | `stateMachine.resume()` | View 直接调用状态机方法 |
| `PopoverView.swift:L95` | `stateMachine.triggerBreakNow()` | View 直接调用状态机方法 |
| `MainWindowView.swift:L105` | `stateMachine.powerManager.update(keepAwake: settings.keepAwake)` | View 内 onChange 直接操作 PowerManager |
| `OverlayView.swift:L38` | `onSkip()` | 通过 closure 间接调用 `stateMachine.skipBreak()` |

**2. View 直接修改状态机：** ⚠️ 存在但不严重——StateMachine 作为 @Observable 被设计为可被 View 调用。更准确地说，缺少一层 UseCase/Intent 抽象。

**3. 多处重复 UI 状态：** ⚠️ 
- `PopoverView` 中的 `@State private var keepAwake` 与 `SettingsStore.shared.keepAwake` 重复
- `menuBarView.swift` 文件存在但未被使用（`MenuBarController` 直接操作 NSStatusItem 而非使用 SwiftUI View）

---

## 六、电源管理审计

**✅ 使用 ProcessInfo.beginActivity**

**✅ 关闭时调用 endActivity**（`AppDelegate.applicationWillTerminate` → `stateMachine.powerManager.disableKeepAwake()`）

**⚠️ Activity 泄漏检查：**
- `enableKeepAwake()` 有 guard `activityToken == nil`（✅ 防重复）
- `disableKeepAwake()` 有 guard `token != nil`（✅ 防重复）
- 在 transition 到 paused 时调用 `disableKeepAwake()`
- 在 transition 到 focusing/resting 时调用 `update(keepAwake:)`（根据 settings 决定）

**⚠️ 潜在问题：** 如果用户在设置中关闭 `keepAwake`，`PowerManager.update(keepAwake: false)` 会调用 `disableKeepAwake()`。但如果此时处于 paused 状态，paused 已经调用了 `disableKeepAwake()`，再次调用是安全的（guard 保护）。✅ 无泄漏。

---

## 七、声音系统审计

**✅ 只在状态切换时播放：** `checkAutoTransition()` 中 resting → focusing 时调用 `soundManager.playBreakEndSound()`

**✅ 防重复播放：** `hasPlayed` flag + `resetPlaybackFlag()` 在 focusing/resting transition 时重置

**⚠️ 可控制开关：** `SettingsStore.shared.soundEnabled` 在 play 前检查 ✅

**⚠️ 一个细微问题：** 
- `SoundManager.resetPlaybackFlag()` 在 `transition(to: .focusing)` 和 `transition(to: .resting)` 时都被调用
- 在 resting 状态时 reset flag 是正确的
- 但如果用户手动触发 `triggerBreakNow()`（focusing → resting），flag 也会被 reset——这没问题，因为进入 resting 后，只有当 resting 结束时才需要播放声音

---

## 八、持久化审计

**✅ 使用 UserDefaults**

**✅ 统一入口 SettingsStore（Singleton）**

**✅ didSet 自动写入：** 每个属性变更时自动调用 `defaults.set()`

**⚠️ 问题：**
- `hasLaunchedBefore` 在 `AppDelegate.applicationDidFinishLaunching` 中被直接赋值（L19-20），这会触发 didSet → `defaults.set(true, forKey: ...)`。正确 ✅
- 但 `SettingsStore` 被多处直接访问（`PopoverView`、`MainWindowView`、`StateMachine`、`TimerEngine`），虽然没有多处写入同一个 key，但读取分散

---

## 九、日志系统审计

**✅ 统一 Logger 入口（`Utils/Logger.swift`），使用 `os.Logger`**

**日志覆盖检查：**

| 事件类型 | 是否记录 | 位置 |
|----------|----------|------|
| 状态切换 | ✅ | `Logger.stateTransition()` in `StateMachine.transition(to:)` |
| 用户操作 (pause/resume/skip/triggerBreak) | ✅ | `Logger.userAction()` in StateMachine methods |
| Overlay show/hide | ✅ | `Logger.uiEvent()` in `OverlayManager.show()/hide()` |
| 系统事件 (sleep/wake) | ✅ | `Logger.systemEvent()` in `StateMachine.handleSleep()/handleWake()` |
| Screen 配置变更 | ✅ | `Logger.systemEvent()` in `OverlayManager.handleScreenChange()` |
| Popover show/hide/dismiss | ✅ | `Logger.uiEvent()` in `MenuBarController` |
| 电源状态变更 | ✅ | `Logger.log()` in `PowerManager` |
| 声音播放 | ✅ | `Logger.log()` in `SoundManager.playBreakEndSound()` |
| Window activationPolicy 切换 | ✅ | `Logger.uiEvent()` in `AppDelegate` |

**⚠️ 缺失的关键日志：**
- Timer engine 计算结果没有日志（无明显必要）
- `checkAutoTransition()` 触发自动切换时没有单独日志（但 `transition(to:)` 已有日志，足够）
- Settings 属性变更没有日志（可在 SettingsStore didSet 中添加）

**⚠️ 日志分散问题：** 不存在。所有日志通过 `Utils/Logger.swift` 统一输出。

---

## 十、潜在问题扫描

### 1. 逻辑 Bug 风险点

| # | 文件位置 | 问题描述 | 影响 | 修复建议 |
|---|----------|----------|------|----------|
| 1 | `OverlayManager.swift:L17` | `stateMachine!` 强制解包。如果 `setStateMachine` 未被调用就执行 `show()`，会 crash | 应用崩溃 | 改为 `guard let` 或 optional chaining |
| 2 | `PopoverView.swift:L34-36` | `keepAwake` 的 @State 与 `SettingsStore.shared.keepAwake` 是两个独立值。如果通过 MainWindowView 修改了 keepAwake，PopoverView 的 @State 不会同步更新 | 设置不同步 | 移除 @State，直接使用 `SettingsStore.shared.keepAwake` 绑定 |
| 3 | `AppDelegate.swift:L85-93` | `willCloseNotification` observer 和 `windowWillClose` delegate 双重清理 `mainWindow = nil` | 无害但不够干净 | 移除其中一个，建议保留 delegate |
| 4 | `PopoverView.swift:L127` | `.disabled(!stateMachine.currentState.isFocusing && !stateMachine.currentState.isPaused)` 在非 paused 状态下，「休息」按钮的 disabled 判断暗示 paused 状态也允许点击，但实际上 `triggerBreakNow()` 中有 guard | UI 在 paused 时闪烁 disabled→enabled→disabled | 将 disabled 条件改为 `!(stateMachine.currentState.isFocusing \|\| stateMachine.currentState.isPaused)` 或直接用 `stateMachine.currentState.isResting` |
| 5 | `StateMachine.swift:L62` | `case .paused` in resume() 的回退逻辑。如果 paused 的 previousState 本身是 paused（极端情况），会回退到 focusing | 恢复时丢失之前的 resting 状态 | 这种嵌套 paused 不应发生（pause 时已有 guard），但可以改为 assertionFailure |

### 2. 架构问题（高优先级）

| # | 位置 | 问题 | 影响 | 修复建议 |
|---|------|------|------|----------|
| 1 | `AppDelegate.swift` | God Object 倾向：持有 StateMachine、MenuBarController、MainWindow，同时处理通知路由、Window 管理、activationPolicy | 可测试性差、职责不清 | 拆分为 `AppLifecycleManager` + `WindowManager` |
| 2 | `MenuBarController.swift` | 职责过多（85-114行的 Ring 绘制逻辑）。同时管理 Timer、Popover、Global Monitor、Ring Image Drawing | 难以维护和测试 | 将 `drawRingImage` 提取到独立的 `MenuBarIconRenderer` |
| 3 | 全局 | View 直接操作 StateMachine 子模块（如 `powerManager`） | 破坏封装、难以追踪副作用 | 引入 `AppIntent` 枚举，View 只 emit intent，由 StateMachine 处理 |
| 4 | 全局 | Force unwrap `stateMachine!` 在多处出现 | crash 风险 | 统一改为 optional chaining + guard |

### 3. 可维护性问题

| # | 位置 | 问题 |
|---|------|------|
| 1 | `MenuBarView.swift` | 文件存在但未被使用（dead code），占用代码库空间 |
| 2 | `OverlayManager.swift:L21` | `onHide` closure 捕获 `windows[screenId]`，但这个 windows 可能在异步回调时已被修改 |
| 3 | `CountdownRingView.swift:L127-146` | `Color.init(hex:)` 放在 CountdownRingView.swift 中，不符合模块化原则 |
| 4 | `MainWindowView.swift:L57-74` | Slider + TextField 的双向绑定逻辑较复杂，重复在 focus 和 break 两个 Section 中 |

### 4. 扩展困难点

| # | 位置 | 扩展场景 | 困难原因 |
|---|------|----------|----------|
| 1 | `AppState.swift` | 添加新状态（如 "长休息"） | 需要修改所有 switch case（约 10 处），且 `isFocusing`/`isResting`/`isPaused` 的计算属性需要新增 |
| 2 | `PopoverView.swift` | 添加新的操作按钮 | 当前 UI 逻辑与状态判断紧耦合，需在 if-else 分支中修改 |
| 3 | `OverlayView.swift` | 休息界面多样化（如不同主题） | OverlayView 硬编码了样式，没有主题抽象 |

---

## 十一、重构建议

### P0（必须立即修复）

| # | 问题 | 位置 | 修复方案 |
|---|------|------|----------|
| 1 | `stateMachine!` 强制解包 | `OverlayManager.swift:L17` | 改为 `guard let sm = stateMachine else { return }` |

### P1（强烈建议）

| # | 问题 | 位置 | 修复方案 |
|---|------|------|----------|
| 1 | PopoverView @State keepAwake 与 SettingsStore 不同步 | `PopoverView.swift:L6` | 移除 @State，使用 `@Bindable var settings = SettingsStore.shared` |
| 2 | 「休息」按钮 disabled 条件逻辑错误 | `PopoverView.swift:L127` | 改为 `stateMachine.currentState.isResting` |
| 3 | drawRingImage 应从 MenuBarController 提取 | `MenuBarController.swift:L85-114` | 创建 `MenuBarIconRenderer` 结构体 |
| 4 | Color.init(hex:) 应移到独立文件 | `CountdownRingView.swift:L127-146` | 创建 `Color+Hex.swift` extension 文件 |
| 5 | MenuBarView.swift 死代码应清理 | `MenuBarView.swift` | 删除文件或标记为未使用 |

### P2（优化项）

| # | 问题 | 位置 | 修复方案 |
|---|------|------|----------|
| 1 | willCloseNotification observer 与 windowWillClose delegate 重复 | `AppDelegate.swift:L85-93, L102-106` | 移除 observer，仅保留 delegate |
| 2 | showMainWindow 存在代码重复 | `AppDelegate.swift:L64-100` | 重构为统一的 window 显示逻辑 |
| 3 | OverlayView animateIn 逻辑冗余（从未传入 false） | `OverlayView.swift:L7` | 移除 animateIn 参数改为 `true`，或保留用于未来跳过动画场景 |
| 4 | MenuBarController globalMouseMonitor 与 transient behavior 可能冗余 | `MenuBarController.swift:L50-61` | 评估是否可移除 global monitor |

---

## 十二、最终审计总结

### 当前项目健康度评分：78/100

| 维度 | 评分 | 说明 |
|------|------|------|
| 架构清晰度 | 75 | 模块划分合理，但 AppDelegate 和 MenuBarController 职责过重 |
| 状态管理 | 85 | 统一入口、private(set)、枚举驱动——整体设计良好 |
| 时间系统 | 90 | Date + endTime 模式正确，sleep/wake 处理正确，无明显时间漂移 |
| Overlay 系统 | 80 | 多屏管理合理，但有 force unwrap 隐患 |
| UI 架构 | 70 | View 直接操作业务逻辑，@State 与真实数据源不同步 |
| 电源管理 | 85 | beginActivity/endActivity 正确使用，无泄漏 |
| 声音系统 | 80 | 防重播机制正确，但 playBreakEndSound 硬编码 NSSound |
| 持久化 | 80 | Singleton + didSet 自动写入，但缺少变更日志 |
| 日志系统 | 85 | 统一入口、覆盖全面，略缺 Settings 变更日志 |
| 代码质量 | 75 | 存在 force unwrap、死代码、重复逻辑 |

### 是否适合继续扩展：是

**原因：**
- 项目核心架构（状态机 + Date 时间源）设计良好
- 代码总量小（~16 文件，~650 行），重构成本低
- 主要问题集中在 UI 层的 @State 同步和 force unwrap，修复简单
- 没有「必须重写」的模块

### 是否存在「必须重构」的模块：否

没有模块需要完全重写。需要的是：
1. **MenuBarController** 的职责拆分（Ring 绘制独立）
2. **PopoverView** 的 @State 同步修复
3. **全局 force unwrap** 清理
4. **死代码** 清理

---

## ADDED Requirements（本次审计输出物）

### Requirement: 审计报告文件
系统 SHALL 生成一份完整的工程审计报告 Markdown 文件，文件名包含 AI 模型名称。

#### Scenario: 报告包含所有审计维度
- **WHEN** 审计完成后
- **THEN** 报告文件包含项目结构、架构分析、状态机审计、时间系统审计、Overlay 系统审计、UI 架构审计、电源管理审计、声音系统审计、持久化审计、日志系统审计、潜在问题扫描、重构建议、最终总结
