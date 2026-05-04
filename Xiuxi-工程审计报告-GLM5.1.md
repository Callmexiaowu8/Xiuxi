# Xiuxi macOS 项目全量工程审计报告

> 审计模型：GLM-5.1  
> 审计日期：2026-05-04  
> 项目路径：/Users/lian/Xcode/Xiuxi  
> 源文件数：14 个 Swift 文件  

---

## 🧩 一、项目结构分析

### ✅ 完整目录树（文件级）

```
Xiuxi/
├── App/
│   ├── AppDelegate.swift          # 应用生命周期、通知注册、主窗口管理
│   └── FocusApp.swift             # SwiftUI @main 入口（空壳）
├── Assets.xcassets/
│   └── Contents.json
├── Core/
│   ├── Overlay/
│   │   ├── OverlayManager.swift   # Overlay 窗口生命周期管理
│   │   └── OverlayWindow.swift    # NSWindow 子类（全屏覆盖）
│   ├── Persistence/
│   │   └── SettingsStore.swift    # UserDefaults 持久化单例
│   ├── Power/
│   │   └── PowerManager.swift     # 阻止系统休眠
│   ├── Sound/
│   │   └── SoundManager.swift     # 声音播放
│   ├── StateMachine/
│   │   ├── AppState.swift         # 状态枚举定义
│   │   └── StateMachine.swift     # 状态机核心 + 子模块容器
│   └── Timer/
│       └── TimerEngine.swift      # 时间计算引擎
├── UI/
│   ├── MainWindow/
│   │   └── MainWindowView.swift   # 设置主窗口（SwiftUI）
│   ├── MenuBar/
│   │   ├── MenuBarController.swift # NSStatusItem + NSPopover + Timer 驱动
│   │   └── MenuBarView.swift      # ⚠️ 死代码，未被任何地方引用
│   ├── Overlay/
│   │   └── OverlayView.swift      # 全屏休息覆盖视图
│   └── Popover/
│       ├── CountdownRingView.swift # 倒计时环形进度视图
│       └── PopoverView.swift      # 菜单栏弹出视图
├── Utils/
│   └── Logger.swift               # 统一日志封装
├── AppIcon.icns
└── Info.plist
```

### ✅ 模块划分与职责

| 模块 | 文件 | 职责 | 评估 |
|------|------|------|------|
| **App 入口** | AppDelegate.swift | 应用生命周期、通知监听、主窗口管理 | ⚠️ 职责过多 |
| **App 入口** | FocusApp.swift | SwiftUI @main 入口 | ✅ 空壳，合理 |
| **状态机** | AppState.swift | 定义三种状态枚举 | ✅ 设计合理 |
| **状态机** | StateMachine.swift | 状态转换 + 持有所有子模块 | ❌ 职责混乱 |
| **计时器** | TimerEngine.swift | 基于 Date 的剩余时间计算 | ✅ 纯函数，设计好 |
| **Overlay** | OverlayManager.swift | 多屏 Overlay 窗口管理 | ⚠️ 基本合理 |
| **Overlay** | OverlayWindow.swift | NSWindow 子类配置 | ✅ 职责单一 |
| **持久化** | SettingsStore.swift | UserDefaults 读写 | ✅ 单例统一入口 |
| **电源** | PowerManager.swift | 阻止系统休眠 | ✅ 职责单一 |
| **声音** | SoundManager.swift | 声音播放与防重 | ✅ 职责单一 |
| **MenuBar** | MenuBarController.swift | 状态栏 + Popover + Timer 驱动 | ❌ 职责过多 |
| **MenuBar** | MenuBarView.swift | 菜单栏图标视图 | ❌ 死代码 |
| **Popover** | PopoverView.swift | 弹出面板 UI | ⚠️ 混入业务逻辑 |
| **Popover** | CountdownRingView.swift | 环形倒计时绘制 | ✅ 纯展示组件 |
| **Overlay** | OverlayView.swift | 全屏覆盖 UI | ⚠️ 直接访问核心 |
| **主窗口** | MainWindowView.swift | 设置界面 | ⚠️ 混入业务逻辑 |
| **日志** | Logger.swift | os.Logger 封装 | ✅ 统一入口 |

### ✅ 架构类型判断

**当前架构：混合结构（偏向 MVC 变体，但严重偏离）**

原因：
1. **无 ViewModel 层** — UI 直接引用 StateMachine，没有中间抽象
2. **StateMachine 是"超级 Controller"** — 既管状态转换，又持有 timerEngine/overlayManager/soundManager/powerManager/settings 五个子模块
3. **AppDelegate 承担了部分 Controller 职责** — 注册通知、管理窗口、协调 StateMachine 和 MenuBarController
4. **MenuBarController 是另一个"超级 Controller"** — 管理 NSStatusItem + NSPopover + Timer 驱动 + 绘制环形图标
5. **UI 层直接操作核心** — PopoverView/OverlayView/MainWindowView 直接调用 StateMachine 方法

