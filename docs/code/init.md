# ulx/init.lua - 服务端主初始化脚本

> **路径**: `lua/ulx/init.lua`
> **类型**: SERVER
> **行数**: 95 (优化后，原 ~180)
> **依赖**: ULib 框架

## 功能概述

服务端入口，按顺序加载 ULX 子模块、注册 AddCSLuaFile、配置语言切换。

## 加载顺序

```
防重入检查 → 核心基础设施 → 消息/命令 → 权限系统 → 语言 → 服务端核心 → 道具 → 模块 → 配置加载
```

### 阶段 1: 核心基础设施
`ulx4_ext` → `defines` → `misc` → `util` → `hook` → `tables` → `player`(shared) → `player`(server) → `bans`

### 阶段 2: 消息+命令
`messages` → `commands` → `concommand` → `srv_util`

### 阶段 3: 权限系统
`sh_ucl` → `ucl` → `phys` → `player_ext` → `entity_ext`

### 阶段 4: 语言+插件
`plugin` → `cami_global` → `cami_ulib` → `language`

### 阶段 5: 服务端核心
`data` → `ulx_lib` → `ulx_command` → `ulx_base` → `log`

### 阶段 6: 道具系统
`items/init` → 遍历 `ulx.ITEM_FILES`

### 阶段 7: 模块加载 (file.Find 自动发现)

```lua
local sv_modules = file.Find("ulx/modules/sv/*.lua", "LUA")
local sh_modules = file.Find("ulx/modules/sh/*.lua", "LUA")
local cl_modules = file.Find("ulx/modules/cl/*.lua", "LUA")
for _, f in ipairs(sv_modules) do safeInclude("sv", f) end
for _, f in ipairs(sh_modules) do safeInclude("sh", f) end
```

与原版 ULX 一致，所有模块通过 `file.Find` 自动发现，无需手动维护模块列表。

## 关键设计

### safeInclude
用 `pcall(include, ...)` 包装模块加载, 一个模块加载失败不影响后续模块。

### 延迟加载 (deferred)
**已移除** — 所有模块现在通过 `file.Find` 统一加载，与原版 ULX 行为一致。
添加新模块只需放入 `modules/sv/` 或 `modules/sh/` 目录，无需修改任何代码。

### 语言切换
通过 `ulx_language` cvar 和 `ULibReplicatedCvarChanged` hook 实现运行时语言切换。

## v3.81 优化记录

| 移除项 | 原因 |
|--------|------|
| `cleanupMemory()` + PreCleanupMap/ShutDown hooks | GMod 自身管理 timer/hook 生命周期 |
| `rebuildSyncCache()` + 同步 net.Receive | 文件 CRC 同步系统过度设计 |
| `UltraULX_ReloadModules()` | 命令重注册机制在单实例下无意义 |
| `ulx_file_sync_manifest` net 消息 | 已移除服务端同步逻辑 |

- `plugin.lua` — 插件系统
- `cami_global.lua` — CAMI 全局
- `cami_ulib.lua` — CAMI-ULib
- `language.lua` — 多语言
- `ulx_defines.lua` — ULX 定义
- `ulx_base.lua` — ULX 命令工厂

### 服务端模块 (server/)
- `player.lua` — 玩家工具
- `bans.lua` — 封禁系统
- `concommand.lua` — 控制台命令
- `srv_util.lua` — 服务端工具
- `ucl.lua` — UCL 服务端
- `phys.lua` — 物理
- `player_ext.lua` — 玩家扩展
- `entity_ext.lua` — 实体扩展
- `data.lua` — 数据管理
- `ulx_lib.lua` — ULX 库
- `ulx_command.lua` — CVar 系统
- `log.lua` — 日志系统
- `end.lua` — 加载收尾

### 功能模块 (modules/)
- **sv**: slots, uteam, votemap, xgui_server
- **sh**: chat, community, extras, fun, menus, rcon, teleport, user, userhelp, util, vote, bhop, crouchjump, coord, admin_ext

## 已修复的问题

### #1: 版本号硬编码
- **问题**: `Msg("// Ultra ULX v2.69.1 Loading... //\n")` 写死了旧版本号
- **修复**: 改为 `string.format("v%.2f", ulx.version or 3.81)` 动态获取
- **影响**: 加载和完成消息现在显示实际版本 3.81

### #2: 命令重注册机制
- **状态**: 保留原有逻辑（通过 `UltraULX_SilentReRegister` 标志覆盖原版命令）
- **说明**: 此机制在 `InitPostEntity` 后通过 timer 触发，确保在原版 ULX 之后加载

## 潜在问题

1. **同步文件列表缺失**: 代码中引用了 `ulx.SYNC_FILES` 但在该文件中未定义，需在 `end.lua` 或其他模块中定义
2. **safeInclude 静默失败**: 模块加载失败只打印错误，不会阻止加载流程
3. **语言切换时机**: 在加载 language 模块后立即切换为 zh-cn，如果 language 模块未完全初始化可能失败

## 依赖关系

```
init.lua
├── ULib (全局框架)
├── ulx (全局命名空间)
├── file (GMod 文件系统)
├── game.ConsoleCommand (控制台命令)
├── net (网络库)
├── hook (Hook 系统)
├── timer (定时器)
├── CAMI (权限互操作)
└── sql (SQLite, 通过 bans/ucl)
```
