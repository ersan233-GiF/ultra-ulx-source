# cl_util.lua

> **路径**: `lua/ulx/client/cl_util.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: 客户端工具——RPC 接收、音效接收、CVar 复制系统（客户端侧）

## 一、概述
客户端工具集，处理服务端发送的 RPC 调用、音效播放、CVar 同步。

## 二、关键内容

### Net 消息处理
| Net 消息 | 方向 | 说明 |
|----------|------|------|
| `URPC` | S→C | 服务端 RPC：解析函数名+参数表并调用 |
| `ulib_sound` | S→C | 播放音效文件 |
| `ulib_repWriteCvar` | S→C | 单个 CVar 复制初始化 |
| `ulib_repWriteCvarBatch_Part` | S→C | CVar 批量复制分块 |
| `ulib_repWriteCvarBatch_Complete` | S→C | CVar 批量复制完成 |
| `ulib_repChangeCvar` | S→C | CVar 变化同步回客户端 |

### CVar 复制流程
1. 服务端发送 CVar 定义（`sv_cvar`, `cl_cvar`, `default_value`, `current_value`）
2. 客户端创建 `CreateClientConVar` 并注册 `cvars.AddChangeCallback`
3. 客户端 CVar 变化时通过 `ulib_update_cvar` 回传服务端
4. 服务端校验后回写新值，客户端设置 `ignore` 标志避免循环

## 三、与原版 ULX 的差异
- CVar 批量复制使用 `util.Decompress` 解压 JSON（匹配服务端的 `util.Compress`）

## 四、优化建议
- `URPC` 中的 `fn_string` 通过 `ULib.findVar` 查找——如果服务端发送了恶意函数名（如 `concommand.RemoveAll`），客户端会执行。需要白名单校验或使用沙箱

## 五、潜在问题
- `ulib_sound` 只检查 `sound/` 目录存在，但不验证文件类型（可能播放非音频文件）
- `clCvarChanged` 使用 `runConsoleCommand` 回写，若服务端拒绝变化会再次通过 net 回写，可能产生轻微的来回同步抖动
