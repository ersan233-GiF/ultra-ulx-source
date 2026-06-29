# ulx/client/cl_util.lua - 客户端工具

> **路径**: `lua/ulx/client/cl_util.lua`
> **类型**: CLIENT
> **功能**: RPC 接收、CVar 复制接收、音效播放

## 功能概述

客户端工具模块，处理服务端发来的 RPC 调用、CVar 复制、音效播放等。

## 核心机制

### RPC 系统 (URPC)

服务端通过 `ULib.clientRPC()` 发送 net 消息 `URPC`，客户端接收后查找并执行对应函数。

**消息格式**:
- `net.ReadString()` — 函数名字符串
- `net.ReadTable()` — 参数表

**安全修复**: 添加了 RPC 函数白名单

```lua
local RPC_WHITELIST = {
    ["ulx.populateClMaps"] = true,
    ["ulx.populateClGamemodes"] = true,
    ["ulx.populateClVotemaps"] = true,
    ["ulx.populateKickReasons"] = true,
    ["ulx.populateHelp"] = true,
    ["ulx.giveItem"] = true,
    ["xgui.prepareData"] = true,
    ["xgui.processData"] = true,
    ["xgui.toggleMenu"] = true,
    ["xgui.clientProcessVotemaps"] = true,
}
```

不在白名单中的函数调用将被拒绝并记录安全警告。

### CVar 复制系统

| 消息 | 说明 |
|------|------|
| `ulib_repWriteCvar` | 创建/设置单个复制 CVar |
| `ulib_repWriteCvarBatch_Part` | 批量 CVar 数据分片 |
| `ulib_repWriteCvarBatch_Complete` | 批量 CVar 解压并应用 |
| `ulib_repChangeCvar` | CVar 值变更通知 |

批量传输使用 `util.Compress`/`util.Decompress` 压缩 JSON 数据。

### 音效播放

`ulib_sound` 消息接收服务端发送的音效路径，验证文件存在性后在本地播放。

## 已修复的问题

### RPC 无函数白名单 (安全)
- **问题**: `ULib.findVar(fn_string)` 可调用任意客户端全局函数
- **风险**: 被入侵的服务端可通过此机制攻击所有客户端
- **修复**: 添加 `RPC_WHITELIST` 预定义安全函数列表

## 依赖关系

```
cl_util.lua
├── net (网络库)
├── ULib.findVar (动态函数查找)
├── hook (CVar 变更回调)
├── cvars (客户端 CVar 系统)
└── util (Decompress/JSON)
```
