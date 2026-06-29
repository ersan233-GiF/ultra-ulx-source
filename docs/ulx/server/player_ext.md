# player_ext.lua

> **路径**: `lua/ulx/server/player_ext.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: Player 元表扩展——玩家限制（禁止 noclip/生成/载具）

## 一、概述
本文件扩展了 GMod 的 Player 元表，提供了对玩家的限制能力：
- `DisallowNoclip` — 禁止穿墙
- `DisallowSpawning` — 禁止生成道具/效果/武器等
- `DisallowVehicles` — 禁止进入/驾驶载具

## 二、关键内容

### 全局变量
- `ULib.spawnWhitelist` — 生成限制的例外操作（如 `colour`、`material`、`weld` 等）

### 元表扩展
| 方法 | 说明 |
|------|------|
| `meta:DisallowNoclip(bool)` | 设置禁止穿墙标志 |
| `meta:DisallowSpawning(bool)` | 设置禁止生成标志 |
| `meta:DisallowVehicles(bool)` | 设置禁止载具标志 |

### Hook
| Hook | 优先级 | 说明 |
|------|--------|------|
| `CanTool` → `ULibPlayerToolCheck` | HOOK_HIGH | 工具枪操作（允许白名单） |
| `PlayerNoClip` → `ULibNoclipCheck` | HOOK_HIGH | 穿墙检查 |
| `PlayerSpawnObject` → `ULibSpawnBlock` | 默认 | 禁止生成物体 |
| `PlayerSpawnEffect` → `ULibSpawnBlock` | 默认 | 禁止生成效果 |
| `PlayerSpawnProp` → `ULibSpawnBlock` | 默认 | 禁止生成道具 |
| `PlayerSpawnNPC` → `ULibSpawnBlock` | 默认 | 禁止生成 NPC |
| `PlayerSpawnVehicle` → `ULibSpawnBlock` | 默认 | 禁止生成载具 |
| `PlayerSpawnRagdoll` → `ULibSpawnBlock` | 默认 | 禁止生成布娃娃 |
| `PlayerSpawnSENT` → `ULibSpawnBlock` | 默认 | 禁止生成 SENT |
| `PlayerGiveSWEP` → `ULibSpawnBlock` | 默认 | 禁止给予 SWEP |
| `CanPlayerEnterVehicle` → `ULibVehicleBlock` | HOOK_HIGH | 禁止进入载具 |
| `CanDrive` → `ULibVehicleDriveBlock` | HOOK_HIGH | 禁止驾驶 |

## 三、与原版 ULX 的差异
- 基本沿用 ULib 原版实现
- `ULib.spawnWhitelist` 列表与原版一致

## 四、优化建议
1. **缺失的 hook**：`PlayerSpawnEffect`、`PlayerSpawnProp`、`PlayerSpawnRagdoll` 等 hook 使用了默认优先级而非 HOOK_HIGH，可能被其他 addon 覆盖
2. **hook 前缀不统一**：大部分 hook 用 `ULib` 前缀，但 `PlayerSpawnObject` 等用 `ULibSpawnBlock`，实际命名不一致但无害
3. **无 net 同步**：限制标志仅在服务端内存中，没有向客户端同步，UI 层无法感知

## 五、潜在问题
- hook 名称不统一（`ULibNoclipCheck` vs `ULibSpawnBlock` vs `ULibVehicleBlock` 等）虽不影响功能但不利于调试搜索
