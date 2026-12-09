---
name: workbuddy-tarot
description: "在豆包工作 / WorkBuddy 等可执行本地命令的 Agent 里运行塔罗 ClawBot 抽牌链路。用户要求抽牌、占卜或测运势时使用；负责唤醒本机服务、创建抽牌链接、在用户抽完后读取真实牌面并解读。"
metadata:
  display_name: 塔罗抽牌
  display_description: 唤醒本机塔罗后端、生成抽牌链接，并在用户抽完后读取真实牌面进行解读。
---

# Workbuddy / 豆包工作 · 塔罗抽牌

本技能让一个能执行本地命令或调用本机 HTTP 接口的 Agent，复用塔罗 ClawBot 的真实抽牌后端。后端负责洗牌、切牌、抽牌和正逆位；Agent 只负责唤醒服务、传递问题、在用户抽完后取回真实牌面并用自己的模型解读。此方式不需要安装 OpenClaw。

运行环境可以是用户自己的电脑，也可以是豆包的云电脑；无论哪种，都需要能访问项目目录和 `127.0.0.1:8787`。首次使用先运行对应的初始化脚本，它会自动安装 Node 并启动后端。

默认后端地址是 `http://127.0.0.1:8787`。如果你的塔罗后端已经在另一台机器或另一个端口运行，请先设置 `TAROT_BACKEND_URL`（例如 `https://你的后端地址`），下面所有 `127.0.0.1:8787` 都改用该地址。

如果当前环境提供以下工具，优先调用工具而不是手动运行命令：`tarot_wake`（唤醒后端）、`tarot_create_draw_link`（创建抽牌链接）、`tarot_get_draw_result`（读取牌面）。没有这些工具时，再按下面的脚本和 HTTP 方式执行。

本技能包只含对话规则，不含后端程序。如果当前目录里没有 `scripts/` 目录，说明后端需要另行部署或已在别处运行：跳过下面的脚本步骤，先确认 `127.0.0.1:8787` 或 `TAROT_BACKEND_URL` 可访问，再直接进入第 2 步。

## 触发条件

- 用户明确要抽牌、占卜、测运势：进入抽牌闭环。
- 用户只问未定之事但没提占卜：先问一次是否愿意抽牌，不自动抽。
- 普通聊天或知识问题：正常回答。
- 遇到自伤或即时危险信号：暂停占卜，优先安全关怀。

## 第 1 步：唤醒本机后端

先运行项目里的唤醒脚本（可重复运行，已在运行时会被复用）：

（当前目录没有 `scripts/` 时跳过本步，确认后端地址可访问即可进入第 2 步。）

Windows：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\setup-backend.ps1
```

Linux / macOS / 豆包云电脑：

```bash
bash ./scripts/setup-backend.sh
```

脚本成功会输出类似 `{"ok":true,"app":"http://127.0.0.1:8787","appLive":true,...}`。如果本机服务已经运行，它会直接复用，不会重复启动。

## 第 2 步：创建会话并拿到抽牌链接

向本机后端发送用户原话。使用一个稳定的 `peerId`：如果平台提供当前用户或会话 ID，就用它；否则统一使用 `local-user`。

```powershell
$body = @{ text = '用户原话'; peerId = 'local-user'; channel = 'workbuddy' } | ConvertTo-Json -Compress
Invoke-RestMethod -Method Post -Uri 'http://127.0.0.1:8787/api/agent/inbound' -ContentType 'application/json' -Body $body
```

根据返回处理：

- `intent = chat` 或 `maybe_divination`：把返回的 `reply` 原样说给用户，不抽牌。
- `intent = divination`：把返回的 `reply` 发给用户，并在其中保留服务端给的 `link`。不要自己拼接 URL、token 或牌面。
- 返回错误或限流：按服务端文案如实告诉用户，不绕过。

保存返回的 `sessionToken`，第 3 步要用。

## 第 3 步：用户抽完后读取真实牌面

用户回来说“抽好了”“抽完了”或“看结果”时，读服务端保存的牌面：

```powershell
Invoke-RestMethod -Uri ('http://127.0.0.1:8787/api/draw/' + '<sessionToken>')
```

返回里包含 `question`、`spread` 和 `cards`，每张牌有 `name`、`positionLabel`、`reversed`、`keywords`。这是唯一合法的牌面来源。

- 如果返回“还没有抽牌记录”，提醒用户先完成网页里的洗牌、切牌和选牌。
- 如果会话不存在或过期，请用户回到对话重新发起一次占卜。

## 第 4 步：解读

只解读接口返回的牌，不新增、不替换、不猜测牌名。把每张牌落回它对应的 `positionLabel` 和正逆位去讲，再结合用户的原始问题。

输出不要用标题、编号、emoji 或固定免责声明。多牌按「判断 → 整体判断 → 逐张 → 总结」组织；单牌写五个自然段：总体判断、该牌与位置、情境承接、可执行建议、接下来。

不做绝对化预测，不做医疗、法律、投资建议。表达趋势和可能性，并把观察与建议分开。

## 失败处理

- 本机服务不可达：重新运行 `wake-tarot.ps1`，再重试一次。
- 连续两次失败：明确告诉用户当前无法建立抽牌，不编造链接或牌面。
