# Xiuxi 项目全量工程审计 Spec

## Why

对当前 macOS SwiftUI + AppKit 项目进行一次基于实际代码的全面工程审计，识别架构问题、逻辑隐患、反模式，并给出按优先级排序的重构建议。

## What Changes

* 输出当前项目真实架构分析（非理想架构）

* 输出各模块职责与边界分析

* 识别逻辑问题 / 隐患 / 反模式（具体到文件/类/方法）

* 可维护性评估

* 可扩展性评估

* 重构建议（按 P0/P1/P2 优先级）

## Impact

* Affected specs: 无（纯审计，不修改代码）

* Affected code: 全部源文件（只读分析）

***

# 一、项目结构分析

## 1.1 完整目录结构

```
Xiuxi/
├── App/
│   ├── AppDelegate.swift          # 应用入口、生命周期、窗口管理
│   └── FocusApp.swift             # @main 入口（空壳）
├── Core/
│   ├── Overlay/
│   │   ├── OverlayManager.swift   # Overlay 窗口生命周期管理
│   │   └── OverlayWindow.swift    # NSWindow 子类（全屏覆盖）
│   ├── Persistence/
│   │   └── SettingsStore.swift    # UserDefaults 持久化（单例）
│   ├── Power/
│   │   └── PowerManager.swift     # 阻止系统休眠
│   ├── Sound/
│   │   └── SoundManager.swift     # 声音播放
│   ├── StateMachine/
│   │   ├── AppState.swift         # 状态枚举定义
│   │   └── StateMachine.swift     # 状态机（核心协调器）
│   └── Timer/
│       └── TimerEngine.swift      # 时间计算（纯函数）
├── UI/
│   ├── MainWindow/
│   │   └── MainWindowView.swift   # 设置主窗口
│   ├── MenuBar/
│   │   ├── MenuBarController.swift # NSStatusItem + NSPopover + Timer
│   │   └── MenuBarView.swift      # 未使用的 View
│   ├── Overlay/
│   │   └── OverlayView.swift      # 全屏休息覆盖层
│   └── Popover/
│       ├── CountdownRingView.swift # 环形进度条
│       └── PopoverView.swift      # Popover 主视图
└── Utils/
    └── Logger.swift               # os.Logger 封装
```

## 1.2 模块划分与职责

| 模块                | 文件                      | 职责                               | 职责是否清晰                      |
| ----------------- | ----------------------- | -------------------------------- | --------------------------- |
| AppState          | AppState.swift          | 定义三态枚举（focusing/resting/paused）  | ✅ 清晰                        |
| StateMachine      | StateMachine.swift      | 状态转换 + 协调各子系统                    | ❌ 职责过重（God Object）          |
| TimerEngine       | TimerEngine.swift       | 剩余时间/过期计算                        | ✅ 清晰（纯函数）                   |
| OverlayManager    | OverlayManager.swift    | Overlay 窗口创建/显示/隐藏               | ⚠️ 部分混乱（持有 stateMachine 引用） |
| OverlayWindow     | OverlayWindow\.swift    | NSWindow 子类配置                    | ✅ 清晰                        |
| PowerManager      | PowerManager.swift      | 阻止系统休眠                           | ✅ 清晰                        |
| SoundManager      | SoundManager.swift      | 声音播放 + 防重复                       | ✅ 清晰                        |
| SettingsStore     | SettingsStore.swift     | UserDefaults 读写                  | ⚠️ 单例全局访问，多处直接写入            |
| MenuBarController | MenuBarController.swift | MenuBar + Popover + **Timer 驱动** | ❌ 职责混乱（UI + 逻辑驱动）           |
| Logger            | Logger.swift            | 统一日志                             | ✅ 清晰                        |

### 职责混乱问题

1. **MenuBarController 同时承担 UI 展示和逻辑驱动**：`startUpdateTimer()` 中的 Timer 既更新 UI 又调用 `checkAutoTransition()`，导致状态转换逻辑依赖于 UI 层的 Timer。
2. **PopoverView 直接修改业务状态**：`SettingsStore.shared.keepAwake = keepAwake` 和 `stateMachine.powerManager.update()` 在 View 中直接调用。
3. **MainWindowView 直接调用 powerManager**：`onChange(of: settings.keepAwake)` 中直接调用 `stateMachine.powerManager.update()`。
4. **OverlayManager 持有 stateMachine 引用**：仅用于 `handleScreenChange()` 中判断 `isResting`，但引入了反向依赖。

## 1.3 架构类型判断

**当前架构：混合型（非标准 MVVM/MVC）**

* 更接近 **God Object + 手动依赖注入** 模式

