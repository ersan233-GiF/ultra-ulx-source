# items/scanner.lua

> **路径**: `lua/ulx/items/scanner.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: 动态道具扫描器——自动检测服务器 CSS 武器和模组武器

## 一、概述

类似 GMod Q 键的设计理念：服务器安装了什么模组，道具面板就显示什么道具。
CSS 武器和模组武器均自动检测，无需手动编辑 `data.lua`。

支持热重载：控制台输入 `ulx_reloaditems` 即可重新扫描所有道具。

## 二、CSS 武器检测

### 检测逻辑
`ulx.isCSSAvailable()` 探测 4 个关键 CSS 武器类名：
- `weapon_ak47`, `weapon_awp`, `weapon_deagle`, `weapon_m4a1`

若 ≥2 个被 `weapons.GetStored()` 识别，则判定 CSS 内容可用。结果缓存在 `ulx._cssChecked`。

### CSS 武器数据库 (CSS_WEAPON_DB)
| 武器 | 类名 | 类型 | 额外权限 |
|------|------|------|----------|
| 手雷(CS) | `weapon_hegrenade` | 2 | `admin` |
| 闪光弹 | `weapon_flashbang` | 2 | — |
| 烟雾弹 | `weapon_smokegrenade` | 2 | — |
| 沙漠之鹰 | `weapon_deagle` | 3 | — |
| AWP | `weapon_awp` | 3 | `superadmin` |
| G3SG1 | `weapon_g3sg1` | 3 | `admin` |
| SG550 | `weapon_sg550` | 3 | `admin` |
| M249 | `weapon_m249` | 3 | `superadmin` |
| ...（共 26 把武器） | | | |

## 三、模组武器自动扫描

`ulx.scanAddonWeapons()` 遍历 `weapons.GetList()` 搜索结果：
1. 类名以 `weapon_` 开头
2. 不在已知列表 (`KNOWN_CLASSES`) 中
3. 不是物理枪（排除 `weapon_phys*`）

## 四、主要函数

| 函数 | 说明 |
|------|------|
| `ulx.isCSSAvailable()` | 检测服务器是否安装 CSS 内容 |
| `ulx.scanAddonWeapons()` | 扫描未知的模组武器 |
| `ulx.clearCategory(cat)` | 清除道具注册表中指定分类 |
| `ulx.scanAllItems()` | 执行完整扫描（CSS + 模组武器） |
| `ulx.reloadItems(ply)` | 热重载道具列表（服务端触发 Hook） |

## 五、热重载命令

`ulx_reloaditems` — 控制台命令，管理员可用。重置 CSS 缓存后重新扫描，服务端会触发 `ULXItemsReloaded` Hook。

## 六、初始化

- **服务端**：启动时立即执行 `ulx.scanAllItems()`
- **客户端**：`InitPostEntity` Hook 中执行扫描并刷新 XGUI 道具面板
