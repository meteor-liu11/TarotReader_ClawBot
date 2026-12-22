# 统一解读规则与单牌参考

发布版本：豆包插件 0.4.0。README 中两个 dist 下载链接对应本次重新生成的 ZIP。

豆包 0.4.0 使用平台自带模型理解问题，先判断必要背景是否缺失，已知信息不重复问，可选补充不强制。月运先确认时间/领域，再通过现有后端两轮接口提交问题与选择；核对实际牌阵后才发送链接。若后端返回单张或不匹配的周期牌阵，停止发送错误链接并说明原因。该调整属于技能流程，未改变后端识别代码；效果仍需在豆包真实对话中验证。本版本按插件内业务技能要求恢复为 `plugin.json` + `skills/tarot-agent/SKILL.md`，并清理 SKILL frontmatter 为 `name`、`description`、`metadata.display_name`、`metadata.display_description` 的最小合规结构。

## 文件与职责

| 仓库路径 | 内容 |
| --- | --- |
| `skills/tarot-reading/SKILL.md` | 所有牌阵共用的解读入口 |
| `skills/tarot-reading/references/reading-contract.md` | 整体判断、逐张解释、单牌与多牌输出契约 |
| `skills/tarot-reading/references/interpretation-examples.md` | 意象到问题的桥接示例 |
| `skills/tarot-reading/references/spread-design.md` | 牌位设计方法 |
| `skills/tarot-card-meanings/SKILL.md` | 牌义读取与意象转译规则 |
| `skills/tarot-card-meanings/references/cards/*.md` | 78 张单牌参考 |
| `skills/tarot-card-meanings/references/index.md` | 牌名到 cardId 的索引 |
| `skills/tarot-card-meanings/references/sources.md` | 来源与解释边界 |
| `skills/tarot-divination/`、`agent/SKILL.md` | 微信闭环接入通用契约 |
| `skills/tarot-agent/` | 豆包读取真实牌后，读取相同契约和本次单牌 |
| `src/reading.mjs` | 后端生成 prompt 时读取契约并去重加载本次抽到的牌义 |
| `setup.ps1`、`scripts/install-inbound-guard.ps1` | 安装和同步三个微信技能 |
| `scripts/check-reading-contract.mjs` | 检查所有内置牌阵使用契约和选中牌义 |
| `scripts/build-skill-packages.ps1` | 从仓库源文件重建两个公开 ZIP |

解读方法只维护在 tarot-reading；旧 case-tarot 为兼容入口，新安装使用 tarot-reading。
历史合集 references/cards.md 保留在源码中供追溯，不作为当前解读入口，也不装入下载包。

## 更新流程

先改开发源目录的 tarot-reading 和 tarot-card-meanings，再同步 demo/skills 做回归。
发布时同步到本仓库 skills/，同步 demo 的 src/reading.mjs 和检查脚本。
实际机器人使用自己的 OpenClaw workspace-tarot/skills/；仓库推送不会自动修改用户运行环境。

```powershell
node scripts/check-reading-contract.mjs
powershell -NoProfile -ExecutionPolicy Bypass -File scripts/build-skill-packages.ps1
```

纯技能包包含四个技能目录；豆包插件包含根目录 plugin.json、tarot-agent、tarot-reading、tarot-card-meanings。
两个包都包含完整78张参考文件。解读时只读取本次抽到的单牌，不把78张全塞进 prompt。
包内不包含模型密钥、登录凭据、数据库、运行日志或牌图。

旧用户更新时同时替换解读技能与牌义技能，重新加载插件；微信自托管用户还应重启后端和 Gateway。
按需读取的代码检查不等同于模型质量评测；发布后仍需要用真实对话检查输出。

本次验证：78 张牌逐一构建 prompt、所有内置牌阵契约检查通过；ZIP 内容逐文件哈希与源文件一致。
旧版 verify.mjs 在基线提交 63477d4 为 44 通过、8 失败、7 待真机。
后续已清理积分、兑换码、赠送积分和牌阵价格字段；新建数据库不再创建积分表，旧数据库历史数据保留且不再使用。
回归改为检查当前产品行为：HTTPS 服务地址兼容、跨平台配置换行、邀请状态、多条消息完整性，以及完成真实步骤后的20用户模拟并发。修正后为52通过、0失败、7待真机。
这些测试使用 mock 网关与模板解读，不代表真实微信投递和模型输出质量已完成验收。