* `StateMachine` 是核心 God Object，持有所有子系统引用

* `AppDelegate` 手动创建并注入依赖

* View 层直接访问 StateMachine 内部子系统（如 `powerManager`、`timerEngine`）

* 没有 ViewModel 层，SwiftUI View 直接操作业务逻辑

**原因**：

1. StateMachine 既是状态容器，又是业务协调器，又是对外接口
2. View 层跨越多层直接操作底层子系统
3. 没有明确的分层边界

***

# 二、状态机与核心逻辑审计

## 2.1 状态管理方式

### 是否存在统一的 AppState

✅ 是。`AppState` 枚举定义了三种状态：`.focusing(endTime:)`、`.resting(endTime:)`、`.paused(previousState:remaining:)`

### 状态是否集中管理

⚠️ 部分集中。`StateMachine.currentState` 是唯一的状态存储点（`private(set)`），但：

* `SoundManager.hasPlayed` 是独立的状态标记

* `PopoverView.keepAwake` 是 View 本地的 `@State`，与 `SettingsStore` 不同步

* `OverlayView.isVisible` 是 View 本地的 `@State`

### 是否存在多处修改状态

✅ 状态修改集中在 `StateMachine.transition(to:)`，所有公开方法（`pause/resume/triggerBreakNow/skipBreak`）都通过 `transition()` 修改状态。没有发现绕过统一入口的直接修改。

## 2.2 状态流正确性验证

### focusing → resting → focusing

* ✅ `checkAutoTransition()`: focusing 过期 → `transition(to: .resting)`

* ✅ `checkAutoTransition()`: resting 过期 → `playBreakEndSound()` → `transition(to: .focusing)`

* **流程正确**

### pause → resume

* ✅ `pause()`: 计算 remaining → `transition(to: .paused(previousState: currentState, remaining: remaining))`

* ✅ `resume()`: 从 paused 提取 previousState 和 remaining → 计算 newEndTime → `transition(to: previousState with newEndTime)`

* **流程正确，但有一个边界问题**：如果 `previousState` 本身是 `.paused`（理论上不可能，因为 `pause()` 有 guard），`resume()` 会 fallback 到 `.focusing`，使用默认 focusDuration 而非原始 remaining 时间

### skip → focusing

* ✅ `skipBreak()`: `transition(to: .focusing(endTime: Date.now + settings.focusDuration))`

* **流程正确**

### triggerBreakNow → resting

* ✅ `triggerBreakNow()`: guard 允许 focusing 或 paused → `transition(to: .resting(endTime: Date.now + settings.breakDuration))`

* ⚠️ **问题**：如果当前是 paused（之前是 resting），`triggerBreakNow()` 仍然允许触发，但此时用户已经在休息暂停状态，触发新休息可能不符合预期

## 2.3 风险检查

### 手动直接修改 state（绕过统一入口）

✅ 未发现。所有状态修改都通过 `transition(to:)`。

### 多处 if 判断状态（而不是状态驱动）

⚠️ 存在以下位置：

* [StateMachine.swift:44](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L44) — `pause()` 中 `guard !currentState.isPaused`

* [StateMachine.swift:52](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L52) — `resume()` 中 `case .paused`

* [StateMachine.swift:66](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L66) — `triggerBreakNow()` 中 `isFocusing || isPaused`

* [StateMachine.swift:72](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L72) — `skipBreak()` 中 `isResting`

* [StateMachine.swift:78](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L78) — `checkAutoTransition()` 中 `!currentState.isPaused`

