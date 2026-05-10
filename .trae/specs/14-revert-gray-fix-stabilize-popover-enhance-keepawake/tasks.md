# Tasks

- [x] Task 1: 回退 Popover 灰暗修复代码
  - [x] 1.1: MenuBarController — 移除 `needsLayout` 和 `layoutSubtreeIfNeeded()` 两行

- [x] Task 2: 修复 Popover 位置位移
  - [x] 2.1: MenuBarController — 将 `NSStatusItem.variableLength` 改为固定宽度 90pt

- [x] Task 3: 增强保持常亮按钮视觉反馈
  - [x] 3.1: PopoverView — 常亮按钮添加圆形背景（开启时蓝色圆形背景+白色图标，关闭时透明+灰色边框）
  - [x] 3.2: 添加缩放动画（开启时 scale 1.0，关闭时 scale 0.9，0.15s easeInOut）

- [x] Task 4: 构建验证
  - [x] 4.1: `xcodebuild` 编译零错误

# Task Dependencies
- Task 1、2、3 独立，可并行执行
- Task 4 依赖 Task 1-3 完成
