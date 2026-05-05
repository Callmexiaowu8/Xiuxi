# Tasks

- [x] Task 1: 交叉比对三份审计报告
  - [x] SubTask 1.1: 提取三方一致确认的问题清单
  - [x] SubTask 1.2: 提取两方确认的问题清单
  - [x] SubTask 1.3: 提取仅一方确认的问题清单
  - [x] SubTask 1.4: 识别三方相互矛盾的判断

- [x] Task 2: 逐项核实问题真伪（重新阅读源代码）
  - [x] SubTask 2.1: 核实一致确认的问题
  - [x] SubTask 2.2: 核实部分确认的问题
  - [x] SubTask 2.3: 核实仅一方确认的问题
  - [x] SubTask 2.4: 裁定矛盾判断
  - [x] SubTask 2.5: 排除误报/夸大

- [x] Task 3: 补充遗漏问题
  - [x] SubTask 3.1: 扫描三份报告均未提及的问题

- [x] Task 4: 输出二次审计报告
  - [x] SubTask 4.1: 整理交叉比对结果
  - [x] SubTask 4.2: 整理经核实的问题清单
  - [x] SubTask 4.3: 整理误报排除说明
  - [x] SubTask 4.4: 输出最终健康度评分与重构建议
  - [x] SubTask 4.5: 生成二次审计 md 文件

# Task Dependencies
- Task 2 依赖 Task 1 的比对结果
- Task 3 可与 Task 2 并行
- Task 4 依赖 Task 2 和 Task 3
