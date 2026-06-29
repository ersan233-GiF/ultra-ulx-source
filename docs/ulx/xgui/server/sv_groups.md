# xgui/server/sv_groups.lua

> **路径**: `lua/ulx/xgui/server/sv_groups.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: XGUI 用户组数据服务端——组/用户/权限/团队数据查询和修改

## 概述
XGUI 用户组面板的服务端数据源。处理组管理命令（创建、删除、重命名、权限分配），向客户端同步用户组和用户数据。**权限校验严格**——所有修改操作都检查是否为 superadmin。
