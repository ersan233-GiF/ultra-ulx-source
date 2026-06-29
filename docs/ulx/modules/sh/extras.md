# extras.lua

> **路径**: `lua/ulx/modules/sh/extras.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULX 额外工具命令——清理、复活、设置模型、设置队伍、给予武器、移除武器

## 一、概述
包含 ULX 的补充工具命令，覆盖地图清理、玩家复活、模型设置、队伍切换、武器管理等场景。

## 二、命令清单
| 命令 | 默认权限 | 参数 | 说明 |
|------|---------|------|------|
| `ulx cleanup` | admin | — | 清理地图道具、NPC、武器 |
| `ulx respawn` | admin | `<players>` | 复活目标（处理 TTT/DarkRP 兼容） |
| `ulx setmodel` | admin | `<players> <模型路径>` | 设置玩家模型 |
| `ulx setteam` | admin | `<players> <队伍编号1-32>` | 切换玩家队伍 |
| `ulx giveweapon` | admin | `<players> <武器名>` | 给予武器（自动补全前缀） |
| `ulx removeweapon` | admin | `<players> <武器名>` | 移除武器 |
| `ulx setammo` | admin | `<players> <弹药数>` | 设置弹药 |

## 三、关键实现
- **respawn**：处理 TTT 模式（`ROLE_INNOCENT`）和 SubRole 兼容
- **setmodel**：调用 `ulx.standardizeModel()` 标准化路径
- **giveweapon**：自动添加 `weapon_` 前缀

## 四、与原版 ULX 的差异
- 原版有此文件，Ultra-ULX 增加了更多兼容性处理
- respawn 的 TTT/DarkRP 检测是新增的

## 五、优化建议
- `giveweapon` 的 `weapons.GetStored` 只检查 SWEP，非 SWEP 武器无法检测
- `respawn` 中硬编码 `TEAM_SPECTATOR` 和 `TEAM_UNASSIGNED`

## 六、潜在问题
- `respawn` 中 `pcall(ply.SetRole)` 静默吞掉 TTT 的错误，但可能隐藏真正的配置问题
