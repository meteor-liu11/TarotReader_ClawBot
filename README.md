# 塔罗 ClawBot

把“微信提问 → 网页抽牌 → 数据回传 → AI 解读 → 回微信”做成一个可自托管的开源塔罗机器人。牌面由服务端真实决定，AI 只负责解读，不编牌、不换牌。

面向两类用户：

- 想快速本地体验完整抽牌闭环的用户：一条命令即可，不需要 API Key。
- 想接入真实微信、用自己的模型 API 运行的用户：按下方进阶说明自托管。

## 特性

- 完整抽卡仪式：洗牌、切牌、选牌，选齐后由服务端统一翻牌。
- 真实牌面：78 张牌、牌阵、正逆位都由后端决定并落库，AI 无法伪造。
- 自带模型接口：不写死任何厂商，OpenAI、DeepSeek 等 OpenAI 兼容接口都能用。
- 零 npm 依赖：后端使用 Node 内置 `node:sqlite` 和 `node:http`，无需 `npm install`。
- 无付费点数系统：用户配置自己的模型 API，成本可控。
- 技能可独立安装：不装后端也能把塔罗技能放进自己的 OpenClaw Agent。

## 快速开始（Windows）

从 GitHub 下载本仓库 ZIP 并解压，然后在解压后的项目根目录打开 PowerShell，运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1 -TemplateOnly
```

脚本会检查并安装 Node.js 与 OpenClaw，初始化本地状态，安装两个塔罗技能，并启动本地演示。`-TemplateOnly` 使用内置解读，不需要 API Key，也不会花钱。

启动后打开：

```text
http://127.0.0.1:8787/
```

按页面提示走一遍“放行 → 抽牌 → 洗牌 → 切牌 → 选牌 → 翻牌 → 解读”即可。

也可以直接运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
```

此时脚本会交互式询问你的 OpenAI 兼容 API Base URL、Key 和模型名，例如 DeepSeek：

```text
API base URL: https://api.deepseek.com
Model name:   deepseek-chat
```

## 配置自己的模型 API

`setup.ps1` 会生成一个 `.env` 文件（已加入 `.gitignore`）。其中关键项是：

```text
GATEWAY_MODE=mock
READING_MODE=template
OPENAI_API_KEY=
OPENAI_BASE_URL=https://api.openai.com/v1
OPENAI_MODEL=gpt-4o-mini
```

- `READING_MODE=template`：离线使用内置解读。
- `READING_MODE=llm`：调用你填写的 OpenAI 兼容接口。
- `GATEWAY_MODE=mock`：本地演示模式，不真的发微信。

## 接真实微信（进阶）

本地演示跑通后，接真实微信还需要三步，`setup.ps1` 不会自动扫码：

1. 安装腾讯微信插件并扫码登录。
2. 给 `tarot` Agent 配置一个聊天模型。
3. 启动 Gateway 并把业务服务切换到真实网关模式。

这一步涉及账号、渠道和公网入口，建议在独立环境中完成。Windows 自托管启动器：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\start-stack.ps1 -LocalOnly
```

配置完成后，日常使用双击 `start-clawbot.bat` 即可：不带参数时会启动 Gateway 和
本地后端；要生成可分享给手机的抽牌链接时，再传入你自己的 GitHub Pages 地址：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\start-stack.ps1 -PagesBaseUrl https://<your-account>.github.io/<repo>/
```

公网模式需要 Cloudflare Tunnel 或 ngrok，并对应修改 GitHub Pages 地址。启动器会自动寻找 `node`、`openclaw` 和状态目录；如使用自定义位置，可设置：

```powershell
$env:TAROT_NODE_PATH = 'C:\path\to\node.exe'
$env:TAROT_OPENCLAW_CMD = 'C:\path\to\openclaw.cmd'
$env:TAROT_OPENCLAW_STATE_DIR = 'C:\path\to\.openclaw'
```

## 单独安装塔罗技能

只想把技能放进自己的 Agent，不装后端：

```powershell
openclaw skills install .\skills\tarot-divination --agent your-agent --as tarot-divination --force
openclaw skills install .\skills\longnv-style-tarot --agent your-agent --as longnv-style-tarot --force
```

详细说明见 [skills/README.md](skills/README.md)。

## 卸载

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\uninstall.ps1
```

卸载脚本默认只清理本项目创建的内容，不会删除你原本就存在的 OpenClaw 配置或其他 Agent。只有需要彻底重置时才使用 `-ForceAll`。

## 目录

```text
skills/                可单独安装的两个塔罗技能
src/                   抽牌后端（Node 内置 sqlite/http，零依赖）
public/                H5 抽卡页面与牌面
scripts/               安装、启动、诊断与自托管脚本
agent/                 OpenClaw Agent 与入站 guard 配置
setup.ps1              一键安装脚本
uninstall.ps1          安全卸载脚本
```

## 隐私与安全

- API Key、Hooks token 等密钥只写入本地 `.env` 或 OpenClaw 状态目录，不进入 Git。
- 后端默认只监听 `127.0.0.1`；公网模式通过隧道转发必要 API，不直接暴露业务端口。
- 抽牌会话使用一次性 token，消费后失效。

## 现状与免责声明

这是一个正在迭代的 MVP：本地演示和真实微信链路都已跑通，但真实微信接入仍需按官方文档完成插件与账号配置。塔罗解读属于反思与娱乐，不构成医疗、法律、投资等专业建议。
