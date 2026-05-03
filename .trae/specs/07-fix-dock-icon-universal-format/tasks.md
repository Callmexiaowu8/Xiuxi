# Tasks

- [x] Task 1: 重新生成 1024x1024 RGBA 图标文件
  - [x] 1.1: 从 icon-512@2x.png 转换为 RGBA 格式，保存为 AppIcon.png

- [x] Task 2: 更新 Contents.json 为 Xcode 14+ 单一图标格式
  - [x] 2.1: 尝试 universal/macos/1024x1024 格式（未生效，actool 不生成 icns）
  - [x] 2.2: 改用手动创建 .icns 文件方案：使用 sips + iconutil 生成完整 AppIcon.icns
  - [x] 2.3: 删除 AppIcon.appiconset 目录（避免 actool 生成不完整 icns 覆盖手动文件）
  - [x] 2.4: 创建 Xiuxi/Info.plist 包含 CFBundleIconFile 和 CFBundleIconName
  - [x] 2.5: 添加 INFOPLIST_FILE 构建设置指向 Xiuxi/Info.plist
  - [x] 2.6: 移除 ASSETCATALOG_COMPILER_APPICON_NAME 构建设置
  - [x] 2.7: 添加 PBXFileSystemSynchronizedBuildFileExceptionSet 排除 Info.plist 被复制到 Resources

- [x] Task 3: 构建验证
  - [x] 3.1: `xcodebuild` 编译零错误
  - [x] 3.2: 编译后的 AppIcon.icns 包含所有尺寸（16/32/128/256/512 及 @2x）
  - [x] 3.3: Info.plist 包含 CFBundleIconFile=AppIcon, CFBundleIconName=AppIcon, LSUIElement=false
  - [x] 3.4: Resources 目录无多余 Info.plist 文件

# Task Dependencies
- Task 1 和 Task 2 顺序执行
- Task 3 依赖 Task 1 和 Task 2 完成
