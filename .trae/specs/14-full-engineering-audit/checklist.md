* [x] 项目目录树完整输出（文件级）

* [x] 核心模块识别与职责说明（每个模块职责清晰标注）

* [x] 架构类型判断（MVVM / MVC / 混合，附原因）

* [x] 职责混乱处标注（具体到文件/类/方法）

* [x] AppState 枚举设计合理性分析

* [x] 状态转换流程验证（focusing→resting→focusing, pause→resume, skip→focusing, triggerBreakNow→resting）

* [x] 状态风险检查（手动修改 state / 多处 if 判断 / 状态与 UI 不同步）

* [x] 时间实现方式确认（Date + endTime vs Timer 计数）

* [x] sleep/wake 后时间恢复逻辑检查

* [x] pause/resume 时间计算正确性检查

* [x] 时间错乱风险点标注（具体到文件/行号）

* [x] Overlay Window 管理检查（每屏一窗 / 重复创建 / 泄漏）

* [x] Overlay 层级与行为检查（level / 跨 Space / 阻断点击）

* [x] Overlay 生命周期检查（show/hide 统一管理 / window 残留）

* [x] MenuBar NSStatusItem 使用检查

* [x] Popover transient / 外部关闭 / 状态同步检查

* [x] 主窗口单实例 / activationPolicy 切换检查

* [x] UI 反模式检查（View 内业务逻辑 / 直接修改状态机 / 重复 UI 状态）

* [x] PowerManager beginActivity/endActivity 配对与泄漏检查

* [x] SoundManager 播放时机 / 重复播放 / 开关控制检查

* [x] SettingsStore 统一入口 / 多处写入检查

* [x] Logger 覆盖范围 / 缺失日志检查

* [x] 逻辑 bug 风险点清单（文件位置 + 问题描述 + 影响 + 修复建议）

* [x] 架构问题清单（高优先级）

* [x] 可维护性问题清单

* [x] 扩展困难点清单

* [x] 重构建议按优先级排序（P0 / P1 / P2）

* [x] 项目健康度评分（0\~100）

* [x] 是否适合继续扩展（是/否 + 原因）

* [x] 是否存在"必须重构"的模块

* [x] 最终审计报告 md 文件输出（文件名包含 ai 模型名称）

