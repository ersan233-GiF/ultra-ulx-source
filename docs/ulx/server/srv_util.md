# srv_util.lua

> **路径**: `lua/ulx/server/srv_util.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: 服务端工具函数——clientRPC、3D音效、复制 CVar 系统

## 一、概述
本文件提供 ULib 服务端核心工具：
1. **clientRPC** — 服务端调用客户端函数（RPC 机制）
2. **play3DSound** — 在指定位置播放 3D 音效
3. **replicatedWritableCvar** — 可复制且客户端可写的 CVar 系统

## 二、关键内容

### 函数清单
| 函数 | 说明 |
|------|------|
| `ULib.clientRPC(plys, fn, ...)` | 向指定玩家发送 RPC（函数名 + 参数表） |
| `ULib.play3DSound(sound, vector, volume, pitch)` | 在 3D 位置播放音效（临时 info_null 实体） |
| `ULib.getAllReadyPlayers()` | 获取所有 ULib 就绪的玩家 |
| `ULib.replicatedWritableCvar(sv_cvar, cl_cvar, default, save, notify, access)` | 创建客户端可写的复制 CVar |

### Net 消息
| Net 消息 | 方向 | 说明 |
|----------|------|------|
| `URPC` | S→C | 客户端 RPC 调用 |
| `ulib_repWriteCvar` | S→C | 单个 CVar 复制 |
| `ulib_repWriteCvarBatch_Part` | S→C | 批量 CVar 复制（分块） |
| `ulib_repWriteCvarBatch_Complete` | S→C | 批量 CVar 复制完成标志 |
| `ulib_repChangeCvar` | S→C | 客户端 CVar 变化回传 |

### CVar 复制流程
1. 玩家就绪时，将所有 `repcvars` 压缩为 JSON 并分块发送（每块 ≤2560 字节）
2. 客户端修改 CVar 后通过 `ulib_repChangeCvar` 回传
3. 服务端校验权限后更新，并通过 hook 通知

### Hook
- `ULibLocalPlayerReady` → `ULibSendCvars` — 玩家就绪时发送复制 CVars
- `ULibReplicatedCvarChanged` — CVar 变化时触发

## 三、与原版 ULX 的差异
- 基本沿用 ULib 原版实现
- CVar 批量发送使用 `util.Compress` 压缩 JSON 数据

## 四、优化建议
1. **RPC 安全**：`ULib.clientRPC` 无权限控制，任何服务端代码都可向客户端任意函数发 RPC；客户端必须有对应的 `net.Receive("URPC")` 处理，且应校验来源
2. **play3DSound 实体泄漏**：每次调用都创建 `info_null` 实体但不删除，可能导致实体累积（GMod 会自动清理但延迟不确定）
3. **CVar 批量发送**：分块机制每块单独发送 net 消息，在高 CVar 数量时每个玩家加入会产生大量网络包；建议增大块大小或使用 `net.WriteData` 更高效的方案
4. **压缩开销**：`util.Compress` 对 JSON 压缩效果一般，建议改用 `util.TableToJSON` + 直接发送（大多 CVar 数量不多）

## 五、潜在问题
- `repCvarOnJoin` 中 `cvars_json` 可能很大（取决于 CVar 数量），JSON 序列化和压缩可能阻塞主线程
- `clientChangeCvar` 中玩家断开连接后可能仍收到 net 消息导致错误
- `play3DSound` 创建的临时实体生命周期不明确
