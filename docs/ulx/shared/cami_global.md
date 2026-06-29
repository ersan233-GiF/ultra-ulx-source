# cami_global.lua

> **路径**: `lua/ulx/shared/cami_global.lua`
> **运行端**: 共享（SERVER + CLIENT）
> **职责**: 实现 CAMI（Common Admin Mod Interface）通用管理模组接口规范，提供跨管理模组的用户组与权限抽象层。

## 一、概述
本文件是 CAMI 规范的标准实现（草案版本 `20150902.1`），由 Falco "FPtje" Peijnenburg 设计。它在 ULX/ULib 体系中扮演"管理模组互操作中间层"的角色：任何第三方插件都可以通过 CAMI 注册用户组/权限，并查询玩家访问权，而无需绑定具体的管理模组实现。本文件只定义 CAMI 抽象层本身，不包含任何 ULX/ULib 特定逻辑（那部分在 `cami_ulib.lua`）。

文件开头有版本保护：`if CAMI and CAMI.Version >= version then return end`，确保只加载一次最新版本。

## 二、关键内容

### 全局/模块变量
- `CAMI` — 全局接口表，`CAMI.Version = 20150902.1`。
- `local usergroups` — 已注册的 `CAMI_USERGROUP` 表，按用户组名索引。默认含 `user`/`admin`/`superadmin` 三个根组（继承关系 user←admin←superadmin）。若 CAMI 已存在则复用 `CAMI.GetUsergroups()`。
- `local privileges` — 已注册的 `CAMI_PRIVILEGE` 表，按权限名索引。
- `local defaultAccessHandler` — 默认访问处理器表，含 `CAMI.PlayerHasAccess` 与 `CAMI.SteamIDHasAccess` 两个 fallback 函数。

### 数据结构
- **CAMI_USERGROUP**: `{ Name=string, Inherits=string }`
- **CAMI_PRIVILEGE**: `{ Name=string, MinAccess="user"|"admin"|"superadmin", HasAccess=function(priv,actor,target)->bool (可选) }`

### 函数清单

#### `CAMI.RegisterUsergroup(usergroup, source)`
- **作用**: 注册一个用户组，触发 `CAMI.OnUsergroupRegistered` hook。
- **参数**: `usergroup`(CAMI_USERGROUP), `source`(任意，用于标识来源、防止 hook 死循环)。
- **返回**: 传入的 usergroup。

#### `CAMI.UnregisterUsergroup(usergroupName, source)`
- **作用**: 注销用户组，触发 `CAMI.OnUsergroupUnregistered` hook。
- **返回**: bool 是否成功（不存在则 false）。

#### `CAMI.GetUsergroups()`
- **返回**: 全部已注册用户组表。

#### `CAMI.GetUsergroup(usergroupName)`
- **返回**: 对应 CAMI_USERGROUP 或 nil。

#### `CAMI.UsergroupInherits(usergroupName1, usergroupName2)`
- **作用**: 判断 group1 是否（直接或间接）继承自 group2；任意组平凡地继承自身；`user` 是终极根。
- **返回**: bool。

#### `CAMI.InheritanceRoot(usergroupName)`
- **作用**: 返回该组最终继承的根组（user/admin/superadmin 之一）。
- **注意**: 内部 while 循环条件 `inherits ~= usergroups[usergroupName].Inherits` 在循环体内未更新 `inherits`，逻辑可疑（见注意事项）。

#### `CAMI.RegisterPrivilege(privilege)` / `CAMI.UnregisterPrivilege(privilegeName)`
- **作用**: 注册/注销第三方权限，触发 `CAMI.OnPrivilegeRegistered` / `CAMI.OnPrivilegeUnregistered`。
- **注意**: 注释明确说明此函数仅供第三方插件注册权限，不应被管理模组用于彼此共享权限。

#### `CAMI.GetPrivileges()` / `CAMI.GetPrivilege(privilegeName)`
- **返回**: 全部权限表 / 单个权限或 nil。

