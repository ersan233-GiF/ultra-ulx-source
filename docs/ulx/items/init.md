# items/init.lua

> **路径**: `lua/ulx/items/init.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: 道具限制系统核心——物品注册表、分类查询、权限过滤

## 概述
ULX 道具限制系统的核心注册和查询模块。所有武器/道具/车辆的限制都通过此系统管理。

## 关键函数
| 函数 | 说明 |
|------|------|
| `ulx.registerItems(items, category)` | 批量注册物品（标准化字段为短名 c/n/t/a/k） |
| `ulx.getItemsByCategory(filterPly)` | 按分类获取玩家可访问的物品 |
| `ulx.getAllItems()` | 获取全部注册物品 |
| `ulx.getItemAccess(classname)` | 查询物品所需的权限 |

## 注册文件列表
`ulx.ITEM_FILES` = `{}`（已合并）—— 原 8 个独立文件（weapons_hl2, weapons_css, weapons_admin, tools, ammo, props, seats, vehicles）的注册内容现已直接内联在 `init.lua` 中。

物品扫描由 `scanner.lua` 的 `ulx.scanAllItems()` 动态完成。
