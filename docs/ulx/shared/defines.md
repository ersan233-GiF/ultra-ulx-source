# defines.lua

> **路径**: `lua/ulx/shared/defines.lua`
> **运行端**: 共享（SERVER + CLIENT）
> **职责**: 定义 ULib/ULX 全局常量、Hook 名、网络消息字符串、颜色与文件同步清单。

## 一、概述
本文件是 ULib/ULib 体系的"常量中心"，在共享端最早加载。它声明版本号、访问等级、颜色主题、所有 `ULib.HOOK_*` 钩子名常量、服务端网络字符串注册，以及 Ultra-ULX 特有的 `ulx.SYNC_FILES` 文件同步清单（用于客户端 lua 文件哈希自动同步）。它是其他共享模块依赖的基础定义层。

## 二、关键内容

### 全局/模块变量
- `ULib.VERSION = 2.72` — ULib 版本（任务说明即基于此）。
- `ULib.RELEASE = false` — 是否发行版（影响更新检查 URL）。
- `ULib.AUTOMATIC_UPDATE_CHECKS = true` — 是否自动检查更新。
- 访问等级常量: `ULib.ACCESS_ALL="user"`, `ACCESS_OPERATOR="operator"`, `ACCESS_ADMIN="admin"`, `ACCESS_SUPERADMIN="superadmin"`, `ULib.DEFAULT_ACCESS=ULib.ACCESS_ALL`。
- 颜色常量: `COLOR_ACCENT`(60,160,240)、`COLOR_SUCCESS`(40,200,80)、`COLOR_WARN`(220,140,0)、`COLOR_ERROR`(220,80,30)、`COLOR_INFO`(0,170,220)、`COLOR_MUTED`(160,160,170)、`COLOR_HIGHLIGHT`(255,180,0)、`DEFAULT_TSAY_COLOR=COLOR_ACCENT`。
- `ulx.VERSION = "2.71.0"`, `ulx.VERSION_STR = "v2.71.0"`（注意：与 `ulx_defines.lua` 中 `ulx.version = 3.81` 并存，存在版本号口径不一致问题，见注意事项）。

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
- `URPC`、`tsayc`、`ulib_repWriteCvar`、`ulib_repWriteCvarBatch_Part`、`ulib_repWriteCvarBatch_Complete`、`ulib_repChangeCvar`、`ulx_version_check`、`ulx_file_sync_manifest`。
- 其中 `ulx_file_sync_manifest` 是 **Ultra-ULX 新增**，配合文件哈希自动同步功能。

### ulx.SYNC_FILES（Ultra-ULX 核心，SERVER）
`ulx.SYNC_FILES` 是一个数组，列出所有需要同步到客户端的 lua 文件相对路径。除标准 ULX 的 shared/cl/xgui 文件外，**新增了 Ultra-ULX 特有模块**：
- `ulx/modules/sh/bhop.lua`、`crouchjump.lua`、`coord.lua` — BHOP、蹲跳、坐标模块。
- `ulx/items/*.lua`（init、weapons_hl2、weapons_css、weapons_admin、tools、ammo、props、seats、vehicles）— 道具系统。
- `ulx/xgui/*.lua` — XGUI 各面板（bans、commands、groups、items、maps、settings、xgui_core、framework、gamemodes/sandbox、settings/client、settings/server）。
- `ulx._sync_cache = {}` — 同步缓存表。

## 三、与原版 ULX/ULib 的差异
- 官方 ULX 的 defines.lua 不含 `ulx_file_sync_manifest` 网络字符串与 `ulx.SYNC_FILES` 文件清单——这是 **Ultra-ULX 的文件哈希自动同步机制**的基础。
- `ulx.SYNC_FILES` 中包含大量官方 ULX 不存在的模块（bhop、crouchjump、coord、items 道具系统、扩展的 xgui），直接反映了 Ultra-ULX "新增 50+ 命令、道具系统、BHOP" 的改版特征。
- 颜色常量、Hook 常量、版本号 2.72 与官方 ULib 2.72 基本对齐。

## 四、优化建议
- **版本号统一**: `ulx.VERSION`（字符串 "2.71.0"）与 `ulx_defines.lua` 的 `ulx.version`（数字 3.81）口径冲突，应统一为一个来源，避免 `ulx help` 等显示混乱。
- **SYNC_FILES 维护**: 该清单是硬编码数组，新增文件易遗漏；建议改为自动扫描 `ulx/` 目录生成，或加载校验。
- **网络字符串集中注册**: 建议把 `ulx_file_sync_manifest` 等新增 net 名集中到一处常量定义，便于排查。

## 五、潜在问题 / 注意事项
- **版本号不一致**: `ulx.VERSION="2.71.0"` 与 `ulx.version=3.81` 同时存在，`ulx_base.lua` 用 `ulx.version` 注册插件，而 defines 用 `ulx.VERSION`，显示给用户时可能产生矛盾。
- **SYNC_FILES 路径硬编码**: 若实际文件结构与清单不符（例如文件被重命名/删除），文件同步会静默失败或同步空内容。
- `ulx.SYNC_FILES` 中 `ulx/cl_init.lua`、`ulx/client/*` 等客户端文件被纳入同步清单，需确保服务端确实能读取到这些文件（VPK/addon 加载顺序）。
- 大量 `util.AddNetworkString` 集中在此，若本文件被重复加载会触发"已注册"警告（虽不致命）。
