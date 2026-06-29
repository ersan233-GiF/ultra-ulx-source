# xgui/framework/layout.lua

> **路径**: `lua/ulx/xgui/framework/layout.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: XGUI 布局工具——标准面板布局工厂函数

## 概述
提供 XGUI 模块的标准布局模板，统一各标签页的视觉结构。

## 布局类型
| 布局 | 说明 |
|------|------|
| `moduleStandard` | 左窄右宽（150+435）——命令/组面板 |
| `moduleSplit3` | 左中右三栏（150+270+160）——封禁面板 |
| `moduleFullWidth` | 全宽内容+底部栏 |
| `moduleDual` | 左右等宽双栏（240+345） |
