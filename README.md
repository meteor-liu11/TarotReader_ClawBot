<div align="center">

<h1>塔罗 ClawBot 🃏</h1>

<p><strong>一个住在你手机里的塔罗师。</strong> 你可以把它安在微信里、豆包里，或者 WorkBuddy 里——想抽的时候，在对话里说出你的问题，它发来一个专属链接；你亲手洗牌、切牌、抽牌，牌面揭开后回到对话窗口，一段只属于你的解读就来了。</p>

<p>牌面由服务端真实决定，AI 只负责把牌讲给你听——<strong>不编牌、不换牌</strong>。</p>

<br>

[![License: MIT](https://img.shields.io/badge/license-MIT-2f6f5e.svg?style=flat-square)](LICENSE)
[![GitHub stars](https://img.shields.io/github/stars/meteor-liu11/TarotReader_ClawBot.svg?style=flat-square)](https://github.com/meteor-liu11/TarotReader_ClawBot/stargazers)
[![GitHub forks](https://img.shields.io/github/forks/meteor-liu11/TarotReader_ClawBot.svg?style=flat-square)](https://github.com/meteor-liu11/TarotReader_ClawBot/network/members)
[![entry: WeChat + Doubao](https://img.shields.io/badge/entry-WeChat%20%2B%20Doubao-2f6f5e.svg?style=flat-square)](#三种使用方式按需求选)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-ff69b4.svg?style=flat-square)](https://github.com/meteor-liu11/TarotReader_ClawBot/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22)

<br>

[💬 提建议](https://github.com/meteor-liu11/TarotReader_ClawBot/issues/new?labels=enhancement) · [🐛 报问题](https://github.com/meteor-liu11/TarotReader_ClawBot/issues/new?labels=bug)

</div>

<details>
<summary>📖 目录</summary>

- [先看一眼](#先看一眼)
- [它是怎么陪你抽一次的](#它是怎么陪你抽一次的)
- [它为什么像一次真实的占卜](#它为什么像一次真实的占卜)
- [它不会只甩一种牌阵给你](#它不会只甩一种牌阵给你)
- [解读是什么样的](#解读是什么样的)
- [三种使用方式，按需求选](#三种使用方式按需求选)
- [真实、可审计、不编牌](#真实可审计不编牌)
- [自带模型，按需付费](#自带模型按需付费)
- [开源与自托管](#开源与自托管)
- [隐私与边界](#隐私与边界)
- [License](#license)

</details>

---

## 先看一眼

| 洗牌跟着手指走 | 切多少，你说了算 | 选齐才一起翻开 |
| :---: | :---: | :---: |
| ![洗牌](demo-shuffle.gif) | ![切牌](demo-cut.gif) | ![翻牌](demo-reveal.gif) |

---

## 它是怎么陪你抽一次的

1. **你提问**：在微信 / 豆包 / WorkBuddy 里说出想问的事，或者简单说一句「抽个十二月运势」。
2. **它发来专属链接**：一个只属于这一次的抽牌链接，真的跟着你的手洗牌、切牌、选牌，不是点一下就随机出结果。
3. **回到对话看解读**：选齐后牌面一起揭开，解读自动回到你的对话窗口。

## 它为什么像一次真实的占卜

- **洗牌跟着手指走**：不是点一下随机生成，牌堆会顺着你的拖动散开、打转，洗得越久，结果越不一样。
- **切牌有分量**：拖动杠杆决定切多少张，切下去的厚度、角度都进入这次牌序。
- **抽牌可以反悔**：轻触先预选，确认后才落位，也能撤回重选；所有牌背朝上，选齐才一起揭开。
- **你的手势真的影响结果**：洗牌时长、切牌位置、点选顺序都会被折进随机种子并落库。结果可复现、可审计，但 AI 全程碰不到牌堆。

## 它不会只甩一种牌阵给你

它不只会机械发链接，会先听你问什么：是明确占卜、单纯倾诉，还是一个还没确定的结果；需要时会像真人塔罗师一样，先问清关系、进展和你在意什么，再按你的问题挑牌阵。

能看懂的话题和牌阵包括：

- 感情、桃花、复合、选择、自我探索
- 事业、财运、日常指引
- 单张指引、三牌时间流、四维关系、五维事业
- 马蹄形牌阵、凯尔特十字
- 月运势、周运势、年运势，可按时间线或生活领域拆开看
- 你也可以说「从事业和感情两个角度看这件事」，让它为你排一个专属牌阵

**牌阵是为你当下这个问题选的，灵活，不固定。**

## 解读是什么样的

- **温和、清醒、有分寸**：不装神弄鬼，也不绝对化，更不把话说死。
- **先看牌面，再把牌阵读成一段情境**：从整组牌的样子出发，结合你的问题和牌位来解读，而不是背牌义。
- **落在反思和方向感上**：把塔罗当作一面镜子，不做预言、不吓唬人。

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

## License

本项目采用 [MIT License](LICENSE)。
