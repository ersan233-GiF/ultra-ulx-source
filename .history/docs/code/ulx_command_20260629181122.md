# ulx/server/ulx_command.lua - CVar 系统

> **路径**: `lua/ulx/server/ulx_command.lua`
> **类型**: SERVER
> **功能**: ULX CVar 注册、autocomplete 发送、CVar 变更持久化

## 功能概述

管理 ULX 的配置变量（CVar）系统，包括：
1. CVar 注册 (`ulx.convar()`)
2. 自动补全数据发送 (地图列表、游戏模式、投票地图、踢出理由)
3. CVar 变更自动写入配置文件

## 核心函数

### `ulx.convar(command, value, help, access)`
注册一个 ULX CVar。
- 创建 `ulx_<command>` 格式的控制台变量
- 注册对应的 UCL 权限 `"ulx <command>"`
- 使用 `ULib.replicatedWritableCvar` 实现客户端同步

```lua
-- 示例: 注册日志回显模式 CVar
local logEcho = ulx.convar("logEcho", "2", "Echo mode 0-Off 1-Anonymous 2-Full", ULib.ACCESS_SUPERADMIN)
```

### Autocomplete 系统

在玩家认证时自动发送以下数据到客户端:
- `ulx.populateClMaps` — 地图列表
- `ulx.populateClGamemodes` — 游戏模式列表
- `ulx.populateClVotemaps` — 投票地图列表
- `ulx.populateKickReasons` — 踢出理由列表

### CVar 持久化 (已修复)

**修复前**: 每次 CVar 变更立即写入 `data/ultra_ulx/config.txt`，高频修改产生大量磁盘 I/O。

**修复后**: 添加 2 秒去抖 (debounce) 机制。
```lua
local cvarDebounceTimers = {}
function cvarChanged(sv_cvar, cl_cvar, ply, old_value, new_value)
    -- ...
    if cvarDebounceTimers[debounceKey] then
        timer.Remove(cvarDebounceTimers[debounceKey])
    end
    cvarDebounceTimers[debounceKey] = "ulx_cvar_save_" .. command
    timer.Create(cvarDebounceTimers[debounceKey], 2, 1, function()
        cvarDebounceTimers[debounceKey] = nil
        doCvarWrite(sv_cvar, command, new_value)
    end)
end
```

### `doCvarWrite(sv_cvar, command, new_value)`
实际执行配置文件写入。
- 读取 `data/ultra_ulx/config.txt`
- 大小写不敏感匹配 CVar 行
- 替换为新值或追加新行
- 写入文件

## 配置持久化路径

- **主配置**: `data/ultra_ulx/config.txt`
- **格式**: `ulx <cvar> <value>; comment`
- 与原版 ULX 的区别: 路径从 `data/ulib/` 改为 `data/ultra_ulx/`

## 依赖关系

```
ulx_command.lua
├── ULib.replicatedWritableCvar (CVar 复制)
├── ULib.clientRPC (autocomplete 发送)
├── ULib.fileRead/Write (配置持久化)
├── ULib.makePatternSafe (字符串转义)
├── hook (UCLAUTH, REPCVARCHANGED)
└── game.GetMap (地图名)
```

## 潜在问题

1. **配置格式脆弱**: 依赖正则替换，如果手动编辑格式不规范可能失败
2. **无配置验证**: 写回配置时不验证值的有效性
3. **并发写入**: 多个管理员同时修改不同 CVar 时，debounce 期间可能丢失部分修改
