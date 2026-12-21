# 开源安装教程（Windows）

这套流程面向“在 GitHub 下载后想自己跑起来”的用户：脚本会帮你安装 Node 和
OpenClaw，配置你自己的大模型 API，并启动一个本地可用的塔罗机器人。

> `setup.ps1` 为兼容 Windows PowerShell 5.1 使用英文交互；本教程用中文说明每一步。

## 你需要准备

1. 一台 Windows 电脑（建议 Windows 10/11）。
2. 一个 OpenAI 兼容的模型 API（任选其一即可）：
   - OpenAI 官方：`https://api.openai.com/v1`
   - DeepSeek：`https://api.deepseek.com`
   - 或任何支持 `/v1/chat/completions` 的接口。
3. 该接口的 API Key 和模型名（例如 `gpt-4o-mini`、`deepseek-chat`）。

## 一键安装

下载并解压 GitHub 仓库后，在解压出来的项目根目录打开 PowerShell，运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
```

脚本会依次：

1. 检查并（可选）通过 winget 安装 Node.js。
2. 用 `npm install -g openclaw` 安装 OpenClaw。
3. 初始化 `~/.openclaw` 状态目录；如果目录原本就存在，不会覆盖你的 Hooks 配置。
4. 创建 `tarot` Agent，并把 `skills/` 里的两个技能装进去。
5. 交互式询问模型 API（Base URL / Key / Model），写入 `.env`。
6. 以本地演示模式启动服务（Gateway 用 mock，不会真发微信）。

装好后浏览器打开 http://127.0.0.1:8787/ 即可体验完整抽牌流程。

## 只想本地体验（不用模型）

如果暂时没有 API Key，运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1 -TemplateOnly
```

解读会用内置模板，离线可跑，不产生费用。

## 自定义 Node 或 OpenClaw 位置

启动脚本默认从 `PATH` 寻找 `node` 和 `openclaw`。如果你的安装位置不在 `PATH`
里，可以在 PowerShell 里先设置：

```powershell
$env:TAROT_NODE_PATH = '你的 node.exe 完整路径'
$env:TAROT_OPENCLAW_CMD = '你的 openclaw.cmd 完整路径'
$env:TAROT_OPENCLAW_STATE_DIR = '你的 OpenClaw 状态目录'
```

## 接真实微信（进阶）

接微信需要额外三步，`setup.ps1` 只做安装和配置，不自动扫码：

1. 安装腾讯微信插件并扫码登录（按 OpenClaw 官方文档操作）。
2. 在 OpenClaw 里给 `tarot` Agent 配置一个聊天模型（例如 DeepSeek）。
3. 启动 Gateway，并让业务服务使用真实网关模式。

`setup.ps1` 会写入 `openclaw-weixin:*` 账号通配绑定。OpenClaw 2026.9.x 中，只写
`--bind openclaw-weixin` 的旧绑定不会命中扫码后生成的真实微信账号，消息会落到默认
`main` Agent（回复“我是 OpenClaw 个人助理”）。如曾手工绑定过旧格式，执行：

```powershell
openclaw agents bind --agent tarot --bind "openclaw-weixin:*"
```

然后重启 Gateway，再在微信发送“你好你是谁”验证是否由阿布回复。

这部分因账号和渠道而异，脚本会在结束时打印对应命令提示。

配置完成后，双击 `start-clawbot.bat` 即可启动 Gateway 和本地后端；不带参数时会
自动使用本地模式。需要生成手机可打开的抽牌链接时，再带参数运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\start-stack.ps1 -PagesBaseUrl https://你的用户名.github.io/仓库名/
```

## 新用户测试与卸载

建议用一个全新的 Windows 用户或虚拟机来验证安装链路，避免污染已有环境。

测试步骤：

1. 登录新用户，下载或 clone 仓库到本地。
2. 在项目根目录运行 `powershell -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1 -TemplateOnly`。
3. 打开 http://127.0.0.1:8787/ ，确认能走完“洗牌 → 切牌 → 选牌 → 翻牌 → 解读”全流程。
4. 重点核对：Node 已安装、`openclaw --version` 可用、技能安装成功、`.env` 已生成、服务已启动。

测试完成后运行卸载脚本：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\uninstall.ps1
```

卸载脚本默认只清理本次安装创建的内容；它不会删除你原本就存在的 OpenClaw
配置或其他 Agent。只有确认需要彻底重置时才使用 `-ForceAll`。

## 目录速览

```text
skills/                可单独下载的两个技能
src/                   抽牌后端（零依赖，Node 内置 sqlite/http）
public/                H5 抽卡页面与牌面
setup.ps1              本安装脚本
uninstall.ps1          安全卸载脚本
start-clawbot.bat      完整栈自托管启动器（已装 OpenClaw 与微信插件时使用）
```
