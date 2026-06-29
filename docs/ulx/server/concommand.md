# concommand.lua

> **路径**: `lua/ulx/server/concommand.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: 聊天命令 (Say Command) 系统——在聊天中触发管理命令

## 一、概述
本文件实现了 ULib 的聊天命令（Say Command）系统。玩家在聊天框输入如 `!kick` 的命令时，会被 `PlayerSay` hook 捕获并解析执行。此文件是 `shared/commands.lua`（控制台命令）的服务端配对。

## 二、关键内容

### 全局变量
- `ULib.sayCmds` — 聊天命令注册表 `table["!kick"] = {fn, hide, access}`

### 函数清单
| 函数 | 说明 |
|------|------|
| `sayCmdCheck(ply, strText, bTeam)` | `PlayerSay` hook 回调，匹配聊天命令 |
| `ULib.addSayCommand(say_cmd, fn_call, access, hide_say, nospace)` | 注册聊天命令（不区分大小写） |
| `ULib.removeSayCommand(say_cmd)` | 移除聊天命令注册 |

### Hook
- `PlayerSay` → `ULib_saycmd` (HOOK_HIGH) — 拦截所有聊天消息

## 三、与原版 ULX 的差异
- 基本保持不变，沿用了 ULib 官方实现
- `sayCmdCheck` 中 `ULib.tsay` 的错误提示仍为英文："You do not have access to this command"

## 四、优化建议
1. **国际化**：`sayCmdCheck` 中的权限不足提示应为中文
2. **性能**：`sayCmdCheck` 每次聊天消息都会遍历 `ULib.sayCmds` 全表，虽然聊天频率不高无大碍，但可考虑前缀索引优化
3. **安全**：`ply:Nick()` 在踢出/封禁场景可能已经过期

## 五、潜在问题
- `ULib.addSayCommand` 中不使用 `nospace` 时会强制在命令后添加空格，导致如 `!kick` 需要空格才能触发，`!kickbob` 无法匹配（这是设计行为，但文档应明确）
- `sayCmdCheck` 中的 `match` 变量选取逻辑可能因大小写问题选取非预期的命令
