# bhop.lua

> **路径**: `lua/ulx/modules/sh/bhop.lua`
> **运行端**: 共享命令模块（SERVER + CLIENT）
> **职责**: 为指定玩家开启 CS 风格自动连跳（Bunny Hop），含速度限制、斜坡加速、自动按键模拟。

## 一、概述
本模块提供 `ulx bhop` 命令，对目标玩家开启自动连跳。开启时会临时修改服务器物理 cvar（`sv_airaccelerate` 等）并调整玩家移动参数（跳跃力、重力、跨步等），同时通过服务端 `SetupMove` 与客户端 `CreateMove` 双重 hook 模拟按住空格的连跳行为，并实现斜坡速度保持。使用引用计数管理全局 cvar 的保存/恢复。

## 二、命令清单

| 命令 | 默认权限 | 参数 | 说明 | say别名 |
|------|----------|------|------|---------|
| `ulx bhop` | ADMIN | `<玩家> [限速 0~5000]` | 开启自动连跳；限速>0 时限制水平速度上限 | `!bhop` |
| `ulx unbhop` | ADMIN | `<玩家>` | 关闭并恢复玩家物理参数与服务器 cvar | `!unbhop` |

> `unbhop` 为 `setOpposite`（`should_disable=true`）。限速参数 `NumArg min=0 max=5000 default=0`，0=不限速。

## 三、关键实现

- **全局 cvar 管理**：`BHOP_CVARS`（6 个）/`BHOP_VALUES`（`2000,5,4,800,10000,10000`）。`applyCvars()` 在第一个玩家开启时（`bhopCount==1`）保存原值并写入新值；`restoreCvars()` 在引用计数归零时恢复。
- **玩家物理**：`savePhysics/restorePhysics/applyPhysics`。`applyPhysics` 设置 RunSpeed=250、WalkSpeed=250、JumpPower=290、Gravity=1、StepSize=18、MaxSpeed=10000。物理参数按 `SteamID64` 缓存于 `playerPhys`。
- **状态表**：`bhopActive[sid64] = speedlimit`，nil 表示未开启。
- **服务端 hook（3 个 `SetupMove`）**：
  - `ULXBHopPhys`：设置 `mv:SetMaxSpeed/SetMaxClientSpeed(10000)`；落地时若水平速度超过 `sl` 则按比例缩放。
  - `ULXBHopAuto`：空中按住 `IN_JUMP` 时清除该按键（防止落地瞬间减速）。
  - `ULXBHopSlope`：落地瞬间检测斜坡（`HitNormal.z` 在 0.7~1.0），用上一帧水平速度比例（上限 1.3）放大当前速度，实现斜坡加速。
- **客户端 hook**：`CreateMove` 中 `ULXBHopCM`，落地时累计 `groundTicks`，超过 15 则移除跳跃键（防止粘地），否则强制 `AddKey(IN_JUMP)`。
- **net 消息**：`ulx_bhop`（bool active + UInt16 speedlimit）。服务端 `net.Receive` 允许客户端（有 `ulx bhop` 权限）反向触发，复用同一套开启/关闭逻辑。
- **生命周期**：`PlayerSpawn` 时若仍处于 bhop 状态则延迟 0.1s 重新 `applyPhysics`；`PlayerDisconnected` 调 `restoreCvars` 并清理；`ShutDown` hook 恢复 cvar。

## 四、与原版 ULX 的差异
- **全新模块**：原版 ULX 无 BHOP 功能，这是 Ultra-ULX 新增的娱乐/竞技向移动增强。
- 全中文提示与日志。
- 同时修改服务器级 cvar 与玩家级物理参数，影响范围比一般 fun 命令大。

## 五、优化建议
- **全局 cvar 副作用**：`sv_airaccelerate` 等是服务器级，只要有一人开启 BHOP 就会影响全体玩家的物理手感。建议改为仅对开启者生效的客户端预测修正，或明确文档告知副作用。
- **引用计数健壮性**：`restoreCvars` 每次自减 `bhopCount`，但 `applyCvars` 仅在 `bhopCount==1` 时保存原值。若多次异常开启/关闭导致计数失同步，cvar 可能无法正确恢复。建议用集合（`bhopActive` 已有）的元素数代替手动计数。
- **`ulx.bhop` 兜底定义**：文件末尾 `if not ulx.bhop then function ulx.bhop() end end` 是为防止命令注册前函数缺失，但空函数会导致命令静默无操作，建议改为报错或移除。
- **斜坡加速系数 1.3**：硬编码，建议提为 convar 便于调节。
- **性能**：3 个 `SetupMove` + 1 个 `CreateMove` 每帧执行，对每个 bhop 玩家都有 trace（斜坡检测用 `TraceHull`），高人数下成本不低。可在无 bhop 玩家时整体跳过。

## 六、潜在问题 / 注意事项
- **`bhopCount` 与 `bhopActive` 双轨**：`bhopCount` 手动加减，`bhopActive` 表为真值来源，二者可能不一致（如客户端 net 触发路径也会改 `bhopActive` 并 `restoreCvars`，但 `bhopCount` 在该路径同样加减，需仔细核对）。
- **`savePhysics` 仅在首次开启时调用**：若玩家已被改过参数（如 `runspeed` 命令），保存的"原值"其实是被改后的值，恢复后不是真正默认值。
- **客户端 `CreateMove` 的 `groundTicks>15`**：阈值硬编码，高 tick 服务器行为可能不同。
- **`applyPhysics` 设 `Gravity=1`**：注意是 `SetGravity(1)`（重力倍率 1），与默认一致，但与 `bhop.lua` 注释"不限速"无直接关系，文档应说明。
- **`net.Receive("ulx_bhop")` 权限检查**：用 `ply:query("ulx bhop")`，但客户端可伪造 net 发送任意 `targets`/`speedlimit`，虽有权限校验，仍应校验目标合法性。
