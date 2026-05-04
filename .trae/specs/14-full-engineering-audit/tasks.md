# Tasks

- [x] Task 1: 项目结构分析 — 输出完整目录树、模块划分、架构类型判断、职责混乱标注
  - [x] SubTask 1.1: 列出完整项目文件级目录树
  - [x] SubTask 1.2: 识别核心模块（StateMachine / TimerEngine / OverlayManager / UI 等）并说明职责
  - [x] SubTask 1.3: 判断架构类型（MVVM / MVC / 混合），标注职责混乱处

- [x] Task 2: 状态机与核心逻辑审计 — 分析 AppState 设计、状态转换正确性、风险检查
  - [x] SubTask 2.1: 分析 AppState 枚举设计合理性
  - [x] SubTask 2.2: 验证状态转换流程正确性（focusing→resting→focusing, pause→resume, skip→focusing, triggerBreakNow→resting）
  - [x] SubTask 2.3: 风险检查 — 是否存在手动直接修改 state、多处 if 判断状态、状态与 UI 不同步

- [x] Task 3: 时间系统审计 — 确认时间实现方式、精度稳定性、时间错乱风险点
  - [x] SubTask 3.1: 确认是否使用 Date + endTime
  - [x] SubTask 3.2: 检查 sleep/wake 后时间恢复逻辑
  - [x] SubTask 3.3: 检查 pause/resume 时间计算正确性
  - [x] SubTask 3.4: 指出所有可能导致时间错乱的代码位置

- [x] Task 4: Overlay 系统审计 — 检查 Window 管理、层级行为、生命周期
  - [x] SubTask 4.1: 检查每个 NSScreen 是否一个 window、是否重复创建、是否泄漏
  - [x] SubTask 4.2: 检查 window.level、跨 Space、阻断点击行为
  - [x] SubTask 4.3: 检查 overlay show/hide 统一管理、window 残留/未释放

- [x] Task 5: UI 架构审计 — 检查 MenuBar / Popover / 主窗口 / UI 反模式
  - [x] SubTask 5.1: 检查 MenuBar NSStatusItem 使用
  - [x] SubTask 5.2: 检查 Popover transient / 外部关闭 / 状态同步
  - [x] SubTask 5.3: 检查主窗口单实例 / activationPolicy 切换
  - [x] SubTask 5.4: 检查 UI 反模式（View 内业务逻辑 / 直接修改状态机 / 重复 UI 状态）

- [x] Task 6: 电源管理 / 声音 / 持久化 / 日志系统审计
  - [x] SubTask 6.1: 检查 PowerManager beginActivity/endActivity 配对与泄漏
  - [x] SubTask 6.2: 检查 SoundManager 播放时机 / 重复播放 / 开关控制
  - [x] SubTask 6.3: 检查 SettingsStore 统一入口 / 多处写入
  - [x] SubTask 6.4: 检查 Logger 覆盖范围 / 缺失日志

- [x] Task 7: 潜在问题扫描 — 列出所有逻辑 bug / 架构问题 / 可维护性问题 / 扩展困难点
  - [x] SubTask 7.1: 扫描逻辑 bug 风险点（文件位置 + 问题描述 + 影响 + 修复建议）
  - [x] SubTask 7.2: 扫描架构问题（高优先级）
  - [x] SubTask 7.3: 扫描可维护性问题
  - [x] SubTask 7.4: 扫描扩展困难点

- [x] Task 8: 重构建议与最终总结
  - [x] SubTask 8.1: 按优先级输出重构建议（P0 / P1 / P2）
  - [x] SubTask 8.2: 输出项目健康度评分（0~100）
  - [x] SubTask 8.3: 输出是否适合继续扩展（是/否 + 原因）
  - [x] SubTask 8.4: 输出是否存在"必须重构"的模块
  - [x] SubTask 8.5: 整理所有审计内容为最终 md 文件

# Task Dependencies
- Task 1 无依赖，可先行
- Task 2~6 依赖 Task 1 的模块识别结果
- Task 7 依赖 Task 2~6 的审计发现
- Task 8 依赖 Task 7 的问题清单
