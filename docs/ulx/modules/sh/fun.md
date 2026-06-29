# fun.lua

> **路径**: `lua/ulx/modules/sh/fun.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULX 娱乐命令——slap、whip、slay、sslay、ignite、god、freeze、jail 等

## 一、概述
ULX 经典娱乐命令模块，是玩家最常接触的管理命令集合。包含 slap/whip（扇巴掌）、slay/sslay（杀死/静默杀死）、ignite（点燃）、god（无敌）、freeze（冻结）、jail（监禁）等。

## 二、命令清单（部分）
| 命令 | 默认权限 | 参数 | 说明 |
|------|---------|------|------|
| `ulx slap` | admin | `<players> [伤害]` | 扇巴掌 |
| `ulx whip` | admin | `<players> [次数] [频率] [伤害]` | 连续扇巴掌 |
| `ulx slay` | admin | `<players>` | 杀死（显示死亡消息） |
| `ulx sslay` | superadmin | `<players>` | 静默杀死 |
| `ulx ignite` | admin | `<players> [秒数]` | 点燃目标 |
| `ulx unignite` | admin | `<players>` | 熄灭火焰 |
| `ulx unigniteall` | admin | — | 熄灭所有火焰 |
| `ulx god` | admin | `<players> [开关]` | 无敌模式 |
| `ulx freeze` | admin | `<players> [开关]` | 冻结 |
| `ulx jail` | admin | `<players> [开关]` | 监禁 |
| `ulx cloak` | admin | `<players> [透明度0-255]` | 隐身 |
| `ulx blind` | admin | `<players> [透明度0-255]` | 致盲（白屏） |
| `ulx strip` | admin | `<players>` | 卸除武器 |
| `ulx jumppower` | admin | `<players> <力度>` | 设置跳跃力 |
| `ulx speed` | admin | `<players> <速度>` | 设置移动速度 |

## 三、关键实现
- 独占状态检查（`ulx.getExclusive`）防止 jailing + freezing 叠加
- `whip` 使用 timer 连续 slap，`unwhip` 停止
- `ignite` 死亡时自动熄灭火焰（`PlayerDeath` hook）
- `ulx.blindUser` 通过 net 消息控制客户端白屏绘制

## 四、与原版 ULX 的差异
- whip/jail/cloak/blind/jumppower/speed 是 Ultra-ULX 新增
- whip 的连续 slap 和频率控制是社区改版常见功能
- slay 使用了中文错误提示

## 五、优化建议
- `whip` 的 timer 使用 `EntIndex()` 作为 ID，如果玩家重连可能冲突
- `blind` 的客户端遮罩使用 `draw.RoundedBox` 每帧重绘，可缓存

## 六、潜在问题
- `whip` 中 targets 为 frozen 玩家时跳过，但 timer 仍创建——应在 for 循环外判断
- `slap` 的日志消息仍为英文 `"#A slapped #T with #i damage"`
