# ulx_base.lua

> **路径**: `lua/ulx/shared/ulx_base.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULX 命令系统核心——ulx.command 工厂函数、帮助系统、CVar 调度

## 一、概述
本文件是 ULX 命令框架的核心：
1. **注册 ULX 插件元数据**（名称、版本、Workshop ID）
2. **`ulx.command()`** — 命令注册工厂函数
3. **`ulx.help()`** — 帮助系统（按分类显示可用命令）
4. **CC `ulx` 分发器** — 控制台 `ulx xxx` 命令的路由（CVar 读/写、命令执行）
5. **`ulx.dumpTable()`** — 调试用表转储
6. **`ulx.uteamEnabled()`** — UTeam 可用性检测

## 二、关键内容

### 命令类
```lua
local ulxCommand = inheritsFrom(ULib.cmds.TranslateCommand)
```
`ulxCommand` 继承自 ULib 的翻译命令类，扩展了：
- `:logString()` — 已废弃的日志字符串方法
- `:oppositeLogString()` — 已废弃的反向日志方法
- `:help(str)` — 设置帮助文本
- `:getUsage(ply)` — 生成使用说明（含 say 别名和反向命令）

### 核心函数
| 函数 | 说明 |
|------|------|
| `ulx.command(category, command, fn, say_cmd, hide_say, nospace, unsafe)` | 注册 ULX 命令（自动归类+去重） |
| `ulx.help(ply)` | 按分类列出可用命令并发送给玩家 |
| `ulx.getVersion()` | 获取 ULX 版本字符串 |
| `ulx.dumpTable(t, indent, done)` | 递归转储表内容（调试用） |
| `ulx.uteamEnabled()` | 返回 UTeam 是否可用（沙盒模式且非 DarkRP） |

### 命令注册机制
`ulx.command()` 创建命令时：
1. 创建 `ulxCommand` 实例
2. 自动添加 `CallingPlayerArg` 参数
3. 写入 `ulx.cmdsByCategory[category]`
4. 如果命令已存在于其他分类，从旧分类中移除

### Console Command `ulx`
`cc_ulx(ply, command, argv)` 处理控制台 `ulx xxx`：
- 无参数 → 提示帮助
- 单参数匹配 CVar → 显示 CVar 值
- 匹配 CVar 且有值 → 设置 CVar
- 否则 → 尝试执行命令

## 三、与原版 ULX 的差异
- `ulx.help()` 中的 footer 文本改为中文："共 X 条命令"
- `cc_ulx` 未匹配命令时的提示改为中文："无效命令。如需帮助..."
- 但 `argn == 0` 时的提示仍为英文："No command entered..."
- **命令重注册机制**（在 `ulx/init.lua` 中通过 `UltraULX_ReloadModules` 实现）利用 `ulx.command` 的去重逻辑来覆盖原版命令——当 `SilentReRegister` 为 true 时静默覆盖

## 四、优化建议
1. **命令去重效率**：`ulx.command` 中遍历全部 `ulx.cmdsByCategory` 来去重，O(n) 复杂度。建议维护反向索引 `ulx.categoryIndex`
2. **CC 分发器国际化不彻底**：`argn == 0` 时的提示仍为英文
3. **已废弃方法**：`logString` 和 `oppositeLogString` 都输出废弃警告，可以直接从命令类中移除
4. **help 消息分块**：帮助系统将 240 字符内的命令拼接发送，超过阈值的处理可能导致消息被截断（使用 `sub` 截断而非中断拼接）

## 五、潜在问题
- `ulx.command` 的去重逻辑从 `pairs(ulx.cmdsByCategory)` 中移除再插入，如果在遍历过程中修改表可能导致跳过某些分类
- `uteamEnabled()` 检测 `GAMEMODE.Name ~= "DarkRP"` 是硬编码，无法支持其他可能冲突的模式
