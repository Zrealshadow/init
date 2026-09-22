---
name: design-doc-style
description: 撰写或修改设计文档、架构说明、系统/引擎/模块设计说明时使用——不限平台（飞书、Markdown、wiki、Confluence 均适用）。图优先、面向无上下文读者、介绍当下设计而非记录改动。只要产出物是"设计文档/设计说明/架构文档"，即使用户没提风格要求，也按本 skill 组织内容；具体平台的文档操作机制走对应工具 skill（如飞书走 lark-doc），本 skill 只管内容与风格。 Use when writing or revising a design document, architecture note or system/engine/module design description on any platform (Feishu, Markdown, wiki, Confluence) — diagrams first, written for readers without context, describing the current design rather than changes. Apply it whenever the deliverable is a design document, even without a style request; platform mechanics go through the matching tool skill (Feishu → lark-doc).
---

# 设计文档写作风格

## 定位与命名

- 文档定位是**某个系统/子系统的设计与执行语义说明**，供不了解上下文的开发者独立阅读；不是 MR 记录、不是改造日志。
- 标题风格：`{项目}-{子系统}设计说明`；同项目文档形成同族命名。
- 姊妹文档互链：上下游子系统的文档在背景节相互引用。

## 内容纪律

- **介绍而非记录改动**：全篇不出现"本次改造/相比旧版/退役了 X"的叙事——直接介绍正确的当下设计（"正确写法是…"），改动动机归 MR 描述与 changelog。
- **面向无上下文读者**：开头必有背景节——系统定位（上游对接什么、下游对接什么）、关键术语（中文附英文 term，如 幂等 idempotent）、阅读路线（第 N 节讲什么）。
- 背景里给**业务动机的一般形式**（如"支持按业务场景自由编排"）并配一到两个真实例子，不要只讲机制。
- 应用侧可自定义的部分要写成可自定义（不要把某个使用方的具体选择写成框架行为）。
- 逐层递进的顺序：静态层与运行态分开成章；先介绍构件（数据结构、状态定义），最后才是主循环/调度——不要一上来讲主循环。读者要先有构件的词汇表，才能读懂主循环；混在一起讲，主循环的每一步都要停下来解释名词。
- 每章用 subsection 划分；核心章节（执行语义/状态机）给最大篇幅：状态定义 → 转移规则 → **逐时刻动态推演例子**（图上标清每一时刻各元素的状态，符号在图内给图例，不能只在正文解释）。
- 收尾配：常见形态/配置组合**速查表** + **扩展指南**（新增一个 X 需要动哪里、不动哪里）。

## 图优先

- 多用示意图，减少语言描述；结构、分层、状态转换、数据流一律图示。
- **图内文字精简**——太多 text 会把图变回文字墙；细节留给图旁的正文。
- 布局：层次/流程图**垂直堆叠**（横排在窄屏/多数渲染器上易翻车）。
- 关键术语在图上标注位置，不只在文字里定义。
- 机制选择：mermaid 覆盖类图/流程/状态图；布局要求精细或目标平台渲染翻车（如 subgraph 方向失效）时改手绘 SVG；写入后预览确认渲染效果。
- 列举型内容（作用清单、职责清单）用要点列表，不用长段落。

## 与其他 skill 的分工

- 平台文档机制走对应工具 skill（飞书 → lark-doc）；本 skill 只约束内容组织与表达风格。
- 中文行文规范（标点、术语排版）另有 tech-doc-style-chinese。
- MR 描述与本 skill 方向相反：MR 写变化（delta），设计文档写当下；两者别串，MR 规则见 drafting-merge-requests。
