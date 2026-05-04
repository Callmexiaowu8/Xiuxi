# Tasks

- [x] Task 1: CountdownRingView 支持副标题
  - [x] 1.1: 新增可选 `subtitle: String?` 参数
  - [x] 1.2: 在 `drawTimeText` 方法中，当 subtitle 不为 nil 时在时间文字下方绘制副标题

- [x] Task 2: PopoverView 界面优化
  - [x] 2.1: "保持常亮" Toggle 改为图标按钮（sun.max / sun.min）
  - [x] 2.2: "进入主窗口"改为"设置"（gearshape 图标）
  - [x] 2.3: 统一"设置"和"退出应用"按钮图标大小（32x32, 18pt）
  - [x] 2.4: "已暂停"/"保持专注"/"休息中"文字移入圆环内（通过 subtitle 参数）
  - [x] 2.5: 移除圆环外部的 stateLabel Text
  - [x] 2.6: 底部按钮增大高度（44pt），更醒目

- [x] Task 3: 核实菜单栏与 Popover 时间同步
  - [x] 3.1: 确认 MenuBarController 使用对齐整秒的定时器
  - [x] 3.2: 确认 PopoverView 使用 TimelineView(.periodic)
  - [x] 3.3: 确认两者时间计算逻辑一致（timerEngine.remainingTime）

- [x] Task 4: 构建验证
  - [x] 4.1: `xcodebuild` 编译零错误

# Task Dependencies
- Task 1 和 Task 2 顺序执行（Task 2 依赖 Task 1）
- Task 3 独立
- Task 4 依赖 Task 1-3 完成
