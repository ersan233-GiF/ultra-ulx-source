# xgui/server/sv_import.lua

> **路径**: `lua/ulx/xgui/server/sv_import.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: XGUI 数据导入——从其他管理插件导入用户和组数据

## 概述
提供从其他管理插件（如 SAM、ServerGuard、Exsto）导入用户组和用户数据的功能。根据源插件格式解析并转换为 ULib 的 UCL 结构。
