# util.lua (modules/sh)

> **路径**: `lua/ulx/modules/sh/util.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULX 工具命令——who、version、map、kick、ban、banid

## 一、概述
ULX 核心管理工具模块。包含最常用的管理命令：查看在线玩家、版本信息、换图、踢人、封禁。

## 二、命令清单
| 命令 | 默认权限 | 参数 | 说明 |
|------|---------|------|------|
| `ulx who` | all | `[SteamID]` | 查看在线玩家列表或查询特定 ID |
| `ulx version` | all | — | 显示版本信息 |
| `ulx map` | superadmin | `<地图> [模式]` | 切换地图（可选游戏模式） |
| `ulx kick` | admin | `<player> [原因]` | 踢出玩家 |
| `ulx ban` | admin | `<player> [分钟0=永久] [原因]` | 封禁玩家 |
| `ulx banid` | admin | `<SteamID> [分钟] [原因]` | 通过 SteamID 封禁 |

## 三、关键实现
- **who**：使用 `utf8.force`/`utf8.len` 处理包含中文的玩家名对齐
- **version**：显示三层版本（Ultra ULX + ULX 兼容层 + ULib）
- **map**：自动补全地图名和游戏模式
- **ban**：使用 `ULib.kickban`（= `ULib.ban`）执行封禁后踢出

## 四、与原版 ULX 的差异
- `who` 使用 UTF-8 对齐（原版未处理中文宽度）
- `version` 新增了 Ultra ULX 版本行

## 五、优化建议
- `who` 的对齐使用硬编码宽度 31，在不同分辨率下可能不准确
- `ban` 中 `ListenServerHost` 免疫检查合理

## 六、潜在问题
- `version` 中 `ulx.VERSION_STR` 可能为 nil，fallback 到 "v2.69.1"（旧版本号）
