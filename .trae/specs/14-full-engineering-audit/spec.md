# macOS 项目全量工程审计 Spec

## Why
项目经过多轮迭代（13+ specs），代码已出现职责边界模糊、状态管理隐患、时间系统风险等问题。需要基于当前代码实际状况进行一次系统性审计，输出具体到文件/类/方法级别的问题清单与重构建议。

## What Changes
- 输出当前项目真实架构分析（非理想架构）
- 输出各模块职责与边界分析
- 输出状态机与核心逻辑审计结果
- 输出时间系统审计结果
- 输出 Overlay 系统审计结果
- 输出 UI 架构审计结果
- 输出电源管理/声音/持久化/日志系统审计结果
- 输出潜在问题扫描（具体到文件/行号）
- 输出重构建议（按优先级排序）
- 输出最终健康度评分与总结

## Impact
- Affected specs: 无（纯审计，不修改代码）
- Affected code: 全部源文件（只读分析）

## ADDED Requirements

### Requirement: 项目结构分析
系统 SHALL 输出完整项目目录树（文件级），识别核心模块及其职责，判断架构类型（MVVM/MVC/混合），标注职责混乱处。

### Requirement: 状态机与核心逻辑审计
系统 SHALL 分析：
1. AppState 枚举设计是否合理
2. StateMachine 状态转换是否正确（focusing→resting→focusing, pause→resume, skip→focusing, triggerBreakNow→resting）
3. 是否存在手动直接修改 state 绕过统一入口
4. 是否存在多处 if 判断状态而非状态驱动
5. 状态与 UI 是否可能不同步

### Requirement: 时间系统审计
系统 SHALL 确认：
1. 是否使用 Date + endTime（而非 Timer 计数）
2. sleep/wake 后时间恢复是否正确
3. pause/resume 时间计算是否正确
4. 是否存在时间漂移风险
5. 必须指出任何可能导致"时间错乱"的代码位置

### Requirement: Overlay 系统审计
系统 SHALL 检查：
1. 每个 NSScreen 是否一个 window
2. window 是否被重复创建
3. 是否存在泄漏风险
4. window.level 是否正确
5. 是否跨 Space
6. overlay show/hide 是否统一管理
7. 是否存在 window 残留/未释放

### Requirement: UI 架构审计
系统 SHALL 检查：
1. MenuBar NSStatusItem 使用是否正确
2. Popover 是否为 transient、能否点击外部关闭、状态是否实时同步
3. 主窗口是否单实例、activationPolicy 切换是否正确
4. SwiftUI View 内是否直接写业务逻辑
5. View 是否直接修改状态机
6. 是否存在多处重复 UI 状态

### Requirement: 电源管理审计
系统 SHALL 检查 ProcessInfo.beginActivity/endActivity 配对是否正确，是否存在泄漏。

### Requirement: 声音系统审计
系统 SHALL 检查声音是否只在状态切换时播放、是否可能重复播放、是否可控制开关。

### Requirement: 持久化审计
系统 SHALL 检查是否统一通过 SettingsStore 写入 UserDefaults，是否存在多处写入。

### Requirement: 日志系统审计
系统 SHALL 检查是否记录状态切换、用户操作、overlay show/hide、系统事件，是否缺少关键日志。

### Requirement: 潜在问题扫描
系统 SHALL 列出所有逻辑 bug 风险点、架构问题、可维护性问题、扩展困难点，每个问题必须包含文件位置、问题描述、影响、修复建议。

### Requirement: 重构建议
系统 SHALL 按优先级输出 P0（必须立即修复）、P1（强烈建议）、P2（优化项）重构建议。

### Requirement: 最终输出总结
系统 SHALL 输出：
1. 项目健康度评分（0~100）
2. 是否适合继续扩展（是/否 + 原因）
3. 是否存在"必须重构"的模块