**不是 MVVM**：没有 ViewModel，没有 Binding 层  
**不是 MVC**：Controller 职责分散在 StateMachine/AppDelegate/MenuBarController 三处  
**不是严格的状态机驱动**：虽然 AppState 设计合理，但 UI 层仍大量使用 if 判断状态

### ⚠️ 职责混乱处

| # | 位置 | 问题 | 严重度 |
|---|------|------|--------|
| 1 | StateMachine.swift:7-11 | StateMachine 持有 5 个子模块实例，既是状态机又是服务容器 | 高 |
| 2 | MenuBarController.swift:70-83 | Timer 驱动 checkAutoTransition 的职责不应在 UI 层 | 高 |
| 3 | MenuBarController.swift:85-114 | 绘制环形图标的逻辑应独立为 ImageRenderer | 中 |
| 4 | PopoverView.swift:33-36 | UI 直接修改 SettingsStore + 调用 powerManager | 高 |
| 5 | PopoverView.swift:83-128 | UI 直接调用 stateMachine.pause()/resume()/triggerBreakNow() | 高 |
| 6 | OverlayView.swift:25-27 | UI 直接读取 stateMachine.timerEngine.remainingTime | 中 |
| 7 | MainWindowView.swift:104-106 | UI 直接调用 stateMachine.powerManager.update() | 中 |
| 8 | AppDelegate.swift:64-100 | 主窗口管理与生命周期管理混在一起 | 中 |
| 9 | MenuBarView.swift:1-17 | 死代码，完全未被引用 | 低 |

---

## 🧠 二、状态机与核心逻辑审计

### ✅ 状态管理方式

1. **是否存在统一的 AppState**：✅ 是。`AppState` 是 indirect enum，定义了三种状态
2. **状态是否集中管理**：✅ 基本是。`currentState` 是 `private(set)`，只能通过 `transition()` 修改
3. **是否存在多处修改状态**：⚠️ `transition()` 是 internal 的，同模块内任何代码都可调用。当前调用点：
   - `StateMachine.transition()` 自身
   - `StateMachine.pause()` → 调用 transition
   - `StateMachine.resume()` → 调用 transition
   - `StateMachine.triggerBreakNow()` → 调用 transition
   - `StateMachine.skipBreak()` → 调用 transition
   - `StateMachine.checkAutoTransition()` → 调用 transition
   - `StateMachine.handleSleep()` → 调用 pause() → transition
   - `StateMachine.handleWake()` → 调用 resume() → transition

   所有状态修改都经过 transition()，这是好的。但 transition() 的 internal 可见性意味着未来新增代码可能绕过语义方法直接调用 transition()。

### ✅ 状态流正确性验证

#### focusing → resting → focusing
- **focusing → resting**：`checkAutoTransition()` 检测 focusing 过期 → `transition(to: .resting(endTime: Date.now + breakDuration))` ✅
- **resting → focusing**：`checkAutoTransition()` 检测 resting 过期 → 播放声音 → `transition(to: .focusing(endTime: Date.now + focusDuration))` ✅

#### pause → resume
- **pause**：`pause()` 保存 remaining → `transition(to: .paused(previousState: currentState, remaining: remaining))` ✅
- **resume**：`resume()` 从 paused 提取 previousState 和 remaining → `transition(to: .focusing/resting(endTime: Date.now + remaining))` ✅

#### skip → focusing
- **skipBreak**：`skipBreak()` guard isResting → `transition(to: .focusing(endTime: Date.now + focusDuration))` ✅

#### triggerBreakNow → resting
- **triggerBreakNow**：guard isFocusing || isPaused → `transition(to: .resting(endTime: Date.now + breakDuration))` ⚠️

  **问题**：当从 paused 状态 triggerBreakNow 时，pause 信息被丢弃，直接进入 resting。如果用户在 focusing 时 pause，然后 triggerBreakNow，resting 结束后会回到 focusing（而非 paused）。这可能是期望行为，但应明确记录。

### ⚠️ 风险检查

#### 1. 手动直接修改 state（绕过统一入口）
- **当前无此问题**。`currentState` 是 `private(set)`
- 但 `transition()` 是 internal，建议改为 private，所有状态变更通过语义方法

#### 2. 多处 if 判断状态（而不是状态驱动）
- **存在此问题**，具体位置：

