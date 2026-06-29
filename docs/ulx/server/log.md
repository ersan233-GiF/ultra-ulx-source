# log.lua

> **路径**: `lua/ulx/server/log.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: ULX 日志系统——命令回显、文件日志、事件日志

## 一、概述
本文件实现 ULX 完整的日志和回显系统：
1. 命令执行的聊天回显（匿名/完整模式）
2. 文件日志记录（`data/ultra_ulx_logs/` 下按日期）
3. 事件日志（玩家连接/断开/死亡）
4. 聊天日志
5. 生成日志（道具/效果/NPC等）

## 二、关键内容

### CVars（全部在 `ulx.convar` 中定义）
| CVar | 默认值 | 说明 |
|------|--------|------|
| `ulx_logEcho` | 2 | 回显模式：0=关 1=匿名 2=完整 |
| `ulx_logEchoColors` | 1 | 回显是否着色 |
| `ulx_logEchoColorDefault` | "151 211 255" | 默认回显颜色 |
| `ulx_logEchoColorConsole` | "0 0 0" | 控制台执行者颜色 |
| `ulx_logEchoColorSelf` | "75 0 130" | 自己看到自己命令的颜色 |
| `ulx_logEchoColorEveryone` | "0 128 128" | "所有人"目标的颜色 |
| `ulx_logEchoColorPlayerAsGroup` | 1 | 玩家名是否用组颜色 |
| `ulx_logEchoColorPlayer` | "255 255 0" | 目标玩家名颜色 |
| `ulx_logEchoColorMisc` | "0 255 0" | 其他杂项颜色 |
| `ulx_logFile` | 1 | 是否记录文件日志 |
| `ulx_logEvents` | 1 | 是否记录事件 |
| `ulx_logChat` | 1 | 是否记录聊天 |
| `ulx_logSpawns` | 1 | 是否记录生成 |
| `ulx_logSpawnsEcho` | 1 | 生成回显等级 |
| `ulx_logJoinLeaveEcho` | 1 | 是否回显加入/离开 |
| `ulx_logDir` | "ultra_ulx_logs" | 日志目录 |

### 特殊权限
- `ulx hiddenecho` — 可查看隐藏回显的权限
- `ulx seeanonymousechoes` — 匿名模式下仍能看到执行者
- `ulx spawnecho` — 查看生成回显和 SteamID

### 核心函数
| 函数 | 说明 |
|------|------|
| `ulx.logUserAct(ply, target, action, hide_echo)` | 记录用户间操作（`#A`→执行者 `#T`→目标） |
| `ulx.logServAct(ply, action, hide_echo)` | 记录服务器操作（仅 `#A`→执行者） |
| `ulx.logString(str, log_to_main)` | 写入文件日志（带时间戳） |
| `ulx.logWriteln(str)` | 写入日志行 |

## 三、与原版 ULX 的差异
- 日志目录从 `ulx_logs` 改为 `ultra_ulx_logs`
- '`logEcho` 匿名模式（=1）和完整模式（=2）的行为**完全一样**：在两种模式下都调用了相同的 `ULib.tsay(_, echo, true)`，这是一个 bug
- 隐藏回显功能（`hide_echo` 参数）有独立实现，但代码重复度高（`logUserAct` 和 `logServAct` 几乎一模一样）

## 四、优化建议
1. **消除重复代码**：`ulx.logUserAct` 和 `ulx.logServAct` 代码高度重复（仅差异在 `#T` 替换），应合并为带 flag 参数的单一函数
2. **修复回显模式 bug**：匿名模式（=1）下应隐藏执行者名字，但目前实现与完整模式（=2）相同
3. **日志轮换**：按日期命名日志文件，但跨天后使用字符串比较 `curDateStr < dateStr` 处理——这在日期跨年/跨月时可能出现问题（字符串比较"2026-01-01" < "2025-12-31" 为 false！）
4. **文件 I/O 效率**：每次 `logWriteln` 都调用 `file.Append`（打开→写入→关闭），高频使用场景下应考虑缓冲写入

## 五、潜在问题
- **严重 BUG**：日志日期比较使用字符串 `<` 运算符，在跨年时（如 "2026-01-01" < "2025-12-31"）会失败，导致日志不会跨越日期
- `logEcho` 模式 1 和 2 的行为完全一致，失去了匿名模式的意义
- `next_log()` 函数在新日期时切换日志文件，但如果 `logFile` 为 false 则 `ulx.log_file` 为 nil，后续调用会失败
