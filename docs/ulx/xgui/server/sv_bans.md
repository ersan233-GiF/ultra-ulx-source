# xgui/server/sv_bans.lua

> **路径**: `lua/ulx/xgui/server/sv_bans.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: XGUI 封禁数据服务端——封禁列表查询、解封处理、数据分块传输

## 概述
XGUI 封禁面板的服务端数据源。向客户端提供封禁列表数据、处理客户端发起的解封请求。使用 XGUI 数据分块机制传输大量封禁记录。
