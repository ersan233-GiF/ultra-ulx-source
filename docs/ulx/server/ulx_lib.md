# ulx_lib.lua

> **路径**: `lua/ulx/server/ulx_lib.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: ULX 扩展库——独占状态、不死模式、插件更新通知、模型标准化

## 一、概述
本文件提供 ULX 专有的辅助功能：
1. **独占状态** (`setExclusive`/`getExclusive`) — 标记玩家处于特殊状态（如被冻结），阻止其他命令叠加
2. **不死模式** (`setNoDie`/`ulxNoDie`) — 玩家死亡时自动重生
3. **插件更新通知** — 管理员上线时检测可用更新
4. **模型路径标准化** (`standardizeModel`)

## 二、关键内容

### 函数清单
| 函数 | 说明 |
|------|------|
| `ulx.setExclusive(ply, action)` | 设置玩家独占状态 |
| `ulx.getExclusive(target, ply)` | 获取玩家独占状态描述（含中文提示） |
| `ulx.clearExclusive(ply)` | 清除独占状态 |
| `ulx.setNoDie(ply, bool)` | 设置不死模式（保存生成信息+阻止死亡） |
| `ulx.standardizeModel(model)` | 标准化模型路径（小写、反斜杠转正斜杠、去重斜杠） |

### Hook
| Hook | 说明 |
|------|------|
| `PlayerDeath` → `ULXCheckDeath` (HOOK_HIGH) | 不死模式校验：阻止死亡、自动重生 |
| `CanPlayerSuicide` → `ULXCheckSuicide` (HOOK_HIGH) | 阻止自杀 |
| `UCLAuthed` → `ULXAdvertiseUpdates` | 管理员认证后检查插件更新 |

### 不死模式实现
当 `ply.ulxNoDie` 为 true 时：
1. 玩家死亡事件被拦截
2. 死亡计数回滚（`AddDeaths(-1)`）
3. 在下帧自动重生并恢复位置和视角
4. 阻止自杀命令

### 插件更新检测
遍历 `ULib.plugins` 表，对比本地 BuildNum 和远程 BuildNum，提示管理员更新。

## 三、与原版 ULX 的差异
- **中文化**：`getExclusive` 的错误提示已中文化（原版为英文）
- **插件更新通知**：添加了中文提示 `"[ULX] 以下插件有可用更新: "`
- `ulx.setExclusive` / `ulx.getExclusive` 是 Ultra-ULX 的新增功能

## 四、优化建议
1. **不死模式性能**：`checkDeath` 中的 `queueFunctionCall` 延迟重生在高速连续死亡场景下可能堆积回调
2. **更新检测时机**：仅在管理员首次认证时检查一次更新，对于长时间运行的服务器不够及时——建议加入定时检查（如每小时）
3. **更新检测 URL**：依赖 `ULib.plugins[].BuildNumRemote` 的外部 URL，若 GitHub 不可访问会静默失败
4. **模型标准化**：`standardizeModel` 使用三次 `gsub`，可合并为一次

## 五、潜在问题
- `checkDeath` 中 `ply.frozen` 检测用于自动重新冻结，但使用了已废弃的 `UnLock()`/`Lock()` API
- `advertiseNewVersions` 中 `ply.ULX_UpdatesAdvertised` 标志因玩家重连而重置，但服务器运行中不会重新检测新版本
