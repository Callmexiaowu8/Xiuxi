# Xiuxi macOS 项目全量工程审计报告

**审计模型**: Kimi K2.6  
**审计日期**: 2026-05-04  
**项目路径**: `/Users/lian/Xcode/Xiuxi`  
**代码版本**: 基于当前磁盘最新状态（17 个 Swift 源文件）

---

## 一、项目结构分析

### 1.1 完整目录树（文件级）

```
Xiuxi/
├── App/
│   ├── AppDelegate.swift          (107 行)
│   └── FocusApp.swift             (12 行)
├── Core/
│   ├── StateMachine/
│   │   ├── AppState.swift         (35 行)
│   │   └── StateMachine.swift     (103 行)
│   ├── Timer/
│   │   └── TimerEngine.swift      (27 行)
│   ├── Overlay/
│   │   ├── OverlayManager.swift   (68 行)
│   │   └── OverlayWindow.swift    (26 行)
│   ├── Persistence/
│   │   └── SettingsStore.swift    (54 行)
│   ├── Power/
│   │   └── PowerManager.swift     (29 行)
│   └── Sound/
│       └── SoundManager.swift     (18 行)
├── UI/
│   ├── MenuBar/
│   │   ├── MenuBarController.swift (142 行)
│   │   └── MenuBarView.swift      (17 行)
│   ├── Popover/
│   │   ├── PopoverView.swift      (139 行)
│   │   └── CountdownRingView.swift (146 行)
│   ├── MainWindow/
│   │   └── MainWindowView.swift   (160 行)
│   └── Overlay/
│       └── OverlayView.swift      (66 行)
└── Utils/
    └── Logger.swift               (25 行)

其他文件:
├── Xiuxi.xcodeproj/
├── Assets.xcassets/
├── AppIcon.icns
├── Info.plist
└── CHANGELOG.md
```

### 1.2 核心模块识别

| 模块 | 文件 | 职责 | 职责是否清晰 |
|------|------|------|-------------|
| **状态机** | `AppState.swift`, `StateMachine.swift` | 定义所有可能状态，管理状态转换规则 | ✅ 清晰 |
| **Timer** | `TimerEngine.swift` | 计算剩余时间、判断是否过期、获取总时长 | ✅ 清晰 |
| **Overlay** | `OverlayManager.swift`, `OverlayWindow.swift` | 多屏窗口管理、显示/隐藏、屏幕变化处理 | ⚠️ 有隐患 |
| **UI - MenuBar** | `MenuBarController.swift`, `MenuBarView.swift` | 状态栏图标、Popover 管理、定时刷新 | ⚠️ 职责过重 |
| **UI - Popover** | `PopoverView.swift`, `CountdownRingView.swift` | Popover 内容、倒计时环绘制 | ✅ 清晰 |
| **UI - MainWindow** | `MainWindowView.swift` | 设置窗口、调试信息 | ⚠️ 混合业务逻辑 |
| **UI - Overlay** | `OverlayView.swift` | 全屏遮罩内容 | ✅ 清晰 |
| **持久化** | `SettingsStore.swift` | UserDefaults 读写、设置默认值 | ✅ 清晰 |
| **电源** | `PowerManager.swift` | 阻止系统睡眠/熄屏 | ✅ 清晰 |
| **声音** | `SoundManager.swift` | 播放休息结束提示音 | ✅ 清晰 |
| **日志** | `Logger.swift` | 统一日志输出（os.Logger） | ✅ 清晰 |

### 1.3 职责混乱点

1. **`MenuBarController.swift` 职责过重**：同时管理 NSStatusItem、NSPopover、全局鼠标事件监听、每秒定时器、状态栏图标绘制（`drawRingImage` 142 行代码中占了 30 行绘图逻辑）。绘图逻辑应抽离到独立组件。

2. **`MainWindowView.swift` 混合业务逻辑**：View 中直接调用 `stateMachine.powerManager.update(keepAwake:)`（L105），直接修改 `SettingsStore.shared.keepAwake`，并包含 TextField 输入校验逻辑。这违反了 View 只负责展示的原则。

3. **`PopoverView.swift` 直接修改状态机**：View 内直接调用 `stateMachine.pause()`、`stateMachine.resume()`、`stateMachine.triggerBreakNow()`（L84, 95, 107, 118），直接修改 `SettingsStore.shared.keepAwake`（L35），直接调用 `stateMachine.powerManager.update()`（L36）。

4. **`MenuBarView.swift` 完全未使用**：虽然存在，但 `MenuBarController` 直接操作 `statusItem.button` 的 `title` 和 `image`，从未实例化 `MenuBarView`。这是一个**死代码文件**。

### 1.4 架构类型判断

**判断结果：混乱结构（MVVM 意图 + MVC 实践 + 直接状态修改）**

**原因**：
- 项目有 MVVM 的意图：`@Observable class StateMachine`、`@Observable class SettingsStore`，SwiftUI View 通过 `@Bindable` 绑定。
- 但实际是 MVC/直接操作混合：View 直接持有 `StateMachine` 引用并调用其方法（如 `PopoverView` 直接调用 `stateMachine.pause()`），这不是 MVVM 的绑定模式，而是直接命令模式。
- 没有 ViewModel 层：UI 状态计算（如 `remainingText`、`subtitleText`、`ringProgress`）全部写在 View 内部（`PopoverView` L8-28），而非由 ViewModel 提供。
- 没有统一的事件/命令层：View 直接修改 Model（SettingsStore）和直接调用业务方法（StateMachine 方法）。

**结论**：当前架构是"有 MVVM 工具但无 MVVM 实践"的混合结构，更接近于**直接引用模式**（View 直接引用 Controller/Manager）。

---

## 二、状态机与核心逻辑审计

### 2.1 状态管理方式

- **状态定义**：使用 `indirect enum AppState`（`AppState.swift` L3），包含 `.focusing(endTime:)`、`.resting(endTime:)`、`.paused(previousState:remaining:)`。
- **状态容器**：`@Observable class StateMachine`（`StateMachine.swift` L4），`currentState` 为 `private(set) var`。
- **修改入口**：理论上只有 `transition(to:)` 方法可以修改状态（L23）。

**问题**：`currentState` 是 `private(set)`，但 `StateMachine` 是 `@Observable`，SwiftUI 会监听其变化。然而 `transition(to:)` 内部没有验证状态转换的合法性（如是否允许从 `resting` 直接到 `focusing` 而不经过 `checkAutoTransition` 或 `skipBreak`）。

