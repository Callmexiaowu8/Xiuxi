# 设计新 App Icon + 项目修改记录文档 Spec

## Why
当前应用图标视觉效果不够突出，需要重新设计一个符合 macOS 原生风格的极简图标；项目缺少统一的修改记录文档，`.trae/specs` 目录中的规范文档缺少顺序标记。

## What Changes
- 使用 Python Pillow 生成全新的 1024x1024 App Icon（柔和天蓝渐变 + 圆形进度环 + 中心点）
- 替换现有 AppIcon.icns 文件
- 创建 `CHANGELOG.md` 项目修改记录文档
- 为 `.trae/specs` 目录中的每个规范目录添加顺序编号前缀

## Impact
- Affected files:
  - `Xiuxi/AppIcon.icns` — 替换为新图标
  - `CHANGELOG.md` — 新增修改记录文档
  - `.trae/specs/` — 目录重命名添加编号前缀

## ADDED Requirements

### Requirement: 新 App Icon 设计
应用图标 SHALL 为 macOS 原生风格圆角方形，采用柔和天蓝渐变背景，中心为圆形进度环与中心点元素，极简现代，符合 Apple HIG。

#### Scenario: 图标视觉效果
- **WHEN** 用户在 Dock 或 Launchpad 中看到应用图标
- **THEN** 图标呈现柔和天蓝渐变背景，中心有圆形进度环和中心点，极简现代

#### Scenario: 小尺寸清晰度
- **WHEN** 图标在 16x16 或 32x32 尺寸下显示
- **THEN** 进度环和中心点仍可识别

### Requirement: 项目修改记录文档
项目根目录 SHALL 包含 `CHANGELOG.md` 文件，记录每次项目修改的日期、内容和涉及的 spec 目录。

#### Scenario: 查看修改历史
- **WHEN** 开发者打开 CHANGELOG.md
- **THEN** 可按时间顺序查看所有修改记录，每条记录包含日期、修改摘要和对应 spec 路径

### Requirement: Spec 目录顺序编号
`.trae/specs/` 目录中的每个规范目录 SHALL 添加顺序编号前缀（如 `01-fix-icon-ui-overlay`），便于按时间顺序查看。

#### Scenario: 查看 specs 目录
- **WHEN** 开发者浏览 `.trae/specs/` 目录
- **THEN** 目录按编号顺序排列，反映修改的时间先后

## MODIFIED Requirements

### Requirement: AppIcon.icns 图标文件
AppIcon.icns SHALL 使用新设计的图标替换，包含全部 10 个尺寸（16/32/128/256/512 及 @2x）。

## REMOVED Requirements

无
