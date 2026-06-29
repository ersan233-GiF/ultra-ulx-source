# messages.lua

> **路径**: `lua/ulx/shared/messages.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULib 消息系统——tsay/csay/console/error 输出

## 一、概述
本文件实现 ULib 的消息输出系统，支持多种消息类型和着色聊天。

## 二、关键内容

### 消息类型
| 函数 | 说明 |
|------|------|
| `ULib.tsay(ply, msg, wait, wasValid)` | 聊天框文字消息（纯文本） |
| `ULib.tsayColor(ply, wait, ...)` | 着色聊天消息（Color+Text 交替） |
| `ULib.tsayError(ply, msg, wait)` | 红色错误消息 |
| `ULib.csay(ply, msg, color, duration, fade)` | 屏幕中央消息 |
| `ULib.console(ply, msg)` | 控制台消息 |
| `ULib.error(s)` | 调试错误消息（带 `[LS/LC ULIB ERROR]` 前缀） |

### 着色聊天实现
`tsayColor` 通过 net 消息 `tsayc` 将 Color 对象和字符串交替发送到客户端，客户端用 `chat.AddText(unpack(...))` 渲染。

**分块机制**：单条消息最多 240 字符，超过自动分割为多条 net 消息，最后一条标记 `last=true`。

客户端使用 `accumulator` 表缓存分块消息，收到最后一块后统一渲染。

### Net 消息
- `tsayc` (S→C)：着色聊天消息

## 三、与原版 ULX 的差异
- 完全沿用 ULib 原版消息系统
- 客户端错误前缀：`[LC ULIB ERROR]` vs 服务端 `[LS ULIB ERROR]`

## 四、优化建议
1. **tsay 颜色参数顺序**：`tsayColor(ply, wait, ...)` 中 `wait` 参数位置容易混淆——通常用法是直接 `tsayColor(ply, true, ...)` 或 `tsayColor(nil, false, ...)`
2. **csay 客户端 RPC**：使用 `ULib.clientRPC` 发送中心消息，在客户端调用 `ULib.csayDraw`——需确保客户端存在该函数

## 五、潜在问题
- `tsayColorCallback` 中 `args` 表被修改（`args[idx] = remaining`），如果 `...` 是多返回值可能产生意外
- 消息分块使用 240 字符阈值，但中文字符在 `#arg` 中算 3 字节（UTF-8），实际渲染宽度更宽，可能导致视觉上不均匀