### 2.2 状态流正确性分析

| 转换路径 | 触发方法 | 是否正确 | 分析 |
|---------|---------|---------|------|
| `focusing → resting` | `checkAutoTransition()`（时间到） | ✅ | L82-83，正确 |
| `focusing → resting` | `triggerBreakNow()` | ✅ | L68，正确 |
| `resting → focusing` | `checkAutoTransition()`（时间到） | ⚠️ | L85-86，先播放声音再转换，顺序正确但声音在转换前 |
| `resting → focusing` | `skipBreak()` | ✅ | L74，正确 |
| `focusing → paused` | `pause()` | ✅ | L44-48，正确 |
| `resting → paused` | `pause()` | ✅ | L44-48，`handleSleep()` 也会触发 |
| `paused → focusing` | `resume()` | ✅ | L51-63，正确恢复 |
| `paused → resting` | `resume()` | ✅ | L58-59，正确恢复 |
| `paused → resting` | `triggerBreakNow()` | ✅ | L66 允许 `isPaused`，转换到 resting |

**关键风险点**：

1. **`resume()` 中 `previousState` 为 `.paused` 的兜底逻辑**（`StateMachine.swift` L60-61）：
   ```swift
   case .paused:
       transition(to: .focusing(endTime: Date.now + settings.focusDuration))
   ```
   这意味着如果由于某种 bug `previousState` 本身也是 `.paused`，会默认回到 focusing。这是一个**防御性代码但掩盖了潜在的状态嵌套问题**。

2. **`checkAutoTransition()` 在 `resting → focusing` 时先播放声音再转换**（L85-86）：
   ```swift
   case .resting:
       soundManager.playBreakEndSound()
       transition(to: .focusing(endTime: Date.now + settings.focusDuration))
   ```
   如果 `playBreakEndSound()` 抛出异常或阻塞（虽然 `NSSound.play()` 是异步的），状态转换会延迟。但当前实现下风险较低。

### 2.3 风险检查

**❌ 多处 if 判断状态而非状态驱动**：
- `PopoverView.swift` L82: `if stateMachine.currentState.isPaused`
- `PopoverView.swift` L104, L127: `.disabled(!stateMachine.currentState.isFocusing && !stateMachine.currentState.isPaused)`
- `OverlayManager.swift` L57: `if stateMachine?.currentState.isResting == true`
- `MainWindowView.swift` L11-17: `switch stateMachine.currentState` 多处

这些虽然功能正确，但说明 UI 层对状态机的依赖是**命令式查询**而非**响应式驱动**。

**⚠️ 状态与 UI 不同步风险**：
- `MenuBarController` 使用自己的 `Timer`（L78）每秒调用 `updateStatusTitle()` 和 `checkAutoTransition()`。
- `PopoverView` 使用 `TimelineView(.periodic(from: .now, by: 1))`（L74）驱动刷新。
- `OverlayView` 也使用 `TimelineView`（L24）驱动刷新。
- `MainWindowView` 的 debugTab 也使用 `TimelineView`（L129）。

**问题**：`MenuBarController` 的 Timer 和 `PopoverView` 的 `TimelineView` 是**独立的时间源**。虽然都基于系统时间计算剩余时间，但刷新时机不同步。`MenuBarController` 在 L77-78 同时调用 `updateStatusTitle()` 和 `checkAutoTransition()`，这意味着状态转换可能由 MenuBar 的 Timer 触发，而 Popover 的 TimelineView 只是被动显示。这会导致**Popover 和 MenuBar 的显示更新存在最多 1 秒的视觉差异**。

---

## 三、时间系统审计

### 3.1 时间实现方式

**使用 `Date + endTime` 模式**（非 Timer 计数）。

- `AppState.focusing(endTime: Date)` 和 `.resting(endTime: Date)` 存储目标结束时间点。
- `TimerEngine.remainingTime(for:)`（`TimerEngine.swift` L4-11）计算 `endTime.timeIntervalSinceNow`。

```swift
func remainingTime(for state: AppState) -> TimeInterval {
    switch state {
    case .focusing(let endTime), .resting(let endTime):
        return max(0, endTime.timeIntervalSinceNow)
    case .paused(_, let remaining):
        return max(0, remaining)
    }
}
```

### 3.2 精度与稳定性分析

**✅ 优点**：
- `Date + endTime` 模式天然免疫 sleep/wake 导致的时间漂移，因为恢复后计算的是绝对时间差。
- `max(0, ...)` 防止负数剩余时间。

**❌ 风险点**：

1. **`pause()` 时间截取精度**（`StateMachine.swift` L46）：
   ```swift
   let remaining = timerEngine.remainingTime(for: currentState)
   ```
   这里截取的是调用时刻的剩余时间。如果用户在 23:59:59.999 暂停，剩余时间会被截取为约 0.001 秒。恢复后 `newEndTime = Date.now + remaining`（L54），这会导致恢复后的结束时间几乎立即到期。这是**正确行为**，没有问题。

2. **`resume()` 中 `Date.now + remaining` 的精度**（L54）：
   使用 `Date.now`（即 `Date()`）作为基准，精度取决于系统时钟。在正常情况下没有问题。

