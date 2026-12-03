# 开源安装教程（Windows）

这套流程面向“想在 GitHub 上下载后自己跑起来”的用户：脚本会帮你装 Node 和
OpenClaw，配置你自己的大模型 API，并启动一个本地可用的塔罗机器人。

> 脚本 `setup.ps1` 为了兼容 Windows PowerShell 5.1，界面是英文；本教程用中文说明每一步。

## 你需要准备

1. 一台 Windows 电脑（建议 Windows 10/11）。
2. 一个 OpenAI 兼容的模型 API（任选其一即可）：
   - OpenAI 官方：`https://api.openai.com/v1`
   - DeepSeek：`https://api.deepseek.com`
   - 或任何支持 `/v1/chat/completions` 的接口。
3. 该接口的 API Key 和模型名（例如 `gpt-4o-mini`、`deepseek-chat`）。

## 一键安装

在项目根目录（`demo/`）打开 PowerShell，运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
```

脚本会依次：

1. 检查并（可选）安装 Node.js。
2. 用 `npm install -g openclaw` 安装 OpenClaw。
3. 初始化 `~/.openclaw` 状态目录。
4. 配置 HTTP Hooks、创建 `tarot` agent，并把 `skills/` 里的两个技能装进去。
5. 交互式询问你的模型 API（Base URL / Key / Model），写入 `.env`。
6. 以本地演示模式启动服务（Gateway 用 mock，不会真发微信）。

装好后浏览器打开 http://127.0.0.1:8787/ 即可体验完整抽牌流程。

## 只想本地体验（不用模型）

如果暂时没有 API Key，运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1 -TemplateOnly
```

解读会用内置的确定性模板，离线可跑。

## 接真实微信（进阶）

接微信需要额外三步，`setup.ps1` 只做安装和配置，不自动扫码：

1. 安装腾讯微信插件并扫码登录（按 OpenClaw 官方文档操作）。
2. 在 OpenClaw 里给 `tarot` agent 配置一个聊天模型（例如 DeepSeek）。
3. 启动 Gateway，并让 `src/gateway.mjs` 使用 `GATEWAY_MODE=live`。

这部分因账号和渠道而异，脚本会在结束时打印对应命令提示。

## 目录速览

```text
skills/               可单独下载的两个技能
src/                  抽牌后端（零依赖，Node 内置 sqlite/http）
public/               H5 抽卡页面与牌面
scripts/setup.ps1     本安装脚本
start-clawbot.bat     完整栈一键启动（本机已有 OpenClaw 时使用）
```
