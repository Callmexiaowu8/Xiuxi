# 三份二次审计交叉分析总结 Spec

## Why
三份独立的二次审计报告（Kimi K2.6、DeepSeek-V4-Pro、GLM-5.1）已完成，各自包含大量审计结论。用户需要对这三份报告进行更高层次的交叉分析，提取经核实的共同问题，排除夸大和不实内容，生成一份客观中立的结构化总结文档。

## What Changes
- 新增一份汇总分析文档（带模型标识），不修改任何源码
- 汇总文档聚焦于"已核实的共同问题"，不含修复建议

## Impact
- Affected specs: 无（只读分析）
- Affected code: 无（只读分析，仅用于问题核实）
- 新增文档: `/Users/lian/Xcode/Xiuxi/三份二次审计交叉分析总结.md`

## ADDED Requirements

### Requirement: 共同问题提取
系统 SHALL 识别三份二次审计报告共同指出的所有问题，按确认频率分类（三方一致/两方确认/一方独有）。

#### Scenario: 问题对齐
- **WHEN** 三份报告均指出同一问题（如 OverlayManager force unwrap）
- **THEN** 标记为"三方一致确认"

### Requirement: 源码真实性验证
系统 SHALL 对照实际项目源码，逐一验证每个共同问题是否客观存在。

#### Scenario: 问题核实
- **WHEN** 验证某问题时
- **THEN** 读取对应源文件对应行号，确认代码行为与报告描述一致

### Requirement: 误报排除
系统 SHALL 排除以下类型的问题：
- 对 Swift/macOS 行为理解错误
- 理论风险但实际不可触发
- 夸大严重度

### Requirement: 总结文档输出
系统 SHALL 生成 Markdown 文档，包含：
1. 各审计报告对应的 AI 模型名称标注
2. 经核实的共同问题清单
3. 每个问题的简要说明及核实依据
4. 不含任何代码修改建议

#### Scenario: 文档生成
- **WHEN** 分析完成
- **THEN** 报告保存到 `/Users/lian/Xcode/Xiuxi/三份二次审计交叉分析总结.md`