3. **潜在"时间错乱"代码位置**：

   **位置 A**：`StateMachine.swift` L14，`init()` 中：
   ```swift
   let endTime = Date.now + settings.focusDuration
   self.currentState = .focusing(endTime: endTime)
   ```
   应用启动时立即进入 focusing。如果 `settings.focusDuration` 被外部修改（如通过 MainWindowView 的 Slider），**当前正在进行的 focusing 的 endTime 不会随之更新**。这意味着用户调整专注时长只影响**下一轮**，当前轮次不受影响。这是设计选择，但需要明确文档说明。

   **位置 B**：`StateMachine.swift` L68，`triggerBreakNow()`：
   ```swift
   transition(to: .resting(endTime: Date.now + settings.breakDuration))
   ```
   从 focusing 触发休息时，使用当前的 `settings.breakDuration`。如果用户在 focusing 期间修改了休息时长，这里会使用最新值。这是**正确且合理**的。

   **位置 C**：`MenuBarController.swift` L72-73 的 Timer 对齐逻辑：
   ```swift
   let fractionalSeconds = now.timeIntervalSince1970.truncatingRemainder(dividingBy: 1.0)
   let delay = 1.0 - fractionalSeconds
   ```
   这个对齐逻辑是为了让 Timer 在每秒整点触发。但 `truncatingRemainder(dividingBy: 1.0)` 在 `now` 非常接近整秒时（如 0.9999），`delay` 会接近 0。如果系统调度延迟，`DispatchQueue.main.asyncAfter` 可能在下一秒才执行，导致**第一次更新延迟约 1 秒**。这不是严重问题，但会导致启动后状态栏时间有短暂延迟。

   **位置 D**：`TimerEngine.isExpired()`（`TimerEngine.swift` L13-15）：
   ```swift
   func isExpired(for state: AppState) -> Bool {
       remainingTime(for: state) <= 0
   }
   ```
   由于 `remainingTime` 使用 `max(0, ...)`，`isExpired` 实际上判断的是 `max(0, endTime.timeIntervalSinceNow) <= 0`，即 `endTime.timeIntervalSinceNow <= 0`。这是正确的。

**结论**：时间系统整体**设计正确**，`Date + endTime` 模式适合 sleep/wake 场景。没有发现会导致"时间错乱"的严重代码缺陷。

---

## 四、Overlay 系统审计

### 4.1 Window 管理

**实现**：每屏一个 `OverlayWindow`，使用字典 `windows: [String: OverlayWindow]` 管理（`OverlayManager.swift` L5）。

**show() 逻辑**（L12-35）：
```swift
func show() {
    let screens = NSScreen.screens
    for screen in screens {
        let screenId = screenIdentifier(screen)
        let overlayView = OverlayView(...)
        if let existingWindow = windows[screenId] {
            existingWindow.contentView = NSHostingView(rootView: overlayView)
            existingWindow.makeKeyAndOrderFront(nil)
        } else {
            let window = OverlayWindow(screen: screen, overlayView: overlayView)
            windows[screenId] = window
            window.makeKeyAndOrderFront(nil)
        }
    }
}
```

### 4.2 层级与行为

**`OverlayWindow.swift` 配置**（L13-20）：
```swift
self.level = .screenSaver          // 高于普通窗口，低于屏保
self.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
self.isOpaque = false
self.hasShadow = false
self.backgroundColor = .clear
self.ignoresMouseEvents = false     // 阻断点击 ✅
self.isReleasedWhenClosed = false
self.hidesOnDeactivate = false
```

**分析**：
- `level = .screenSaver`：正确，确保 overlay 在最上层。
- `collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]`：正确，确保跨 Space 和全屏辅助。
- `ignoresMouseEvents = false`：正确，阻断用户点击底层应用。
- `isReleasedWhenClosed = false`：配合 `OverlayManager` 的字典管理，避免 window 被释放。

### 4.3 生命周期与泄漏风险

**❌ 风险 1：Window 残留/未释放**：
`OverlayManager.hide()`（L39-44）只调用 `window.orderOut(nil)`，**从不关闭或释放 window**：
```swift
func hide() {
    for (_, window) in windows {
        window.orderOut(nil)   // 只是隐藏，不 close
    }
}
```

当用户多次进入 resting 状态时，`show()` 会复用已有的 window（L27-29），这很好。但如果屏幕配置发生变化（如拔掉外接显示器），`handleScreenChange()`（L46-60）会 `window.close()` 并移除字典条目。然而**正常的 hide/show 循环中，window 永远不会被 close**，只是 `orderOut`/`makeKeyAndOrderFront` 切换。

这意味着如果应用运行很长时间，window 对象会一直驻留内存。虽然数量等于屏幕数（通常 1-3 个），内存占用不大，但这是一个**生命周期管理不完整**的问题。

**❌ 风险 2：`stateMachine!` 强制解包**（`OverlayManager.swift` L17）：
```swift
let overlayView = OverlayView(
    stateMachine: stateMachine!,
    ...
)
```
虽然 `setStateMachine()` 在 `AppDelegate.applicationDidFinishLaunching`（L12-13）中被调用，但如果 `show()` 在 `setStateMachine()` 之前被调用（理论上不可能，但代码层面有风险），会崩溃。

**❌ 风险 3：`onHide` 闭包直接操作字典**（L22-23）：
```swift
onHide: { [weak self] in
    self?.windows[screenId]?.orderOut(nil)
}
```
`OverlayView` 的跳过按钮在动画结束后调用 `onHide()`，这会直接对特定 screenId 的 window 调用 `orderOut`。但 `OverlayManager.hide()` 已经会隐藏所有 window。这会导致**跳过休息后，Overlay 先由 `onHide` 隐藏，然后 `transition(to: .focusing)` 调用 `overlayManager.hide()` 再次隐藏**。虽然 `orderOut` 多次调用无害，但逻辑上存在重复。

**更深层问题**：`OverlayView` 的跳过按钮动画逻辑（`OverlayView.swift` L33-40）：
```swift
Button(action: {
    withAnimation(.easeInOut(duration: 0.3)) {
        isVisible = false
    }
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
        onSkip()
        onHide()
    }
}) { ... }
```
这里先调用 `onSkip()`（会触发 `stateMachine.skipBreak()` → `transition(to: .focusing)` → `overlayManager.hide()`），然后调用 `onHide()`（再次 `orderOut`）。顺序是 `onSkip` 先执行，状态机转换到 focusing，`OverlayManager.hide()` 被调用。然后 `onHide()` 执行。由于 `onHide` 闭包捕获了 `[weak self]` 和 `screenId`，如果在这 0.3 秒内屏幕配置发生变化（`handleScreenChange()` 移除了该 window），`self?.windows[screenId]` 会是 nil，不会崩溃。但如果 window 已被 `handleScreenChange` close 掉，`orderOut(nil)` 对已 close 的 window 调用是安全的。

**结论**：Overlay 系统功能正确，但存在 window 生命周期管理不完整（只 hide 不 close）、强制解包风险、以及 `onHide` 与 `OverlayManager.hide()` 的重复调用问题。

---

## 五、UI 架构审计

### 5.1 MenuBar

**`MenuBarController.swift` 分析**：

