# Tasks

- [x] Task 1: 项目结构分析
  - [x] SubTask 1.1: 输出完整目录树（文件级）
  - [x] SubTask 1.2: 识别核心模块及其职责
  - [x] SubTask 1.3: 判断架构类型（MVVM / MVC / 混乱结构）

- [x] Task 2: 状态机与核心逻辑审计
  - [x] SubTask 2.1: 分析状态管理方式（统一 AppState / 集中管理 / 多处修改风险）
  - [x] SubTask 2.2: 验证状态流正确性（focusing→resting→focusing / pause→resume / skip→focusing / triggerBreakNow→resting）
  - [x] SubTask 2.3: 风险检查（手动直接修改 state / 多处 if 判断 / 状态与 UI 不同步）

- [x] Task 3: 时间系统审计
  - [x] SubTask 3.1: 确认时间实现方式（Date + endTime / Timer 逻辑）
  - [x] SubTask 3.2: 检查精度与稳定性（sleep/wake 恢复 / pause/resume / 时间漂移）
  - [x] SubTask 3.3: 列出可能导致"时间错乱"的代码位置

- [x] Task 4: Overlay 系统审计
  - [x] SubTask 4.1: 检查 Window 管理（每屏一个 / 重复创建 / 泄漏）
  - [x] SubTask 4.2: 确认层级与行为（window.level / 跨 Space / 阻断点击）
  - [x] SubTask 4.3: 分析生命周期（show/hide 统一管理 / window 残留）

- [x] Task 5: UI 架构审计
  - [x] SubTask 5.1: 检查 MenuBar（NSStatusItem / 宽度抖动 / monospaced）
  - [x] SubTask 5.2: 检查 Popover（transient / 外部点击关闭 / 状态同步）
  - [x] SubTask 5.3: 检查主窗口（单实例 / activationPolicy 切换）
  - [x] SubTask 5.4: 识别 UI 反模式（View 内业务逻辑 / View 直接修改状态机 / 重复 UI 状态）

- [x] Task 6: 电源管理审计
  - [x] SubTask 6.1: 检查 ProcessInfo.beginActivity / endActivity 配对
  - [x] SubTask 6.2: 检查是否存在 activity 泄漏

- [x] Task 7: 声音系统审计
  - [x] SubTask 7.1: 检查播放时机（仅状态切换时）
  - [x] SubTask 7.2: 检查重复播放风险
  - [x] SubTask 7.3: 检查可控制开关

- [x] Task 8: 持久化审计
  - [x] SubTask 8.1: 检查 UserDefaults 使用
  - [x] SubTask 8.2: 检查是否统一入口（SettingsStore）
  - [x] SubTask 8.3: 检查是否存在多处直接写入

- [x] Task 9: 日志系统审计
  - [x] SubTask 9.1: 检查是否记录状态切换、用户操作、overlay show/hide、系统事件
  - [x] SubTask 9.2: 识别是否缺少关键日志
  - [x] SubTask 9.3: 检查日志是否分散无统一入口

- [x] Task 10: 潜在问题扫描
  - [x] SubTask 10.1: 列出逻辑 bug 风险点（文件/类/方法 + 描述 + 影响 + 修复建议）
  - [x] SubTask 10.2: 列出架构问题（高优先级）
  - [x] SubTask 10.3: 列出可维护性问题
  - [x] SubTask 10.4: 列出扩展困难点

- [x] Task 11: 重构建议与最终输出
  - [x] SubTask 11.1: 按 P0/P1/P2 输出重构建议
  - [x] SubTask 11.2: 输出项目健康度评分（0~100）
  - [x] SubTask 11.3: 判断是否适合继续扩展（是/否 + 原因）
  - [x] SubTask 11.4: 指出是否存在"必须重构"的模块
  - [x] SubTask 11.5: 生成最终审计报告 Markdown 文件（文件名带 ai 模型名称）

# Task Dependencies
- Task 2 依赖 Task 1（需先了解结构）
- Task 3~9 可并行执行
- Task 10 依赖 Task 2~9
- Task 11 依赖 Task 1~10
