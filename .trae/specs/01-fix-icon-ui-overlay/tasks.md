# Tasks

- [x] Task 1: 重新生成天蓝色应用图标
  - [x] 1.1: 编写 Swift 脚本，生成天蓝色基调 1024x1024 图标（蓝白渐变背景 + 白色时钟图案）
  - [x] 1.2: 运行脚本生成 PNG 到 AppIcon.appiconset 目录，替换旧图标
  - [x] 1.3: 确认 Contents.json 正确引用新图标文件
  - [x] 1.4: 清理临时脚本

- [x] Task 2: 修复 Overlay 休息结束后立即消失
  - [x] 2.1: StateMachine.swift — resting→focusing 切换时将 `overlayManager.hideAnimated()` 改为 `overlayManager.hide()`
  - [x] 2.2: OverlayManager.swift — 移除 `hideAnimated()` 方法
  - [x] 2.3: OverlayView.swift — 跳过按钮保留 0.3 秒短淡出（用户主动操作，不露出专注倒计时）

- [x] Task 3: Popover 排版美化 + 新增屏幕常亮开关
  - [x] 3.1: PopoverView — 添加"屏幕常亮"Toggle，绑定 `SettingsStore.shared.keepAwake`，onChange 调用 `stateMachine.powerManager.update()`
  - [x] 3.2: PopoverView — 美化排版：状态图标 + 标签更醒目、倒计时更大、按钮间距统一、Divider 分区
  - [x] 3.3: PopoverView — 统一按钮风格，使用 `.buttonStyle(.bordered)` 或自定义样式

- [x] Task 4: 主窗口排版美化
  - [x] 4.1: MainWindowView — 通用标签页：统一 Section 间距、Slider 标签更清晰、TextField 对齐
  - [x] 4.2: MainWindowView — 调试标签页：信息排版更整洁
  - [x] 4.3: MainWindowView — 整体窗口最小尺寸调整，确保控件不拥挤

- [x] Task 5: 构建验证
  - [x] 5.1: `xcodebuild` 编译零错误
  - [x] 5.2: 确认 `hideAnimated` 无残留调用
  - [x] 5.3: 确认 Popover 包含屏幕常亮 Toggle

# Task Dependencies
- Task 2 独立
- Task 3 独立
- Task 4 独立
- Task 1 独立
- Task 5 依赖 Task 1-4 完成