#### `CAMI.PlayerHasAccess(actorPly, privilegeName, callback, targetPly, extraInfoTbl)`
- **作用**: 异步查询玩家是否拥有某权限。结果通过 `callback(bool, string)` 返回。内部以 `hook.Call("CAMI.PlayerHasAccess", defaultAccessHandler, ...)` 派发，无管理模组应答时由 `defaultAccessHandler` 兜底。
- **extraInfoTbl** 支持成员: `Fallback`("user"/"admin"/"superadmin")、`IgnoreImmunity`(bool)、`CommandArguments`(table)。

#### `CAMI.GetPlayersWithAccess(privilegeName, callback, targetPly, extraInfoTbl)`
- **作用**: 异步获取当前所有拥有该权限的在线玩家列表，结果通过 `callback(players)` 返回。内部用倒计数 `countdown` 同步收集所有玩家查询结果。

#### `CAMI.SteamIDHasAccess(actorSteam, privilegeName, callback, targetSteam, extraInfoTbl)`
- **作用**: 异步查询某 SteamID（可不在线）是否拥有权限。默认 fallback 永远返回 `false, "No information available."`。

#### `CAMI.SignalUserGroupChanged(ply, old, new, source)`
- **作用**: 通知其他管理模组某在线玩家的用户组已变更，触发 `CAMI.PlayerUsergroupChanged` hook。

#### `CAMI.SignalSteamIDUserGroupChanged(steamId, old, new, source)`
- **作用**: 通知其他管理模组某离线玩家（按 SteamID）的用户组已变更，触发 `CAMI.SteamIDUsergroupChanged` hook。

### Hook
- `CAMI.OnUsergroupRegistered(usergroup, source)`
- `CAMI.OnUsergroupUnregistered(usergroup, source)`
- `CAMI.OnPrivilegeRegistered(privilege)` / `CAMI.OnPrivilegeUnregistered(privilege)`
- `CAMI.PlayerHasAccess` / `CAMI.SteamIDHasAccess`（带 defaultAccessHandler 兜底）
- `CAMI.PlayerUsergroupChanged` / `CAMI.SteamIDUsergroupChanged`

## 三、与原版 ULX/ULib 的差异
本文件是 CAMI 官方草案脚本的原样搬运（注释中提及可用 `wget` 从 `glua/CAMI` 仓库更新），与官方 ULX 仓库中的 `sh_cami.lua` 基本一致，**未做 Ultra-ULX 特有的中文化改动**。Ultra-ULX 的 CAMI 集成逻辑改在 `cami_ulib.lua` 中实现，保持此抽象层的纯净以便后续同步上游。

## 四、优化建议
- **缓存根组判定**: `UsergroupInherits` 每次都走 repeat 循环，对深层继承链可缓存 `InheritanceRoot`。
- **异步结果顺序**: `GetPlayersWithAccess` 依赖倒计数，若某次 callback 未被调用则永远不触发最终回调；建议加超时保护。
- **defaultAccessHandler 的 Fallback 短路逻辑**: `not extraInfoTbl.Fallback and actorPly:IsAdmin()` 表意不直观，建议用显式 `extraInfoTbl.Fallback == nil` 提升可读性。

## 五、潜在问题 / 注意事项
- **`CAMI.InheritanceRoot` 实现有 bug**: while 循环条件 `inherits ~= usergroups[usergroupName].Inherits`，但循环体只重新取 `usergroups[usergroupName].Inherits` 赋给 `usergroupName`，`inherits` 变量从未更新，导致循环要么不执行要么立即退出。实际上该函数当前只能返回传入组自身的 `Inherits` 字段而非真正的根。这是上游 CAMI 草案本身的问题。
- **`defaultAccessHandler` 中 `fallback` 表达式优先级**: `not extraInfoTbl.Fallback and actorPly:IsAdmin()` 受 Lua 运算符优先级影响，意图与实际可能不符，当 `Fallback` 未指定时仅凭 `IsAdmin()` 判定。
- 草案性质：文件头注明 "This is a draft script. It is very much WIP."，规范可能变动。