| 文件 | 行号 | 代码 | 问题 |
|------|------|------|------|
| StateMachine.swift | 29-41 | `switch newState { case .focusing: ... case .resting: ... case .paused: ... }` | ✅ 状态驱动，合理 |
| StateMachine.swift | 45 | `guard !currentState.isPaused` | ⚠️ 用 bool 判断而非模式匹配 |
| StateMachine.swift | 52 | `guard case .paused(let previousState, let remaining)` | ✅ 模式匹配，合理 |
| StateMachine.swift | 66 | `guard currentState.isFocusing \|\| currentState.isPaused` | ⚠️ 用 bool 判断 |
| StateMachine.swift | 72 | `guard currentState.isResting` | ⚠️ 用 bool 判断 |
| StateMachine.swift | 78 | `guard !currentState.isPaused` | ⚠️ 用 bool 判断 |
| PopoverView.swift | 82 | `if stateMachine.currentState.isPaused` | ⚠️ UI 层判断状态 |
| PopoverView.swift | 104 | `.disabled(!stateMachine.currentState.isFocusing && !stateMachine.currentState.isPaused)` | ⚠️ UI 层判断状态 |
| PopoverView.swift | 127 | `.disabled(!stateMachine.currentState.isFocusing && !stateMachine.currentState.isPaused)` | ⚠️ 重复判断 |
| OverlayManager.swift | 57 | `if stateMachine?.currentState.isResting == true` | ⚠️ Overlay 层判断状态 |

#### 3. 状态与 UI 不同步
- **风险存在**。StateMachine 是 @Observable，但 UI 更新依赖两个不同机制：
  - MenuBarController 的 Timer（1 秒间隔）驱动 `updateStatusTitle()` 和 `checkAutoTransition()`
  - PopoverView/OverlayView 使用 `TimelineView(.periodic(from: .now, by: 1))` 刷新
  - 如果状态变化（如 pause）但 TimelineView 尚未刷新，UI 可能短暂显示旧状态

---

## ⏱ 三、时间系统审计

### ✅ 时间实现方式

**确认：使用 Date + endTime 方案** ✅

- `AppState.focusing(endTime: Date)` — 关联值存储结束时间
- `AppState.resting(endTime: Date)` — 关联值存储结束时间
- `AppState.paused(previousState: AppState, remaining: TimeInterval)` — 存储剩余秒数
- `TimerEngine.remainingTime()` 基于 `endTime.timeIntervalSinceNow` 计算
- **不依赖 Timer 计数**，无累积漂移风险 ✅

### ✅ 精度与稳定性

#### sleep / wake 后恢复
- **sleep**：`handleSleep()` → `pause()` → 保存 remaining → `transition(to: .paused)` ✅
- **wake**：`handleWake()` → `resume()` → `Date.now + remaining` → 新 endTime ✅
- **逻辑正确**：sleep 时冻结，wake 时基于当前时间恢复

#### pause / resume
- **pause**：`remaining = timerEngine.remainingTime(for: currentState)` → 保存快照 ✅
- **resume**：`newEndTime = Date.now + remaining` → 正确恢复 ✅

#### 时间漂移
- **不存在累积漂移**：每次计算都基于 `Date.now` vs `endTime`，不依赖计数 ✅
- **Timer 延迟不影响精度**：Timer 只负责触发检查，时间计算基于系统时钟 ✅

### ❗ 可能导致"时间错乱"的代码位置

| # | 文件 | 行号 | 问题 | 影响 | 严重度 |
|---|------|------|------|------|--------|
| 1 | StateMachine.swift | 92-96 | `handleSleep()` 只在 `!isPaused` 时 pause。如果 sleep 通知未到达（强制休眠/内核 panic），状态不会暂停，wake 后 endTime 已过期，checkAutoTransition 会立即触发状态转换 | 用户可能错过休息提醒 | 中 |
| 2 | StateMachine.swift | 98-102 | `handleWake()` 只在 `isPaused` 时 resume。如果 sleep 时未成功 pause（上条），wake 后不会 resume，状态卡在 focusing/resting 但 endTime 已过期 | 状态卡住直到下次 Timer 触发 | 中 |
| 3 | MenuBarController.swift | 70-83 | `startUpdateTimer()` 使用 `DispatchQueue.main.asyncAfter` 对齐整秒，然后启动 Timer。如果 main queue 拥堵，delay 计算可能不精确 | 首次更新可能延迟 | 低 |
| 4 | MenuBarController.swift | 78 | Timer.scheduledTimer 在 macOS 上通常可靠，但如果 app 被系统挂起（虽不常见），Timer 可能暂停 | 倒计时暂停但不影响最终精度（基于 Date） | 低 |
| 5 | StateMachine.swift | 14 | `init()` 中 `endTime = Date.now + settings.focusDuration`，如果 focusDuration 在 init 后被修改，当前 focusing 周期不会更新 | 设置变更需等下一周期生效（可能是期望行为） | 低 |

