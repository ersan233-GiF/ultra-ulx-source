# ulx/cl_init.lua - 客户端初始化脚本

> **路径**: `lua/ulx/cl_init.lua`
> **类型**: CLIENT
> **依赖**: 所有客户端和共享模块

## 功能概述

Ultra ULX 客户端入口文件。负责加载客户端和共享模块，管理 UCL 认证流程，以及文件版本同步。

## 加载流程

```mermaid
sequenceDiagram
    autorun->>cl_init.lua: include("ulx/cl_init.lua")
    cl_init.lua->>cl_init.lua: 防重入检查 (ulx._ultra)
    cl_init.lua->>shared: 加载 defines, misc, util, hook, tables
    cl_init.lua->>client: 加载 cl_commands, cl_util, draw
    cl_init.lua->>shared: 加载 messages, player, commands
    cl_init.lua->>shared: 加载 sh_ucl, plugin, cami, language
    cl_init.lua->>shared: 加载 ulx_defines, ulx_base
    cl_init.lua->>client: 加载 ulx_cl_lib
    cl_init.lua->>modules: 加载 cl/sh 模块
    cl_init.lua->>cl_init.lua: 注册网络消息
```

## 关键机制

### UCL 认证流程
1. `authPlayerIfReady(ply, userid)` — 如果玩家实体已就绪立即认证
2. `OnEntityCreated` hook — 延迟认证未就绪的玩家
3. `InitPostEntity` hook — 本地玩家就绪后调用 `ULib.HOOK_LOCALPLAYERREADY`
4. 发送 `ulib_cl_ready` 到服务端

### 文件版本同步 (已修复)

**原始行为 (危险)**:
1. 接收服务端文件清单 (路径+CRC)
2. 对比本地文件哈希
3. **删除**不匹配的文件
4. **强制重连** (`RunConsoleCommand("retry")`)
5. 可能无限循环

**修复后行为 (安全)**:
1. 接收服务端文件清单
2. 对比本地文件哈希
3. 仅输出**警告信息**到控制台
4. 列出所有不一致的文件
5. 建议用户重新安装插件
6. 不执行任何删除或重连操作

```lua
-- 修复后: 仅警告模式
net.Receive("ulx_file_sync_manifest", function()
    -- 对比文件哈希
    if #mismatchedFiles == 0 then
        Msg("[ULX] 所有核心文件哈希一致，无需同步\n")
        return
    end
    Msg("[ULX] 警告: 检测到 " .. #mismatchedFiles .. " 个核心文件不一致\n")
    Msg("[ULX] 建议重新安装 Ultra ULX 插件\n")
    -- 不再删除文件或强制重连
end)
```

## 网络消息

| 消息名 | 方向 | 说明 |
|--------|------|------|
| `ulx_file_sync_manifest` | S→C | 文件同步清单 |
| `ulx_version_check` | S→C | 版本检查 |
| `ulib_cl_ready` | C→S | 客户端就绪通知 |

## 需要认证的实体 Hook

```lua
hook.Add("OnEntityCreated", "ULibPlayerAuthCheck", function(ent)
    if ent:IsPlayer() and needs_auth[ent:UserID()] then
        hook.Call(ULib.HOOK_UCLAUTH, _, ent)
        needs_auth[ent:UserID()] = nil
    end
end, HOOK_MONITOR_HIGH)
```

## 已修复的问题

### 文件同步破坏性问题 (严重)
- **问题**: 删除客户端文件后强制重连
- **风险**: 无限循环、数据丢失、用户体验极差
- **修复**: 改为仅警告模式
