# ulx_defines.lua

> **路径**: `lua/ulx/shared/ulx_defines.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: ULX 专属常量——版本号、菜单 ID、Hook 名称

## 一、概述
本文件定义 ULX（而非 ULib）的专属常量和配置值。与 `defines.lua`（ULib 层面）区分。

## 二、关键内容

| 常量 | 值 | 说明 |
|------|-----|------|
| `ulx.version` | 3.81 | ULX 版本号（与 addon.txt 一致） |
| `ulx.release` | false | 标记为非正式版 |
| `ulx.LOW_ARGS` | (英文) | 参数不足提示（仍为英文！） |
| `ulx.ID_ORIGINAL` | 1 | 命令 type 标识 |
| `ulx.ID_PLAYER_HELP` | 2 | 玩家帮助 type 标识 |
| `ulx.ID_HELP` | 3 | 帮助 type 标识 |
| `ulx.ID_MMAIN` | 1 | 菜单主类别 ID |
| `ulx.ID_MCLIENT` | 2 | 菜单客户端类别 ID |
| `ulx.ID_MADMIN` | 3 | 菜单管理类别 ID |
| `ulx.HOOK_ULXDONELOADING` | `"ULXLoaded"` | ULX 加载完成 Hook |
| `ulx.HOOK_VETO` | `"ULXVetoChanged"` | 投票否决变更 Hook |

## 三、与原版 ULX 的差异
- `ulx.version = 3.81` — Ultra-ULX 自己的版本号（原版 ULX 大约 3.7x）
- `ulx.LOW_ARGS` 仍为英文，未中文化
- `HOOK_ULXDONELOADING` 和 `HOOK_VETO` 是 Ultra-ULX 新增的 hook

## 四、优化建议
1. **版本统一**：`ulx.version = 3.81` 与 `ULib.VERSION = 2.72` 代表不同层级（ULX vs ULib），但 `ulx.VERSION_STR`（在 init.lua 中使用）未在此定义，版本体系混乱
2. **国际化**：`ulx.LOW_ARGS` 仍为英文，应调用翻译系统

## 五、潜在问题
- `ulx.release = false` 表示非正式版，但版本号 3.81 暗示已发布——两者的矛盾可能影响更新检查逻辑
- 文件极短（~12 行），可考虑合并到 `ulx_base.lua`
