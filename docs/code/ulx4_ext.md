# ulx/shared/ulx4_ext.lua - 扩展层

> **路径**: `lua/ulx/shared/ulx4_ext.lua`
> **类型**: SHARED (服务端+客户端)
> **功能**: ULib.parseTime 中文时间解析、ULib.table 扩展、TimeArg 命令参数类型

## 功能概述

提供 Ultra ULX 相对于原版 ULib 的扩展功能，主要包括：
1. **中文时间解析** — 支持 "1小时30分" 等中文时间格式
2. **表操作工具** — DeepCopy, Count, Merge, Union, Difference, Intersection 等
3. **TimeArg 类型** — ULX 命令系统的专用时间参数类型

## 核心函数

### `ULib.parseTime(str)`
将时间字符串解析为秒数。

**支持格式**:
- 纯数字: `"60"` → 60分钟 (3600秒)
- 数字+单位: `"1h30m"` → 5400秒
- 中文: `"1小时30分钟"` → 5400秒
- 混合: `"1d2h"` → 93600秒
- 永久: `"永久"`, `"0"`, `"perm"` → 0 (表示永久)

**单位映射表**:
| 单位 | 秒数 | 中文 | 英文 |
|------|------|------|------|
| 秒 | 1 | 秒 | s, sec, second(s) |
| 分钟 | 60 | 分, 分钟 | m, min, minute(s) |
| 小时 | 3600 | 小, 时, 小时 | h, hour(s) |
| 天 | 86400 | 天 | d, day(s) |
| 周 | 604800 | 周, 星期, 礼拜 | w, week(s) |
| 月 | 2592000 | 月, 个月 | mo, month(s) |

### `ULib.table` 函数集
| 函数 | 说明 |
|------|------|
| `DeepCopy(t, seen)` | 深度复制表(含元表)，循环引用安全 |
| `Count(t)` | 计算表键数量 |
| `Merge(t1, t2)` | 将 t2 合并到 t1 (原地修改) |
| `Union(t1, t2)` | 返回两表的键并集 |
| `Difference(t1, t2)` | 返回 t1 有但 t2 无的键 |
| `Intersection(t1, t2)` | 返回两表的键交集 |
| `FirstKey(t)` | 返回第一个键 |
| `Keys(t)` | 返回所有键的数组 |
| `Values(t)` | 返回所有值的数组 |

## 已修复的问题

### #1: UTF-8 中文时间解析错误 (严重)
- **问题**: 原代码逐字节遍历字符串，使用单字节 Lua 模式匹配多字节 UTF-8 中文字符
- **表现**:
  - `"1小时"` → 字节序列 `E5 B0 8F E6 97 B6`
  - 单字节匹配 `c:match("[...]")` 只能匹配 `E5`、`B0` 等单个字节
  - 导致中文时间单位完全无法正确解析
- **修复**: 完全重写为 `gmatch` 模式匹配方式
  - 使用 `s:gmatch("(%d*)%s*([^%d]+)")` 同时提取数字和单位
  - 中文单位作为完整多字节字符串匹配（如 "小时"、"分钟"）
  - 支持更多单位变体（星期、礼拜、分钟等）

```lua
-- 修复前 (逐字节遍历，无法处理多字节中文)
for i = 1, #s do
    local c = s:sub(i, i)  -- 取单个字节，破坏 UTF-8 字符!
    if c:match("[a-z%E5%88%86...]") then
        -- 字节级匹配，不可靠
    end
end

-- 修复后 (基于字符串模式匹配)
for num, unit in s:gmatch("(%d*)%s*([^%d]+)") do
    local n = tonumber(num) or 1
    local multiplier = unitMultipliers[unit:Trim():lower()]
    if multiplier then total = total + n * multiplier end
end
```

## `ULib.cmds.TimeArg`
继承自 `NumArg` 的时间参数类型，自动调用 `ULib.parseTime()` 进行解析。
- 支持 `cmds.optional` 和 `cmds.allowTimeString` 标志
- 默认值为 0（表示没有时间限制）

## 依赖关系
- 无外部依赖（纯 Lua 工具函数）
- 被 `init.lua` 第一个加载，确保其他模块可用
- `ULib.cmds.TimeArg` 依赖 `ULib.cmds.NumArg`（需在 `commands.lua` 之后注册）

## 测试用例

```lua
-- 应通过的测试
assert(ULib.parseTime("1h") == 3600)
assert(ULib.parseTime("1小时") == 3600)
assert(ULib.parseTime("1h30m") == 5400)
assert(ULib.parseTime("1小时30分") == 5400)
assert(ULib.parseTime("1d") == 86400)
assert(ULib.parseTime("永久") == 0)
assert(ULib.parseTime("perm") == 0)
assert(ULib.parseTime("1w") == 604800)
assert(ULib.parseTime("2mo") == 5184000)
```
