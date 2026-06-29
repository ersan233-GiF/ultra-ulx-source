# ulx_command.lua

> **路径**: `lua/ulx/server/ulx_command.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: ULX 核心命令框架——CVar 注册、地图/模式列表、配置文件管理

## 一、概述
本文件是 ULX 命令框架的核心服务端组件：
1. **ulx.convar** — ULX CVar 注册系统，自动生成 `ulx_` 前缀 CVar
2. 地图列表和游戏模式列表的加载
3. 封禁原因预设列表管理
4. CVar 配置持久化——将 CVar 变化自动写入 `data/ultra_ulx/config.txt`
5. 客户端自动补全数据推送

## 二、关键内容

### 核心函数
| 函数 | 说明 |
|------|------|
| `ulx.convar(command, value, help, access)` | 注册 ULX CVar（生成 `ulx_xxx` 格式并关联权限） |
| `ulx.addToHelpManually(category, cmd, string, access_tag)` | 手动添加帮助条目 |
| `ulx.addKickReason(reason)` | 添加封禁原因预设 |
| `sendAutocompletes(ply)` | 向客户端推送地图/模式/原因数据 |
| `cvarChanged(sv_cvar, cl_cvar, ply, old_value, new_value)` | CVar 变化时自动更新 `config.txt` |

### 全局变量
- `ulx.cvars` — CVar 注册表 `table["command"] = {help, cvar, original, obj}`
- `ulx.maps` — 服务器地图列表
- `ulx.gamemodes` — 可用游戏模式列表
- `ulx.common_kick_reasons` — 封禁原因预设

### Hook
- `UCLAuthed` → `sendAutoCompletes` — 玩家认证后发送补全数据
- `PlayerInitialSpawn` → `sendAutoCompletes` — 玩家加入时发送
- `ULibReplicatedCvarChanged` → `ULXCheckCvar` — CVar 变化时写配置（延迟到 ULX 加载完成后注册）

## 三、与原版 ULX 的差异
- 配置文件路径从 `data/ulib/config.txt` 改为 `data/ultra_ulx/config.txt`
- `cvarChanged` 中配置文件更新逻辑使用正则替换，处理了 CVar 大小写不敏感
- 增加了 `ulx.addToHelpManually` 用于手动添加帮助项（原版可能没有）

## 四、优化建议
1. **CVar 写配置的竞态**：多个 CVar 同时变化时，`cvarChanged` 中的读-改-写操作存在竞态条件（两个 CVar 快速连续变化可能导致第二个覆盖第一个的修改）
2. **配置持久化 IO**：每次 CVar 变化都触发 `file.Read` + `file.Write`，高频修改场景（如多个 CVar 连续变化）会导致大量 IO。建议使用去抖动（debounce）延迟写入
3. **正则替换健壮性**：`cvarChanged` 中的正则替换逻辑复杂（大小写不敏感匹配+值替换），可能在某些边缘情况（如含特殊字符的路径）失效
4. **`gsub` 的双重调用**：`cvarChanged` 中 `config:gsub(Ulib.makePatternSafe...)` + 内嵌 `gsub("%a", ...)` 的双重模式处理过于复杂，建议用更简单的方式（如逐行匹配）

## 五、潜在问题
- `sendAutocompletes` 在 `PlayerInitialSpawn` 和 `UCLAuthed` 都注册了，可能导致数据重复发送
- `cvarChanged` 中 `config:match("\r?\n")` 可能在 Windows/Linux 混用环境下选择错误的换行符