- **NSStatusItem**：使用 `statusItem(withLength: 80)`（L16），固定宽度。
- **等宽字体**：`button.font = NSFont.monospacedSystemFont(ofSize: 14, weight: .regular)`（L19），防止宽度抖动 ✅。
- **图标绘制**：使用 `drawRingImage(progress:isDarkMode:)`（L85-114）手动绘制 NSImage，18x18 像素，包含轨道环和进度环。

**❌ 问题 1：宽度硬编码为 80**：
```swift
statusItem = NSStatusBar.system.statusItem(withLength: 80)
```
如果未来时间格式变为 "HH:MM:SS"（6 字符 + 图标），80 像素可能不够。当前 "MM:SS" 是 5 字符 + 18px 图标 + 间距，80 像素刚好。但这是一个**魔法数字**。

**❌ 问题 2：`MenuBarView.swift` 完全未使用**：
该文件定义了 `MenuBarView`（L3-16），但 `MenuBarController` 从未实例化它。`MenuBarController` 直接操作 `statusItem.button` 的 `image` 和 `title`。`MenuBarView` 是**死代码**，应删除。

### 5.2 Popover

**配置分析**：
- `popover.behavior = .transient`（L25）：正确，点击外部自动关闭 ✅。
- **外部点击关闭**：除了 `.transient` 行为外，还额外添加了 `globalMonitor`（L50-68）监听全局鼠标事件，手动关闭 Popover。这是**双重机制**。

**❌ 问题：`globalMonitor` 与 `.transient 行为冲突**：
`.transient` 已经会在应用外部点击时关闭 Popover。额外的 `globalMonitor` 是为了处理什么场景？代码注释（L52-59）显示它检查点击位置是否在 Popover 窗口外：
```swift
if let popoverWindow = popover.contentViewController?.view.window,
   !popoverWindow.frame.contains(NSEvent.mouseLocation) {
    popover.performClose(nil)
    ...
}
```

但 `.transient` 行为在 macOS 中**已经会**在点击外部时关闭 Popover。这个 `globalMonitor` 可能是为了解决某个历史 bug，但当前造成了**重复逻辑**。更糟的是，`globalMonitor` 只监听鼠标按下事件，如果用户通过键盘（如 Esc）或其他方式操作，它不会响应（不过 `.transient` 会）。

**❌ 问题：Popover 状态不同步**：
`PopoverView` 在 `TimelineView` 中读取 `stateMachine.currentState` 和 `timerEngine.remainingTime`。由于 `TimelineView` 是独立的时间源，如果 `MenuBarController` 的 Timer 触发了 `checkAutoTransition()` 导致状态变化，Popover 最多延迟 1 秒才刷新。这在实际中几乎不可感知，但架构上不完美。

### 5.3 主窗口

**单实例检查**：`AppDelegate.showMainWindow()`（L64-100）检查 `if let window = mainWindow`，如果是则 bring to front，否则创建新窗口 ✅。

**activationPolicy 切换**：
- 显示窗口时：`NSApp.setActivationPolicy(.regular)`（L66, L96）
- 关闭窗口时：`NSApp.setActivationPolicy(.accessory)`（L90, L103）

**❌ 严重问题：activationPolicy 切换重复且可能不一致**：

1. `showMainWindow()` 中，如果 `mainWindow` 已存在（L65-70），设置 `.regular` 并 `makeKeyAndOrderFront`。
2. 如果 `mainWindow` 不存在，创建窗口（L73-84），然后设置 `.regular`（L96）。
3. 窗口关闭时有两个处理路径：
   - `NSWindow.willCloseNotification` 的 Observer（L85-93）：设置 `.accessory`，`mainWindow = nil`。
   - `windowWillClose(_:)` delegate 方法（L102-106）：同样设置 `.accessory`，`mainWindow = nil`。

**这意味着当窗口关闭时，`activationPolicy` 会被设置两次，且 `mainWindow` 会被置 nil 两次**。虽然设置相同值不会导致问题，但这是**重复逻辑**。更关键的是，`willCloseNotification` 的 observer 是在每次 `showMainWindow()` 创建新窗口时添加的（L85-93），但**从未移除**。如果用户多次打开/关闭主窗口，会累积多个 observer，导致窗口关闭时触发多次 `.accessory` 设置和 `mainWindow = nil`。

**验证**：第一次 show → 添加 observer1。关闭 → observer1 触发。第二次 show → 添加 observer2。关闭 → observer1（已不对应新窗口，但还在）和 observer2 都可能触发。虽然 `object: window` 参数会过滤，但 observer1 的 `object` 是第一次的窗口（已释放），不会触发。observer2 会触发。所以实际上是**每创建一次窗口就泄漏一个 observer**，但这些 observer 由于 `object: window` 且 window 已释放，不会实际触发。这是**observer 泄漏**，不是行为 bug，但代码不整洁。

### 5.4 UI 反模式

**❌ 反模式 1：SwiftUI View 内直接写业务逻辑**：
- `PopoverView.swift` L34-36：Button 的 action 中直接 `keepAwake.toggle()`，然后 `SettingsStore.shared.keepAwake = keepAwake`，然后 `stateMachine.powerManager.update(keepAwake: keepAwake)`。
- `MainWindowView.swift` L103-105：`Toggle` 的 `onChange` 中直接 `stateMachine.powerManager.update(keepAwake: settings.keepAwake)`。

**❌ 反模式 2：View 直接修改状态机**：
- `PopoverView.swift` 中多处直接调用 `stateMachine.pause()`、`stateMachine.resume()`、`stateMachine.triggerBreakNow()`。
- `OverlayView.swift` L38：`onSkip()` 闭包中调用（间接通过 StateMachine）。

**❌ 反模式 3：多处重复 UI 状态计算**：
- 时间格式化逻辑（MM:SS）在以下位置重复：
  - `MenuBarController.updateStatusTitle()`（L120-122）
  - `PopoverView.remainingText`（L8-12）
  - `OverlayView` 的 `TimelineView` 中（L26-28）
  - `MainWindowView.formatRemaining()`（L31-34）

- 进度环计算逻辑重复：
  - `MenuBarController.updateStatusTitle()`（L127-128）
  - `PopoverView.ringProgress`（L23-28）

---

## 六、电源管理审计

### 6.1 ProcessInfo.beginActivity / endActivity 配对

**`PowerManager.swift` 实现**：

```swift
func enableKeepAwake() {
    guard activityToken == nil else { return }
    activityToken = ProcessInfo.processInfo.beginActivity(
        options: [.idleSystemSleepDisabled, .idleDisplaySleepDisabled],
        reason: "Focus Mode"
    )
}

