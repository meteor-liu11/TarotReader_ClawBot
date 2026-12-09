# 三种使用方式指南

这个仓库按三种方式使用。先看你要哪一种，再下载对应的内容。

## 方式一：完整自托管（微信 ClawBot 链路）

**适合谁**：想在 Windows 上自己跑微信机器人，愿意配置微信插件和模型。

**下载内容**：整个仓库。

下载地址：[Download ZIP](https://github.com/meteor-liu11/TarotReader_ClawBot/archive/refs/heads/main.zip)

**使用步骤**：

1. 解压 ZIP，进入解压出来的项目根目录。
2. 打开 PowerShell，运行 `powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1`。
3. 按提示装 Node、OpenClaw，并填你的模型 API（也可以 `-TemplateOnly` 先离线体验）。
4. 本地体验打开 http://127.0.0.1:8787/ 。
5. 接真实微信：安装微信插件、扫码登录、给 `tarot` Agent 配模型。
6. 日常启动：双击 `start-clawbot.bat`。不带参数是本地模式；手机要开抽牌链接时带 `-PagesBaseUrl`。

## 方式二：只下载塔罗技能

**适合谁**：已经有 OpenClaw，已经有自己的 Agent 和模型，只要塔罗的对话规则和解读方法。

**下载内容**：两个技能目录。

下载已经打好的技能包 `dist/TarotReader-skills-only.zip`，解压后按下面的命令安装。

**安装**：

```powershell
openclaw skills install .\skills\tarot-divination --agent your-agent --as tarot-divination --force
openclaw skills install .\skills\longnv-style-tarot --agent your-agent --as longnv-style-tarot --force
```

说明：只装技能不会获得真实抽牌能力；真实牌面仍需本仓库后端或你自己的抽牌服务。

## 方式三：豆包工作 / WorkBuddy 本地唤醒

**适合谁**：想用豆包工作或 WorkBuddy 自带模型，不单独配 OpenAI 兼容 API，让 Agent 每次对话自动唤醒本机抽牌服务。

**前提**：本机装有 Node 22+，Agent 所在环境能执行本机 PowerShell 命令。**不需要安装 OpenClaw**。

**下载内容**：整个仓库 ZIP（后端 `src/`、`public/` 必须和脚本一起存在），或至少保留这些目录和文件：

- `src/`
- `public/`
- `scripts/wake-tarot.ps1`、`scripts/wake-tarot.bat`、`scripts/setup-backend.ps1`
- `skills/workbuddy-tarot/SKILL.md`

**在豆包工作中的配置**：

1. 打开豆包桌面客户端，切到「工作模式」，执行环境选「本地电脑」。
2. 解压仓库后运行 `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup-backend.ps1`，只准备后端，不装 OpenClaw；云电脑用 `bash ./scripts/setup-backend.sh`。
3. 让豆包在任务中读取 `workbuddy-tarot/SKILL.md`，或把技能内容粘贴为任务背景。
4. 允许它执行本地 PowerShell 命令。

**在 WorkBuddy 中的配置**：

1. 打开 WorkBuddy，打开本仓库目录。
2. 先运行 `.\scripts\setup-backend.ps1`，只准备后端，不装 OpenClaw。
3. 确认它使用本地模型或你自己添加的模型。
4. 让 WorkBuddy 读取 `skills/workbuddy-tarot/SKILL.md`。
5. 允许它执行本地终端命令。

**测试流程**：

1. 对 Agent 说「帮我抽个今日运势」。
2. 它应该先运行 `powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\wake-tarot.ps1`，输出 `{"ok":true,...}`。
3. 然后调用 `POST http://127.0.0.1:8787/api/agent/inbound`，请求体类似：

```json
{"text":"帮我抽个今日运势","peerId":"local-user","channel":"workbuddy"}
```

4. Agent 把返回的 `reply` 和 `link` 发给你。
5. 在浏览器打开链接，完成洗牌、切牌、选牌、翻牌。
6. 回来说「抽好了」，Agent 调用 `GET http://127.0.0.1:8787/api/draw/<sessionToken>` 拿到真实牌面并解读。

**预期结果**：Agent 不发链接时，先看它是否真的执行了 `wake-tarot.ps1`；如果它把命令发到云端沙箱而不是本机，会连不上 `127.0.0.1`，这时要切换回「本地电脑」执行。

**卸载**：Windows 双击解压目录里的 `uninstall-backend.bat`，它会停掉后端、删除 `.env/data/.work`，再删掉整个文件夹；云电脑运行 `bash ./scripts/uninstall-backend.sh`，然后手动删除文件夹即可。想连同 Node 一起删，Windows 再运行 `winget uninstall OpenJS.NodeJS.LTS`，云电脑删除 `~/.nvm`。
