# ulx/cl_init.lua - 客户端初始化脚本

> **路径**: `lua/ulx/cl_init.lua`
> **类型**: CLIENT
> **行数**: 58 (优化后，原 ~170)
> **依赖**: 所有客户端和共享模块

## 功能概述

客户端入口。加载共享和客户端模块，管理 UCL 认证流程。

## 加载流程

```
防重入检查 → shared 模块 → client 模块 → cl/sh modules
```

## 关键机制

### UCL 认证流程
1. `authPlayerIfReady(ply, userid)` — 如果玩家实体已就绪立即认证
2. `OnEntityCreated` hook (MOITOR_HIGH) — 延迟认证未就绪的玩家
3. `InitPostEntity` hook — 本地玩家就绪后触发 `ULibLocalPlayerReady`
4. 发送 `ulib_cl_ready` 到服务端

## v3.81 优化

**移除文件同步系统**: 删除了全套 CRC 对比 + 版本检查网络消息 (~50 行)。
- `syncState` 状态管理
- `ulx_file_sync_manifest` net.Receive (CRC 对比 + 警告)
- `ulx_version_check` net.Receive (版本比对 + 请求清单)
- 原因: 文件 CRC 同步在 Workshop/手动安装模式下无实际价值, 只增加网络往返
    end
end, HOOK_MONITOR_HIGH)
```

## 已修复的问题

### 文件同步破坏性问题 (严重)
- **问题**: 删除客户端文件后强制重连
- **风险**: 无限循环、数据丢失、用户体验极差
- **修复**: 改为仅警告模式
