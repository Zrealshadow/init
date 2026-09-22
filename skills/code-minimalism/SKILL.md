---
name: code-minimalism
description: 写或修改任何代码、注释、docstring、测试、配置文件时使用——注释不写演进史、测试只留必要用例零注释、死代码死配置即删。只要产出物是代码或配置，即使用户没提"注释/测试怎么写"，也按本 skill 的规范执行。 Use when writing or changing any code, comment, docstring, test or config file — comments state current constraints not history, tests keep only necessary cases with zero comments, dead code and dead config get deleted. Apply it whenever the output is code or config, even if the user never mentioned how to write comments or tests.
---

# 代码即全部：注释、测试与死物的最小主义

## 注释：只写当前约束，不写故事

代码库应当自己说明一切——"a codebase shows everything, you cannot write your code like a story"。

- **不写演进史**：不出现 attemptN、"实证 N 次"、修复编号（如 "T7 修"）、"原实现是…后来改成…"之类的记录。历史归 git log 与 changelog。
- **不写导航式指向**："见 xxx.py"、"由 Y 引用"这类让读者跳走的句子删掉——文件会移动，指针会腐烂。约束依赖可以点名，"依赖 X 的排序不变式"是在说本体的约束。
- **只说代码说不出的事**：一条注释存在的唯一理由是陈述代码本身表达不了的约束（为何必须如此、什么不变式在此依赖）。解释"下一行做什么"、对 reviewer 表功的注释，合入即噪音。

为什么：叙事注释随代码演进变成噪音与死引用，且诱导读者读故事而不读代码。

## 测试：必要用例、纯代码

- 只留必要用例，不为覆盖率堆用例。
- 测试文件零注释、零 docstring、零 notation——测试由 agent 维护，人不逐行读，注释是纯 review 负担。
- 迁移/重写既有测试时顺手剥离叙事注释与 docstring。
- 修改代码导致既有测试失配时，在测试侧修（最小机械适配），不为迁就测试让生产代码分层走样。

## 死物即删

零消费方的东西留着只有误导价值——"看着配了/看着有能力"比"没有"更危险，会把排障者引向错误方向：

- **死配置键**：声明了但全仓无读取方的 YAML 键/dataclass 字段。删除前 grep 全部消费方确认，连带更新守着旧契约的测试。
- **死代码**：无调用方的方法、函数体内未消费的参数、过期的 docstring 表述。语义已不成立的辅助方法（如并发化后判定条件失真的旧 helper）更要删——留着诱导误用。
- **恒等映射是坏味道**：A 层逐字硬抄 B 层的常量/枚举做"翻译"，却没有任何翻译发生——这是漂移温床。改为单一真源常量集 + 引用，让新增值只改一处。
- 例外：**同值显式声明是有意设计**——配置树里与默认值相同的显式声明表达"此处经过决策"，去重清理不删它们；只删真正无消费方的死键，且逐项确认。