---

## 🖥 四、Overlay 系统审计

### ✅ Window 管理

#### 每个 NSScreen 一个 window
- ✅ `show()` 遍历 `NSScreen.screens`，用 `screenIdentifier()` 生成唯一 key
- ✅ 已有 window 时只替换 contentView，不重复创建

#### window 是否被重复创建
- ⚠️ **部分问题**：`show()` 每次都创建新的 `OverlayView` 实例并设置为 contentView。虽然 window 本身不重复创建，但 SwiftUI 视图每次都重建，可能导致：
  - `@State` 状态丢失（如 `isVisible`）
  - 不必要的视图重建开销

#### 是否存在泄漏风险
- ⚠️ `windows` 字典持有 OverlayWindow 强引用
- `OverlayWindow.isReleasedWhenClosed = false`，close() 后 window 仍在内存
- `handleScreenChange()` 清理断开屏幕的 window ✅
- 但 `hide()` 只调用 `orderOut`，不释放 window。这是有意设计（复用），但如果屏幕数增加后减少，旧 window 会被 handleScreenChange 清理 ✅

### ✅ 层级与行为

| 检查项 | 结果 | 位置 |
|--------|------|------|
| window.level | ✅ `.screenSaver`（最高层级） | OverlayWindow.swift:13 |
| 跨 Space | ✅ `.canJoinAllSpaces, .fullScreenAuxiliary` | OverlayWindow.swift:14 |
| 阻断点击 | ✅ `ignoresMouseEvents = false` | OverlayWindow.swift:18 |
| 透明背景 | ✅ `backgroundColor = .clear, isOpaque = false` | OverlayWindow.swift:15-17 |
| 不随 app 隐藏 | ✅ `hidesOnDeactivate = false` | OverlayWindow.swift:20 |

### ⚠️ 生命周期问题

| # | 问题 | 文件 | 行号 | 影响 |
|---|------|------|------|------|
| 1 | OverlayView 的 `onHide` 回调直接调用 `self?.windows[screenId]?.orderOut(nil)`，绕过了 OverlayManager.hide() | OverlayManager.swift | 22-23 | 管理不统一，可能导致日志缺失 |
| 2 | `show()` 每次重建 OverlayView，`@State isVisible` 会被重置为 false，然后 onAppear 中设置 true。对于已有 window（existingWindow 分支），这会导致动画重播 | OverlayManager.swift | 27-29 | 每次显示都播放入场动画（可能是期望行为，但需确认） |
| 3 | `handleScreenChange()` 在 isResting 时调用 `show()`，但 `show()` 会为所有屏幕创建/更新 window，包括已有 window | OverlayManager.swift | 57-59 | 屏幕变更时所有 overlay 重建 |
| 4 | OverlayWindow 没有 `deinit` 或清理逻辑，依赖字典移除后 ARC 释放 | OverlayWindow.swift | 全文 | 无显式泄漏，但难以调试 |

---

## 🧩 五、UI 架构审计

### ✅ MenuBar

| 检查项 | 结果 | 详情 |
|--------|------|------|
| NSStatusItem | ✅ 使用正确 | MenuBarController.swift:16 |
| monospaced 字体 | ✅ `monospacedSystemFont` | MenuBarController.swift:19 |
| 宽度抖动 | ⚠️ 风险存在 | statusItem 长度固定 80，但 button 同时显示 image + title，不同状态字符宽度可能不同 |
| 环形图标绘制 | ⚠️ 职责不当 | drawRingImage() 应独立为工具类，不应在 Controller 中 |

### ✅ Popover

| 检查项 | 结果 | 详情 |
|--------|------|------|
| transient | ✅ `popover.behavior = .transient` | MenuBarController.swift:25 |
| 点击外部关闭 | ✅ 实现了 globalMonitor | MenuBarController.swift:50-61 |
| 状态实时同步 | ⚠️ 部分问题 | PopoverView 使用 TimelineView 刷新倒计时，但 `@State keepAwake` 与 SettingsStore 可能不同步 |