* [OverlayManager.swift:57](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Overlay/OverlayManager.swift#L57) — `handleScreenChange()` 中 `isResting`

* [PopoverView.swift:82](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L82) — `isPaused` 判断显示不同按钮

* [PopoverView.swift:104](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L104) — `disabled` 条件中 `isFocusing && isPaused`

这些 if 判断本身是合理的（guard 模式），但 PopoverView 中的状态判断应该由 ViewModel 驱动而非 View 内联。

### 状态与 UI 不同步

⚠️ **存在风险**：

* `PopoverView.keepAwake` 是 `@State`，初始化时从 `SettingsStore.shared` 读取，但之后独立维护。如果其他地方修改了 `SettingsStore.shared.keepAwake`（如 MainWindowView），PopoverView 不会同步更新。

* `OverlayView` 使用 `TimelineView(.periodic(from: .now, by: 1))` 刷新时间显示，但 `stateMachine.currentState` 的变化是否能正确触发 View 更新取决于 `@Observable` 的传播机制。

***

# 三、时间系统审计

## 3.1 时间实现方式

### 是否使用 Date + endTime

✅ 是。`AppState.focusing(endTime: Date)` 和 `AppState.resting(endTime: Date)` 使用 `endTime` 模式。`TimerEngine.remainingTime(for:)` 通过 `endTime.timeIntervalSinceNow` 计算剩余时间。

### 是否错误使用 Timer 作为逻辑

❌ **是，这是一个严重问题**。

[MenuBarController.swift:78](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MenuBar/MenuBarController.swift#L78) 中的 `Timer.scheduledTimer` 同时承担两个职责：

1. 更新 UI（`updateStatusTitle()`）
2. 驱动状态转换（`checkAutoTransition()`）

**问题**：状态转换逻辑不应该由 UI 层的 Timer 驱动。如果 MenuBarController 被释放或 Timer 被意外停止，状态转换将不再发生，导致计时器永远不会过期。

## 3.2 精度与稳定性

### sleep/wake 后是否正确恢复

⚠️ **部分正确，但有隐患**：

* [StateMachine.swift:92-96](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L92) — `handleSleep()` 调用 `pause()`，保存 remaining

* [StateMachine.swift:98-102](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L98) — `handleWake()` 调用 `resume()`，基于 remaining 重新计算 endTime

* **隐患**：`handleWake()` 无条件 resume，即使用户在 sleep 前手动 pause 了，wake 后也会自动 resume。因为 `handleSleep()` 只在 `!isPaused` 时 pause，所以如果用户已手动 pause，sleep 不会再次 pause，wake 也不会 resume。这个逻辑实际上是正确的。

### pause/resume 是否正确

✅ 基本正确。`pause()` 保存 `remaining`，`resume()` 基于 `remaining` 重新计算 `endTime`。

### 是否存在时间漂移

⚠️ **存在潜在漂移**：

* `startUpdateTimer()` 中使用 `DispatchQueue.main.asyncAfter` 对齐到整秒，然后使用 `Timer.scheduledTimer(withTimeInterval: 1.0)` 每秒触发。但 `Timer` 在主线程繁忙时可能延迟触发，导致 UI 显示的时间偶尔跳秒。

* 更重要的是，`checkAutoTransition()` 依赖这个 Timer 来检测过期。如果 Timer 延迟了几百毫秒，状态转换也会延迟。

### 可能导致"时间错乱"的代码位置

1. **[MenuBarController.swift:70-83](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MenuBar/MenuBarController.swift#L70)** — Timer 是状态转换的唯一驱动源。如果 Timer 停止（如 App 进入后台、主线程阻塞），状态不会转换。
2. **[StateMachine.swift:14](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L14)** — `init()` 中 `Date.now + settings.focusDuration`，如果 focusDuration 在运行中被修改，当前周期的 endTime 不会更新（这是正确行为，但用户可能困惑）。
3. **[OverlayView.swift:24-31](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Overlay/OverlayView.swift#L24)** — `TimelineView(.periodic(from: .now, by: 1))` 的刷新与 MenuBarController 的 Timer 不同步，可能导致 Overlay 显示的时间与 MenuBar 不同。

***

# 四、Overlay 系统审计

## 4.1 Window 管理

### 是否每个 NSScreen 一个 window

✅ 是。[OverlayManager.swift:13-35](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Overlay/OverlayManager.swift#L13) 遍历 `NSScreen.screens`，为每个 screen 创建/更新一个 window，使用 `screenIdentifier` 作为 key。

### window 是否被重复创建

⚠️ **部分问题**。`show()` 方法对已存在的 window 会替换 `contentView` 而非创建新 window（正确），但每次 `show()` 都会创建新的 `OverlayView` 实例和 `NSHostingView`，旧的 `contentView` 被替换但没有显式释放（依赖 ARC）。

### 是否存在泄漏风险

⚠️ **存在潜在泄漏**：

* [OverlayManager.swift:18](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Overlay/OverlayManager.swift#L18) — `stateMachine!` 强制解包，如果 stateMachine 为 nil 会崩溃

* [OverlayManager.swift:16-25](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Overlay/OverlayManager.swift#L16) — `onSkip` 和 `onHide` 闭包捕获了 `self`（通过 `weak self`，正确），但 `OverlayView` 持有 `stateMachine` 强引用

* `windows` 字典持有 `OverlayWindow` 强引用，window 的 `isReleasedWhenClosed = false` 意味着即使 close 也不会释放。`handleScreenChange()` 中对移除的 screen 调用 `window.close()` + `removeValue`，这是正确的

## 4.2 层级与行为

### window\.level 是否正确

✅ 是。[OverlayWindow.swift:13](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Overlay/OverlayWindow.swift#L13) — `self.level = .screenSaver`，这是最高层级之一，能覆盖几乎所有内容。

### 是否跨 Space

✅ 是。[OverlayWindow.swift:14](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Overlay/OverlayWindow.swift#L14) — `self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]`

### 是否阻断点击

✅ 是。[OverlayWindow.swift:18](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Overlay/OverlayWindow.swift#L18) — `self.ignoresMouseEvents = false`，overlay 会接收点击事件（"跳过休息"按钮需要点击）

## 4.3 生命周期

### overlay show/hide 是否统一管理

✅ 是。所有 show/hide 都通过 `OverlayManager.show()/hide()` 统一管理。

### 是否存在 window 残留/未释放

⚠️ **存在风险**：

* `hide()` 只调用 `orderOut(nil)`，不关闭 window。window 保留在 `windows` 字典中。这是有意为之（复用 window），但如果 App 退出时没有调用 `close()`，window 可能残留。

* [AppDelegate.swift:25-28](file:///Users/lian/Xcode/Xiuxi/Xiuxi/App/AppDelegate.swift#L25) — `applicationWillTerminate` 中没有显式关闭 overlay windows

***

# 五、UI 架构审计

## 5.1 MenuBar

### 是否使用 NSStatusItem

✅ 是。[MenuBarController.swift:16](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MenuBar/MenuBarController.swift#L16) — `NSStatusBar.system.statusItem(withLength: 80)`

### 是否存在宽度抖动问题

⚠️ **存在**。`withLength: 80` 是固定宽度，但时间文本 "00:00" 到 "59:59" 的宽度可能不同。虽然使用了 `monospacedSystemFont`，但 ring image + text 的组合可能导致微小的布局变化。

### 是否使用 monospaced 字体

✅ 是。[MenuBarController.swift:19](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MenuBar/MenuBarController.swift#L19) — `NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)`

## 5.2 Popover

### 是否为 transient

✅ 是。[MenuBarController.swift:25](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MenuBar/MenuBarController.swift#L25) — `popover.behavior = .transient`

### 是否能点击外部关闭

✅ 是。[MenuBarController.swift:50-61](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MenuBar/MenuBarController.swift#L50) — 通过 `addGlobalMonitor` 监听外部点击

### 状态是否实时同步

⚠️ **部分不同步**：

* `PopoverView.keepAwake` 是 `@State`，不从 `SettingsStore` 实时同步

* `TimelineView(.periodic(from: .now, by: 1))` 每秒刷新时间显示，但 `stateMachine.currentState` 的变化依赖 `@Observable` 传播

## 5.3 主窗口

### 是否单实例

⚠️ **部分**。[AppDelegate.swift:64-100](file:///Users/lian/Xcode/Xiuxi/Xiuxi/App/AppDelegate.swift#L64) — `showMainWindow()` 检查 `mainWindow` 是否存在，存在则复用。但 `windowWillClose` 和 `willCloseNotification` 都会设置 `mainWindow = nil`，可能导致重复创建。

### activationPolicy 切换是否正确

❌ **存在 bug**。[AppDelegate.swift:85-93](file:///Users/lian/Xcode/Xiuxi/Xiuxi/App/AppDelegate.swift#L85) 和 [AppDelegate.swift:102-106](file:///Users/lian/Xcode/Xiuxi/Xiuxi/App/AppDelegate.swift#L102) 中，`NSWindow.willCloseNotification` 的回调和 `windowWillClose` delegate 方法都会执行 `setActivationPolicy(.accessory)` 和 `mainWindow = nil`，导致双重执行。

### 是否影响 menu bar 行为

✅ 切换到 `.regular` 时 Dock 图标显示，切换回 `.accessory` 时隐藏，行为正确。

## 5.4 UI 反模式检查

### SwiftUI View 内直接写业务逻辑

❌ **存在**：

* [PopoverView.swift:34-36](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L34) — `keepAwake.toggle()` + `SettingsStore.shared.keepAwake = keepAwake` + `stateMachine.powerManager.update()`

* [MainWindowView.swift:104-106](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MainWindow/MainWindowView.swift#L104) — `stateMachine.powerManager.update(keepAwake: settings.keepAwake)`

### View 直接修改状态机

❌ **存在**：

* [PopoverView.swift:84](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L84) — `stateMachine.resume()`

* [PopoverView.swift:95](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L95) — `stateMachine.triggerBreakNow()`

* [PopoverView.swift:107](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L107) — `stateMachine.pause()`

* [PopoverView.swift:117](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L117) — `stateMachine.triggerBreakNow()`

### 多处重复 UI 状态

❌ **存在**：

* `PopoverView.keepAwake` (`@State`) 与 `SettingsStore.shared.keepAwake` 不同步

* `OverlayView` 和 `PopoverView` 各自独立计算并显示剩余时间

* `MenuBarController.updateStatusTitle()` 和 `PopoverView.remainingText` 各自独立计算时间

***

# 六、电源管理审计

## 是否使用 ProcessInfo.beginActivity

✅ 是。[PowerManager.swift:8-10](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Power/PowerManager.swift#L8) — `ProcessInfo.processInfo.beginActivity(options:reason:)`

## 是否在关闭时调用 endActivity

✅ 是。[PowerManager.swift:15-18](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Power/PowerManager.swift#L15) — `disableKeepAwake()` 调用 `endActivity`
✅ [AppDelegate.swift:26](file:///Users/lian/Xcode/Xiuxi/Xiuxi/App/AppDelegate.swift#L26) — `applicationWillTerminate` 调用 `disableKeepAwake()`

## 是否存在泄漏（未结束 activity）

⚠️ **存在风险**：

* `enableKeepAwake()` 有 `guard activityToken == nil` 防止重复创建

* `disableKeepAwake()` 有 `guard let token` 防止空释放

* 但如果 `enableKeepAwake()` 被调用两次（中间没有 disable），第二次会被 guard 拦截，不会创建新的 activity。这是正确的。

* **风险**：`StateMachine.transition()` 中，每次进入 `.focusing` 或 `.resting` 都调用 `powerManager.update(keepAwake:)`，如果 `keepAwake` 为 true，会调用 `enableKeepAwake()`。由于 guard 保护，不会重复创建。但如果在 paused 状态下 `disableKeepAwake()` 被调用，然后 resume 后 `enableKeepAwake()` 被调用，token 会被正确管理。**整体正确，无泄漏。**

***

# 七、声音系统审计

## 是否只在状态切换时播放

✅ 是。`playBreakEndSound()` 只在 `checkAutoTransition()` 中 resting → focusing 转换时调用。

## 是否可能重复播放

✅ 不会。`hasPlayed` 标记防止重复播放，`resetPlaybackFlag()` 在每次 `transition()` 到 focusing 或 resting 时重置。

## 是否可控制开关

✅ 是。`guard SettingsStore.shared.soundEnabled` 检查开关。

***

# 八、持久化审计

## 是否使用 UserDefaults

✅ 是。[SettingsStore.swift:7](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Persistence/SettingsStore.swift#L7) — `UserDefaults.standard`

## 是否统一入口

⚠️ **部分统一**。`SettingsStore` 是统一入口，但：

* [SoundManager.swift:7](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Sound/SoundManager.swift#L7) — 直接访问 `SettingsStore.shared.soundEnabled`

* [TimerEngine.swift:20-22](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Timer/TimerEngine.swift#L20) — 直接访问 `SettingsStore.shared.focusDuration` 和 `.breakDuration`

* [PopoverView.swift:35](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L35) — 直接写入 `SettingsStore.shared.keepAwake`

## 是否存在多处写入

❌ **存在**：

* [PopoverView.swift:35](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L35) — `SettingsStore.shared.keepAwake = keepAwake`

* [MainWindowView.swift:56-68](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MainWindow/MainWindowView.swift#L56) — `$settings.focusDuration` 通过 `@Bindable` 双向绑定

* [MainWindowView.swift:80-97](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MainWindow/MainWindowView.swift#L80) — `$settings.breakDuration` 通过 `@Bindable` 双向绑定

* [MainWindowView.swift:103](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MainWindow/MainWindowView.swift#L103) — `$settings.keepAwake` 通过 `@Bindable` 双向绑定

* [MainWindowView.swift:108](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MainWindow/MainWindowView.swift#L108) — `$settings.soundEnabled` 通过 `@Bindable` 双向绑定

***

# 九、日志系统审计

## 是否记录状态切换

✅ 是。[StateMachine.swift:25](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L25) — `Logger.stateTransition(from, to)`

## 是否记录用户操作

✅ 是。[StateMachine.swift:47](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L47) — `Logger.userAction("pause")` 等

## 是否记录 overlay show/hide

✅ 是。[OverlayManager.swift:36](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Overlay/OverlayManager.swift#L36) — `Logger.uiEvent("Overlay shown...")`
✅ [OverlayManager.swift:43](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Overlay/OverlayManager.swift#L43) — `Logger.uiEvent("Overlay hidden")`

## 是否记录系统事件

✅ 是。[StateMachine.swift:94](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L94) — `Logger.systemEvent("sleep")`
✅ [StateMachine.swift:100](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L100) — `Logger.systemEvent("wake")`

## 是否缺少关键日志

⚠️ **缺少**：

* Timer 过期检测没有日志（`checkAutoTransition()` 中 `isExpired` 为 true 时没有日志）

* Overlay window 创建/销毁没有日志

* Popover 显示/隐藏有日志但不够详细

* Settings 变更没有日志

## 是否日志分散无统一入口

✅ 否。所有日志都通过 `Logger` 统一入口。

***

# 十、潜在问题扫描

## 10.1 逻辑 Bug 风险点

### BUG-1: windowWillClose 双重触发

* **文件**: [AppDelegate.swift:85-93](file:///Users/lian/Xcode/Xiuxi/Xiuxi/App/AppDelegate.swift#L85) + [AppDelegate.swift:102-106](file:///Users/lian/Xcode/Xiuxi/Xiuxi/App/AppDelegate.swift#L102)

* **问题**: `NSWindow.willCloseNotification` 回调和 `windowWillClose` delegate 方法都会执行相同的逻辑（`setActivationPolicy(.accessory)` + `mainWindow = nil`），导致双重执行

* **影响**: activationPolicy 被重复设置（虽然结果相同），mainWindow 被重复设 nil。功能上无害，但逻辑冗余且可能导致调试困惑

* **修复建议**: 移除 `NotificationCenter` 的 `willCloseNotification` 监听，仅保留 `windowWillClose` delegate 方法

### BUG-2: OverlayManager 强制解包 stateMachine

* **文件**: [OverlayManager.swift:18](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Overlay/OverlayManager.swift#L18)

* **问题**: `stateMachine!` 强制解包，如果 `setStateMachine()` 未被调用或 stateMachine 被释放，会崩溃

* **影响**: 潜在 crash

* **修复建议**: 使用 `guard let stateMachine` 或 `weak var stateMachine` + 可选绑定

### BUG-3: OverlayView onSkip + onHide 导致 orderOut 双重调用

* **文件**: [OverlayView.swift:33-41](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Overlay/OverlayView.swift#L33) + [StateMachine.swift:31](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L31)

* **问题**: 点击"跳过休息"时，先动画隐藏，0.3s 后调用 `onSkip()`（→ `skipBreak()` → `transition(to: .focusing)` → `overlayManager.hide()` → `orderOut`）和 `onHide()`（→ `orderOut`），导致 `orderOut` 被调用两次

* **影响**: 功能上无害（重复 orderOut 不报错），但逻辑混乱

* **修复建议**: 移除 `onHide` 回调，仅依赖 `transition()` 中的 `overlayManager.hide()`

### BUG-4: PopoverView keepAwake 状态不同步

* **文件**: [PopoverView.swift:7](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L7)

* **问题**: `@State private var keepAwake` 初始化后独立于 `SettingsStore`，如果 MainWindowView 修改了 `keepAwake`，PopoverView 不会更新

* **影响**: UI 状态不一致

* **修复建议**: 直接使用 `SettingsStore.shared.keepAwake` 或通过 `@Observable` 绑定

### BUG-5: triggerBreakNow 在 paused(resting) 状态下允许触发

* **文件**: [StateMachine.swift:66](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L66)

* **问题**: `guard currentState.isFocusing || currentState.isPaused` 允许 paused 状态触发休息，但如果 paused 之前是 resting，触发新休息可能不符合预期

* **影响**: 用户在休息暂停时点"休息"会重新开始休息计时

* **修复建议**: 检查 paused 的 previousState 是否为 focusing

### BUG-6: 环形进度条方向不一致

* **文件**: [PopoverView.swift:23-28](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L23) vs [MenuBarController.swift:127](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MenuBar/MenuBarController.swift#L127)

* **问题**: PopoverView 中 `ringProgress = remaining / total`（从满到空递减），MenuBarController 中 `progress = 1.0 - remaining / total`（从空到满递增）。两者视觉方向相反

* **影响**: 用户体验不一致——Popover 环形逐渐消失，MenuBar 环形逐渐填满

* **修复建议**: 统一进度方向

## 10.2 架构问题（高优先级）

### ARCH-1: StateMachine 是 God Object

* **文件**: [StateMachine.swift](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift)

* **问题**: StateMachine 持有 TimerEngine、OverlayManager、SoundManager、PowerManager、SettingsStore 五个子系统引用，既是状态容器又是业务协调器

* **影响**: 难以测试、难以扩展、修改一个子系统可能影响其他

* **修复建议**: 拆分为独立的服务，通过协议/事件机制解耦

### ARCH-2: Timer 驱动逻辑在 UI 层

* **文件**: [MenuBarController.swift:70-83](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MenuBar/MenuBarController.swift#L70)

* **问题**: `checkAutoTransition()` 由 MenuBarController 的 Timer 驱动，状态转换逻辑依赖于 UI 层

* **影响**: 如果 Timer 停止，状态不会转换；UI 层和逻辑层耦合

* **修复建议**: 将 Timer 移入 StateMachine 或独立的 TimerService

### ARCH-3: View 直接访问子系统

* **文件**: [PopoverView.swift](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift), [MainWindowView.swift](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MainWindow/MainWindowView.swift)

* **问题**: View 直接调用 `stateMachine.powerManager.update()`、`stateMachine.timerEngine.remainingTime()` 等

* **影响**: 破坏封装，View 层与底层实现耦合

* **修复建议**: 引入 ViewModel 层，View 只与 ViewModel 交互

### ARCH-4: 手动依赖注入

* **文件**: [AppDelegate.swift](file:///Users/lian/Xcode/Xiuxi/Xiuxi/App/AppDelegate.swift)

* **问题**: `setStateMachine()` 手动注入，容易遗漏

* **影响**: 如果忘记调用 `setStateMachine()`，运行时 crash（如 BUG-2）

* **修复建议**: 使用构造器注入或依赖注入框架

## 10.3 可维护性问题

### MAINT-1: MenuBarView\.swift 未使用

* **文件**: [MenuBarView.swift](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MenuBar/MenuBarView.swift)

* **问题**: 文件存在但从未被引用

* **影响**: 死代码，增加维护负担

* **修复建议**: 删除或整合

### MAINT-2: 硬编码 UI 字符串

* **文件**: 多处

* **问题**: "Xiuxi 设置"、"跳过休息"、"休息时间"等字符串硬编码

* **影响**: 无法国际化

* **修复建议**: 使用 Localizable.strings

### MAINT-3: 魔法数字

* **文件**: 多处

* **问题**: 窗口尺寸 (500x400, 280x420)、字体大小、动画时长等硬编码

* **影响**: 修改困难，容易遗漏

* **修复建议**: 提取为常量

### MAINT-4: debugTab 在生产代码中

* **文件**: [MainWindowView.swift:128-159](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MainWindow/MainWindowView.swift#L128)

* **问题**: 调试信息标签页在生产构建中可见

* **影响**: 暴露内部状态信息

* **修复建议**: 使用 `#if DEBUG` 条件编译

### MAINT-5: displayTab 是空占位

* **文件**: [MainWindowView.swift:118-126](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MainWindow/MainWindowView.swift#L118)

* **问题**: "显示设置"标签页只有"即将推出…"

* **影响**: 用户体验差

* **修复建议**: 实现功能或移除标签页

## 10.4 扩展困难点

### EXT-1: 添加新状态困难

* **文件**: [AppState.swift](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/AppState.swift)

* **问题**: 添加新状态需要修改 AppState 枚举 + StateMachine 的所有 switch 语句 + 所有 View 的状态判断

* **影响**: 扩展成本高

* **修复建议**: 考虑状态模式或更灵活的状态管理

### EXT-2: 添加新设置项困难

* **文件**: [SettingsStore.swift](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Persistence/SettingsStore.swift)

* **问题**: 每个设置项需要手动添加 Key + 属性 + didSet + init 读取，且多处直接访问 `SettingsStore.shared`

* **影响**: 容易遗漏同步

* **修复建议**: 使用 Property Wrapper 简化

### EXT-3: 添加新 UI 触发点困难

* **问题**: 当前只有 PopoverView 和 OverlayView 可以触发状态变更。添加新入口（如快捷键、通知）需要在多处添加代码

* **影响**: 横切关注点分散

* **修复建议**: 统一命令模式

***

# 十一、重构建议（按优先级排序）

## P0（必须立即修复）

### P0-1: 将 Timer 驱动逻辑从 UI 层移到核心层

* **位置**: [MenuBarController.swift:70-83](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MenuBar/MenuBarController.swift#L70)

* **问题**: `checkAutoTransition()` 由 UI Timer 驱动，如果 Timer 停止则状态永远不过期

* **方案**: 在 StateMachine 中创建独立的 Timer，MenuBarController 仅负责 UI 刷新

### P0-2: 修复 OverlayManager 强制解包

* **位置**: [OverlayManager.swift:18](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Overlay/OverlayManager.swift#L18)

* **问题**: `stateMachine!` 可能崩溃

* **方案**: 改为 `guard let stateMachine` 或构造器注入

### P0-3: 修复 windowWillClose 双重触发

* **位置**: [AppDelegate.swift:85-93](file:///Users/lian/Xcode/Xiuxi/Xiuxi/App/AppDelegate.swift#L85) + [AppDelegate.swift:102-106](file:///Users/lian/Xcode/Xiuxi/Xiuxi/App/AppDelegate.swift#L102)

* **问题**: 通知回调和 delegate 方法重复执行

* **方案**: 移除通知监听，仅保留 delegate 方法

## P1（强烈建议）

### P1-1: 拆分 StateMachine God Object

* **位置**: [StateMachine.swift](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift)

* **问题**: 持有5个子系统引用，职责过重

* **方案**: StateMachine 仅管理状态转换，子系统通过协议/事件机制交互

### P1-2: 引入 ViewModel 层

* **位置**: [PopoverView.swift](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift), [MainWindowView.swift](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MainWindow/MainWindowView.swift)

* **问题**: View 直接操作业务逻辑

* **方案**: 创建 PopoverViewModel、MainWindowViewModel 封装业务逻辑

### P1-3: 修复 PopoverView keepAwake 状态不同步

* **位置**: [PopoverView.swift:7](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L7)

* **问题**: `@State` 与 `SettingsStore` 不同步

* **方案**: 直接绑定 `SettingsStore.shared`

### P1-4: 修复环形进度条方向不一致

* **位置**: [PopoverView.swift:23-28](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L23) vs [MenuBarController.swift:127](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MenuBar/MenuBarController.swift#L127)

* **问题**: Popover 递减 vs MenuBar 递增

* **方案**: 统一为同方向

### P1-5: 修复 triggerBreakNow 在 paused(resting) 状态的行为

* **位置**: [StateMachine.swift:66](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L66)

* **问题**: paused(resting) 时允许触发新休息

* **方案**: 检查 previousState 是否为 focusing

### P1-6: 移除 OverlayView onHide 回调

* **位置**: [OverlayView.swift:33-41](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Overlay/OverlayView.swift#L33)

* **问题**: onSkip 已触发 overlayManager.hide()，onHide 导致双重 orderOut

* **方案**: 移除 onHide，仅依赖 transition() 中的 hide()

## P2（优化项）

### P2-1: 删除未使用的 MenuBarView\.swift

* **位置**: [MenuBarView.swift](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MenuBar/MenuBarView.swift)

### P2-2: 提取魔法数字为常量

* **位置**: 多处

### P2-3: debugTab 使用 #if DEBUG

* **位置**: [MainWindowView.swift:128-159](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MainWindow/MainWindowView.swift#L128)

### P2-4: 实现或移除 displayTab

* **位置**: [MainWindowView.swift:118-126](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MainWindow/MainWindowView.swift#L118)

### P2-5: 添加单元测试

* **位置**: 无测试文件

* **方案**: 为 StateMachine、TimerEngine、PowerManager 添加测试

### P2-6: 使用 Property Wrapper 简化 SettingsStore

* **位置**: [SettingsStore.swift](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Persistence/SettingsStore.swift)

### P2-7: 添加缺失的日志

* **位置**: Timer 过期检测、Overlay window 创建/销毁、Settings 变更

***

# 十二、最终输出总结

## 1. 当前项目健康度评分：68/100

**评分依据**：

* ✅ 核心状态机逻辑基本正确（+25）

* ✅ 时间系统使用 Date+endTime 模式（+15）

* ✅ Overlay 多屏支持完善（+10）

* ✅ 日志系统统一（+5）

* ✅ 电源管理正确（+5）

* ✅ 声音防重复机制（+3）

* ❌ Timer 驱动在 UI 层（-10）

* ❌ StateMachine God Object（-8）

* ❌ View 直接操作业务逻辑（-7）

* ❌ 强制解包风险（-5）

* ❌ 状态不同步（-5）

* ❌ 双重触发 bug（-3）

* ❌ 进度方向不一致（-3）

* ❌ 无测试（-4）

## 2. 是否适合继续扩展：有条件地适合

**原因**：

* 核心状态机逻辑正确，扩展新状态是可行的（虽然成本较高）

* 当前架构的 God Object 和 UI-逻辑耦合问题会在扩展过程中加剧

* **建议**：先完成 P0 和 P1 重构后再扩展新功能

## 3. 是否存在"必须重构"的模块

**是**，以下模块必须重构：

1. **MenuBarController** — Timer 驱动逻辑必须移出 UI 层（P0-1）
2. **StateMachine** — 必须拆分 God Object（P1-1）
3. **PopoverView / MainWindowView** — 必须引入 ViewModel（P1-2）