func disableKeepAwake() {
    guard let token = activityToken else { return }
    ProcessInfo.processInfo.endActivity(token)
    activityToken = nil
}
```

**配对分析**：
- `enableKeepAwake()` 有 `guard activityToken == nil`，防止重复 begin ✅。
- `disableKeepAwake()` 有 `guard let token = activityToken`，防止重复 end ✅。
- `update(keepAwake:)` 根据布尔值调用 enable/disable ✅。

### 6.2 关闭时是否调用 endActivity

**`AppDelegate.applicationWillTerminate`**（L25-28）：
```swift
func applicationWillTerminate(_ notification: Notification) {
    stateMachine.powerManager.disableKeepAwake()
    menuBarController.deactivate()
}
```

✅ 正确调用了 `disableKeepAwake()`。

### 6.3 是否存在 activity 泄漏

**❌ 潜在泄漏场景**：

1. **`StateMachine.init()` 中如果 `settings.keepAwake == true` 会启用**（L18-20）。如果应用启动时 keepAwake 为 true，activity 被创建。

2. **`transition(to:)` 中 `.paused` 状态会 `disableKeepAwake()`**（L40）。恢复后会根据 `settings.keepAwake` 重新启用（L33, L37）。

3. **`AppDelegate.applicationWillTerminate` 会 disable**。但如果应用**崩溃**或被**强制退出**（Force Quit），`applicationWillTerminate` 不会调用，activity token 会泄漏。这是 macOS 系统 activity 的已知限制，不是代码 bug。

4. **更关键的逻辑问题**：`StateMachine.init()` 中：
   ```swift
   init() {
       let endTime = Date.now + settings.focusDuration
       self.currentState = .focusing(endTime: endTime)
       ...
       if settings.keepAwake {
           powerManager.enableKeepAwake()
       }
   }
   ```
   如果 `settings.keepAwake` 为 false，`enableKeepAwake()` 不会被调用。之后用户在 Popover 或 MainWindow 中开启 keepAwake，`update(keepAwake: true)` 会启用。这是正确的。

**结论**：电源管理实现**基本正确**，配对逻辑安全，没有明显的 activity 泄漏风险。

---

## 七、声音系统审计

### 7.1 是否只在状态切换时播放

**`SoundManager.swift` 实现**：

```swift
func playBreakEndSound() {
    guard SettingsStore.shared.soundEnabled else { return }
    guard !hasPlayed else { return }
    hasPlayed = true
    NSSound(named: "Glass")?.play()
}

