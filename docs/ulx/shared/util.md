# util.lua

> **路径**: `lua/ulx/shared/util.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULib HL2 专用工具——文件 I/O、序列化、沙盒检测、配置执行

## 一、概述
本文件提供 ULib 的 HL2/GMod 特定工具函数，主要包括文件系统抽象层和配置执行系统。区别于 `misc.lua` 的纯字符串工具。

## 二、关键内容

### 文件系统抽象
| 函数 | 说明 |
|------|------|
| `ULib.fileExists(f, noMount)` | 检查文件/目录存在性 |
| `ULib.fileRead(f, noMount)` | 读取文件内容 |
| `ULib.fileWrite(f, content)` | 写入文件（仅 data 目录） |
| `ULib.fileAppend(f, content)` | 追加写入 |
| `ULib.fileCreateDir(f)` | 创建目录（仅 data 目录） |
| `ULib.fileDelete(f)` | 删除文件（仅 data 目录） |
| `ULib.fileIsDir(f, noMount)` | 检查是否为目录 |
| `ULib.filesInDir(dir, recurse, noMount, root)` | 列出目录文件 |

**注意**：写入类函数（Write/Append/CreateDir/Delete）仅在 `data/` 子目录下工作。

### 配置执行系统
| 函数 | 说明 |
|------|------|
| `ULib.execFile(f, queueName, noMount)` | 执行配置文件（引擎命令） |
| `ULib.execString(f, queueName)` | 执行配置字符串（按行） |
| `ULib.execFileULib(f, safeMode, noMount)` | 执行 ULib 命令配置（不走引擎队列） |
| `ULib.execStringULib(f, safeMode)` | 执行 ULib 命令字符串 |

### 其他
| 函数 | 说明 |
|------|------|
| `ULib.serialize(v)` | 序列化变量为代码字符串 |
| `ULib.isSandbox()` | 检测是否为沙盒模式 |
| `ULib.consoleCommand(cmd)` | 封装 `game.ConsoleCommand` |
| `ULib.queueFunctionCall(fn, ...)` | 下帧执行函数 |
| `ULib.namedQueueFunctionCall(name, fn, ...)` | 命名队列执行（去重） |
| `ULib.pcallError(fn, ...)` | 保护调用并记录错误 |
| `ULib.splitArgs(str)` | 分割命令行参数（支持引号） |
| `ULib.stringTimeToMinutes(str)` | 时间字符串转分钟 |
| `ULib.secondsToStringTime(secs)` | 秒数转可读字符串 |

## 三、与原版 ULX 的差异
- 基本沿用 ULib 原版实现
- `ULib.stringTimeToMinutes` 和 `ULib.secondsToStringTime` 的时间解析与原版基本一致
- 文件 I/O 抽象层是 ULib 的标志性特性

## 四、优化建议
1. **文件写入限制**：写入类函数仅支持 `data/` 子目录，但没有明确文档说明
2. **配置执行 10 行批处理**：`execString` 每 10 行批处理一次，但批处理使用同一 `queueName`，可能导致执行顺序混乱
3. **`execStringULib` 安全模式**：通过 `cmdTable.__unsafe` 标记跳过不安全命令

## 五、潜在问题
- `fileExists` 中 `isDataFolder` 的判断逻辑使用了取反（`~=` 而非 `==`），但后面的注释掉了变量使用——代码可读性差
- `filesInDir` 的递归实现在大量文件时可能性能较差
