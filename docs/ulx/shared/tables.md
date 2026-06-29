# tables.lua

> **路径**: `lua/ulx/shared/tables.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULib 表操作工具——只读表、查找、矩阵化

## 一、概述
本文件提供 ULib 的表操作工具函数：
1. **`ULib.makeReadOnly()`** — 创建深度只读表（通过元表阻止修改）
2. **`ULib.ropairs()`** — 只读表的 pairs 替代
3. **`ULib.findInTable()`** — 数字键表查找（比 `table.HasValue` 更精确）
4. **`ULib.matrixTable()`** — 将列表按列矩阵化

## 二、关键内容

### 函数清单
| 函数 | 说明 |
|------|------|
| `ULib.makeReadOnly(t)` | 创建深度只读表（__index/__newindex/__pairs 元方法） |
| `ULib.ropairs(t)` | 遍历只读表 |
| `ULib.findInTable(t, check, init, last, recursive)` | 在数字键表中查找值，返回索引或 false |
| `ULib.matrixTable(t, columns)` | 将一维表按列数分成二维矩阵 |

### 只读表实现
- 使用 `__metatable = "read only table"` 隐藏元表
- `__index` 递归将子表也包装为只读
- `__newindex` 抛出错误
- 使用 `metatable_cache`（弱键表）追踪已包装的表

## 三、与原版 ULX 的差异
- 完全沿用 ULib 原版实现，未做改动

## 四、优化建议
- `makeReadOnly` 每次访问子表时都创建新的只读代理表，频繁访问会产生大量临时表。建议缓存已创建的只读子表

## 五、潜在问题
- `findInTable` 中 `recursive` 参数为 true 时，如果第一个元素就是表，会立即递归进入而忽略后续元素——这似乎是设计意图，但行为不符合直觉
- 只读表的 `__pairs` 在每次迭代中都会重新创建 `nexter` 闭包
