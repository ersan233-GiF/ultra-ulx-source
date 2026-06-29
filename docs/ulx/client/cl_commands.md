# cl_commands.lua

> **路径**: `lua/ulx/client/cl_commands.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: 命令重定向——将客户端命令转发到服务端（`_u` 管道）

## 一、概述
将客户端输入的控制台命令通过 `RunConsoleCommand("_u", ...)` 重定向到服务端处理。客户端不直接执行管理命令，安全模型为：客户端请求 → 服务端校验 → 服务端执行。

## 二、关键内容

### `ULib.redirect(ply, command, argv)`
- 参数：`ply` 调用者, `command` 命令名, `argv` 参数表
- 将命令名和参数拼接后通过 `_u` 控制台命令发送到服务端
- `_u` 是服务端注册的接收命令（在 `server/concommand.lua` 相关处理中）

## 三、与原版 ULX 的差异
- 完全沿用 ULib 原版实现

## 四、优化建议
- 无特别优化点，这是一个极其简单的转发函数

## 五、潜在问题
- 无已知问题
