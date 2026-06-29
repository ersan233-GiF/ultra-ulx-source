# xgui/server/sv_settings.lua

> **路径**: `lua/ulx/xgui/server/sv_settings.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: XGUI 设置数据服务端——服务器/客户端设置 CVars 读取和修改

## 概述
XGUI 服务器设置面板的数据源。提供服务器和客户端设置的读写接口。**需严格权限校验**——修改操作必须检查管理员权限。
