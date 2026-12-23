# 口袋里的塔罗师·阿布

**一个住在微信、豆包、WorkBuddy 和你自己 Agent 里的开源塔罗师。**

_你亲手洗牌、切牌、抽牌；牌序、牌阵和正逆位由服务端决定，AI 只负责把牌讲给你听。_

> [快速开始](#快速开始) · [为什么做它](#为什么做它) · [核心特性](#核心特性) · [文档](#文档)

## 一句话看懂

说一句你想问的事，阿布发来一个专属抽牌链接；你打开链接，跟着手指洗牌、切牌、抽牌，选齐后牌面一起翻开，解读再回到对话窗口。

<table>
  <tr>
    <td><img src="demo-shuffle.gif" width="100%" alt="洗牌"></td>
    <td><img src="demo-cut.gif" width="100%" alt="切牌"></td>
    <td><img src="demo-reveal.gif" width="100%" alt="抽牌"></td>
  </tr>
  <tr>
    <td align="center">洗牌</td>
    <td align="center">切牌</td>
    <td align="center">抽牌</td>
  </tr>
</table>

## 下载：按入口选

| 你想在哪用 | 下载 / 安装 | 说明 |
| --- | --- | --- |
| 微信 | [下载整个仓库](https://github.com/meteor-liu11/TarotReader_ClawBot/archive/refs/heads/main.zip)，运行 `setup.ps1` | 一条命令装好 Node、OpenClaw，配置模型 API |
| 豆包 | [TarotReader-Doubao-agent.zip](https://github.com/meteor-liu11/TarotReader_ClawBot/raw/main/dist/TarotReader-Doubao-agent.zip) | 插件包，上传到「普通插件」项目 |
| WorkBuddy | 在 WorkBuddy 技能商店搜索「口袋里的塔罗师·阿布」 | 已上架，免费使用 |
| 自己的 Agent / Codex | [TarotReader-Codex-skills.zip](https://github.com/meteor-liu11/TarotReader_ClawBot/raw/main/dist/TarotReader-Codex-skills.zip) | 技能文件夹，放进 `~/.codex/skills/` 或你的 Agent 技能目录 |

## 快速开始

### 在微信里用（一条命令）

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
```

脚本会自动检查并安装 Node.js 和 OpenClaw，然后引导你填写模型和 API Key；配置完双击 `start-clawbot.bat`，就能在微信里找阿布抽牌。只想先体验流程，可以加 `-TemplateOnly` 用内置离线模板跑。详细步骤见 [GUIDE.md](GUIDE.md)。

### 在豆包里用

下载 `TarotReader-Doubao-agent.zip`，在豆包 / 飞书开放平台创建「普通插件」项目，到「上传资源」上传这个 ZIP，发布后在豆包工作里启用。对豆包说「帮我抽个今日运势」即可。

### 在 WorkBuddy 里用

打开 WorkBuddy 技能商店，搜索「口袋里的塔罗师·阿布」，免费安装并按提示启用。

### 装进自己的 Agent / Codex

下载 `TarotReader-Codex-skills.zip`，解压把技能文件夹放进 Codex 的技能目录（`~/.codex/skills/`，或你自己的 Agent 技能目录）。技能会带来阿布的对话流程和解读方法；真实抽牌需要本仓库的后端在运行。详见 [skills/README.md](skills/README.md)。

## 三步完成一次占卜

1. 在微信 / 豆包 / WorkBuddy 里说一句「帮我抽个十二月运势」，或者说你真正想问的事。
2. 点开它发来的链接，跟着手指把牌洗开、切好、抽出来。
3. 选齐后牌面一起揭开，解读自动发回对话窗口。

## 为什么做它

大多数「AI 算塔罗」只是点一下随机蹦一张牌，没有洗牌、切牌的过程，也说不清牌是不是模型临时编的。阿布想把占卜还原成一次真实的抽牌：牌由服务端真实决定，过程你亲自参与，结果可以复核；AI 只负责把牌讲给你听。

## 核心特性

### 先听懂问题，再定牌阵

它不只会机械发链接。先理解你问的是感情、事业、选择还是运势，再从已注册的牌阵里挑；都不贴合时，会按「最少够用」的原则把问题拆成 1–6 个观察角度，组合成一个专属牌阵。你也可以说「从事业和感情两个角度看这件事」，让它现排一个。

### 真实抽牌，可审计

完整 78 张牌，牌阵、牌位、正逆位都由服务端决定并落库；洗牌时长、切牌份量、点选顺序会折进随机种子，同一局可以复核。每次链接是一次性 token，10 分钟过期。

### 抽牌有仪式感

洗牌跟手散开、切牌有杠杆分量、抽牌可预选可撤回；所有牌背朝上，选齐才一起翻开。

### 解读直接，不绕弯子

作者自己会塔罗，把抽牌、读牌的习惯，加上整理的 800 份真实塔罗回答，写成一套图像优先、直接不绕弯子的解读方法；78 张牌义按需读取，不把整本牌义塞进提示词。

### 不锁模型，零依赖

任意 OpenAI 兼容接口都能接（DeepSeek、OpenAI 等）；没有 Key 也能用内置离线模板先跑通流程。后端只用 Node 内置模块，不需要 npm install。

## 文档

- [GUIDE.md](GUIDE.md)：第一次使用的说明书
- [SETUP.md](SETUP.md)：微信自托管详细配置
- [skills/README.md](skills/README.md)：技能与解读方法说明
- [docs/SKILL-SYNC.md](docs/SKILL-SYNC.md)：技能包同步与更新说明

## 隐私与边界

你的 API Key、聊天内容都留在本机。塔罗解读属于反思与娱乐，不构成医疗、法律、投资等专业建议。牌面是确定的，解读是开放的；现实永远比牌面更值得你认真对待。

后端运行位置：豆包云电脑和 WorkBuddy 云端模式使用临时后端，任务或沙箱结束后即释放；WorkBuddy 本地桌面、Codex / Claude Code、微信 / OpenClaw 的后端跑在你自己的电脑上，抽牌记录和配置留在本机。

## 开源与许可

MIT 许可，牌面使用公版 Rider-Waite 牌组。欢迎 star、提 issue、一起改进。

## 更新记录

- 豆包插件 0.4.0：插件内业务技能按 `plugin.json` + `skills/tarot-agent/SKILL.md` 结构打包；新增「问题理解与牌阵选择」技能。详见 [技能同步说明](docs/SKILL-SYNC.md)。
