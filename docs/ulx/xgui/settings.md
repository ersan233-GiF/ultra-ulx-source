# xgui/settings.lua

> **路径**: `lua/ulx/xgui/settings.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: XGUI 设置标签页容器——管理所有 XGUI 设置子模块的标签页

## 概述
XGUI 的设置管理标签页容器。使用 `DPropertySheet` 承载所有设置子模块（沙盒、服务器、客户端、XGUI 设置等），提供标签页切换动画。

## 子模块
- sandbox.lua — 沙盒限制
- server.lua — 服务器设置
- client.lua — 客户端设置
- XGUI 自身设置（skin、动画等）
