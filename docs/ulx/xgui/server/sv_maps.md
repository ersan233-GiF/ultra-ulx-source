# xgui/server/sv_maps.lua

> **路径**: `lua/ulx/xgui/server/sv_maps.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: XGUI 地图数据服务端——地图列表、BSP 扫描、换图请求处理

## 概述
XGUI 地图面板的服务端数据源。扫描 `maps/` 目录获取可用地图列表，处理客户端发起的换图请求。