func resetPlaybackFlag() {
    hasPlayed = false
}
```

**调用点**：
- 唯一调用位置：`StateMachine.checkAutoTransition()` L85，在 `resting → focusing` 转换前播放。

**`resetPlaybackFlag()` 调用点**：
- `StateMachine.transition(to:)` L32, L36：进入 `.focusing` 或 `.resting` 时重置。

**分析**：
- 声音只在休息自然结束时播放（`resting → focusing` 的自动转换）✅。
- `hasPlayed` 标志防止重复播放 ✅。
- 每次进入 focusing 或 resting 时重置标志，为下一轮做准备 ✅。

### 7.2 是否可能重复播放

**❌ 潜在重复播放风险**：

`checkAutoTransition()` 由 `MenuBarController` 的每秒 Timer 调用（L77-78, L80-81）。如果 `remainingTime` 在某一秒内被多次检查（虽然 Timer 是每秒一次），且 `hasPlayed` 由于某种原因未被重置，可能会跳过播放。反过来，如果 `hasPlayed` 被意外重置，也可能重复播放。

更现实的场景：如果 `checkAutoTransition()` 被多处调用（目前只有 MenuBarController 的 Timer），且调用时机恰好在状态转换边界，由于 `hasPlayed` 的保护，不会重复播放。

### 7.3 是否可控制开关

**`SettingsStore.soundEnabled`**（`SettingsStore.swift` L35-38）：
```swift
var soundEnabled: Bool {
    didSet {
        defaults.set(soundEnabled, forKey: Keys.soundEnabled)
    }
}
```

**UI 控制**：`MainWindowView.swift` L108：`Toggle("休息结束提示音", isOn: $settings.soundEnabled)` ✅。

**结论**：声音系统实现**正确且安全**。

---

## 八、持久化审计

### 8.1 是否使用 UserDefaults

**是**。`SettingsStore.swift` 使用 `UserDefaults.standard`（L7）。

### 8.2 是否统一入口

**`SettingsStore` 是统一入口**，所有设置属性都通过它读写：
- `focusDuration`
- `breakDuration`
- `keepAwake`
- `soundEnabled`
- `hasLaunchedBefore`

### 8.3 是否存在多处写入

**❌ 存在多处直接写入**：

1. **`PopoverView.swift` L35**：
   ```swift
   SettingsStore.shared.keepAwake = keepAwake
   ```
   虽然 `SettingsStore` 是统一入口，但 View 直接修改了 shared instance 的属性。

2. **`MainWindowView.swift` L56-73, L80-97**：TextField 的 `onSubmit` 中直接修改 `settings.focusDuration` 和 `settings.breakDuration`。

这些写入虽然通过 `SettingsStore` 的属性 didSet 最终写入 UserDefaults，但**写入逻辑分散在多个 View 中**，没有通过统一的方法或命令层来管理。

**❌ 更严重的问题**：`SettingsStore` 是 `@Observable`，SwiftUI View 通过 `@Bindable` 绑定。但 `PopoverView` 没有使用 `@Bindable`，而是直接读取 `SettingsStore.shared.keepAwake`（L6）并直接赋值（L35）。这导致 `PopoverView` 中的 `keepAwake` `@State` 和 `SettingsStore.shared.keepAwake` 之间**只有单向同步**（Popover 修改时更新 SettingsStore，但 SettingsStore 被外部修改时 Popover 不会自动更新）。

**验证**：`PopoverView` L6：
```swift
@State private var keepAwake: Bool = SettingsStore.shared.keepAwake
```
这里只在初始化时读取一次。如果用户在 `MainWindowView` 中修改了 `settings.keepAwake`，`PopoverView` 的 `keepAwake` 状态**不会更新**，导致 Popover 中的太阳图标显示与实际设置不一致。

**结论**：持久化入口统一，但**写入点分散**，且 `PopoverView` 中的 `keepAwake` 状态与 `SettingsStore` **不同步**。

---

## 九、日志系统审计

### 9.1 日志记录内容检查

| 事件类型 | 是否记录 | 记录位置 | 分析 |
|---------|---------|---------|------|
| **状态切换** | ✅ | `Logger.stateTransition()` | `StateMachine.transition(to:)` L25 |
| **用户操作** | ✅ | `Logger.userAction()` | `pause()`, `resume()`, `triggerBreakNow()`, `skipBreak()` |
| **Overlay show** | ✅ | `Logger.uiEvent()` | `OverlayManager.show()` L36 |
| **Overlay hide** | ✅ | `Logger.uiEvent()` | `OverlayManager.hide()` L43 |
| **系统事件 - sleep** | ✅ | `Logger.systemEvent()` | `StateMachine.handleSleep()` L94 |
| **系统事件 - wake** | ✅ | `Logger.systemEvent()` | `StateMachine.handleWake()` L100 |
| **屏幕配置变化** | ✅ | `Logger.systemEvent()` | `OverlayManager.handleScreenChange()` L47 |
| **activationPolicy 切换** | ✅ | `Logger.uiEvent()` | `AppDelegate` 多处 |
| **Popover 显示/隐藏** | ✅ | `Logger.uiEvent()` | `MenuBarController.togglePopover()` L40, L45 |
| **Popover 外部点击关闭** | ✅ | `Logger.uiEvent()` | `MenuBarController.addGlobalMonitor()` L58 |
| **声音播放** | ✅ | `Logger.log()` | `SoundManager.playBreakEndSound()` L12 |
| **电源管理** | ✅ | `Logger.log()` | `PowerManager` enable/disable |

### 9.2 是否缺少关键日志

**❌ 缺少的日志**：

1. **Timer 过期自动转换**：`checkAutoTransition()` 中虽然记录了 `userAction`（如 pause/resume），但**没有记录自动转换事件本身**。当 `timerEngine.isExpired` 为 true 时，应该记录 "Timer expired, auto transitioning from X to Y"。当前只通过 `transition(to:)` 记录了状态变化，但没有说明是"自动"触发的。

2. **设置变更日志**：`SettingsStore` 的属性修改（如 focusDuration、keepAwake 变化）没有记录日志。

3. **主窗口打开/关闭日志**：`showMainWindow()` 中没有记录窗口打开日志（只有 activationPolicy 切换日志）。

4. **错误/异常日志**：如果 `NSSound(named: "Glass")` 返回 nil（L11），没有记录错误。如果 `OverlayManager.show()` 中 `stateMachine!` 解包失败（虽然理论不可能），没有记录错误。

### 9.3 是否日志分散无统一入口

**日志入口统一**：所有日志都通过 `Logger.swift` 的静态方法输出（`log`, `stateTransition`, `userAction`, `systemEvent`, `uiEvent`）。

**❌ 问题：日志分类可能不够精确**：
- `activationPolicy` 切换被归类为 `uiEvent`，但它实际上是应用生命周期事件。
- 缺少 `error` 或 `warning` 级别的日志方法。

**结论**：日志系统**设计良好**，入口统一，覆盖了主要事件，但缺少自动转换原因说明、设置变更日志和错误日志。

---

## 十、潜在问题扫描

### 10.1 逻辑 Bug 风险点

#### Bug-1：Popover 中 keepAwake 状态与 SettingsStore 不同步
- **文件**: `PopoverView.swift`
- **位置**: L6, L34-36
- **问题描述**: `@State private var keepAwake: Bool = SettingsStore.shared.keepAwake` 只在初始化时读取一次。如果用户通过 MainWindowView 修改了 keepAwake 设置，Popover 中的太阳图标不会更新。
- **影响**: Popover 显示的 keepAwake 状态与实际设置不一致，用户困惑。
- **修复建议**: 使用 `@Bindable var settings = SettingsStore.shared` 替代 `@State private var keepAwake`，或者监听 SettingsStore 变化。

#### Bug-2：主窗口关闭 Observer 泄漏
- **文件**: `AppDelegate.swift`
- **位置**: L85-93
- **问题描述**: 每次 `showMainWindow()` 创建窗口时都会添加一个 `willCloseNotification` observer，但从未移除。虽然 `object: window` 参数防止了已释放窗口的 observer 触发，但 observer 本身会累积。
- **影响**: 长期运行后内存中存在大量无效 observer（虽然不影响功能）。
- **修复建议**: 将窗口关闭逻辑统一到 `windowWillClose(_:)` delegate 方法中，移除 `willCloseNotification` 的 observer 添加逻辑。

#### Bug-3：activationPolicy 在 windowWillClose 和 willCloseNotification 中重复设置
- **文件**: `AppDelegate.swift`
- **位置**: L90-93, L102-106
- **问题描述**: 窗口关闭时，两个处理路径都会设置 `.accessory` 和 `mainWindow = nil`。
- **影响**: 重复执行，虽然无害但代码冗余。如果未来在某处添加副作用（如保存窗口状态），会执行两次。
- **修复建议**: 只保留 `windowWillClose(_:)` delegate 方法，移除 notification observer。

#### Bug-4：MenuBarView.swift 死代码
- **文件**: `MenuBarView.swift`
- **位置**: 整个文件
- **问题描述**: `MenuBarView` 定义了状态图标（🍅/☕/⏸），但 `MenuBarController` 从未使用它，而是直接绘制 NSImage 并设置 title。
- **影响**: 维护困惑，代码冗余。
- **修复建议**: 删除 `MenuBarView.swift`，或将图标逻辑整合到 MenuBarController 中。

#### Bug-5：OverlayView 跳过按钮动画与状态机转换的竞态条件
- **文件**: `OverlayView.swift`
- **位置**: L33-40
- **问题描述**: 点击跳过按钮后，先播放 0.3 秒动画，然后 `DispatchQueue.main.asyncAfter` 调用 `onSkip()` 和 `onHide()`。在这 0.3 秒内，如果 `checkAutoTransition()` 被触发（如 Timer 刚好到期），状态可能从 resting 自动变为 focusing，导致 `onSkip()` 被调用时状态已经不是 resting。
- **影响**: `skipBreak()` 中有 `guard currentState.isResting else { return }`，所以不会崩溃，但用户点击了"跳过休息"却没有任何反应（因为状态已经自动转换了）。
- **修复建议**: 在 `OverlayView` 的 Button action 中立即禁用按钮（或立即调用 onSkip，动画只用于 UI 淡出）。

#### Bug-6：CountdownRingView 的 Color hex 扩展对非法输入处理不完整
- **文件**: `CountdownRingView.swift`
- **位置**: L126-145
- **问题描述**: `Color.init(hex:)` 对 `hex.count` 只处理了 6 位情况，其他情况（如 3 位、8 位、非法字符串）都返回黑色 `(255, 0, 0, 0)`。注意这里 a=255, r=0, g=0, b=0 是透明黑？不，a=255 是不透明黑。
- **影响**: 如果未来传入 3 位 hex（如 "#FFF"），会显示黑色而非预期颜色。
- **修复建议**: 添加 3 位 hex 支持（如 "FFF" → "FFFFFF"），或添加断言/日志记录非法输入。

### 10.2 架构问题（高优先级）

#### Arch-1：View 直接引用并修改 StateMachine
- **文件**: `PopoverView.swift`, `OverlayView.swift`, `MainWindowView.swift`
- **问题**: View 直接调用 `stateMachine.pause()`、`stateMachine.resume()` 等方法，违反了分层架构原则。StateMachine 既是状态管理器又是业务逻辑协调器，被 View 直接依赖。
- **影响**: 难以测试（View 与 StateMachine 强耦合），难以替换状态管理实现，难以在 View 层添加拦截逻辑（如确认对话框）。
- **修复建议**: 引入 ViewModel 层或 Command 模式。View 只发送意图（如 `viewModel.pauseTapped()`），由 ViewModel 调用 StateMachine。

#### Arch-2：UI 状态计算分散在多个 View 中
- **文件**: `MenuBarController.swift`, `PopoverView.swift`, `OverlayView.swift`, `MainWindowView.swift`
- **问题**: 时间格式化（MM:SS）、进度计算、状态图标选择等逻辑在 4 个位置重复实现。
- **影响**: 修改时间格式或添加新状态时，需要修改多处代码，容易遗漏。
- **修复建议**: 在 `TimerEngine` 或新的 `TimeFormatter`/`StatePresenter` 中统一提供格式化方法。

#### Arch-3：StateMachine 职责过重（God Object 倾向）
- **文件**: `StateMachine.swift`
- **问题**: `StateMachine` 同时持有 `timerEngine`, `overlayManager`, `soundManager`, `powerManager`, `settings`。它既是状态机，又是业务协调器。
- **影响**: 随着功能增加，StateMachine 会越来越庞大。当前 103 行尚可，但已显现出 God Object 特征。
- **修复建议**: 引入协调器（Coordinator）或中介者（Mediator）模式，将状态转换后的副作用（显示 overlay、播放声音、更新电源）从 StateMachine 中分离。

### 10.3 可维护性问题

#### Maint-1：魔法数字
- `MenuBarController.swift` L16: `statusItem(withLength: 80)`
- `MenuBarController.swift` L24: `contentSize = NSSize(width: 280, height: 420)`
- `MenuBarController.swift` L86: `size = NSSize(width: 18, height: 18)`
- `PopoverView.swift` L76: `.frame(width: 200, height: 200)`
- `PopoverView.swift` L133: `.frame(width: 280)`
- `OverlayView.swift` L21: `.font(.system(size: 48, ...))`
- `OverlayView.swift` L29: `.font(.system(size: 72, ...))`

#### Maint-2：缺乏单元测试
- 项目中没有任何测试文件（没有 `XiuxiTests` 或 `XiuxiUITests` 目录）。
- `TimerEngine` 是纯计算逻辑，非常适合单元测试，但当前没有。

#### Maint-3：缺乏文档注释
- 17 个 Swift 文件中，没有任何一个公共方法或类有文档注释（`///` 或 `/** */`）。
- 例如 `StateMachine.transition(to:)` 的状态转换规则、`TimerEngine.remainingTime(for:)` 的行为，都只能通过阅读代码理解。

