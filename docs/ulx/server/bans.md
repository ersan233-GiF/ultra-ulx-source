# bans.lua

> **路径**: `lua/ulx/server/bans.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: ULib 封禁系统核心——封禁/解封逻辑、SQLite 持久化、连接拦截

## 一、概述
本文件是 ULib 封禁系统的完整实现，负责：
1. 封禁/解封玩家的核心逻辑
2. SQLite 数据库持久化存储 (`ulib_bans` 表)
3. 玩家加入时的封禁检查（通过 `CheckPassword` hook）
4. 旧版封禁数据迁移 (`data/ulib/bans.txt` → SQLite)
5. 封禁消息模板渲染

## 二、关键内容

### 全局变量
- `ULib.BanMessage` — 封禁消息模板，支持 `{{REASON}}`、`{{TIME_LEFT}}` 等占位符
- `ULib.bans` — 内存中的封禁表（`table[steamid] = banData`）

### SQLite 表结构
```sql
ulib_bans (steamid INTEGER PRIMARY KEY, time INTEGER, unban INTEGER, reason TEXT, name TEXT, admin TEXT, modified_admin TEXT, modified_time INTEGER)
```

### 函数清单
| 函数 | 说明 |
|------|------|
| `ULib.getBanMessage(steamid, banData, templateMessage)` | 渲染封禁消息模板 |
| `ULib.ban(ply, time, reason, admin)` | 封禁玩家（封装 `addBan`） |
| `ULib.addBan(steamid, time, reason, name, admin)` | 核心封禁函数：写内存+写库+踢人+写 `banned_user.cfg`+触发 hook |
| `ULib.unban(steamid, admin)` | 解封：删内存+删库+`removeid`+触发 hook |
| `ULib.refreshBans()` | 从 SQLite 加载全部封禁到内存；迁移旧版数据 |
| `ULib.getLegacyBans()` | 读取旧版 `data/ulib/bans.txt` |
| `checkBan(steamid64, ip, password, clpassword, name)` | 加入时检查封禁（`CheckPassword` hook） |

### Hook
- `CheckPassword` → `ULibBanCheck` (HOOK_LOW) — 阻断被封玩家连接
- `Initialize` → `ULibLoadBans` (HOOK_MONITOR_HIGH) — 启动时加载封禁

## 三、与原版 ULX 的差异
- 基本沿用官方 ULib 的 bans.lua 结构，未做大改
- `addBan` 中增加了 `game.KickID()` 调用以写入 `banned_user.cfg`

## 四、优化建议
1. **批量写入优化**：`addBan` 每次封禁都立即 `writeBan()`，在高频封禁场景下可能产生大量单条 SQL 写入，建议增加批量提交或事务
2. **`hook.Call` 参数不一致**：`ULib.ban` 调用 `ULib.addBan` 时未传递 `admin` 参数，导致 `writeBan` 中 `admin` 字段可能为 nil
3. **`HOOK_USER_BANNED` / `HOOK_USER_UNBANNED`** 钩子回调参数文档不全，建议补充

## 五、潜在问题
- `addBan` 在 `time == 0` 时 `strTime` 为 nil，但 `shortReason` 拼接时未做 nil 保护（"Banned for " .. (nil or "eternity") 正常，但后续 `longReason` 中 `strTime` 可能为 nil）
- 未对 `addBan` 的 `steamid` 做格式校验
- `writeBan` 中 `reason`/`name`/`admin` 可能有 SQL 注入风险（虽用了 `sql.SQLStr` 但 `modified_time` 直接拼数字）
