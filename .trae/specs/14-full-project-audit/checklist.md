# Checklist

## 项目结构分析
- [x] 完整目录树（文件级）已输出
- [x] 核心模块（状态机 / Timer / Overlay / UI / 持久化 / 电源 / 声音 / 日志）已识别
- [x] 每个模块职责已说明
- [x] 架构类型已判断（MVVM / MVC / 混乱结构）

## 状态机与核心逻辑审计
- [x] 存在统一的 AppState 已确认
- [x] 状态集中管理方式已分析
- [x] 多处修改状态风险已评估
- [x] focusing → resting → focusing 流已验证
- [x] pause → resume 流已验证
- [x] skip → focusing 流已验证
- [x] triggerBreakNow → resting 流已验证
- [x] 手动直接修改 state 风险已检查
- [x] 多处 if 判断状态问题已检查
- [x] 状态与 UI 不同步问题已检查

## 时间系统审计
- [x] 时间实现方式已确认（Date + endTime / Timer）
- [x] sleep / wake 后恢复正确性已检查
- [x] pause / resume 正确性已检查
- [x] 时间漂移风险已评估
- [x] 可能导致"时间错乱"的代码位置已列出

## Overlay 系统审计
- [x] 每个 NSScreen 一个 window 已确认
- [x] window 重复创建风险已检查
- [x] 泄漏风险已评估
- [x] window.level 正确性已确认
- [x] 跨 Space 行为已确认
- [x] 阻断点击行为已确认
- [x] overlay show/hide 统一管理已分析
- [x] window 残留 / 未释放风险已检查

## UI 架构审计
- [x] NSStatusItem 使用已检查
- [x] 宽度抖动问题已检查
- [x] monospaced 字体使用已确认
- [x] Popover transient 行为已确认
- [x] 点击外部关闭已确认
- [x] 状态实时同步已检查
- [x] 主窗口单实例已确认
- [x] activationPolicy 切换正确性已检查
- [x] SwiftUI View 内直接写业务逻辑反模式已识别
- [x] View 直接修改状态机反模式已识别
- [x] 多处重复 UI 状态已识别

## 电源管理审计
- [x] ProcessInfo.beginActivity 使用已检查
- [x] 关闭时 endActivity 调用已检查
- [x] activity 泄漏风险已评估

## 声音系统审计
- [x] 播放时机（仅状态切换时）已确认
- [x] 重复播放风险已检查
- [x] 可控制开关已确认

## 持久化审计
- [x] UserDefaults 使用已确认
- [x] 统一入口（SettingsStore）已确认
- [x] 多处写入风险已检查

## 日志系统审计
- [x] 状态切换日志已检查
- [x] 用户操作日志已检查
- [x] overlay show/hide 日志已检查
- [x] 系统事件（sleep/wake）日志已检查
- [x] 关键日志缺失已识别
- [x] 日志统一入口已检查

## 潜在问题扫描
- [x] 逻辑 bug 风险点已列出（含文件/类/方法/描述/影响/修复建议）
- [x] 架构问题（高优先级）已列出
- [x] 可维护性问题已列出
- [x] 扩展困难点已列出

## 重构建议与最终输出
- [x] P0（必须立即修复）建议已输出
- [x] P1（强烈建议）建议已输出
- [x] P2（优化项）建议已输出
- [x] 项目健康度评分（0~100）已输出
- [x] 是否适合继续扩展（是/否 + 原因）已输出
- [x] "必须重构"的模块已指出
- [x] 最终审计报告 Markdown 文件已生成（文件名带 ai 模型名称）
