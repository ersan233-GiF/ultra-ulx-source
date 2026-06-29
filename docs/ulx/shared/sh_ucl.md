# sh_ucl.lua

> **路径**: `lua/ulx/shared/sh_ucl.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: UCL 共享权限系统——query、继承链、Player 元表扩展、客户端初始化

## 一、概述
本文件实现 ULib 权限控制列表（UCL）的**共享端核心逻辑**，包括权限查询、组继承、玩家元表扩展等。

## 二、关键内容

### 核心函数
| 函数 | 说明 |
|------|------|
| `ucl.query(ply, access, hide)` | 权限查询——检查玩家是否有某权限（遍历 allow→deny→组继承链） |
| `ucl.groupInheritsFrom(group)` | 获取组的直接父组（user 返回 nil） |
| `ucl.getInheritanceTree()` | 获取完整继承树（树形结构） |
| `ucl.getGroupCanTarget(group)` | 获取组的 `can_target` 属性 |

### 客户端初始化
`ucl.initClientUCL(authed, groups)` — 客户端接收服务端同步的 UCL 数据：
1. 设置 `ucl.authed` 和 `ucl.groups`
2. 将非内置组注册到 CAMI

### Player 元表扩展
| 方法 | 说明 |
|------|------|
| `Player:query(access, hide)` | `ucl.query` 的便捷别名 |
| `Player:IsAdmin()` | 覆盖 GMod 原生 `IsAdmin`（支持继承链） |
| `Player:IsSuperAdmin()` | 覆盖 GMod 原生 `IsSuperAdmin`（支持继承链） |
| `Player:GetUserGroup()` | 获取玩家所在组名 |
| `Player:CheckGroup(group)` | 检查玩家是否属于某组（含继承链） |

### 权限查询流程
1. **Listen Server Host** 无条件返回 true（除非 `hide=true`）
2. **access 为 nil** → 返回 true
3. 查找玩家 `unique_id` 在 `ucl.authed` 表中
4. 检查 deny 列表 → 有则返回 false
5. 检查 allow 列表 → 有则返回 true（含限制值）
6. 沿组继承链向上查找 → 有则返回 true
7. 返回 nil（未授权）

## 三、与原版 ULX 的差异
- 基本沿用 ULib 原版实现
- `query` 中的 ListenHost 检查逻辑与原版一致

## 四、优化建议
1. **query 缓存**：权限查询是 ULX 最频繁调用的函数之一，应为活跃玩家添加结果缓存并在 UCL 变更时清除
2. **deny 优先于 allow**：当前的 deny 检查在 allow 之前，这意味着 deny 优先（正确行为），但在文档中不够明确
3. **allow 限制值**：`ucl.query` 返回的第二值（`playerInfo.allow[access]`）是 allow 的限制值，但大部分调用方忽略了这个返回值

## 五、潜在问题
- `query` 中遍历继承链时没有循环检测（虽然 `reloadGroups` 中有检测），如果组配置被外部破坏可能导致死循环
- `IsAdmin` 和 `IsSuperAdmin` 在 `ucl.groups[ULib.ACCESS_ADMIN]` 不存在时回退到原生实现——但如果组存在但损坏，可能返回意外结果
