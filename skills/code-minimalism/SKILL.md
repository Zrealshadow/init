---
name: code-minimalism
description: 写或修改任何代码、注释、docstring、测试、配置文件时使用，包括给一个类型定方法/接口、拆 helper、加 Store/Manager/Operator 类、写 to_dict/from_dict 时——注释不写演进史、测试只留必要用例零注释、死代码死配置即删、接口数不超过真实用例数。只要产出物是代码或配置，即使用户没提"注释/测试/接口怎么写"，也按本 skill 的规范执行。 Use when writing or changing any code, comment, docstring, test or config file, including when defining methods or interfaces on a type, splitting helpers, adding Store/Manager/Operator classes or writing to_dict/from_dict — comments state current constraints not history, tests keep only necessary cases with zero comments, dead code and dead config get deleted, interface count never exceeds real use cases. Apply it whenever the output is code or config, even if the user never mentioned how to write comments, tests or interfaces.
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

## 接口面：入口数 = 真实用例数

一个类型公开的方法数不超过它当前调用方的用例数。设计或 review 一个类型时先数用例，再定入口；多出来的每个方法都是一个要被读、被理解、被兼容的契约。

- **操作归类型**：以某类型为参数或返回值的自由函数（`compute_x` / `read_x` / `write_x` / `build_x`）挂到该类型上。产出对象的写 classmethod，消费实例的写实例方法。
- **单实现不建抽象**：只有一个实现就没有 ABC、Protocol、`XxxStore` / `XxxOperator`；持有一个路径字符串的包装类不成立。
- **中间步骤不成接口**：只被一处调用的公开方法内联进调用方；推导逻辑要拆就拆成模块私有 `_helper`，不做方法。
- **序列化用语言自带的**：dataclass 有 `asdict` 和 `cls(**payload)`，不手写 `to_dict` / `from_dict`——字段列表只在声明处出现一次。
- **还原 ≠ 推导**：从磁盘 `load` 是逐字段取回记录值，不重算哈希/校验字段；不让它复用 `save` 的推导路径。

| 合理化 | 实情 |
|------|------|
| "分离数据与操作更清晰，加个 Store/Operator 类" | 只有一个实现，分离只增加一次跳转；等第二个后端出现再抽 |
| "build 和 save 各管一件事，拆开可测" | build 只被 save 调用，就是 save 的前半段；测 save 即测 build |
| "值对象带 to_dict/from_dict 是标准形态" | 标准形态是 `asdict`；手写版是把字段抄第二遍 |
| "先留着，以后可能用" | 无调用方的公开方法就是死代码，见"死物即删" |
