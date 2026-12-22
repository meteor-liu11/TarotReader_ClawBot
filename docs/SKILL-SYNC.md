# 统一解读规则与单牌参考

发布版本：豆包插件 0.3.5。README 中两个 dist 下载链接对应本次重新生成的 ZIP。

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
完整旧版 verify.mjs 在基线提交 63477d4 和此次更新均为 44 通过、8 失败、7 待真机。
旧失败项涉及隧道断言、历史积分接口、意图与输出格式、并发历史测试，本次没有将其标记为通过。
