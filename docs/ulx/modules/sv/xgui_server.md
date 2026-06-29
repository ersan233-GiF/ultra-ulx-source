# xgui_server.lua

> **路径**: `lua/ulx/modules/sv/xgui_server.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: XGUI 服务端入口——加载所有 XGUI 模块、注册命令和数据类型

## 一、概述
XGUI 管理面板的服务端加载器。负责加载所有 XGUI 子模块（面板定义和服务端逻辑）、注册 `!xgui`/`!menu` 聊天命令、管理数据类型注册。

## 二、关键内容

### 加载的文件
- `framework/init.lua` + `framework/layout.lua` — XGUI 框架
- 主模块：`bans`, `commands`, `groups`, `items`, `maps`, `settings`, `xgui_core`
- 设置模块：`settings/client.lua`, `settings/server.lua`
- 游戏模式：`gamemodes/sandbox.lua`
- 服务端模块：`sv_bans`, `sv_groups`, `sv_items`, `sv_maps`, `sv_sandbox`, `sv_settings`

### 聊天命令
- `!xgui` / `!menu` — 打开/关闭 XGUI 管理面板

### 命令系统
| 函数 | 说明 |
|------|------|
| `xgui.addCmd(name, func)` | 注册 XGUI 子命令 |
| `xgui.cmd(ply, cmd, args)` | 路由 `_xgui` 控制台命令 |
| `xgui.addDataType(name, func, access, maxChunk, priority)` | 注册数据类型 |
| `xgui.addSVModule(name, initFunc, postinitFunc)` | 注册服务端模块 |
| `xgui.getdata(ply, args)` | 发送数据表给客户端 |

## 三、与原版 ULX 的差异
- 基本沿用原版
- 加载的文件列表一致

## 四、优化建议
- `xgui.addDataType` 的去重逻辑每次都遍历全部类型并排序，应延迟排序
- `Msg` 输出的大量 `////` 装饰只对服务器控制台可见，可考虑条件化

## 五、潜在问题
- `sv_ai_bot.lua` 和 `sv_import.lua` 存在于目录但不在加载列表中——可能被其他方式加载（如 `sv_ai_bot` 由 `xgui_server.lua` 的注释外逻辑加载，或遗漏）
