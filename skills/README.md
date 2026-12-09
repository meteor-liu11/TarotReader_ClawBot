# Skills（可直接装进你自己的 Agent）

这个目录把 ClawBot 的“技能”单独拆出来，方便你只下载技能、不下载整套后端。
一共两层：

## 1. `tarot-divination` —— 对话与抽牌闭环

负责：判断用户是不是要占卜、何时发抽牌链接、真实牌面回传后按什么结构写解读。

- `SKILL.md`：主技能（触发条件、真实抽牌边界、解读输出结构、安全边界）。
- `SOUL.md`：Agent 人设（温和、清醒、不装神秘）。

注意：这个技能默认配合 ClawBot 的后端抽牌服务（`src/`）和入站 guard 一起工作；
单独安装它只能拿到“对话流程与解读结构”，不会自动获得真实抽牌能力。

安装到任意 OpenClaw agent（把 `your-agent` 换成你的 agent 名）：

```powershell
openclaw skills install ./skills/tarot-divination --agent your-agent --as tarot-divination --force
```

## 2. `longnv-style-tarot` —— 图像优先的解牌方法

负责：先看牌面图像、把多张牌读成一段情境、用牌组关系校准单牌、逆位不机械反义。
这是“怎么解读”的方法层，可以单独用在你自己的塔罗 agent 里（只要你能提供真实牌名/牌位/正逆位）。

安装：

```powershell
openclaw skills install ./skills/longnv-style-tarot --agent your-agent --as longnv-style-tarot --force
```

两个技能建议一起装：`tarot-divination` 管流程，`longnv-style-tarot` 管解读方法。

## 3. `workbuddy-tarot` —— 豆包工作 / WorkBuddy 本地唤醒版

给能执行本地命令的 Agent（豆包工作模式、WorkBuddy 等）用：Agent 会先运行
`scripts/wake-tarot.ps1` 拉起本机抽牌服务，再调用本机接口创建抽牌链接，用户抽完后
读取真实牌面，用 Agent 自己的模型解读。不需要配置 OpenAI 兼容模型。

这个技能需要和仓库里的后端脚本一起用，单独装它只有对话规则，没有真实抽牌能力。
把它复制到豆包工作或 WorkBuddy 的用户技能目录，或直接让 Agent 阅读本文件。

## 许可证与来源

- `longnv-style-tarot` 是一份方法提炼，不是任何创作者的官方教程、授权分身或逐字复刻；来源说明见 `longnv-style-tarot/references/source-notes.md`。
- 塔罗牌义与解读属反思/娱乐性质，不构成医疗、法律、投资等专业建议。
