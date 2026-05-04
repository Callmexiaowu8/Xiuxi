# Tasks

- [x] Task 1: 重新设计并生成 App Icon
  - [x] 1.1: 使用 Python Pillow 编写脚本生成 1024x1024 新图标（白色渐变背景 + 蓝色圆环 + 中心时钟图标）
  - [x] 1.2: 从源图生成 .iconset 目录全部 10 个尺寸（16/32/128/256/512 及 @2x 版本）
  - [x] 1.3: 使用 iconutil 工具生成 AppIcon.icns 并替换现有文件

- [x] Task 2: 创建 CountdownRingView 倒计时圆环组件
  - [x] 2.1: 在 UI/Popover/ 目录下创建 CountdownRingView.swift
  - [x] 2.2: 实现 SwiftUI Canvas 绘制圆形进度条（蓝色渐变、8pt 线宽、圆角端点）
  - [x] 2.3: 添加中心时钟图标（使用 SF Symbol 或自定义绘制）
  - [x] 2.4: 实现进度绑定和动画效果（平滑过渡）
  - [x] 2.5: 支持亮色/暗色模式自适应颜色（背景轨道颜色）

- [ ] Task 3: 重写 PopoverView 四段式布局
  - [ ] 3.1: 重构 PopoverView.swift 为四段式垂直布局（VStack spacing: 16）
  - [ ] 3.2: 实现第一段 - 状态区（蓝点 + 状态文字："专注中"/"休息中"/"已暂停"）
  - [ ] 3.3: 实现第二段 - 时间显示区（48pt 等宽字体，居中显示 MM:SS）
  - [ ] 3.4: 实现第三段 - 倒计时圆环区（集成 CountdownRingView，120x120pt）
  - [ ] 3.5: 实现第四段 - 操作与设置区（暂停/休息按钮 + 屏幕常亮 Toggle + 主窗口/退出菜单项）
  - [ ] 3.6: 调整整体样式：padding、宽度 280pt、Divider 分隔、颜色适配亮色/暗色模式
  - [ ] 3.7: 移除原有的 TimelineView 和秒表样式代码

- [x] Task 4: 更新菜单栏显示
  - [x] 4.1: 修改 MenuBarController.swift 的 updateStatusTitle() 方法
  - [x] 4.2: 更新图标为时钟 emoji "⏱"，格式改为 "⏱ 01:39"
  - [x] 4.3: 验证菜单栏显示正常，时间同步更新

- [ ] Task 5: 构建验证与测试
  - [ ] 5.1: 运行 xcodebuild 编译项目，确保零错误零警告
  - [ ] 5.2: 验证 App Icon 在 Dock 中正确显示（无边缘留白、圆环清晰）
  - [ ] 5.3: 验证 Popover 四段式布局完整显示（状态→时间→圆环→操作）
  - [ ] 5.4: 验证倒计时圆环动态更新（进度递减、动画流畅）
  - [ ] 5.5: 验证亮色模式下所有 UI 元素正常显示
  - [ ] 5.6: 验证暗色模式下所有 UI 元素自适应且可读
  - [ ] 5.7: 验证菜单栏显示 "⏱ 01:39" 格式，时间每秒同步更新
  - [ ] 5.8: 验证暂停/继续/休息按钮功能正常
  - [ ] 5.9: 验证屏幕常亮开关功能正常
  - [ ] 5.10: 验证主窗口和退出按钮功能正常

# Task Dependencies
- Task 1 (App Icon) 独立，可与 Task 2/3/4 并行
- Task 2 (CountdownRingView) 必须在 Task 3 (PopoverView) 之前完成
- Task 3 (PopoverView) 可在 Task 2 完成后开始
- Task 4 (菜单栏) 独立，可与 Task 2/3 并行
- Task 5 (验证) 依赖 Task 1-4 全部完成
