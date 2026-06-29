# admin_ext.lua

> **路径**: `lua/ulx/modules/sh/admin_ext.lua`
> **运行端**: 共享命令模块（SERVER + CLIENT，实际逻辑全在 SERVER）
> **职责**: 基于本地 SQLite 的限时禁言/禁聊、警告（自动升级处罚）、举报、处罚历史、维护模式等管理增强。

## 一、概述
本模块是 Ultra-ULX 的"管理增强"核心，使用一张本地 SQLite 表 `ultra_punishments` 持久化记录禁言、禁聊、警告、举报、IP 封禁等处罚。所有命令分类为"管理"。模块自带一个轻量级翻译函数 `_T`（中文化），并在玩家进入时恢复未过期的 mute/gag 状态。警告达到 3 次自动禁言 1 小时，达到 5 次自动封禁 24 小时。

## 二、命令清单

| 命令 | 默认权限 | 参数 | 说明 | say别名 |
|------|----------|------|------|---------|
| `ulx tmute` | ADMIN | `<玩家> [时间 30m/1h/永久]` | 限时禁言（语音），写入数据库；0/永久为永久禁言 | `!tmute` / `!untmute` |
| `ulx tgag` | ADMIN | `<玩家> [时间]` | 限时禁聊（文字聊天） | `!tgag` / `!untgag` |
| `ulx warn` | ADMIN | `<玩家> [原因]` | 警告玩家；累计 3 次自动 `timedMute` 1h，5 次自动 `banid` 24h 并清空警告 | `!warn` |
| `ulx unwarn` | ADMIN | `<玩家>` | 撤销该玩家最后一条活跃警告（按 `created DESC LIMIT 1`） | `!unwarn` |
| `ulx report` | ALL | `<玩家> [原因]` | 玩家举报，向所有在线管理员 `tsay` + net 通知；60 秒冷却 | `!report` |
| `ulx history` | ADMIN | `<玩家>` | 查询该玩家最近 20 条处罚记录（类型/原因/到期/状态） | `!history` |
| `ulx maintenance` | SUPERADMIN | （无可见参数） | 切换维护模式：开启后非管理员无法加入服务器 | `!maintenance` / `!endmaintenance` |

> 注：`tmute`/`tgag` 的"取消"通过 `setOpposite` 以 `should_unmute/should_ungag=true` 实现（`!untmute`/`!untgag`）。时间参数为 `ULib.cmds.TimeArg`，可选。

## 三、关键实现

- **数据库**：优先使用 `ULib.getDatabase("ultra_ulx_admin")`；若 ULib 无该接口则降级为直接 `sql.Query`（`db._direct=true`，`db:query(q, cb)` 回调签名为 `cb(err, data)`）。
- **表结构**：`ultra_punishments(id, steamid, admin_steamid, type, reason, expiry, created, active)`，并在 `steamid` 上建索引。`type` 取值：`mute/gag/warn/report/banip`。
- **`esc(v)`**：转义函数。`nil→"NULL"`，数字直接 `tostring`，字符串用 `sql.SQLStr` 再包单引号。
- **过期清理**：`timer.Create("ULXCleanPunish", 300, 0, cleanExpired)`，每 5 分钟把过期记录置 `active=0`。
- **状态应用**：`applyMute/applyGag` 设置 `ply.ulx_muted/ulx_gagged` 与 `SetNWBool`；通过 `PlayerCanHearPlayersVoice`（mute）与 `PlayerSay`（gag）hook 拦截。
- **恢复**：`PlayerAuthed` 时查询活跃记录重新应用 mute/gag。
- **警告升级**：`ulx.warn` 写入记录后 `SELECT COUNT(*)` 统计活跃警告数，`count>=5` 调 `ulx.banid` 24h 并清空该玩家警告；`count>=3` 调 `ulx.timedMute` 60 分钟。
- **`ulx.banip` 包装**：`local origBanIP = ulx.banip` 保存原版实现，新版本先调用原版再向 DB 插入 `banip` 记录。
- **维护模式**：`maintenanceMode` 布尔量，通过 `ulx_maintenance` net 广播；`CheckPassword` hook 中将非在线管理员的连接拒绝（返回 `false, "服务器正在维护中"`）。
- **net 消息**：`ulx_report_notify`（举报通知）、`ulx_maintenance`（维护状态广播）。

## 四、与原版 ULX 的差异
- **全新模块**：原版 ULX 没有数据库化的限时 mute/gag、警告自动升级、举报、处罚历史、维护模式。
- 中文化：所有提示、日志、`help` 均为中文；内置 `_T` 翻译表（兼容 `ULib.ulx_lang.T`）。
- `ulx.banip` 被包装以同步写入本地处罚库（原版仅写 ULib 封禁表）。
- 维护模式是 Ultra-ULX 独有的"开服只允许管理员"开关。

## 五、优化建议
- **安全**：`esc` 对数字参数直接 `tostring`，需保证 `minutes` 等始终为数字（当前由 `ULib.parseTime`/`tonumber` 保证，尚可）；建议对 `type` 字段使用白名单常量而非拼接。
- **健壮性**：`reportCD` 以 `calling_ply` 对象为 key，玩家断开未清理，存在轻微内存泄漏与跨玩家复用风险；建议改用 `SteamID64` 并在断开时清理。
- **并发**：所有 DB 操作为同步 `sql.Query`（SQLite），高频写入（大量 warn/report）可能卡主线程；可考虑批量或异步。
- **可维护性**：`_T` 表与 `warn_lv_tbl` 在 `warn` 内又定义了一份 `{"口头","书面","最终"}`，与顶部 `admin_warn_lv` 重复，应统一。
- **维护模式判断**：`CheckPassword` 中遍历在线玩家判断是否管理员，正在加入的管理员（尚未在线）会被挡——这是设计预期，但建议改用 `ULib.ucl` 直接按 SteamID 查组，避免依赖在线状态。

## 六、潜在问题 / 注意事项
- **`ulx.banip` 重定义冲突**：`community.lua` 同样定义了 `ulx.banip`（不带 DB 记录），加载顺序决定最终生效版本。若 community 后加载，则 admin_ext 的 DB 记录逻辑被覆盖，IP 封禁不再入库。需统一。
- **`ulx.warn`/`ulx.unwarn` 冲突**：`community.lua` 也定义了同名函数（纯内存计数版），二者必有一被覆盖。
- **`history` 中 `us` 显示逻辑**：`r.expiry>0` 显示到期时间，`r.expiry==0` 显示"永久"，但 `banip` 等记录的 `expiry` 含义一致，逻辑尚可。
- **`unwarn` 仅撤销一条**：按 `created DESC LIMIT 1`，无法批量撤销。
- **`report` net 通知**：`ulx_report_notify` 已注册，但客户端接收处理需在 cl 端实现（本文件未含 cl 接收）。
- **`banid` 调用**：`ulx.warn` 升级时调 `ulx.banid(calling_ply, sid, 1440, ...)`，签名依赖 util 模块的 `ulx.banid`，需确保加载顺序。
