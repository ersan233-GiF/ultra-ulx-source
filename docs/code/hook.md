# ulx/shared/hook.lua - Hook 优先级系统

> **路径**: `lua/ulx/shared/hook.lua`
> **类型**: SHARED
> **功能**: 为 GMod 原生 hook 表增加优先级队列支持

## 设计原理

GMod 的原生 `hook` 系统不支持优先级。此模块通过替换 `hook` 元表, 提供 5 级优先级:

| 常量 | 值 | 用途 |
|------|-----|------|
| HOOK_MONITOR_HIGH | -2 | 监控用, 无法拦截返回值 |
| HOOK_HIGH | -1 | 高优先级, 可拦截 |
| HOOK_NORMAL | 0 | 默认 |
| HOOK_LOW | 1 | 低优先级 |
| HOOK_MONITOR_LOW | 2 | 监控用, 无法拦截返回值 |

优先级 -2 和 2 的 hook 返回值被忽略 (仅用于监控/日志), 其余优先级的 hook 可以返回非 nil 值来拦截执行链。

## 实现细节

- `hook.GetTable()` → 返回向后兼容的 `{ [event] = { [name] = func } }` 表
- `hook.GetULibTable()` → 返回内部优先级队列表
- 现有 hook 在加载时自动迁移到优先级队列 (默认优先级 0)
- 未经 ULib 管理的 hook 通过 `oldHookCall` 回退执行

## v3.81 优化

**移除 pcall 自动移除逻辑**: 原版用 `pcall` 包装每个 hook 调用, 出错的 hook 会被自动移除并打印中文错误消息。这隐藏了 bug, 且每个 hook 都有 pcall 运行时开销。优化后让错误自然传播, 开发者能在控制台看到完整错误栈。

## 依赖

- 无外部依赖, 纯 hook 元表替换
