# Tasks

- [x] Task 1: 重设计 PopoverView 四段式原生布局
  - [x] 1.1: 重写 PopoverView，实现 4 段布局结构（状态区、主操作区、设置区、次要操作区）
  - [x] 1.2: 状态区：左侧小图标+状态文字，下方大号等宽倒计时（最大视觉权重）
  - [x] 1.3: 主操作区：1–2 个文本/无边框按钮水平排列（暂停/继续、立刻休息）
  - [x] 1.4: 设置区：Toggle 开关（标签左对齐，开关右对齐），包含"屏幕常亮"
  - [x] 1.5: 次要操作区：文本样式菜单项（"打开主窗口"、"退出"），退出用 secondary 色
  - [x] 1.6: 区域间使用细 Divider 或间距分隔，整体紧凑（宽度 260–280pt）
  - [x] 1.7: 使用系统颜色，状态文字可带微妙色彩暗示，计时器居中

- [x] Task 2: 修复菜单栏与 Popover 计时 1 秒误差
  - [x] 2.1: 移除 PopoverView 中的 TimelineView，改为由 StateMachine 的 objectWillChange 驱动刷新
  - [x] 2.2: 在 MenuBarController 的 Timer 回调中触发 StateMachine 的 advanceTick()，使 PopoverView 基于同一时刻的 remainingTime 刷新
  - [x] 2.3: 验证菜单栏标题和 Popover 倒计时在同一秒内显示一致

- [x] Task 3: 重新设计 App Icon（无边缘留白）
  - [x] 3.1: 使用 Python Pillow 生成 1024x1024 新图标：内容填满圆角方形、无边缘留白、圆形进度环+中心焦点+微妙番茄暗示、内阴影/高光深度感、柔和蓝色系配色
  - [x] 3.2: 从 1024x1024 源图生成 .iconset 目录（10 个尺寸）
  - [x] 3.3: 使用 iconutil 生成 AppIcon.icns 并替换

- [x] Task 4: 构建验证
  - [x] 4.1: `xcodebuild` 编译零错误
  - [x] 4.2: Popover 显示四段式布局，视觉层次清晰
  - [x] 4.3: 菜单栏与 Popover 计时同步，无 1 秒差异
  - [x] 4.4: App Icon 无边缘留白，在 Dock 中显示正常

# Task Dependencies
- Task 1 和 Task 2 有依赖：Task 2 的计时同步修改影响 PopoverView 的刷新机制，应在 Task 1 重设计时一并处理
- Task 3 独立，可与 Task 1/2 并行
- Task 4 依赖 Task 1-3 全部完成
