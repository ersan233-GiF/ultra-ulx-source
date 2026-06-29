# xgui/server/sv_ai_bot.lua

> **路径**: `lua/ulx/xgui/server/sv_ai_bot.lua`
> **运行端**: 服务端 (SERVER)
> **职责**: AI BOT 管理面板的服务端——处理 XGUI 客户端发送的 BOT 操作命令

## 一、概述

配合 `xgui/ai_bot.lua`（客户端 UI），本文件提供以下服务端 concommand：

| ConCommand | 功能 |
|------------|------|
| `_xgui_bot_freeze` | 冻结 BOT |
| `_xgui_bot_unfreeze` | 解冻 BOT |
| `_xgui_bot_strip` | 缴械 BOT |
| `_xgui_bot_hp` | 设置 BOT 血量 |
| `_xgui_bot_kick` | 踢出指定 BOT |

所有命令均需 `xgui_managebots` 权限（默认 `superadmin`），且通过 `fancyLogAdmin` 记录日志。

## 二、权限注册

```
xgui_managebots — 默认 superadmin — 允许使用 XGUI AI BOT 管理面板
```

## 三、辅助函数

`getBotByUserID(userid)` — 通过 UserID 在 `player.GetAll()` 中查找 BOT 实体
