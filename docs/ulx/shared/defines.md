# defines.lua

> **路径**: `lua/ulx/shared/defines.lua`
> **运行端**: 共享（SERVER + CLIENT）
> **职责**: 定义 ULib/ULX 全局常量、Hook 名、网络消息字符串、颜色与版本信息。

## 一、概述
本文件是 ULib/ULX 体系的"常量中心"，在共享端最早加载。它声明版本号、访问等级、颜色主题、所有 `ULib.HOOK_*` 钩子名常量，以及服务端网络字符串注册。它是其他共享模块依赖的基础定义层。

## 二、关键内容

### 全局/模块变量
- `ULib.VERSION = 2.72` — ULib 版本（任务说明即基于此）。
- `ULib.RELEASE = false` — 是否发行版（影响更新检查 URL）。
- `ULib.AUTOMATIC_UPDATE_CHECKS = true` — 是否自动检查更新。
- 访问等级常量: `ULib.ACCESS_ALL="user"`, `ACCESS_OPERATOR="operator"`, `ACCESS_ADMIN="admin"`, `ACCESS_SUPERADMIN="superadmin"`, `ULib.DEFAULT_ACCESS=ULib.ACCESS_ALL`。
- 颜色常量: `COLOR_ACCENT`(60,160,240)、`COLOR_SUCCESS`(40,200,80)、`COLOR_WARN`(220,140,0)、`COLOR_ERROR`(220,80,30)、`COLOR_INFO`(0,170,220)、`COLOR_MUTED`(160,160,170)、`COLOR_HIGHLIGHT`(255,180,0)、`DEFAULT_TSAY_COLOR=COLOR_ACCENT`。
- `ulx.VERSION = "2.98.50"`、`ulx.VERSION_STR = "v2.98.50"` — Ultra 自身版本。
- `ulx.BASE_ULX = "3.81"`、`ulx.BASE_ULIB = "2.72"` — 当前兼容的官方基准版本。
- `ulx.version = tonumber(ulx.BASE_ULX)` — 保留给原版 ULX 插件注册/兼容路径使用。

### Hook 常量（ULib.HOOK_*）
| 常量 | 字符串值 | 说明 |
|---|---|---|
| `HOOK_UCLAUTH` | `"UCLAuthed"` | 玩家被 UCL 重新认证 |
| `HOOK_UCLCHANGED` | `"UCLChanged"` | ucl.users/authed/groups 任意变化 |
| `HOOK_ACCESS_REGISTERED` | `"UCLAccessRegistered"` | 注册了未识别的 access |
| `HOOK_REPCVARCHANGED` | `"ULibReplicatedCvarChanged"` | 复制 cvar 变更 |
| `HOOK_LOCALPLAYERREADY` | `"ULibLocalPlayerReady"` | 本地玩家实体就绪 |
| `HOOK_COMMAND_CALLED` | `"ULibCommandCalled"` | ULib 命令执行前（return false 阻止） |
| `HOOK_PLAYER_TARGET` | `"ULibPlayerTarget"` | 单玩家定向前 |
| `HOOK_PLAYER_TARGETS` | `"ULibPlayerTargets"` | 多玩家定向前 |
| `HOOK_POST_TRANSLATED_COMMAND` | `"ULibPostTranslatedCommand"` | 翻译命令成功后（v2.72 增 callResult 参数） |
| `HOOK_PLAYER_NAME_CHANGED` | `"ULibPlayerNameChanged"` | 玩家改名 |
| `HOOK_GETUSERS_CUSTOM_KEYWORD` | `"ULibGetUsersCustomKeyword"` | getUsers 自定义关键字 |
| `HOOK_GETUSER_CUSTOM_KEYWORD` | `"ULibGetUserCustomKeyword"` | getUser 自定义关键字 |
| `HOOK_USER_KICKED` | `"ULibPlayerKicked"` | kick |
| `HOOK_USER_BANNED` | `"ULibPlayerBanned"` | addBan |
| `HOOK_USER_UNBANNED` | `"ULibPlayerUnBanned"` | unban |
| `HOOK_GROUP_CREATED`/`REMOVED`/`ACCESS_CHANGE`/`RENAMED`/`INHERIT_CHANGE`/`CANTARGET_CHANGE` | 对应字符串 | 用户组生命周期 |
| `HOOK_USER_GROUP_CHANGE`/`ACCESS_CHANGE`/`REMOVED` | 对应字符串 | 用户权限生命周期 |

### SERVER 端定义
- `ULib.UCL_LOAD_DEFAULT = true`
- UCL 文件路径: `ULib.UCL_USERS="data/ulib/users.txt"`, `UCL_GROUPS="data/ulib/groups.txt"`, `UCL_REGISTERED="data/ulib/misc_registered.txt"`。
- `ULib.DEFAULT_GRANT_ACCESS = { allow={}, deny={}, guest=true }`。

### 网络字符串（SERVER `util.AddNetworkString`）
- `URPC`、`tsayc`、`ulib_repWriteCvar`、`ulib_repWriteCvarBatch_Part`、`ulib_repWriteCvarBatch_Complete`、`ulib_repChangeCvar`。

## 三、与原版 ULX/ULib 的差异
- 版本信息拆成 Ultra 自身版本与官方 ULX/ULib 兼容基准，避免把 `addon.json` 版本、ULX 插件注册版本和 ULib 版本混在一起。
- 颜色常量、Hook 常量、`ULib.VERSION = 2.72` 与官方 ULib 2.72 基本对齐。

## 四、优化建议
- **版本号维护**: 修改 Ultra 版本时同步 `ulx.VERSION` 与 `addon.json`，兼容基准只在对齐官方 ULX/ULib 时修改。
- **网络字符串集中注册**: 当前 net 名集中在本文件，新增消息时继续保持集中注册，便于排查。

## 五、潜在问题 / 注意事项
- 大量 `util.AddNetworkString` 集中在此，若本文件被重复加载会触发"已注册"警告（虽不致命）。
