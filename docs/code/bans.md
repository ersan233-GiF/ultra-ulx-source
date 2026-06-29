# ulx/server/bans.lua - 封禁系统

> **路径**: `lua/ulx/server/bans.lua`
> **类型**: SERVER
> **数据存储**: SQLite (`ulib_bans` 表)
> **依赖**: ULib 框架

## 功能概述

完整的玩家封禁管理系统，支持临时/永久封禁、封禁消息模板、SQLite 持久化存储。

## 数据库结构

```sql
CREATE TABLE IF NOT EXISTS ulib_bans (
    steamid        INTEGER NOT NULL PRIMARY KEY,  -- SteamID64
    time           INTEGER NOT NULL,               -- 封禁时间 (Unix timestamp)
    unban          INTEGER NOT NULL,               -- 解封时间 (0=永久)
    reason         TEXT,                           -- 封禁原因
    name           TEXT,                           -- 被封玩家名
    admin          TEXT,                           -- 执行管理员
    modified_admin TEXT,                           -- 最后修改者
    modified_time  INTEGER                         -- 最后修改时间
);
CREATE INDEX IDX_ULIB_BANS_TIME ON ulib_bans (time DESC);
CREATE INDEX IDX_ULIB_BANS_UNBAN ON ulib_bans (unban DESC);
```

## 核心函数

### `ULib.ban(ply, time, reason, admin)`
封禁玩家。`time` 以分钟为单位，0 = 永久。
- 调用 `ULib.addBan()` 执行实际封禁
- 检查 `IsListenServerHost()` 防止封禁自己

### `ULib.addBan(steamid, time, reason, name, admin)`
底层封禁函数。
- 支持 `admin` 为字符串、Player 对象或 nil
- 自动踢出在线玩家
- 调用 `game.KickID()` 添加到封禁列表
- 写入 SQLite 数据库
- 触发 `ULib.HOOK_USER_BANNED` Hook

### `ULib.unban(steamid, admin)`
解封玩家。
- 从 `ULib.bans` 表中移除
- 从 SQLite 删除记录
- 执行 `removeid` 和 `writeid` 控制台命令
- 触发 `ULib.HOOK_USER_UNBANNED` Hook

### `ULib.getBanMessage(steamid, banData, templateMessage)`
生成封禁消息。支持模板变量:
- `{{BANNED_BY}}` — 执行者
- `{{BAN_START}}` — 封禁开始时间
- `{{REASON}}` — 封禁原因
- `{{TIME_LEFT}}` — 剩余时间
- `{{STEAMID}}` — SteamID
- `{{STEAMID64}}` — SteamID64

### `ULib.kickban`
`ULib.ban` 的别名。

## 安全检查

```lua
hook.Add("CheckPassword", "ULibBanCheck", checkBan, HOOK_LOW)
```
在玩家连接时检查封禁列表，封禁玩家返回 false 阻止连接。

## 旧版兼容

`ULib.getLegacyBans()` 从 `data/ulib/bans.txt` 读取 2.7 以前版本的封禁文件，使用 `ULib.parseKeyValues()` 解析。

## 已修复的问题

### #1: ULib.ban 不传递 admin 参数
- **问题**: `ULib.ban(ply, time, reason, admin)` 中 admin 参数未被传递给 `ULib.addBan()`
- **影响**: 封禁记录中不显示执行管理员
- **修复**: 改为 `ULib.addBan(steamid, time, reason, name, admin or ply)`
  - 如果传入了 admin 参数则使用
  - 否则默认使用被封玩家自身 (通常由命令系统传入 calling_ply)

## SQL 安全

- 使用 `escapeOrNull()` 转义所有字符串参数
- `util.SteamIDTo64()` 转换 SteamID 为数字
- 非字符串参数直接使用 `%i` 格式化

## 潜在问题

1. **`game.KickID()` 可能失败**: 如果 SteamID 格式不正确
2. **无封禁理由模板验证**: 用户自定义模板可能导致格式错误
3. **旧版数据迁移未自动化**: `getLegacyBans()` 需要手动调用
