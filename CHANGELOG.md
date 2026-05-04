# Xiuxi 修改记录

## 2026-05-03 — #12 统一 App Icon 与 Popover 设计风格
- 重新设计 App Icon：浅灰白渐变背景 + 蓝色进度环 + 深灰色时钟指针，与参考图一致
- 重写 PopoverView：顶部状态标签（带彩色圆点指示器）、大号倒计时数字、圆形进度环、操作按钮、设置区域
- Popover 支持亮/暗色模式自适应
- 菜单栏 StatusItem 使用蓝色圆环图标替代 emoji
- Spec: `.trae/specs/12-unify-icon-popover-design/`

## 2026-05-02 — #08 设计新 App Icon + 项目修改记录文档
- 重新设计应用图标：柔和天蓝渐变 + 圆形进度环 + 中心点，极简现代风格
- 创建 CHANGELOG.md 项目修改记录文档
- 为 .trae/specs 目录添加顺序编号前缀
- Spec: `.trae/specs/08-design-new-icon-add-changelog/`

## 2026-05-02 — #07 修复 Dock 图标显示（手动 icns 方案）
- 发现 asset catalog 编译器生成的 icns 仅包含 16x16 和 128x128，缺少大尺寸
- 改用手动创建 AppIcon.icns（1.2MB，10 个尺寸），绕过 actool
- 删除 AppIcon.appiconset，创建 Xiuxi/Info.plist 包含 CFBundleIconFile
- 添加 PBXFileSystemSynchronizedBuildFileExceptionSet 排除 Info.plist 被复制到 Resources
- Spec: `.trae/specs/07-fix-dock-icon-universal-format/`

## 2026-05-02 — #06 暂停支持立刻休息 + Popover 按钮同行 + Dock 图标修复
- triggerBreakNow() 支持暂停状态调用（isFocusing || isPaused）
- 休息结束后自动开始新的专注循环
- Popover "打开主窗口"和"退出"按钮合并到同一行
- INFOPLIST_KEY_LSUIElement 从 YES 改为 NO
- Spec: `.trae/specs/06-fix-paused-break-popover-layout-dock-icon/`

## 2026-05-02 — #05 Popover 布局优化 + Dock 图标修复 + 主窗口单位位置调整
- Popover 暂停状态同时显示"继续"和"立刻休息"按钮
- 移除所有 AppIcon 图标文件 alpha 通道（使用 Pillow RGBA→RGB）
- 主窗口时间输入框与单位标签互换位置（输入框在左，单位在右）
- Spec: `.trae/specs/05-optimize-popover-fix-icon-swap-unit/`

## 2026-05-02 — #04 修复程序坞图标 + 音效触发逻辑
- 补全 AppIcon.appiconset 的 Contents.json 图标尺寸条目
- 从 1024x1024 源图生成各尺寸图标文件
- 移除专注时间结束时的音效播放，仅保留休息时间自然结束时播放
- Spec: `.trae/specs/04-fix-dock-icon-sound-logic/`

## 2026-05-02 — #03 UI 术语统一
- 菜单栏 StatusItem 使用固定宽度，等宽字体
- 时间格式统一为 MM:SS（含前导零）
- Popover 点击外部自动关闭
- Overlay 进入/退出有渐变动画
- immediateBreak 重命名为 triggerBreakNow
- Spec: `.trae/specs/03-fix-ui-terminology/`

## 2026-05-02 — #02 Overlay 闪烁修复 + 标签页合并 + TextField 输入
- OverlayView 使用 TimelineView 驱动倒计时，消除闪烁
- "时间配置"与"行为设置"合并为"通用"标签页
- 专注时长和休息时长支持 TextField 直接输入
- Spec: `.trae/specs/02-fix-overlay-flicker-merge-tabs/`

## 2026-05-02 — #01 图标 + UI + Overlay 优化
- 应用图标使用天蓝色基调
- 休息结束后 Overlay 立即消失（无渐变动画）
- Popover 添加"屏幕常亮"Toggle 开关
- 主窗口通用标签页排版美化
- Spec: `.trae/specs/01-fix-icon-ui-overlay/`
