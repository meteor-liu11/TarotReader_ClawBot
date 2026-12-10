# 塔罗 ClawBot

一个住在你微信里的塔罗师：你说出想问的事，它发来一个专属抽牌链接；你亲手洗牌、切牌、抽牌，牌面揭开后，一段只属于你的解读会发回微信。

**牌面由服务端真实决定，AI 只负责把牌讲给你听——不编牌、不换牌。**

[![License: MIT](https://img.shields.io/badge/license-MIT-2f6f5e.svg)](LICENSE)
[![Node](https://img.shields.io/badge/node-zero--dependency-2f6f5e.svg)](#开源与自托管)
[![H5](https://img.shields.io/badge/H5-live%20demo-2f6f5e.svg)](https://meteor-liu11.github.io/TarotReader_ClawBot/)
[![entry](https://img.shields.io/badge/entry-WeChat%20%2B%20Doubao-2f6f5e.svg)](#三种使用方式按需求选)

<table>
  <tr>
    <td align="center"><img src="docs/assets/demo-shuffle.gif" width="230" alt="洗牌跟着手指散开"><br><sub>洗牌跟着手指散开</sub></td>
    <td align="center"><img src="docs/assets/demo-cut.gif" width="230" alt="拖动杠杆切牌"><br><sub>切多少，你说了算</sub></td>
    <td align="center"><img src="docs/assets/demo-reveal.gif" width="230" alt="选齐后一起翻牌"><br><sub>选齐四张才一起翻开</sub></td>
  </tr>
</table>

不用下载，先在浏览器里抽一把：[在线抽牌页](https://meteor-liu11.github.io/TarotReader_ClawBot/)（纯 H5 前端；接真实微信、看下面的完整自托管）。

## 下载前先分清两样东西

| 你要做什么 | 下载这个 | 里面有什么 |
| --- | --- | --- |
| 在云电脑或本机跑完整抽牌页 + 后端 | 整个仓库 [main.zip](https://github.com/meteor-liu11/TarotReader_ClawBot/archive/refs/heads/main.zip) | `src/`、`public/`（含 `draw.js`、`play.js`、牌图）、`scripts/` |
| 只给已有后端装豆包插件 | [TarotReader-Doubao-agent.zip](https://github.com/meteor-liu11/TarotReader_ClawBot/raw/main/dist/TarotReader-Doubao-agent.zip) | `plugin.json` + `SKILL.md` + `cloud-start.sh`，**不含抽牌页** |
| 只给已有后端装 WorkBuddy 插件 | [TarotReader-WorkBuddy-plugin.zip](https://github.com/meteor-liu11/TarotReader_ClawBot/raw/main/dist/TarotReader-WorkBuddy-plugin.zip) | 同上，清单在 `.codebuddy-plugin/` |

只下载插件包不会更新抽牌页。抽牌页、翻牌逻辑和后端代码都在仓库里；云电脑里要跑最新翻牌逻辑，必须把**仓库**更新到最新，而不是只换插件。

## 三种使用方式，按需求选

### 方式一：完整自托管，接真实微信

适合想在自己的 Windows 电脑上跑完整链路的人，包括微信入口、Gateway、抽牌服务和解读回传。

下载整个仓库：[Download ZIP](https://github.com/meteor-liu11/TarotReader_ClawBot/archive/refs/heads/main.zip)

开始：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
```

接微信后双击 `start-clawbot.bat`，不带参数时默认启动本地模式；需要手机打开抽牌链接时再传入你自己的 GitHub Pages 地址。

### 方式二：只要塔罗技能，装进自己的 Agent

适合已经用 OpenClaw、有自己的 Agent 和模型，只想拿走对话规则和解读方法的人。

下载已经打好的技能包：[TarotReader-skills-only.zip](https://github.com/meteor-liu11/TarotReader_ClawBot/raw/main/dist/TarotReader-skills-only.zip)

安装：

```powershell
openclaw skills install .\skills\tarot-divination --agent your-agent --as tarot-divination --force
openclaw skills install .\skills\longnv-style-tarot --agent your-agent --as longnv-style-tarot --force
```

### 方式三：豆包工作 / WorkBuddy 插件包

适合想用豆包工作或 WorkBuddy 自带模型、让它每次对话自动拉起本机抽牌服务的人。后端需要已经在本机（`127.0.0.1:8787`）或 Agent 能访问的地址运行。

豆包和 WorkBuddy 的插件清单位置不同，请按平台下载对应包，不要混用：

- 豆包工作：下载 [TarotReader-Doubao-agent.zip](https://github.com/meteor-liu11/TarotReader_ClawBot/raw/main/dist/TarotReader-Doubao-agent.zip)，在豆包/飞书开放平台创建「普通插件」项目后到「上传资源」上传（不要选「定制工作台」）；插件包根目录必须放 `plugin.json`。
- WorkBuddy：下载 [TarotReader-WorkBuddy-plugin.zip](https://github.com/meteor-liu11/TarotReader_ClawBot/raw/main/dist/TarotReader-WorkBuddy-plugin.zip)，用 `codebuddy --plugin-dir` 或 `/plugin install` 加载；清单在 `.codebuddy-plugin/plugin.json`。

两个包都只含技能规则，不含牌图和后端程序。后端要从零自建，请回到方式一下载整个仓库。详细步骤见 [GUIDE.md](GUIDE.md)。

如果你用的是豆包或 WorkBuddy 的云电脑：它是临时沙箱，没有常驻公网后端，每次新会话都要重新执行 `bash scripts/cloud-start.sh` 拉起后端（技能也会先尝试自动拉起）。脚本会自动开一条 localhost.run 隧道，让抽牌链接能在手机上打开；隧道失败时看 `.work/tunnel.log`。抽完牌后需要回一句「抽好了」，Agent 才会读取牌面并解读——聊天平台不会在后台主动给你推消息。

## 三步，完成一次占卜

1. 在微信里说一句「帮我抽个十二月运势」，或者说你心里真正想问的事。
2. 点开它发来的链接，跟着手指把牌洗开、切好、抽出来。
3. 选齐后牌面一起揭开，解读自动发回微信，你直接回对话看。

## 它为什么像一次真实的占卜

- **洗牌跟着手指走**：不是点一下随机生成，牌堆会顺着你的拖动散开、打转，洗得越久，结果越不一样。
- **切牌有分量**：拖动杠杆决定切多少张，切下去的厚度、角度都进入这次牌序。
- **抽牌可以反悔**：轻触先预选，确认后才落位，也能撤回重选；所有牌背朝上，选齐才一起揭开。
- **你的手势真的影响结果**：洗牌时长、切牌位置、点选顺序都会被折进随机种子并落库。结果可复现、可审计，但 AI 全程碰不到牌堆。

## 它会听你问什么

它不只会机械发链接。先判断你是在明确占卜、单纯倾诉，还是想问一个还没确定的结果；需要时会像真人塔罗师一样，先问清关系、进展和你在意什么，再给你挑牌阵。

能看懂的话题和牌阵包括：

- 感情、桃花、复合、选择、自我探索
- 事业、财运、日常指引
- 单张指引、三牌时间流、四维关系、五维事业
- 马蹄形牌阵、凯尔特十字
- 月运势、周运势、年运势，可按时间线或生活领域拆开看
- 你也可以说「从事业和感情两个角度看这件事」，让它给你排一个专属牌阵

## 真实、可审计、不编牌

- 完整 78 张塔罗牌库，牌阵位置、正逆位都由服务端决定并保存。
- 抽牌种子来自安全随机源，洗牌手势一起落库，同一局可以复核。
- 每次链接都是一次性 token，10 分钟过期，用完即失效。
- 你的 API Key、聊天内容都留在本机，不进入仓库。

## 自带模型，按需付费

不绑定任何厂商。配置一个 OpenAI 兼容接口就能用，DeepSeek、OpenAI 或其它支持 `/v1/chat/completions` 的服务都可以。

没有 API Key 也能跑：内置离线解读模板，先体验完整流程，再决定接哪个模型。

## 开源与自托管

这是开源项目，你可以自己跑一个。Windows 用户一条命令启动本地演示：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1 -TemplateOnly
```

然后打开 http://127.0.0.1:8787/ 体验完整抽牌闭环。要接真实微信，安装微信插件并配置自己的模型即可，详见 [SETUP.md](SETUP.md)。

只想把塔罗技能放进自己的 OpenClaw Agent，不装后端：

```powershell
openclaw skills install .\skills\tarot-divination --agent your-agent --as tarot-divination --force
openclaw skills install .\skills\longnv-style-tarot --agent your-agent --as longnv-style-tarot --force
```

详见 [skills/README.md](skills/README.md)。

第三种玩法是给豆包工作或 WorkBuddy 装插件：每次对话它会自己唤醒本机抽牌服务、创建链接、取回真实牌面，用平台自带模型解读，不需要配置 API Key。豆包下载 `TarotReader-Doubao-agent.zip`，WorkBuddy 下载 `TarotReader-WorkBuddy-plugin.zip`，对话规则见 `skills/workbuddy-tarot/SKILL.md`。

## 隐私与边界

塔罗解读属于反思与娱乐，不构成医疗、法律、投资等专业建议。牌面是确定的，解读是开放的；现实永远比牌面更值得你认真对待。