### 10.4 扩展困难点

#### Ext-1：添加新状态困难
- 当前 `AppState` 只有 focusing/resting/paused 三种状态。如果要添加 "longBreak"、"idle" 等状态，需要修改：
  - `AppState.swift`：添加枚举 case
  - `StateMachine.swift`：修改所有 `switch` 语句
  - `PopoverView.swift`：修改 `subtitleText`、`disabled` 逻辑
  - `MenuBarController.swift`：修改 `updateStatusTitle()`（如果有状态特定逻辑）
  - `OverlayView.swift`：修改显示逻辑
  - `MainWindowView.swift`：修改 `stateDebugText`、`stateIcon`

  状态与 UI 的耦合导致**添加新状态需要修改 6+ 个文件**。

#### Ext-2：支持多计时器困难
- 当前 `StateMachine` 是单例模式（虽然没明确用 `shared`，但 `AppDelegate` 只创建一个实例）。`TimerEngine` 也无状态（纯函数）。如果要支持多个并行的 focus session，需要重构整个状态机架构。

#### Ext-3：支持自定义声音困难
- `SoundManager` 硬编码使用 `NSSound(named: "Glass")`。如果要支持自定义声音文件或音量调节，需要修改 `SoundManager` 和 `SettingsStore`（添加新设置项），以及 `MainWindowView`（添加 UI）。

---

## 十一、重构建议（按优先级排序）

### P0（必须立即修复）

1. **修复 Popover keepAwake 状态不同步**
   - **文件**: `PopoverView.swift`
   - **操作**: 将 `@State private var keepAwake` 替换为 `@Bindable var settings = SettingsStore.shared`，直接使用 `settings.keepAwake`。
   - **原因**: 当前存在明确的 UI 状态与数据状态不一致 bug。

2. **修复 AppDelegate 窗口关闭 Observer 泄漏**
   - **文件**: `AppDelegate.swift`
   - **操作**: 移除 `willCloseNotification` observer 添加逻辑，只保留 `windowWillClose(_:)` delegate 方法处理关闭事件。
   - **原因**: 每次打开窗口都泄漏一个 observer，长期运行后内存污染。

3. **删除死代码 MenuBarView.swift**
   - **文件**: `MenuBarView.swift`
   - **操作**: 删除整个文件，或在 `MenuBarController` 中实际使用它。
   - **原因**: 死代码造成维护困惑。

