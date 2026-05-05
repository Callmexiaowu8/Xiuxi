# Xiuxi 四份审计文档系统性分析与修复方案 Spec

## Why
三份二次审计报告（GLM-5.1、DeepSeek-V4-Pro、Kimi K2.6）和一份交叉分析总结（Qwen3.6-Plus）已完成，但各报告在问题范围、优先级评定、误报判断上仍存在分歧。需要对这些文档进行系统性整合分析，建立统一的问题追踪矩阵，逐一交叉验证与再次确认，并输出一份包含详细修复方案的权威文档。

## What Changes
- 新增一份综合修复方案文档，不修改任何源码
- 文档包含：问题汇总清单、优先级分布、详细修复建议、误报复核结果
- 文档中不包含对代码文件的直接修改内容，仅提供修复指导建议

## Impact
- Affected specs: 15-second-audit-cross-review, 15-cross-model-audit-verification, 16-meta-audit-cross-analysis
- Affected code: 无（只读分析）
- 输入文档:
  - `/Users/lian/Xcode/Xiuxi/Xiuxi-二次审计报告-GLM5.1.md`
  - `/Users/lian/Xcode/Xiuxi/audit-report-secondary-DeepSeek-V4-Pro.md`
  - `/Users/lian/Xcode/Xiuxi/audit-report-secondary-kimi-k2.6.md`
  - `/Users/lian/Xcode/Xiuxi/三份二次审计交叉分析总结.md`
- 输出文档: `/Users/lian/Xcode/Xiuxi/Xiuxi-综合修复方案.md`

## ADDED Requirements

### Requirement: 问题追踪矩阵建立
系统 SHALL 从四份文档中提取所有问题，建立统一的问题追踪矩阵。对相同或相似问题进行合并去重，对存在差异的问题描述进行对比分析。

#### Scenario: 问题合并去重
- **WHEN** GLM 报告中的 C-1 与 Kimi 报告中的 P0-1 描述同一问题（PopoverView @State keepAwake 不同步）
- **THEN** 合并为同一问题条目，标注各文档中的原始编号和优先级差异

#### Scenario: 差异对比
- **WHEN** 同一问题在不同文档中的严重度评定不同（如 Kimi 定为 P0，DeepSeek 定为 P1）
- **THEN** 在矩阵中标注差异，并给出经源码复核后的最终裁定

### Requirement: 逐一交叉验证与再次确认
系统 SHALL 对照项目源码，对每个问题进行独立的交叉验证，确认问题的真实性、准确性和完整性。

#### Scenario: 源码核实
- **WHEN** 验证某问题时
- **THEN** 读取对应源文件对应行号，确认代码行为与问题描述一致

#### Scenario: 完整性补充
- **WHEN** 某文档对问题的描述不够完整（如缺少影响分析或复现步骤）
- **THEN** 基于源码分析补充完整

### Requirement: 优先级评定
系统 SHALL 根据以下标准对每个经确认真实存在的问题评定优先级：
- **P0**：严重影响系统运行或安全的关键问题，可能导致系统崩溃、数据泄露或核心功能完全不可用，需立即修复
- **P1**：影响系统功能或性能的重要问题，导致部分功能异常或性能明显下降，但系统仍可基本运行，需在短期内修复
- **P2**：轻微影响或优化类问题，不影响核心功能和系统稳定性，但存在用户体验不佳或代码可维护性问题，可在后续迭代中修复

#### Scenario: P0 评定
- **WHEN** 问题可能导致应用崩溃（如 force unwrap）
- **THEN** 评定为 P0

#### Scenario: P1 评定
- **WHEN** 问题导致 UI 状态与实际数据不一致，但不崩溃
- **THEN** 评定为 P1

### Requirement: 详细修复方案
系统 SHALL 为每个经确认真实存在的问题提供具体、可实施的修复方案，包含：
1. 问题详细描述：明确问题表现、复现步骤及相关环境信息
2. 问题根本原因分析：深入剖析导致问题的技术因素或设计缺陷
3. 修复思路与技术实现建议：提供清晰的解决方向和具体的技术实现方法
4. 验证方法：制定可量化的验证标准和测试步骤

#### Scenario: 修复方案完整性
- **WHEN** 为某问题编写修复方案
- **THEN** 方案必须包含上述四项内容，且不包含对代码文件的直接修改

### Requirement: 误报复核
系统 SHALL 对文档中标记为误报的问题进行二次复核确认，检查是否存在因理解偏差、环境差异或信息不全导致的误判。

#### Scenario: 误报确认
- **WHEN** 某问题被标记为误报
- **THEN** 需独立阅读源码验证，记录复核过程、判断依据及最终结论

#### Scenario: 误报推翻
- **WHEN** 复核发现原误报判断有误
- **THEN** 将问题恢复为有效问题，并说明推翻原因

### Requirement: 修复方案文档输出
系统 SHALL 生成结构清晰的 Markdown 文档，包含以下部分：
1. 问题汇总清单（含追踪矩阵）
2. 优先级分布统计
3. P0/P1/P2 各级别的详细修复建议
4. 误报复核结果
5. 文档中不得包含对任何代码文件的直接修改内容

#### Scenario: 文档生成
- **WHEN** 分析完成
- **THEN** 文档保存到 `/Users/lian/Xcode/Xiuxi/Xiuxi-综合修复方案.md`
