# entity_ext.lua

> **路径**: `lua/ulx/server/entity_ext.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: Entity 元表扩展——实体保护（禁止移动/删除、自动重建）

## 一、概述
本文件扩展了 GMod 的 Entity 元表，提供了 `DisallowMoving` 和 `DisallowDeleting` 两个方法，用于保护特定实体不被玩家移动或删除。同时还实现了实体被删除时的自动重建功能。

## 二、关键内容

### 全局变量
- `ULib.delWhitelist` — 允许对被保护实体执行的操作白名单（如 `colour`、`material`、`weld` 等）
- `ULib.moveWhitelist` — 允许对被保护实体执行的移动操作白名单

### 元表扩展
| 方法 | 说明 |
|------|------|
| `meta:DisallowMoving(bool)` | 设置实体不可移动（禁止 physgun、工具枪操作） |
| `meta:DisallowDeleting(bool, callback, no_replication)` | 设置实体不可删除（自动重建）、可选 callback 和禁用复制 |

### Hook
| Hook | 优先级 | 说明 |
|------|--------|------|
| `CanTool` → `ULibEntToolCheck` | HOOK_HIGH | 工具枪操作检查 |
| `CanProperty` → `ULibEntPropertyCheck` | HOOK_HIGH | 属性修改检查 |
| `PhysgunPickup` → `ULibEntPhysCheck` | HOOK_HIGH | 物理枪拾取检查 |
| `CanPlayerUnfreeze` → `ULibEntUnfreezeCheck` | HOOK_HIGH | 解冻检查 |
| `OnPhysgunReload` → `ULibEntPhysReloadCheck` | HOOK_HIGH | 物理枪重载检查 |
| `EntityRemoved` → `ULibEntRemovedCheck` | HOOK_MONITOR_HIGH | 实体被删时自动重建 |

## 三、与原版 ULX 的差异
- 基本沿用 ULib 原版实现，未做大改
- 白名单列表与原版一致

## 四、优化建议
1. **白名单扩展**：将白名单改为可配置（从文件读取），方便服务器管理员自定义
2. **自动重建**：`EntityRemoved` 中的重建逻辑使用 `queueFunctionCall` 复制实体，但 `table.Merge(ent2:GetTable(), t)` 可能不正确（直接合并元表数据），建议使用 `duplicator` 系统
3. **性能**：`CanTool` hook 中的 `nail` 二次检测存在递归调用风险

## 五、潜在问题
- `EntityRemoved` → `ULibEntRemovedCheck` 中，`table.Merge(ent2:GetTable(), t)` 直接复制实体内部表可能导致数据不一致
- 自动重建的实体可能与约束系统交互异常
- `NoReplication` 标志为 true 时不进行重建，但该标志未在 net 同步中传递
