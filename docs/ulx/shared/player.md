# player.lua (shared)

> **路径**: `lua/ulx/shared/player.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULib 共享玩家函数——目标选择器、玩家查找

## 一、概述
本文件提供 ULib 的共享端玩家相关函数：
1. **`ULib.getPicker()`** — 获取玩家准星指向的玩家
2. **`ULib.getPlyByID()`** — 通过 ID 查找玩家（支持多种 ID 类型）
3. **`ULib.getUniqueIDForPlayer()`** — 获取玩家的唯一标识
4. **`ULib.getUsers()`** — 强大的玩家目标选择器（支持 `*`、`^`、`@`、`#`、`%`、`$` 语法）

## 二、关键内容

### 目标选择器语法（`ULib.getUsers`）
| 语法 | 说明 |
|------|------|
| `*` | 所有玩家 |
| `^` | 自己 |
| `@` | 准星指向的玩家 |
| `#group` | 直接属于某个组的玩家 |
| `%group` | 属于某个组（含继承）的玩家 |
| `$id` | 通过唯一 ID 匹配 |
| `!group` | 取反：排除 |
| `,` | 分隔多个条件 |

### 核心函数
| 函数 | 说明 |
|------|------|
| `ULib.getPicker(ply, radius)` | 返回准星指向的玩家（先射线，再角度差） |
| `ULib.getPlyByID(id)` | 按 UniqueID/IP/SteamID/UserID 依次查找 |
| `ULib.getUniqueIDForPlayer(ply)` | 获取玩家唯一 ID（单选模式返回 "1"） |
| `ULib.getUsers(target, enable_keywords, ...)` | 目标选择器主函数 |

### 查找优先级
`getPlyByID` 按顺序尝试：UniqueID → IP → SteamID → UserID

## 三、与原版 ULX 的差异
- 基本沿用 ULib 原版实现

## 四、优化建议
1. **`getPlyByID` 效率**：每次调用遍历所有玩家 4 次（每种 ID 类型一次），可以合并为一次遍历
2. **`getUsers` 复杂度过高**：目标选择器语法过于灵活，解析逻辑复杂，建议限制嵌套深度
3. **IP 查找在客户端**：客户端 `getPlyByID` 尝试 IP 匹配但客户端无 IP 信息（`splitPort` 返回空），实际上会跳过

## 五、潜在问题
- `getUniqueIDForPlayer` 在客户端使用 `game.SinglePlayer()` → `"1"` 作为 ID，但在服务端多人模式下可能与其他 ID 类型冲突
