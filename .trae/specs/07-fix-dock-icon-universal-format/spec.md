# 修复 Dock 图标显示 Spec

## Why
编译后的 AppIcon.icns 仅包含 16x16 和 128x128 两种尺寸，缺少 Dock 所需的 256x256 和 512x512 尺寸，导致 Dock 无法正确渲染图标。根因是 Contents.json 使用了旧版多尺寸条目格式，Xcode 14+ 的 asset catalog 编译器未能正确处理，仅生成了部分尺寸。

## What Changes
- 将 AppIcon.appiconset 的 Contents.json 改为 Xcode 14+ 的单一图标格式（`idiom: "universal"`, `platform: "macos"`, `size: "1024x1024"`）
- 使用原始 1024x1024 图标文件（RGBA，含 alpha 通道）作为唯一图标源
- 删除不再需要的多尺寸 icon-*.png 文件

## Impact
- Affected code:
  - `AppIcon.appiconset/Contents.json` — 改为单一图标条目格式
  - `AppIcon.appiconset/` — 仅保留一个 1024x1024 图标文件，删除 icon-*.png

## ADDED Requirements

### Requirement: 使用 Xcode 14+ 单一图标格式
AppIcon.appiconset SHALL 使用 Xcode 14+ 的单一 1024x1024 图标格式，Contents.json 仅包含一个图标条目，idiom 为 "universal"，platform 为 "macos"，size 为 "1024x1024"。Xcode 将自动生成所有所需尺寸。

#### Scenario: Dock 显示图标
- **WHEN** 应用以 `.regular` activationPolicy 运行
- **THEN** Dock 中正确显示应用图标

## MODIFIED Requirements

### Requirement: AppIcon.appiconset 图标配置
Contents.json SHALL 使用以下格式替代当前的多尺寸条目：
```json
{
  "images" : [
    {
      "filename" : "AppIcon.png",
      "idiom" : "universal",
      "platform" : "macos",
      "size" : "1024x1024"
    }
  ],
  "info" : {
    "author" : "xcode",
    "version" : 1
  }
}
```

## REMOVED Requirements

无