### P1（强烈建议）

4. **引入 ViewModel 层，解耦 View 与 StateMachine**
   - **文件**: 新建 `PopoverViewModel.swift`, `MainWindowViewModel.swift`
   - **操作**: ViewModel 持有 StateMachine 引用，提供 `pause()`、`resume()` 等方法，View 只调用 ViewModel 方法。ViewModel 负责将状态转换为 View 可绑定的属性（如 `remainingText`、`isPaused`）。
   - **原因**: 当前 View 直接修改 StateMachine，架构混乱，难以测试。

5. **统一时间格式化和状态呈现逻辑**
   - **文件**: 新建 `TimeFormatter.swift` 或扩展 `TimerEngine`
   - **操作**: 提供 `formatMMSS(_: TimeInterval) -> String`、`progress(for state: AppState) -> Double` 等静态方法，替换所有 View 和 Controller 中的重复计算。
   - **原因**: 减少重复代码，降低修改成本。

6. **修复 OverlayManager window 生命周期管理**
   - **文件**: `OverlayManager.swift`
   - **操作**: 在 `deinit` 或应用退出时 `close()` 所有 window。或者，在 `hide()` 中考虑是否需要 `close()`（如果确定不需要复用）。
   - **原因**: 当前 window 只 hide 不 close，生命周期不完整。

7. **移除 globalMonitor 的重复逻辑**
   - **文件**: `MenuBarController.swift`
   - **操作**: 由于 `popover.behavior = .transient` 已经处理外部点击关闭，移除 `globalMonitor` 相关代码（`addGlobalMonitor`、`removeGlobalMonitor`）。
   - **原因**: 重复逻辑，增加维护负担。

### P2（优化项）

8. **为 StateMachine 添加状态转换验证**
   - **文件**: `StateMachine.swift`
   - **操作**: 在 `transition(to:)` 中添加允许转换的验证表，非法转换时记录 warning 日志。
   - **原因**: 防止未来代码修改引入非法状态转换。

9. **提取绘图逻辑到独立组件**
   - **文件**: `MenuBarController.swift`
   - **操作**: 将 `drawRingImage` 提取到 `MenuBarIconRenderer` 类中。
   - **原因**: MenuBarController 职责过重。

10. **为 SettingsStore 添加变更日志**
    - **文件**: `SettingsStore.swift`, `Logger.swift`
    - **操作**: 在 didSet 中添加 `Logger.log("Setting changed: \(key) = \(newValue)")`。
    - **原因**: 便于调试用户设置相关的问题。

11. **添加单元测试**
    - **文件**: 新建 `XiuxiTests/TimerEngineTests.swift`
    - **操作**: 为 `TimerEngine.remainingTime()`、`isExpired()`、`duration()` 添加测试；为 `AppState` 的 `Equatable` 实现添加测试。
    - **原因**: 提高代码可靠性，便于后续重构。

12. **统一刷新时间源**
    - **文件**: `MenuBarController.swift`, `PopoverView.swift`, `OverlayView.swift`
    - **操作**: 考虑使用 `Timer.publish(every: 1, on: .main, in: .common)` 或 Combine 框架，在 StateMachine 层面统一每秒 tick，然后通知所有 UI 刷新。
    - **原因**: 消除多个独立 Timer/TimelineView 导致的刷新不同步问题。

---

## 十二、最终输出总结

### 12.1 当前项目健康度评分

**综合评分：72 / 100**

| 维度 | 得分 | 说明 |
|------|------|------|
| 项目结构 | 80 | 目录组织清晰，但存在死代码和职责过重文件 |
| 状态机设计 | 78 | 枚举设计合理，转换逻辑正确，但缺少转换验证 |
| 时间系统 | 85 | Date+endTime 模式正确，sleep/wake 处理正确 |
| Overlay 系统 | 68 | 功能正确，但 window 生命周期管理不完整 |
| UI 架构 | 55 | 存在 View 直接修改 StateMachine、状态不同步等严重架构问题 |
| 电源管理 | 88 | 配对正确，关闭时清理，无明显泄漏 |
| 声音系统 | 90 | 实现简洁正确，有防重复播放机制 |
| 持久化 | 70 | 入口统一，但写入分散，存在状态同步 bug |
| 日志系统 | 82 | 入口统一，覆盖主要事件，但缺少错误日志 |
| 可维护性 | 60 | 重复代码多，无测试，无文档注释 |

### 12.2 是否适合继续扩展

**答案：是，但需要先修复 P0 和 P1 问题。**

**原因**：
- ✅ 项目规模小（17 个文件，约 1000 行 Swift 代码），理解和修改成本低。
- ✅ 核心逻辑（状态机、时间系统）设计正确，没有根本性缺陷。
- ✅ 模块划分有基本框架，Overlay、Sound、Power 等子系统职责相对清晰。
- ❌ 当前 UI 层与业务层严重耦合，如果直接添加新功能（如统计、通知、快捷键），会导致代码进一步混乱。
- ❌ 存在明确的 UI 状态同步 bug（Popover keepAwake）和架构反模式（View 直接修改 StateMachine）。

**建议**：在添加任何新功能前，先完成 P0 修复和 P1 中的 ViewModel 引入。否则技术债务会快速累积。

### 12.3 是否存在"必须重构"的模块

**是。以下模块必须重构：**

1. **UI 层（PopoverView + MainWindowView + MenuBarController）**
   - **原因**：View 直接引用并调用 StateMachine 方法，直接修改 SettingsStore，存在状态同步 bug，重复代码多。
   - **重构目标**：引入 ViewModel 层，View 只绑定 ViewModel 的属性，通过 ViewModel 发送用户意图。

2. **AppDelegate（窗口管理部分）**
   - **原因**：Observer 泄漏、activationPolicy 重复设置、关闭逻辑分散在两个位置。
   - **重构目标**：统一窗口生命周期管理，使用 delegate 模式处理关闭事件。

3. **OverlayManager（生命周期部分）**
   - **原因**：Window 只 hide 不 close，强制解包风险。
   - **重构目标**：完善 window 生命周期，show/hide/close 行为一致且可预测。

---

*报告结束。本报告基于 2026-05-04 的代码状态生成，所有文件路径和行号均指向当前磁盘上的实际代码。*
