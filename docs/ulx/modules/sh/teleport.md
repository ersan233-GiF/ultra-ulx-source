# teleport.lua

> **路径**: `lua/ulx/modules/sh/teleport.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULX 传送命令——bring、goto、send、teleport、return

## 一、概述
ULX 核心传送功能模块，提供最常用的管理传送命令。使用螺旋网格算法进行传送落点碰撞检测。

## 二、命令清单
| 命令 | 默认权限 | 参数 | 说明 |
|------|---------|------|------|
| `ulx bring` | admin | `<players>` | 将目标传送到身边 |
| `ulx goto` | admin | `<player>` | 传送到目标旁边 |
| `ulx send` | admin | `<players> <target>` | 将玩家 A 传送到玩家 B |
| `ulx teleport` | admin | `<players> <坐标或实体>` | 传送到指定坐标/实体 |
| `ulx return` | admin | `<players>` | 返回之前位置 |
| `ulx toggleteleport` | admin | `<players>` | 切换玩家传送权限 |

## 三、关键实现
### 螺旋网格算法（`spiralGrid`）
`playerSend` 使用 24 环螺旋网格搜索安全的传送落点：
- 在目标周围 4 个方向尝试放置玩家
- 碰撞检测使用 `util.TraceEntity`
- `force=true` 时即使碰撞也传送（记录 `ulx_prevpos` 用于 return）

### 位置记录
- `ulx_prevpos` / `ulx_prevang` — 记录上次传送前的位置，供 `return` 使用

## 四、与原版 ULX 的差异
- 基本沿用原版实现
- 增加了中文错误提示（通过 `L.T()` 翻译系统）

## 五、优化建议
- `spiralGrid(24)` 生成 2209 个格点，但 `playerSend` 实际只用前 4 个方向 —— 大部分格点浪费
- `return` 命令依赖 `ulx_prevpos`，如果玩家在此期间死亡重生，返回位置可能无效

## 六、潜在问题
- `playerSend` 中螺旋网格预计算在模块加载时执行（2209 个 Vector 计算），但实际每次传送只用 4 个点
