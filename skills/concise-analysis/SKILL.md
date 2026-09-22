---
name: concise-analysis
description: 回答问题、分析故障/异常、汇报进展、写面向团队的文档或说明时使用——先因果链后细节、减少读者阅读负担。只要输出是给人读的分析、解释或文档，即使用户没要求"简短一点"，也按本 skill 的表达规范执行。 Use when answering questions, analyzing failures, reporting progress or writing team-facing documents — causal chain first, detail on request, minimal reading load. Apply it whenever the output is analysis, explanation or documentation for a human reader, even if the user did not ask for brevity.
---

# 面向读者的表达：因果链、阅读负担、无上下文可读

## 分析与答疑：先因果链，追问才展开

任何"为什么/怎么回事"类问题，第一版回答给：

1. **一条简短因果链**（A → B → C → 症状，每环一句），
2. **一行修复/结论**。

不铺表格、不分节；细节、备选解释、旁证在用户追问时再展开。理由：分析的消费者要的是决策依据，不是调查全过程；把阅读负担降到"清晰、简单、必要"。

带数字的结论给判据与来源；不确定的明确标注不确定，不用长度掩盖低置信度。

解释性问题（机制是什么、怎么工作）基于已读代码直接答，给结论加代码位置；需要验证的点标"未实测"，由用户决定是否验证，不主动写脚本跑实验佐证。

## 文档与设计说明：图与表优先于长段落

本节适用于文档和设计说明；一问一答式分析仍按上一节，只给因果链加一行结论。

- 结构/拓扑/流程/状态转换关系用图（流程图、示意图、ASCII 图皆可），不用文字绕。
- 可枚举的对比用表格，解释放表外的正文。
- 图内文字精简——太多 text 会把图的阅读负担变回文字的。

写给团队的文档按 design-doc-style 组织：面向无上下文读者、介绍当下设计、引用真实标识符。
