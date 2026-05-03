# Tasks

- [x] Task 1: 修复 Dock 图标显示异常
  - [x] 1.1: 使用 Python Pillow 移除所有 icon-*.png 文件的 alpha 通道（sips 方式无效，改用 Pillow RGBA→RGB 合成白色背景）
  - [x] 1.2: 验证所有图标文件 hasAlpha 为 false
  - [x] 1.3: 删除不再引用的旧 AppIcon.png 文件

- [x] Task 2: 重新设计 PopoverView 按钮布局
  - [x] 2.1: 修改暂停状态下的按钮显示：同时显示"继续"和"立刻休息"按钮
  - [x] 2.2: 统一按钮风格和布局排版，确保视觉美观操作便捷
  - [x] 2.3: 调整 Popover 内容高度以适配新布局（320→360）

- [x] Task 3: 主窗口时间输入框与单位标签互换位置
  - [x] 3.1: 专注时长区域：TextField 在左，"分钟" Text 在右
  - [x] 3.2: 休息时长区域：TextField 在左，"秒" Text 在右
  - [x] 3.3: 移除 TextField 的 placeholder 单位文字

- [x] Task 4: 构建验证
  - [x] 4.1: `xcodebuild` 编译零错误
  - [x] 4.2: 确认 Popover 暂停状态显示"继续"+"立刻休息"按钮
  - [x] 4.3: 确认主窗口时间单位在输入框右侧

# Task Dependencies
- Task 1、Task 2、Task 3 独立，可并行执行
- Task 4 依赖 Task 1-3 完成
