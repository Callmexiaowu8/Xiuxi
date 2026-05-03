# Tasks

- [x] Task 1: 修复 AppIcon 在 Dock 中不显示的问题
  - [x] 1.1: 从现有 1024x1024 源图生成 macOS 所需的各尺寸图标文件（16、32、128、256、512 的 1x 和 2x），移除 alpha 通道
  - [x] 1.2: 更新 Contents.json，补全所有图标尺寸条目（icon-16.png, icon-16@2x.png, icon-32.png, icon-32@2x.png, icon-128.png, icon-128@2x.png, icon-256.png, icon-256@2x.png, icon-512.png, icon-512@2x.png）
  - [x] 1.3: 验证图标文件格式正确（无 alpha 通道，PNG 格式）

- [x] Task 2: 修复音效触发逻辑
  - [x] 2.1: StateMachine.swift — 在 `checkAutoTransition()` 的 `case .focusing:` 分支中移除 `soundManager.playBreakEndSound()` 调用
  - [x] 2.2: 确认 `case .resting:` 分支保留 `soundManager.playBreakEndSound()` 调用
  - [x] 2.3: 确认 `skipBreak()` 方法不调用音效（已正确）

- [x] Task 3: 构建验证
  - [x] 3.1: `xcodebuild` 编译零错误
  - [x] 3.2: 确认 focusing→resting 切换不播放音效
  - [x] 3.3: 确认 resting→focusing 切换播放音效

# Task Dependencies
- Task 1 和 Task 2 独立，可并行执行
- Task 3 依赖 Task 1 和 Task 2 完成
