# user.lua

> **路径**: `lua/ulx/modules/sh/user.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULX 用户管理——添加/移除用户、用户权限管理、组管理

## 一、概述
ULX 核心权限管理模块。管理用户组成员、用户级权限授予/撤销、组管理。所有命令默认仅 **superadmin** 可用。

## 二、命令清单
| 命令 | 默认权限 | 参数 | 说明 |
|------|---------|------|------|
| `ulx adduser` | superadmin | `<player> <组名>` | 将在线玩家添加到指定组 |
| `ulx adduserid` | superadmin | `<SteamID/IP/UID> <组名>` | 通过 ID 添加用户到组 |
| `ulx removeuser` | superadmin | `<player>` | 移除用户所有权限 |
| `ulx removeuserid` | superadmin | `<SteamID/IP/UID>` | 通过 ID 移除用户 |
| `ulx userallow` | superadmin | `<player> <权限> [标签]` | 授予用户特定权限 |
| `ulx userallowid` | superadmin | `<ID> <权限> [标签]` | 通过 ID 授予权限 |
| `ulx userdeny` | superadmin | `<player> <权限> [撤销]` | 拒绝用户权限 |
| `ulx userdenyid` | superadmin | `<ID> <权限> [撤销]` | 通过 ID 拒绝权限 |
| `ulx addgroup` | superadmin | `<组名> [继承自]` | 创建用户组 |
| `ulx removegroup` | superadmin | `<组名>` | 删除用户组 |
| `ulx renamegroup` | superadmin | `<旧名> <新名>` | 重命名用户组 |
| `ulx setgroupcantarget`| superadmin | `<组名> [目标限制]` | 设置组可目标对象 |
| `ulx groupallow` | superadmin | `<组名> <权限> [标签]` | 授予组权限 |
| `ulx groupdeny` | superadmin | `<组名> <权限>` | 撤销组权限 |
| `ulx usermanagementhelp`| all | — | 显示用户管理帮助 |

## 三、关键实现
- **ID 校验**：`checkForValidId` 验证 IP、SteamID、UniqueID 格式
- **组名补全**：`ulx.group_names` 和 `ulx.group_names_no_user` 动态更新
- 权限 tag 支持限制参数（如 `* 0:10` 限制伤害值）

## 四、与原版 ULX 的差异
- 基本沿用原版
- 错误提示中文化
- `removeuser` 使用 `UniqueID()` 而非 `SteamID()`

## 五、潜在问题
- `removeuser` 和 `adduser` 对在线玩家使用 `UniqueID()`，但 `adduserid` 使用传入的 ID 原样存储——ID 类型不一致可能导致同一玩家有两条记录
