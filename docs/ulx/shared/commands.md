# commands.lua

> **路径**: `lua/ulx/shared/commands.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULib 命令系统——参数类型定义、命令注册、翻译命令、执行、自动补全

## 一、概述
本文件是 ULib 命令框架的**核心参数系统**，定义了命令的参数类型和翻译命令机制。这是 ULX 所有命令的基础。约 1000+ 行，极其重要。

## 二、关键内容

### 特殊标志
| 标志 | 说明 |
|------|------|
| `cmds.optional` | 标记参数为可选 |
| `cmds.restrictToCompletes` | 字符串参数限制为补全列表 |
| `cmds.takeRestOfLine` | 字符串参数消耗剩余所有参数 |
| `cmds.round` | 数值参数四舍五入 |
| `cmds.ignoreCanTarget` | 忽略 can_target 限制 |
| `cmds.allowTimeString` | 数值参数允许时间字符串 |

### 参数类型类
| 类 | 说明 |
|-----|------|
| `cmds.BaseArg` | 基类，定义 `parseAndValidate`/`complete`/`usage` 接口 |
| `cmds.NumArg` | 数值参数——min/max 限制、round、allowTimeString |
| `cmds.BoolArg` | 布尔参数——支持 0/1、true/false、yes/no、中英文 |
| `cmds.StringArg` | 字符串参数——restrictToCompletes、takeRestOfLine |
| `cmds.PlayerArg` | 玩家参数——支持 `*`、`^`、`@`、`#`、`%`、`$` 等选择器 |
| `cmds.CallingPlayerArg` | 调用者自身参数（自动填充） |
| `cmds.StringArg` | （复数定义，可能是多态） |

### 翻译命令类
`cmds.TranslateCommand` — 带玩家目标验证的命令类：
- `:addParam()` — 添加参数定义
- `:setDefaultAccess()` — 设置默认权限
- `:defaultAccess()` — 设置命令默认权限（别名）
- `:execute()` — 执行命令（解析参数、校验权限、调用回调）
- 自动处理 can_target 校验

### 核心函数
| 函数 | 说明 |
|------|------|
| `cmds.addCommand(name, callback, access, help)` | 注册简单控制台命令 |
| `cmds.getCommandTableAndArgv(name, argv)` | 命令表查找和参数分割 |
| `cmds.execute(cmdTable, ply, name, argv)` | 执行已注册命令 |

## 三、与原版 ULX 的差异
- 基本沿用 ULib 2.72 的命令系统，改动较少
- 可能在 BoolArg 中增加了中文 true/false 匹配（"是/否"、"开/关"等），需确认

## 四、优化建议
1. **文件过长**：1000+ 行的单文件不利于维护，建议拆分为 `arg_types/` 目录，每个参数类型一个文件
2. **BoolArg 解析**：支持 0/1/true/false/yes/no 和中文，但解析逻辑分散在多个 if/elseif 分支中
3. **PlayerArg**：玩家目标解析是最复杂的部分，包含大量模式匹配——可读性较差
4. **错误消息国际化**：参数校验错误消息多为英文

## 五、潜在问题
- `cmds.StringArg` 被定义了两次（可能有两个不同的类），需确认是否是 bug
- `TranslateCommand:execute` 中的 can_target 校验与 hook 回调交互复杂，容易遗漏
