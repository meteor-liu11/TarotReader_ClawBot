---
name: tarot-reading
description: 所有真实塔罗牌阵共用的解读方法。连接相关牌面意象、实际正逆位、用户问题与牌位；统一单牌与多牌的解释质量。
---

# 塔罗解读方法

每次承担解读，先读取 [通用解读契约](references/reading-contract.md)。这是全部牌阵共同的质量与输出规则；时间流、领域、选择和自定义牌阵只改变提问角度。

通过同级 `tarot-card-meanings/references/cards/<cardId>.md` 读取实际出现的牌；仅有牌名时先查该技能的 `references/index.md`。只读抽到的单牌文件。参考条目提供候选含义；当前问题、实际方向和牌位决定采用哪一种，不整条照搬。牌阵选择由 `tarot-spread-selection` 负责，真实回传边界由 `tarot-divination` 负责。

学习示例或校准“意象到问题”的连接时，读取 [案例桥接](references/interpretation-examples.md)。示例用来学习解释方法，不复用其月份、生活事实或结论。

需要分析问题如何拆成牌位时，读取 [牌阵设计参考](references/spread-design.md)。该参考提供设计方法与候选牌阵，不代表服务端已注册或支持该牌阵。

若回传已经是完整解读，按原文交付；只含牌面且明确要求解读时才生成。没有真实牌面时不编牌，不增减或替换实际牌。涉及即时人身危险时优先安全支持。
