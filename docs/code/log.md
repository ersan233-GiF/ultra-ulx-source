# ulx/server/log.lua - 日志系统

> **路径**: `lua/ulx/server/log.lua`
> **类型**: SERVER
> **功能**: 管理员操作日志、聊天日志、事件日志、回显控制

## 功能概述

ULX 日志系统负责记录所有管理员操作、玩家聊天、连接/断开、死亡等事件。支持三种回显模式：关闭(0)、匿名(1)、完整(2)。

## CVar 配置表

| CVar | 默认值 | 说明 |
|------|--------|------|
| `ulx_logEcho` | 2 | 回显模式: 0=关闭 1=匿名 2=完整 |
| `ulx_logEchoColors` | 1 | 是否在聊天中使用颜色回显 |
| `ulx_logEchoColorDefault` | 151 211 255 | 默认文本颜色 (RGB) |
| `ulx_logEchoColorConsole` | 0 0 0 | 控制台操作颜色 |
| `ulx_logEchoColorSelf` | 75 0 130 | 自身在回显中的颜色 |
| `ulx_logEchoColorEveryone` | 0 128 128 | 全体目标颜色 |
| `ulx_logEchoColorPlayerAsGroup` | 1 | 是否使用用户组颜色 |
| `ulx_logEchoColorPlayer` | 255 255 0 | 玩家颜色(组颜色关闭时) |
| `ulx_logEchoColorMisc` | 0 255 0 | 其他内容颜色 |
| `ulx_logFile` | 1 | 是否写入日志文件 |
| `ulx_logEvents` | 1 | 是否记录事件 |
| `ulx_logChat` | 1 | 是否记录聊天 |
| `ulx_logSpawns` | 1 | 是否记录生成 |
| `ulx_logSpawnsEcho` | 1 | 生成回显级别 |
| `ulx_logJoinLeaveEcho` | 1 | 进出回显 |
| `ulx_logDir` | ultra_ulx_logs | 日志目录 |

## 核心函数

### `ulx.logUserAct(ply, target, action, hide_echo)`
记录玩家对玩家的操作。
- `action` 中 `#A` 替换为管理员昵称，`#T` 替换为目标昵称
- `logEcho=1` (匿名): 显示 "(管理员)" 而非昵称；有 `seeanonymousechoes` 权限者可见真实昵称
- `logEcho=2` (完整): 显示真实管理员昵称
- `hide_echo=true` 时静默执行，仅特殊权限者可见

### `ulx.logServAct(ply, action, hide_echo)`
记录玩家的服务端操作（无特定目标）。

### `ulx.logString(str, log_to_main)`
写入日志字符串，自动处理日期切换。

### `ulx.logWriteln(str)`
写入一行到日志文件。

## Hook 监听

| Hook | 优先级 | 功能 |
|------|--------|------|
| `PlayerSay` | MONITOR_LOW | 聊天日志 |
| `PlayerConnect` | MONITOR_HIGH | 连接日志 |
| `PlayerInitialSpawn` | MONITOR_HIGH | 生成日志 |
| `PlayerDisconnected` | MONITOR_HIGH | 断开日志 |
| `PlayerDeath` | MONITOR_HIGH | 死亡日志 |

## 已修复的问题

### #1: 日期字符串比较 Bug (严重)
- **问题**: `curDateStr < dateStr` 使用字符串比较，"2026-01-01" < "2025-12-31" 因字符 '2'>'1' 返回 false
- **影响**: 跨年/跨月时日志不会自动切换到新文件
- **修复**: 添加 `dateToNum()` 辅助函数，将 "YYYY-MM-DD" 转换为数字 `YYYY*10000+MM*100+DD` 进行比较

```lua
-- 修复前
if curDateStr < dateStr then  -- 字符串比较!
    next_log()
end

-- 修复后
if dateToNum(curDateStr) < dateToNum(dateStr) then
    next_log()
end
```

### #2: 匿名模式输出完全相同 (严重)
- **问题**: `logEcho=1` (匿名) 和 `logEcho=2` (完整) 的 if-else 分支执行完全相同代码
- **影响**: 匿名模式完全失效，管理员身份暴露
- **修复**:
  - `logEcho=1`: 显示 "(管理员)" 替代昵称
  - 拥有 `seeanonymousechoes` 权限的管理员可见真实昵称
  - `logEcho=2`: 保持原有完整回显

```lua
-- 修复后逻辑
if level == 1 then  -- 匿名
    local echo = action:gsub("#A", "(管理员)", 1)
    ULib.tsay(_, echo, true)
    -- 有权限者可见真实昵称
    local echoFull = action:gsub("#A", nick, 1)
    for _, player in ipairs(player.GetAll()) do
        if ULib.ucl.query(player, seeanonymousechoAccess) then
            ULib.tsay(player, echoFull, true)
        end
    end
else  -- 完整
    local echo = action:gsub("#A", nick, 1)
    ULib.tsay(_, echo, true)
end
```

## 权限标签

| 权限 | 默认级别 | 说明 |
|------|---------|------|
| `ulx hiddenecho` | superadmin | 查看静默回显 |
| `ulx seeanonymousechoes` | admin | 匿名模式下查看执行者 |
| `ulx spawnecho` | admin | 查看生成回显和 SteamID |

## 潜在问题

1. **logUserAct/logServAct 代码 95% 重复**: 两个函数几乎相同，应该合并或提取公共逻辑
2. **日志目录硬编码检查**: `init()` 创建目录时使用硬编码路径
3. **无日志轮转大小限制**: 日志文件可能无限增长
