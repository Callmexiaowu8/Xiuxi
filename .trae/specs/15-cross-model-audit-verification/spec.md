# 三模型交叉审计验证 Spec（二次审计）

## Why
三份独立 AI 模型（Kimi K2.6、DeepSeek-V4-Pro、GLM-5.1）对同一项目进行了全量工程审计，输出结果存在评分差异（62~78 分）、优先级分歧和个别误报。需要通过交叉对比和源码复核，去伪存真，输出一份经核实的权威二次审计报告。

## What Changes
- 交叉对比三份审计报告，识别一致确认的问题、矛盾/分歧点、独有发现
- 对照实际源码逐项核实问题真实性，排除误报和夸大
- 补充三份报告均未发现的遗漏问题
- 输出统一的二次审计 Markdown 报告（带"二次审计"标识和模型名）

## Impact
- Affected specs: 14-full-project-audit（Kimi 初审）
- Affected code: 全部 Swift 源文件（只读复核）
- 输入文档:
  - `/Users/lian/Xcode/Xiuxi/audit-report-kimi-k2.6.md`
  - `/Users/lian/Xcode/Xiuxi/Xiuxi_Audit_Report_DeepSeek-V4-Pro.md`
  - `/Users/lian/Xcode/Xiuxi/Xiuxi-工程审计报告-GLM5.1.md`

## ADDED Requirements

### Requirement: 交叉对比分析
系统 SHALL 对三份审计报告进行逐项对比，分类为：
- **三模型一致确认**（High Confidence）
- **两模型确认/一模型未提**（Medium Confidence）
- **单模型独有**（需重点核实）
- **模型间矛盾**（需仲裁）

#### Scenario: 问题分类
- **WHEN** 三份报告对同一问题的严重度评级不同
- **THEN** 二次审计应给出经源码复核后的最终评级

### Requirement: 源码复核
系统 SHALL 对照实际 Swift 源码逐项核实问题，排除以下类型的误报：
- 代码已不存在或已修复的问题
- 对 Swift/OS 行为理解错误的问题
- 理论风险但实际不可触发的问题
- 夸大严重度的问题

#### Scenario: 误报排除
- **WHEN** 某模型报告"activationPolicy 重复设置会导致严重 bug"
- **THEN** 经源码复核后应指出"重复设置无害，属于代码冗余而非 bug"

### Requirement: 遗漏发现
系统 SHALL 检查三份报告均未覆盖的潜在问题，包括：
- 代码中实际存在但三模型均未发现的问题
- 三模型都未深入分析的模块

#### Scenario: 遗漏识别
- **WHEN** 检查 `handleWake()` 在非 paused 状态下的行为
- **THEN** 应发现三模型均未充分分析的 wake 后状态过期风险

### Requirement: 最终报告输出
系统 SHALL 生成统一的二次审计报告，包含：
1. 交叉对比摘要（一致/矛盾/独有）
2. 经核实的问题清单（含置信度标记）
3. 误报澄清
4. 遗漏补充
5. 统一的健康度评分
6. 最终重构优先级（P0/P1/P2）

#### Scenario: 报告生成
- **WHEN** 二次审计完成
- **THEN** 报告保存到 `/Users/lian/Xcode/Xiuxi/audit-report-secondary-kimi-k2.6.md`

## MODIFIED Requirements

### Requirement: 健康度评分仲裁
三模型评分分别为 Kimi 68、DeepSeek 78、GLM 62。二次审计应基于核实后的真实问题数量/严重度，给出统一评分。

## REMOVED Requirements

### Requirement: 单模型独有但已证伪的问题
以下问题经源码复核后应降级或移除：
- **"globalMonitor 与 transient 冲突"** — 实际不冲突，globalMonitor 处理的是 Popover 外部点击（包括其他应用窗口），transient 只处理同一应用内的失焦。两者互补而非冲突。
- **"width 80 可能溢出"** — monospaced 字体 + 固定格式 MM:SS + 18px 图标，80pt 在 macOS 状态栏中足够。
- **"resume() 中 paused 嵌套"** — pause() 有 guard !isPaused，不可能嵌套。
- **"sleep 通知丢失导致状态卡住"** — 属于系统级极端场景，非代码 bug。
