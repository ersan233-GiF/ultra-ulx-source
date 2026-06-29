# player.lua

> **路径**: `lua/ulx/server/player.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: 玩家核心操作——slap、kick、隐身、重生（spawn）

## 一、概述
本文件实现 ULX 对玩家的核心操作功能：
1. **slap** — 拍打（随机方向施加物理力 + 伤害 + 视角抖动）
2. **kick** — 踢出玩家
3. **invisible** — 隐身（透明度 + 材质替换）
4. **getSpawnInfo / spawn** — 保存/恢复重生信息（生命、护甲、武器）

## 二、关键内容

### 全局变量
- `slapSounds` — slap 音效列表（8 种物理碰撞音效随机选择）

### 函数清单
| 函数 | 说明 |
|------|------|
| `ULib.slap(ent, damage, power, nosound)` | 拍打实体（随机方向力 + 伤害 + ViewPunch） |
| `ULib.kick(ply, reason, calling_ply)` | 踢出玩家（拼接原因 + SteamID） |
| `ULib.invisible(ply, bool, visibility)` | 设置隐身（Alpha 透明度 + vol_light 材质 + 武器跟随） |
| `ULib.getSpawnInfo(ply)` | 保存玩家武器/弹药/生命/护甲信息 |
| `ULib.spawn(ply, ...)` | 重生玩家并恢复保存的信息 |

### Hook
- `Think` → `InvisThink` — 隐身状态维护（武器切换检测）
- `PlayerDeath` → `checkDeath` — `ulxNoDie` 不死模式

## 三、与原版 ULX 的差异
- `ULib.spawn` 中使用了 `ply:SetTeam()` 和团队保留逻辑（原版可能不同）
- slap 的 `power` 默认值改为 500（原版可能为不同的值）
- `ULib.invisible` 增加了对 `gmod_tool` 的特殊处理（隐藏世界模型）

## 四、优化建议
1. **slap 伤害与力的顺序**：当前 slap 先施加力再扣血，如果 `newHp <= 0` 则 `ent:Kill()`，但力已施加可能导致尸体飞出——应在扣血前决定是否跳过力的施加
2. **隐身 Think Hook**：`InvisThink` 每帧遍历所有玩家，在无隐身玩家时仍注册了 hook 直到检测到才移除——应该在一个玩家取消隐身后检查是否需要保留 hook
3. **kick 执行者信息**：`calling_ply` 可能为 `Entity(-1)`（控制台），但代码中只检查了 `calling_ply:IsValid()` 和 `:IsPlayer()`，未处理控制台实体
4. **spawn 恢复武器**：`ULib.spawn` 使用 `timer.Simple` 延迟恢复，可能在快速连续重生时出现竞态

## 五、潜在问题
- `ULib.invisible` 在 `bool=true` 时强制设置 hook，即使已有隐身玩家。`doInvis` 函数处理多玩家隐身的逻辑正确但效率低
- `ULib.spawn` 中武器恢复 `timer.Simple(0.01, ...)` 使用的延迟时间可能不够（取决于服务器 tick rate）
