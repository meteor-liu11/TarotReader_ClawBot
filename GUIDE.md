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

## 方式三：豆包工作 / WorkBuddy 插件包

**适合谁**：想用豆包工作或 WorkBuddy 自带模型，不单独配 OpenAI 兼容 API，让 Agent 每次对话自动唤醒本机抽牌服务。

**前提**：后端已经在本机（默认 `127.0.0.1:8787`）或 Agent 能访问的地址运行；Agent 所在环境能执行本地命令。**不需要安装 OpenClaw**。

豆包和 WorkBuddy 的插件清单位置不同，是两个不同的包，请按平台下载：

### 豆包工作

**下载**：`dist/TarotReader-Doubao-agent.zip`（根目录放 `plugin.json`，含 `skills/workbuddy-tarot/SKILL.md`）。

**上传**：进入豆包/飞书开放平台创建项目时，类型必须选「普通插件」（Skill/MCP），**不要选「定制工作台」或「应用插件」**。创建后到「上传资源」上传这个 ZIP。校验规则是插件根目录必须直接放 `plugin.json`，`SKILL.md` 放在 `skills/<技能名>/` 下。如果报 `ZIP does not declare a workbench`，说明项目类型选成了「定制工作台」，换一个「普通插件」项目重传即可。

**使用**：上传并发布后，在豆包工作里启用该插件；执行环境选「本地电脑」，对豆包说「帮我抽个今日运势」。如果后端不在本机，先设置 `TAROT_BACKEND_URL` 指向可用地址。

### WorkBuddy

WorkBuddy 有两个入口，按你用的地方选：

**A. WorkBuddy 技能/插件上传入口（要求文件夹或 zip 含 `SKILL.md`）**

下载 `dist/TarotReader-WorkBuddy-skill.zip`。解压后根目录就是 `SKILL.md`（YAML 头包含 `name: workbuddy-tarot` 和 `description`）和 `scripts/cloud-start.sh`，把解压出的整个文件夹或这个 zip 直接上传即可。

**B. WorkBuddy Code CLI 插件**

下载 `dist/TarotReader-WorkBuddy-plugin.zip`（清单在 `.codebuddy-plugin/plugin.json`，`skills/` 在插件根目录）。解压后任选一种：

```bash
codebuddy --plugin-dir ./解压目录
```

或先进入 WorkBuddy，用 `/plugin install` 从本地目录安装。装完 `/reload-plugins` 加载技能。

**使用**：对 WorkBuddy 说「帮我抽个今日运势」，技能会唤醒本机后端、生成链接并读取真实牌面。后端不在本机时设置 `TAROT_BACKEND_URL`。

### 云电脑（临时体验）

豆包云电脑是一个临时 Debian 沙箱。想在里面跑一次看效果：

1. 下载整个仓库，把项目上传到云电脑并解压。
2. 运行 `bash scripts/cloud-start.sh`。脚本会自动装 Node、绑定 `0.0.0.0:8787`、开一条 localhost.run 隧道、启动后端，并打印手机可打开的地址。
3. 用手机打开脚本打印的 `<公网地址>/health`。

能打开说明沙箱把 8787 暴露到了公网，抽牌链接也能在手机上打开；打不开说明沙箱没有公网入站端口，需要加隧道或把后端放到固定公网机器上。豆包和它在同一台云电脑时用 `http://127.0.0.1:8787` 即可。注意沙箱回收后需要重新上传、重新运行。

**通用测试流程**：

1. 对 Agent 说「帮我抽个今日运势」。
2. 它先确认后端可用（本机 `127.0.0.1:8787` 或 `TAROT_BACKEND_URL`）。
3. 然后调用 `POST http://127.0.0.1:8787/api/agent/inbound`，请求体类似：

```json
{"text":"帮我抽个今日运势","peerId":"local-user","channel":"workbuddy"}
```

4. Agent 把返回的 `reply` 和 `link` 发给你。
5. 在浏览器打开链接，完成洗牌、切牌、选牌、翻牌。
6. 回来说「抽好了」，Agent 调用 `GET http://127.0.0.1:8787/api/draw/<sessionToken>` 拿到真实牌面并解读。

**预期结果**：Agent 不发链接时，先看它是否真的连到了本机后端；如果它把命令发到云端沙箱而不是本机，会连不上 `127.0.0.1`，这时要切换回「本地电脑」执行。

**卸载**：豆包在开放平台停用/删除插件即可；WorkBuddy 用 `/plugin` 停用后删除插件目录。后端本身由你部署，删除后端目录即可。
