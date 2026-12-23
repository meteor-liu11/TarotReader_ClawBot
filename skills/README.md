# Skills（可直接装进你自己的 Agent）

这个目录把 ClawBot 的「技能」单独拆出来，方便你只下载技能、不下载整套后端。解读能力分为 `tarot-reading` 方法层和 `tarot-card-meanings` 牌义层，配合微信、豆包、WorkBuddy 或你自己的 Agent（如 Codex）使用。每次只读本次抽到的单牌文件。更新说明见 [技能同步说明](../docs/SKILL-SYNC.md)。

## 1. `tarot-divination` —— 对话与抽牌闭环

负责：判断用户是不是要占卜、何时发抽牌链接、真实牌面回传后按什么结构写解读。

- `SKILL.md`：主技能（触发条件、真实抽牌边界、解读输出结构、安全边界）。
- `SOUL.md`：Agent 人设（温和、清醒、不装神秘）。

注意：这个技能默认配合 ClawBot 的后端抽牌服务（`src/`）和入站 guard 一起工作；单独安装它只能拿到「对话流程与解读结构」，不会自动获得真实抽牌能力。

安装到任意 OpenClaw agent（把 `your-agent` 换成你的 agent 名）：

```powershell
openclaw skills install ./skills/tarot-divination --agent your-agent --as tarot-divination --force
```

## 2. `tarot-reading` —— 图像优先的解牌方法

负责：先看牌面图像、把多张牌读成一段情境、用牌组关系校准单牌、逆位不机械反义。这是「怎么解读」的方法层，可以单独用在你自己的塔罗 agent 里（只要你能提供真实牌名 / 牌位 / 正逆位）。

安装：

```powershell
openclaw skills install ./skills/tarot-reading --agent your-agent --as tarot-reading --force
```

微信使用时四个技能一起装：`tarot-divination` 管流程，`tarot-reading` 管解读方法，`tarot-card-meanings` 提供按需牌义，`tarot-spread-selection` 管问题如何变成牌阵。

## 3. `tarot-agent` —— 豆包工作本地唤醒版

给能执行本地命令的 Agent（豆包工作模式）用：Agent 会先运行 `scripts/cloud-start.sh` 拉起本机抽牌服务（云电脑里会自动开一条隧道），再调用本机接口创建抽牌链接，用户抽完后读取真实牌面，用 Agent 自己的模型解读。不需要配置 OpenAI 兼容模型。

这个技能需要和仓库里的后端脚本一起用，单独装它只有对话规则，没有真实抽牌能力。把它复制到豆包工作的用户技能目录，或直接让 Agent 阅读本文件。

## 4. `tarot-card-meanings` —— 78 张牌的单牌牌义与解读角度

负责：回答「这张牌代表什么、在当前问题里怎么读」。按「母题 / 正位 / 逆位 / 读它」的正逻辑组织，覆盖 22 张大阿卡纳和 56 张小阿卡纳（权杖、圣杯、宝剑、星币）。

- `SKILL.md`：使用规则（正逻辑、先牌义后角度、只取需要的条目）。
- `references/index.md + references/cards/<cardId>.md`：78 张牌的完整牌义索引。

它不负责抽牌、选牌阵或整段解读编排，和解读方法层（`tarot-reading`）配合使用；需要确认某张牌的含义时，只读取对应条目。

安装：

```powershell
openclaw skills install ./skills/tarot-card-meanings --agent your-agent --as tarot-card-meanings --force
```

## 5. `tarot-spread-selection` —— 问题理解与牌阵选择

负责：在建立抽牌会话前，根据用户问题和已知线索理解问题，优先选用已注册牌阵，都不贴合时按最小够用原则组合 1–6 位的自定义牌阵。后端会读取本 Skill 并注入当前注册牌阵目录；LLM 不可用或输出不合法时回退到领域默认牌阵。

它不抽牌、不解读，也不决定正逆位。后端没有接牌阵选择服务时，单独安装它不会改变既有选牌阵行为。

安装：

```powershell
openclaw skills install ./skills/tarot-spread-selection --agent your-agent --as tarot-spread-selection --force
```

## 6. 装进 Codex 或其他 Agent

这些技能都带 `name` + `description` 的 YAML 头部，可以直接被 Codex 这类支持 Markdown Skill 的 Agent 识别。

1. 下载 `dist/TarotReader-Codex-skills.zip`。
2. 解压，把 `tarot-divination`、`tarot-reading`、`tarot-card-meanings`、`tarot-spread-selection` 四个文件夹放进 Codex 的技能目录（`~/.codex/skills/`），或你自己的 Agent 技能目录。
3. 装好后，Codex 会获得阿布的对话流程、牌阵选择与解读方法：需要解读时调用 `tarot-reading`，查单牌时用 `tarot-card-meanings`，定牌阵时用 `tarot-spread-selection`。

注意：技能包本身不含后端，真实抽牌仍需要本仓库的后端服务在运行。

## 许可证与来源

- `tarot-reading` 由作者根据自己的塔罗实践和约 800 个真实案例总结提炼；方法与来源见 `tarot-reading/references/method-notes.md`。
- `tarot-card-meanings` 以韦特体系为主，按正逻辑整理 78 张牌的通用牌义与解读角度。
- 塔罗牌义与解读属反思 / 娱乐性质，不构成医疗、法律、投资等专业建议。
