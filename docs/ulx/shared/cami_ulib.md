# cami_ulib.lua

> **路径**: `lua/ulx/shared/cami_ulib.lua`
> **运行端**: 共享（SERVER + CLIENT）
> **职责**: 将 ULib 的 UCL 权限系统接入 CAMI 抽象层，实现 ULX 用户组/权限与其他管理模组的双向同步。

## 一、概述
本文件是 ULib 对 CAMI 规范的"驱动层"。`cami_global.lua` 只定义抽象接口，而本文件负责把 ULX 自身的 `ULib.ucl`（用户控制列表）桥接到 CAMI：既让 CAMI 的访问查询走 UCL，又监听 CAMI 的用户组/权限变更事件来同步更新 UCL。客户端仅注册访问查询 hook，服务端额外负责用户组与权限的双向同步。通过 `CAMI.ULX_TOKEN = "ULX"` 标识来源，避免自身触发的事件再回流造成死循环。

## 二、关键内容

### 全局/模块变量
- `CAMI.ULX_TOKEN = "ULX"` — 标识事件来源为 ULX，所有自身发起的 Signal/操作都带此 token，回调中据此跳过以防止递归。

### 函数清单（含 hook 回调）

#### `playerHasAccess(actorPly, priv, callback, targetPly, extra)`（local，hook 回调）
- **作用**: hook `CAMI.PlayerHasAccess` 的 ULX 处理器。把权限名转小写后调用 `ULib.ucl.query(actorPly, priv, true)`，将结果 `not not result` 转为 bool 传给 callback，并 `return true` 表示已接管。
- **返回**: true（声明已处理）。

#### `steamIDHasAccess(steamid, priv, callback, targetPly, extra)`（local，hook 回调）
- **作用**: hook `CAMI.SteamIDHasAccess` 的 ULX 处理器。校验 SteamID 合法性（`ULib.isValidSteamID`，统一大写），若该 SteamID 当前在线则委托 `playerHasAccess`；不在线则不返回（交给下一个 handler / fallback）。

#### `onGroupRegistered(camiGroup, originToken)`（SERVER）
- **作用**: hook `CAMI.OnUsergroupRegistered`。忽略 ULX 自身来源与三大根组（superadmin/admin/user）；其余组若 UCL 中不存在则 `ULib.ucl.addGroup(name, nil, Inherits, true)`（第四参数 true 表示静默）。

#### `onGroupRemoved(camiGroup, originToken)`（SERVER）
- **作用**: hook `CAMI.OnUsergroupUnregistered`。同样忽略自身与根组，调用 `ULib.ucl.removeGroup(name, true)`。

#### `onSteamIDUserGroupChanged(id, oldGroup, newGroup, originToken)`（SERVER）
- **作用**: hook `CAMI.SteamIDUsergroupChanged`。新组为 `ULib.ACCESS_ALL`(user) 时移除该用户记录；否则若 UCL 无该组则先按 CAMI 的 Inherits 建组，再 `ULib.ucl.addUser`。

#### `onPlayerUserGroupChanged(ply, oldGroup, newGroup, originToken)`（SERVER）
- **作用**: hook `CAMI.PlayerUsergroupChanged`。校验 ply 有效，取其注册 ID（`ULib.ucl.getUserRegisteredID`，无则回退 `ply:SteamID()`），转交 `onSteamIDUserGroupChanged`。

#### `onPrivilegeRegistered(camiPriv)`（SERVER）
- **作用**: hook `CAMI.OnPrivilegeRegistered`。将权限名转小写后 `ULib.ucl.registerAccess(priv, camiPriv.MinAccess, "A privilege from CAMI", "CAMI")`。

### 初始化同步（SERVER，文件末尾）
- 遍历 `CAMI.GetPrivileges()` 对每个已有权限调用 `onPrivilegeRegistered`。
- 遍历 `CAMI.GetUsergroups()` 调用 `onGroupRegistered` 把 CAMI 已有组导入 UCL。
- 反向遍历 `ULib.ucl.groups`，对非三大根组的组调用 `CAMI.RegisterUsergroup({Name, Inherits}, CAMI.ULX_TOKEN)`，把 UCL 已有组广播给 CAMI。

### Hook 注册一览
- `CAMI.PlayerHasAccess` → `"ULXCamiPlayerHasAccess"`
- `CAMI.SteamIDHasAccess` → `"ULXCamiSteamidHasAccess"`
- `CAMI.OnUsergroupRegistered` → `"ULXCamiGroupRegistered"`
- `CAMI.OnUsergroupUnregistered` → `"ULXCamiGroupRemoved"`
- `CAMI.SteamIDUsergroupChanged` → `"ULXCamiSteamidUserGroupChanged"`
- `CAMI.PlayerUsergroupChanged` → `"ULXCamiPlayerUserGroupChanged"`
- `CAMI.OnPrivilegeRegistered` → `"ULXCamiPrivilegeRegistered"`

## 三、与原版 ULX/ULib 的差异
本文件对应官方 ULX 仓库的 `sh_ucl.lua` 中的 CAMI 集成段（或独立 `cami_ulib.lua`），逻辑结构与官方基本一致：同样的 token 防递归、同样的三大根组豁免、同样的初始化双向同步。Ultra-ULX 在此**未做明显中文化改动**，主要是作为 ULib 2.72 标准桥接层保留。差异主要体现在配套的 `sh_ucl.lua` 与新增命令侧。

## 四、优化建议
- **死循环防护**: 现有 `originToken == CAMI.ULX_TOKEN` 判断依赖所有管理模组都遵守"携带 source"约定；建议在 `addGroup`/`removeGroup` 内部也加防重入标志，防止第三方模组不带 token 触发回流。
- **初始化顺序**: 文件末尾的三段初始化同步若在 `ULib.ucl` 尚未加载完成时执行会报错；建议包一层 pcall 或延后到 `UCLAuthed`。
- **离线 SteamID 查询**: `steamIDHasAccess` 对离线玩家直接不返回，导致 fallback 永远返回 false；可考虑查 `ULib.ucl.users` 表给出更准确答案。

## 五、潜在问题 / 注意事项
- **`steamIDHasAccess` 不在线即放弃**: 当目标 SteamID 不在线时函数不调用 callback 也不 return true，控制权落到 `defaultAccessHandler`，后者恒返回 `false, "No information available."`，意味着 CAMI 层对离线玩家权限查询永远否定——这对依赖 CAMI 做离线判定的第三方插件是隐患。
- **`onGroupRegistered` 的 `addGroup` 第四参数**: 传 `true`（静默）会跳过部分 hook，可能导致 `ULibGroupCreated` 不触发，依赖该 hook 的插件行为异常。
- **`getUserRegisteredID` 回退到 SteamID**: 对于 Bot 或监听主机，SteamID 可能与 UCL 记录的 ID 不一致，导致同步错位。
- 客户端在 `onGroupRegistered` 等服务端 hook 处由于 `if CLIENT then return end` 提前返回，确保同步逻辑只在服务端跑，正确。
