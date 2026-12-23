# 第一次使用指南：口袋里的塔罗师·阿布

阿布有四个入口，第一次用先选一个。想完整体验「问问题 → 抽牌 → 解读」，推荐从微信开始；只想快速试试，直接去 WorkBuddy 免费装。

| 入口 | 适合谁 | 难度 |
| --- | --- | --- |
| 微信 | 想跑完整链路，能配置模型 | 一条命令 |
| 豆包 | 用豆包工作，不想配 API Key | 上传插件 |
| WorkBuddy | 想免费快速上手 | 商店安装 |
| 自己的 Agent / Codex | 已有 Agent，只想要技能 | 放文件夹 |

## 入口一：微信（一条命令）

1. 下载整个仓库并解压：[Download ZIP](https://github.com/meteor-liu11/TarotReader_ClawBot/archive/refs/heads/main.zip)。
2. 在解压出的项目根目录打开 PowerShell，运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
```

脚本会自动检查并安装 Node.js 和 OpenClaw，然后引导你填写模型和 API Key；没有 Key 时也可以用 `-TemplateOnly` 先跑内置离线模板。

3. 配置完成后双击 `start-clawbot.bat` 启动。
4. 在微信里找到阿布，说一句想问的事，它就会发来抽牌链接。

手机打不开抽牌链接时，按 [SETUP.md](SETUP.md) 里的 `-PagesBaseUrl` 说明配置你的 GitHub Pages 地址。

## 入口二：豆包（上传插件）

1. 下载 [TarotReader-Doubao-agent.zip](https://github.com/meteor-liu11/TarotReader_ClawBot/raw/main/dist/TarotReader-Doubao-agent.zip)。
2. 到豆包 / 飞书开放平台创建项目，类型选「普通插件」（Skill / MCP），不要选「定制工作台」或「应用插件」。
3. 在「上传资源」上传这个 ZIP。插件根目录必须直接放 `plugin.json`，业务技能放在 `skills/tarot-agent/SKILL.md`。
4. 发布后在豆包工作里启用，对豆包说「帮我抽个今日运势」。

如果报 `ZIP does not declare a workbench`，说明项目类型选成了「定制工作台」，换一个「普通插件」项目重传即可。

## 入口三：WorkBuddy（技能商店，免费）

1. 打开 WorkBuddy 的技能商店。
2. 搜索「口袋里的塔罗师·阿布」。
3. 免费安装并按提示启用，然后直接和它对话。

## 入口四：自己的 Agent / Codex（装技能）

1. 下载 [TarotReader-Codex-skills.zip](https://github.com/meteor-liu11/TarotReader_ClawBot/raw/main/dist/TarotReader-Codex-skills.zip)。
2. 解压，把技能文件夹放进 Codex 的技能目录（`~/.codex/skills/`），或你自己的 Agent 技能目录。
3. 装好后，Agent 会获得阿布的对话流程、牌阵选择和解读方法：需要解读时调用 `tarot-reading`，查单牌时用 `tarot-card-meanings`，定牌阵时用 `tarot-spread-selection`。

注意：技能包本身不含后端。真实抽牌（拿到专属链接、落库、回传牌面）需要本仓库的后端在运行；只装技能时，适合用它来解牌、学牌义或跑对话流程。

## 常见问题

- **打开抽牌链接提示缺少会话编号**：抽牌页必须先由阿布创建会话才会生成链接，不要直接打开仓库里的静态页面。
- **豆包上传报 `ZIP does not declare a workbench`**：项目类型选成了「定制工作台」，换「普通插件」重传。
- **手机打不开抽牌链接**：后端默认只监听本机，需要按 [SETUP.md](SETUP.md) 配置公网地址（GitHub Pages 或隧道）。
- **抽完牌没有收到解读**：回到对话窗口说一声「抽好了」，Agent 才会读取牌面并解读。

更细的部署和排障说明见 [SETUP.md](SETUP.md) 和 [docs/SKILL-SYNC.md](docs/SKILL-SYNC.md)。
