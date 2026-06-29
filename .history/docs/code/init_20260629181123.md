# ulx/init.lua - 服务端主初始化脚本

> **路径**: `lua/ulx/init.lua`
> **类型**: SERVER (仅在服务端执行)
> **依赖**: ULib 框架、所有 shared/、server/、modules/ 子模块

## 功能概述

这是 Ultra ULX 的服务端入口文件，负责按顺序加载所有 ULX 子模块，注册网络消息，管理文件同步，以及配置语言切换。

## 加载流程

```mermaid
sequenceDiagram
    participant autorun
    participant init.lua
    participant shared
    participant server
    participant modules

    autorun->>init.lua: include("ulx/init.lua")
    init.lua->>init.lua: 防重入检查 (ulx._ultra)
    init.lua->>init.lua: 创建 ulib/ultra_ulx 目录
    init.lua->>shared: 加载 ulx4_ext, defines, misc, util, hook, tables
    init.lua->>shared: 加载 player, messages, commands
    init.lua->>server: 加载 concommand, srv_util, ucl, phys
    init.lua->>server: 加载 player_ext, entity_ext
    init.lua->>shared: 加载 plugin, cami, language
    init.lua->>server: 加载 data, ulx_command, ulx_lib
    init.lua->>shared: 加载 ulx_base
    init.lua->>server: 加载 log
    init.lua->>modules: 加载所有 sv/sh 模块
    init.lua->>server: 加载 end.lua
    init.lua->>init.lua: 注册 AddCSLuaFile (客户端文件)
    init.lua->>init.lua: 注册文件同步 + 语言切换
```

## 关键变量

| 变量 | 类型 | 说明 |
|------|------|------|
| `ulx._ultra` | boolean | 防重入标志，设为 true 后再次加载会跳过 |
| `ULib.consoleCommand` | function | 控制台命令执行函数，兜底为 `game.ConsoleCommand` |
| `ulx.SYNC_FILES` | table | 需要同步到客户端的核心文件列表 |
| `ulx._sync_cache` | table | 文件 CRC 缓存 |
| `ulx._sync_ready` | boolean | 同步缓存是否就绪 |

## 模块加载列表

### 共享模块 (shared/)
- `ulx4_ext.lua` — 扩展层 (parseTime, table utils)
- `defines.lua` — ULib 核心定义和 Hooks
- `misc.lua` — 杂项工具
- `util.lua` — HL2 工具
- `hook.lua` — Hook 系统
- `tables.lua` — 表操作
- `player.lua` — 玩家函数
- `messages.lua` — 消息系统
- `commands.lua` — 命令参数类型
- `sh_ucl.lua` — 共享 UCL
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