**PopoverView @State keepAwake 不同步问题详解**：
- [PopoverView.swift:6](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/Popover/PopoverView.swift#L6) `@State private var keepAwake: Bool = SettingsStore.shared.keepAwake`
- 初始化时从 SettingsStore 读取，但之后 `@State` 是本地副本
- 如果 MainWindowView 修改了 `settings.keepAwake`，PopoverView 的 `@State` 不会更新
- 应改为直接使用 `SettingsStore.shared.keepAwake`（因为 SettingsStore 是 @Observable）

### ✅ 主窗口

| 检查项 | 结果 | 详情 |
|--------|------|------|
| 单实例 | ✅ `mainWindow` 变量检查 | AppDelegate.swift:65 |
| activationPolicy 切换 | ⚠️ 重复调用 | 关闭窗口时 `.accessory` 被设置两次 |
| 影响 menu bar | ✅ `.accessory` 模式隐藏 Dock 图标 | AppDelegate.swift:10 |

**activationPolicy 重复调用详解**：
- [AppDelegate.swift:66](file:///Users/lian/Xcode/Xiuxi/Xiuxi/App/AppDelegate.swift#L66) `showMainWindow()` 设置 `.regular`
- [AppDelegate.swift:90](file:///Users/lian/Xcode/Xiuxi/Xiuxi/App/AppDelegate.swift#L90) `willCloseNotification` 回调设置 `.accessory`
- [AppDelegate.swift:103](file:///Users/lian/Xcode/Xiuxi/Xiuxi/App/AppDelegate.swift#L103) `windowWillClose()` delegate 方法又设置 `.accessory`
- 两个回调都会触发，导致 `.accessory` 设置两次，日志也记录两次

### ❗ UI 反模式检查

| # | 反模式 | 文件 | 行号 | 具体代码 |
|---|--------|------|------|----------|
| 1 | SwiftUI View 内直接写业务逻辑 | PopoverView.swift | 33-36 | `keepAwake.toggle(); SettingsStore.shared.keepAwake = keepAwake; stateMachine.powerManager.update(keepAwake:)` |
| 2 | View 直接修改状态机 | PopoverView.swift | 84 | `stateMachine.resume()` |
| 3 | View 直接修改状态机 | PopoverView.swift | 95 | `stateMachine.triggerBreakNow()` |
| 4 | View 直接修改状态机 | PopoverView.swift | 107 | `stateMachine.pause()` |
| 5 | View 直接修改状态机 | PopoverView.swift | 117 | `stateMachine.triggerBreakNow()` |
| 6 | View 直接修改核心模块 | MainWindowView.swift | 105 | `stateMachine.powerManager.update(keepAwake:)` |
| 7 | 多处重复 UI 状态 | PopoverView/OverlayView/MenuBarController/MainWindowView | 多处 | `remainingText` 计算逻辑重复 4 次 |
| 8 | View 直接读取核心数据 | OverlayView.swift | 25-27 | `stateMachine.timerEngine.remainingTime(for:)` |

---

## 🔋 六、电源管理审计

| 检查项 | 结果 | 详情 |
|--------|------|------|
| beginActivity | ✅ 正确使用 | PowerManager.swift:8-11 |
| endActivity | ✅ 正确配对 | PowerManager.swift:16-17 |
| 防重复 enable | ✅ guard activityToken == nil | PowerManager.swift:7 |
| 防空释放 | ✅ guard let token | PowerManager.swift:16 |
| terminate 时清理 | ✅ disableKeepAwake() | AppDelegate.swift:26 |
| 状态转换时更新 | ✅ transition() 中调用 update() | StateMachine.swift:33,37 |

**⚠️ 潜在问题**：
- [PowerManager.swift:4](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/Power/PowerManager.swift#L4) `activityToken` 类型为 `(any NSObjectProtocol)?`，而 `ProcessInfo.beginActivity` 返回 `ProcessInfo.Activity`（Swift 5.9+）。使用更宽泛的类型虽然兼容，但降低了类型安全性。
- 没有日志记录 beginActivity/endActivity 的具体调用上下文（哪个状态触发的）。

---

## 🔊 七、声音系统审计

| 检查项 | 结果 | 详情 |
|--------|------|------|
| 只在状态切换时播放 | ✅ | 只在 `checkAutoTransition()` resting→focusing 时调用 |
| 防重复播放 | ✅ `hasPlayed` 标志 | SoundManager.swift:4,8 |
| 开关控制 | ✅ `soundEnabled` 检查 | SoundManager.swift:7 |
| 标志重置 | ✅ 每次 transition 重置 | StateMachine.swift:32,36 |

**⚠️ 潜在问题**：
- [StateMachine.swift:85](file:///Users/lian/Xcode/Xiuxi/Xiuxi/Core/StateMachine/StateMachine.swift#L85) 声音在 `transition(to: .focusing)` 之前播放。如果 transition 失败（理论上不会），声音已播放但状态未变。
- 用户手动 `skipBreak()` 时不播放声音。这是否是期望行为需要确认——用户跳过休息后直接进入专注，可能不需要提示音。
- `NSSound(named: "Glass")` 使用系统音效，如果用户自定义了系统音效方案，可能听不到预期声音。

---

## 💾 八、持久化审计

| 检查项 | 结果 | 详情 |
|--------|------|------|
| 使用 UserDefaults | ✅ | SettingsStore.swift:7 |
| 统一入口 | ✅ 单例模式 | SettingsStore.swift:5 |
| didSet 自动写入 | ✅ | SettingsStore.swift:18-44 |
| 多处写入 | ⚠️ 间接存在 | 见下文 |

**⚠️ 多处写入分析**：
所有写入都通过 `SettingsStore.shared` 的属性 setter，这是统一入口。但写入触发点分散：

| 写入位置 | 文件 | 行号 | 写入属性 |
|----------|------|------|----------|
| PopoverView 按钮点击 | PopoverView.swift | 35 | `keepAwake` |
| MainWindowView Slider | MainWindowView.swift | 56 | `focusDuration` |
| MainWindowView TextField | MainWindowView.swift | 68 | `focusDuration` |
| MainWindowView Slider | MainWindowView.swift | 80 | `breakDuration` |
| MainWindowView TextField | MainWindowView.swift | 91 | `breakDuration` |
| MainWindowView Toggle | MainWindowView.swift | 103 | `keepAwake` |
| MainWindowView Toggle | MainWindowView.swift | 108 | `soundEnabled` |
| AppDelegate 首次启动 | AppDelegate.swift | 20 | `hasLaunchedBefore` |

虽然都通过 SettingsStore，但**缺少验证逻辑**：
- [MainWindowView.swift:66-73](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MainWindow/MainWindowView.swift#L66) TextField 的范围验证（1-60 分钟）在 UI 层而非 Model 层
- [MainWindowView.swift:89-96](file:///Users/lian/Xcode/Xiuxi/Xiuxi/UI/MainWindow/MainWindowView.swift#L89) TextField 的范围验证（5-300 秒）在 UI 层而非 Model 层
- 如果未来新增设置入口，可能绕过验证

---

## 🧾 九、日志系统审计

### ✅ 当前日志覆盖

| 类别 | 方法 | 覆盖场景 |
|------|------|----------|
| 通用 | `log()` | PowerManager enable/disable |
| 状态转换 | `stateTransition()` | 所有 transition() 调用 |
| 用户操作 | `userAction()` | pause/resume/triggerBreakNow/skipBreak |
| 系统事件 | `systemEvent()` | sleep/wake/screenChange |
| UI 事件 | `uiEvent()` | overlay show/hide, popover show/hide, activationPolicy 变化 |

### ❗ 缺失的关键日志

| # | 缺失日志 | 影响 | 建议添加位置 |
|---|----------|------|-------------|
| 1 | SettingsStore 值变更 | 无法追踪配置变化 | SettingsStore.swift didSet |
| 2 | TimerEngine 计算结果 | 无法调试时间问题 | TimerEngine.swift remainingTime() |
| 3 | OverlayManager 窗口创建/复用 | 无法追踪窗口生命周期 | OverlayManager.swift show() |
| 4 | SoundManager 播放/跳过 | 无法追踪声音行为 | SoundManager.swift playBreakEndSound() |
| 5 | PopoverView 用户交互 | 无法追踪 UI 操作 | PopoverView.swift 按钮回调 |
| 6 | MainWindowView 设置修改 | 无法追踪配置变更 | MainWindowView.swift onChange |
| 7 | AppState 初始化 | 无法追踪启动状态 | StateMachine.swift init() — 已有但可增强 |
| 8 | checkAutoTransition 检查结果 | 无法追踪自动转换决策 | StateMachine.swift checkAutoTransition() |

### ❗ 日志分散问题
- ✅ Logger 是统一入口，所有日志都通过 Logger 方法
- ⚠️ 但日志调用分散在各模块中，没有统一的日志策略（如哪些场景必须记录）
- ⚠️ 缺少结构化日志字段（如 stateFrom/stateTo/duration 等），不利于后续分析

---

## ⚠️ 十、潜在问题扫描

### 1. 逻辑 Bug 风险点

| # | 文件 | 行号 | 问题描述 | 影响 | 修复建议 |
|---|------|------|----------|------|----------|
| L1 | StateMachine.swift | 60-61 | `resume()` 中 `case .paused` 嵌套 paused 时，回退到 focusing(endTime: Date.now + focusDuration)，丢弃了原始 remaining | 边缘情况：如果 paused 嵌套 paused（理论上不应发生），恢复时间不正确 | 添加 guard 防止 paused 嵌套 paused，或在 pause() 中展平嵌套 |
| L2 | StateMachine.swift | 92-96 | `handleSleep()` 只在 `!isPaused` 时 pause。如果 sleep 通知丢失，wake 后不会 resume | 状态卡在 focusing/resting，endTime 已过期 | 在 handleWake() 中添加对非 paused 状态的检查，如果 endTime 已过期则触发 checkAutoTransition |
| L3 | PopoverView.swift | 6 | `@State keepAwake` 是本地副本，与 SettingsStore.shared 不同步 | 如果在 MainWindowView 修改 keepAwake，PopoverView 显示不一致 | 改为直接读取 SettingsStore.shared.keepAwake |
| L4 | AppDelegate.swift | 85-93, 102-106 | `willCloseNotification` 和 `windowWillClose()` 都设置 `.accessory`，导致重复执行 | 日志重复，activationPolicy 切换两次 | 移除其中一个（建议保留 delegate 方法，移除 notification observer） |
| L5 | OverlayManager.swift | 22-23 | `onHide` 回调直接 orderOut window，绕过 OverlayManager.hide() | 管理不统一，可能跳过日志 | onHide 应调用 OverlayManager.hide() 或统一方法 |
| L6 | MenuBarController.swift | 16 | `statusItem` 长度固定 80，但内容是 image + title，不同状态可能溢出或留白 | 菜单栏显示不美观 | 使用 NSStatusItem.variableLength 或根据内容动态调整 |

### 2. 架构问题（高优先级）

| # | 文件 | 问题 | 影响 | 修复建议 |
|---|------|------|------|----------|
| A1 | StateMachine.swift | StateMachine 是"上帝对象"，持有 5 个子模块 | 高耦合，难以测试和扩展 | 将子模块注入而非持有，或引入 ServiceContainer |
| A2 | MenuBarController.swift | Timer 驱动 checkAutoTransition 的职责在 UI 层 | 状态转换逻辑分散，UI 层承担了核心职责 | 将 Timer 移入 StateMachine 或独立的 TimerScheduler |
| A3 | 全局 | UI 直接操作 StateMachine 方法 | UI 与核心逻辑紧耦合 | 引入 ViewModel/Intent 层，UI 只发送意图 |
| A4 | 全局 | remainingText 计算逻辑重复 4 处 | 维护成本高，修改需同步 4 处 | 提取为共享的 TimeFormatter 工具 |
| A5 | MenuBarView.swift | 死代码 | 代码库噪音 | 删除 |

### 3. 可维护性问题

| # | 文件 | 问题 | 影响 | 修复建议 |
|---|------|------|------|----------|
| M1 | StateMachine.swift | transition() 是 internal，任何同模块代码可调用 | 未来可能绕过语义方法直接调用 | 改为 private |
| M2 | SettingsStore.swift | 验证逻辑在 UI 层而非 Model 层 | 新增设置入口可能绕过验证 | 在 SettingsStore setter 中添加验证 |
| M3 | OverlayManager.swift | stateMachine 是 weak var + force unwrap | 潜在崩溃风险 | 改为 weak var + guard let |
| M4 | MenuBarController.swift | drawRingImage() 在 Controller 中 | 职责不清，难以复用 | 提取为独立的 ImageRenderer |
| M5 | 全局 | 无单元测试 | 无法验证核心逻辑正确性 | 至少为 StateMachine/TimerEngine 添加测试 |

### 4. 扩展困难点

| # | 问题 | 影响 | 修复建议 |
|---|------|------|----------|
| E1 | AppState 是 enum，添加新状态需修改所有 switch | 扩展性差 | 考虑使用协议+结构体，或确保所有 switch 有 default |
| E2 | StateMachine 持有所有子模块，添加新功能需修改 StateMachine | 违反开闭原则 | 使用依赖注入 + 协议 |
| E3 | UI 直接引用 StateMachine，添加新 UI 需了解内部结构 | UI 与核心耦合 | 引入 ViewModel 层 |
| E4 | OverlayView 硬编码中文文本 | 国际化困难 | 使用 Localizable.strings |
| E5 | SoundManager 只支持一种声音 | 扩展困难 | 支持声音配置 |

---

## 🚀 十一、重构建议（按优先级排序）

### P0 — 必须立即修复

| # | 建议 | 涉及文件 | 原因 |
|---|------|----------|------|
| P0-1 | 将 Timer 驱动 checkAutoTransition 从 MenuBarController 移入 StateMachine | MenuBarController.swift, StateMachine.swift | 核心逻辑不应在 UI 层，当前如果 MenuBar 未初始化，状态不会自动转换 |
| P0-2 | 修复 PopoverView @State keepAwake 与 SettingsStore 不同步 | PopoverView.swift | 可能导致 UI 显示与实际设置不一致 |
| P0-3 | 修复 OverlayManager.show() 中 stateMachine force unwrap | OverlayManager.swift:17 | 潜在崩溃风险 |
| P0-4 | 修复 AppDelegate activationPolicy 重复设置 | AppDelegate.swift | 逻辑冗余，日志混乱 |

### P1 — 强烈建议

| # | 建议 | 涉及文件 | 原因 |
|---|------|----------|------|
| P1-1 | 将 StateMachine 拆分为状态机 + 服务容器 | StateMachine.swift | 降低耦合，提高可测试性 |
| P1-2 | 引入 ViewModel 层，UI 通过 ViewModel 交互 | PopoverView/OverlayView/MainWindowView | 解耦 UI 与核心逻辑 |
| P1-3 | 提取 remainingText 为共享 TimeFormatter | 4 个文件 | 消除重复代码 |
| P1-4 | 将 transition() 改为 private | StateMachine.swift | 防止绕过语义方法 |
| P1-5 | 在 SettingsStore setter 中添加验证 | SettingsStore.swift | 防止无效值写入 |
| P1-6 | 添加 handleWake 对非 paused 状态的处理 | StateMachine.swift | 防止 sleep 通知丢失后状态卡住 |
| P1-7 | 统一 OverlayManager 的 hide 路径 | OverlayManager.swift, OverlayView.swift | 确保所有 hide 操作经过统一入口 |
| P1-8 | 添加核心模块单元测试 | 新建 Tests/ | 确保状态转换和时间计算正确性 |

### P2 — 优化项

| # | 建议 | 涉及文件 | 原因 |
|---|------|----------|------|
| P2-1 | 删除 MenuBarView.swift 死代码 | MenuBarView.swift | 代码整洁 |
| P2-2 | 提取 drawRingImage 为独立工具 | MenuBarController.swift | 职责分离 |
| P2-3 | 增强 Logger 覆盖范围 | 多个文件 | 便于调试 |
| P2-4 | 使用 NSStatusItem.variableLength | MenuBarController.swift | 防止宽度问题 |
| P2-5 | PowerManager activityToken 使用具体类型 | PowerManager.swift | 类型安全 |
| P2-6 | 国际化支持 | OverlayView/PopoverView | 可扩展性 |
| P2-7 | SoundManager 支持自定义声音 | SoundManager.swift | 可扩展性 |
| P2-8 | 添加结构化日志字段 | Logger.swift | 便于日志分析 |

---

## 🎯 十二、最终输出总结

### 1. 项目健康度评分：**62 / 100**

| 维度 | 得分 | 满分 | 说明 |
|------|------|------|------|
| 架构合理性 | 12 | 20 | 模块划分基本清晰，但 StateMachine 是上帝对象，UI 层承担了核心职责 |
| 状态管理 | 14 | 20 | AppState 设计合理，状态转换基本正确，但存在边缘风险 |
| 时间系统 | 16 | 20 | Date+endTime 方案正确，sleep/wake 基本可靠，存在通知丢失风险 |
| UI 架构 | 8 | 15 | 功能完整但反模式多，UI 直接操作核心逻辑 |
| 代码质量 | 8 | 15 | 代码整洁但重复多，死代码存在，验证逻辑位置不当 |
| 可维护性 | 4 | 10 | 无测试，核心逻辑分散，修改风险高 |
| **总分** | **62** | **100** | |

### 2. 是否适合继续扩展：**有条件的是**

**原因**：
- ✅ 核心状态机设计合理，AppState enum 清晰表达业务语义
- ✅ 时间系统基于 Date+endTime，天然正确
- ✅ SettingsStore 单例统一了持久化入口
- ⚠️ 但当前架构下，每新增一个功能都需要修改 StateMachine（上帝对象）
- ⚠️ UI 与核心逻辑紧耦合，新增 UI 需了解内部结构
- ⚠️ 无测试覆盖，重构风险高

**前提条件**：在继续扩展前，应先完成 P0 和 P1 级别重构，特别是引入 ViewModel 层和拆分 StateMachine。

### 3. 是否存在"必须重构"的模块

**是**，以下模块必须重构：

| 模块 | 原因 | 优先级 |
|------|------|--------|
| **StateMachine** | 上帝对象，持有 5 个子模块，既是状态机又是服务容器 | P1-1 |
| **MenuBarController** | Timer 驱动 checkAutoTransition 的核心逻辑不应在 UI 层 | P0-1 |
| **PopoverView** | 直接操作 StateMachine + SettingsStore + PowerManager，UI 与核心完全耦合 | P1-2 |

---

> 审计完成。本报告基于 2026-05-04 代码快照，所有问题定位均基于实际代码分析。
