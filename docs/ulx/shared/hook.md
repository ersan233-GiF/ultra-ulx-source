# hook.lua

> **路径**: `lua/ulx/shared/hook.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULib 增强 Hook 系统——优先级支持、钩子表独立管理

## 一、概述
本文件覆盖了 GMod 原生的 `hook` 库，提供带优先级的钩子系统：
- 支持 5 级优先级：`HOOK_MONITOR_HIGH(-2)`, `HOOK_HIGH(-1)`, `HOOK_NORMAL(0)`, `HOOK_LOW(1)`, `HOOK_MONITOR_LOW(2)`
- 维护独立的 hook 表（不污染原生 hook 表）
- 保持对原生 hook API 的兼容

## 二、关键内容

### 优先级常量
| 常量 | 值 | 说明 |
|------|-----|------|
| `HOOK_MONITOR_HIGH` | -2 | 最高优先级（ULib 内部使用） |
| `HOOK_HIGH` | -1 | 高优先级 |
| `HOOK_NORMAL` | 0 | 默认优先级 |
| `HOOK_LOW` | 1 | 低优先级 |
| `HOOK_MONITOR_LOW` | 2 | 最低优先级 |

### 内部数据
- `Hooks` — ULib 的钩子表 `{[event][priority][name] = {fn, isstring}}`
- `BackwardsHooks` — 向后兼容的钩子表 `{[event][name] = func}`

### 覆盖函数
| 函数 | 说明 |
|------|------|
| `hook.GetTable()` | 返回向后兼容的钩子表 |
| `hook.GetULibTable()` | 返回 ULib 内部钩子表（新增） |
| `hook.Add(event, name, func, priority)` | 注册钩子（支持优先级，替换原生） |
| `hook.Remove(event, name)` | 移除钩子 |
| `hook.Call(event, gm, ...)` | 按优先级调用所有已注册钩子 |

### 优先级限制
- 优先级被限制在 [-2, 2] 范围内
- 如果传入非数值优先级，默认为 0

## 三、与原版 ULX 的差异
- 完全沿用 ULib 的增强 hook 系统，未做改动
- 这是 ULib 的标志性特性之一

## 四、优化建议
1. **性能**：每次 `hook.Call` 都遍历 5 个优先级层级，即使某些优先级没有钩子。可以维护一个"活跃优先级位掩码"来跳过空层级
2. **原生兼容**：如果 `name` 不是字符串，会回退到原生 `oldHookAdd`，但这个分支在现代 GMod 中几乎不会触发
3. **错误处理**：`hook.Call` 中钩子回调的错误会被静默，可能导致调试困难

## 五、潜在问题
- 与其他也覆盖 hook 系统的 addon 可能冲突（如某些调试工具）
- `BackwardsHooks` 表的 `pairs` 遍历顺序不确定，但这是 Lua 特性
