# chat.lua

> **路径**: `lua/ulx/modules/sh/chat.lua`
> **运行端**: 共享命令模块（SERVER + CLIENT）
> **职责**: 聊天相关命令——私聊、管理员消息、广播、屏幕中央消息、时间、广告轮播、gimp/mute/gag、`/me` 表情、欢迎消息。

## 一、概述
本模块覆盖聊天类命令，分类为"聊天"。除命令外还实现了广告（adverts）定时轮播系统、gimp（蠢话替换）、`/me` 表情动作、反刷屏（chattime）、欢迎消息等常驻功能。`psay` 与 mute 联动（被禁言者无法私聊）。

## 二、命令清单

| 命令 | 默认权限 | 参数 | 说明 | say别名 |
|------|----------|------|------|---------|
| `ulx psay` | ALL | `<玩家> <消息>` | 私聊；被 `ulx_muted` 者禁用并提示用 asay | `!p` |
| `ulx asay` | ALL | `<消息>` | 向所有有 `ulx seeasay` 权限者发送管理员消息；`/me ` 前缀触发动作格式 | `@` |
| `ulx tsay` | ADMIN | `<消息>` | 聊天框广播 | `@@` |
| `ulx csay` | ADMIN | `<消息>` | 屏幕中央广播 | `@@@` |
| `ulx thetime` | ALL | （无） | 显示服务器时间，60 秒冷却 | `!thetime` |
| `ulx gimp` | ADMIN | `<玩家>` | 限制目标只能说预设蠢话 | `!gimp` / `!ungimp` |
| `ulx mute` | ADMIN | `<玩家>` | 禁言（聊天） | `!mute` / `!unmute` |
| `ulx gag` | ADMIN | `<玩家>` | 禁语音 | `!gag` / `!ungag` |

> 注：`asay/tsay/csay` 注册时第 6 参数为 `true`（hide Say 命令别名）。`seeasay` 权限默认 OPERATOR。`gimp/mute/gag` 用 `setOpposite` 提供解除别名。

## 三、关键实现

- **`psay` mute 联动**：开头检查 `calling_ply:GetNWBool("ulx_muted")`，命中则报错并引导用 `asay`。
- **`asay` 收件人过滤**：遍历所有玩家，保留有 `seeasayAccess` 或发送者本人。
- **广告系统 `ulx.addAdvert`**：支持分组与不分组；`doAdvert` 递归用 timer 串联下一条，支持 `%curmap%/%host%/%ulx_version%` 占位符替换；`info.len` 存在则 `csay` 否则 `tsayColor` 按行。
- **gimp/mute 状态**：用 `ply.gimp` 字段（`ID_GIMP=1`/`ID_MUTE=2`），并 `SetNWBool("ulx_gimped"/"ulx_muted")`。`PlayerSay` 的 `ULXGimpCheck` hook（`HOOK_LOW`）：MUTE 返回 `""`，GIMP 返回随机 `gimpSays`。
- **gag**：`talker.ulx_gagged` 通过 `PlayerCanHearPlayersVoice` 的 `ULXGag` hook 返回 `false`。
- **反刷屏**：convar `ulx chattime`（默认 1.5 秒），`PlayerSay` 中 `ulxPlayerSay` 拦截过快消息。
- **`/me`**：convar `ulx_meChatEnabled`（0 禁用/1 仅沙盒/2 全开）；`ULXMeCheck` hook 处理 `*** 名字 动作` 并按队伍广播。
- **欢迎消息**：convar `ulx_welcomemessage`，`PlayerInitialSpawn` 时 `ChatPrint`，支持占位符。

## 四、与原版 ULX 的差异
- 行为基本沿用原版 ULX chat 模块，主要差异为**全面中文化**：`help`、错误提示（如 psay 的"你已被禁言"）均为中文。
- `psay` 新增了与 mute 的联动提示（引导用 asay 紧急联系），原版无此引导。
- `gimp/mute/gag` 额外 `SetNWBool` 同步客户端状态，便于其他模块/UI 读取。

## 五、优化建议
- **`tsay/csay` 无权限二次校验**：`tsay`/`csay` 直接调用 `ULib.tsay/csay(_)`，`_` 即 nil（全体），符合 ADMIN 权限预期，但建议对消息长度做上限防止刷屏。
- **`thetime` 冷却表**：`lasttimeusage` 为全局变量，所有玩家共享冷却（一人问了所有人都要等），设计是否符合预期需确认；若需按玩家冷却应改表。
- **广告 timer 名**：`"ULXAdvert"..type(group)..group`，若 group 为数字与字符串混用可能碰撞，建议统一 `tostring`。
- **`gimpCheck` 返回 `nil`**：当 `#gimpSays<1` 时返回 `nil`（放行原消息），合理；但 `ID_MUTE` 返回 `""` 会吞消息，需确认与 `admin_ext` 的 gag hook 不冲突（两者都挂 `PlayerSay`，顺序由 `HOOK_LOW` 保证）。

## 六、潜在问题 / 注意事项
- **`mute` 实现复用 `gimp` 字段**：`ulx.mute` 把 `v.gimp` 设为 `ID_MUTE`，与 `gimp` 命令共用同一字段，若同时使用可能互相覆盖状态。
- **与 admin_ext 的 mute/gag hook 共存**：`admin_ext.lua` 也挂了 `PlayerSay(ULXCheckTGag)` 和 `PlayerCanHearPlayersVoice(ULXCheckTMute)`，二者都检查 `ulx_gagged/ulx_muted`，功能重叠但不会冲突（任一返回即生效）。
- **`asay` 无冷却**：ALL 权限可发，理论上可被滥用刷管理员屏，建议加冷却或限频。
- **`psay` 的 `target="!^"`**：默认目标为自身，需显式指定对象，UX 上易误发给自己。
- **convar 字符串**：`ulx_logChat` 等使用 `GetConVarNumber`（旧 API），新版建议 `GetConVar`。
