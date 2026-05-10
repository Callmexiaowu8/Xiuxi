# Tasks

- [x] Task 1: 在 AppDelegate 中关闭 SwiftUI 自动创建的空白窗口
  - [x] SubTask 1.1: 在 `applicationDidFinishLaunching` 方法中，在 `NSApp.setActivationPolicy(.accessory)` 之后，遍历 `NSApp.windows` 并关闭所有非 OverlayWindow 类型的窗口（排除手动创建的 mainWindow 和 OverlayWindow）
  - [x] SubTask 1.2: 编译验证

- [x] Task 2: 保护 windowWillClose delegate 不被 SwiftUI 窗口误触发
  - [x] SubTask 2.1: 在 `windowWillClose` 方法中添加窗口身份检查，仅当关闭的窗口是 `mainWindow` 时才执行激活策略切换和 mainWindow 重置逻辑
  - [x] SubTask 2.2: 编译验证

- [x] Task 3: 构建验证与功能测试
  - [x] SubTask 3.1: 执行项目完整构建，确认无编译错误
  - [x] SubTask 3.2: 验证启动时无空白窗口
  - [x] SubTask 3.3: 验证首次启动时主窗口正常显示
  - [x] SubTask 3.4: 验证手动打开设置窗口功能正常
  - [x] SubTask 3.5: 验证关闭设置窗口后激活策略正确切换

# Task Dependencies
- Task 1 和 Task 2 无依赖，可并行执行
- Task 3 依赖 Task 1 和 Task 2
