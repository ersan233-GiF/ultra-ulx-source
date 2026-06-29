# xgui/settings/server.lua

> **路径**: `lua/ulx/xgui/settings/server.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: XGUI「服务器设置」标签页——常用服务器 CVar 的 GUI 管理

## 一、概述

在 XGUI 中注册 `server` 设置模块（mtype=`server`）。提供常用服务器 CVar 的可视化控件。

## 二、控件列表

| 控件 | 对应 CVar | 类型 |
|------|-----------|------|
| 全局语音模式 | `rep_sv_alltalk` | 下拉框 (本地/队伍/附近/全局) |
| 服务器语言 | `ulx_language` | 下拉框 (简体中文/English/Русский/文言文) |
| 语音聊天 | `sv_voiceenable` / `rep_sv_voiceenable` | 复选框 |
| AI 禁用 | `ai_disabled` / `rep_ai_disabled` | 复选框 |
| AI 忽略玩家 | `ai_ignoreplayers` / `rep_ai_ignoreplayers` | 复选框 |
| 保留尸体 | `ai_serverragdolls` / `rep_ai_serverragdolls` | 复选框 |
| 粘附地面 | `sv_sticktoground` / `rep_sv_sticktoground` | 复选框 |
| 玩家拾取 | `sv_playerpickupallowed` / `rep_sv_playerpickupallowed` | 复选框 |
| 跌落伤害 | `mp_falldamage` / `rep_mp_falldamage` | 复选框 |
| HEV 防护服 | `gmod_suit` / `rep_gmod_suit` | 复选框 |
| 重力 | `sv_gravity` | 滑块 (-1000~1000) |
| 摩擦力 | `sv_friction` | 滑块 (0~16) |
| 物理时间倍率 | `phys_timescale` | 滑块 (0~4, 两位小数) |
| 部署速度 | `sv_defaultdeployspeed` | 滑块 (0.1~10) |
| 穿墙速度 | `sv_noclipspeed` | 滑块 (1~10) |
| 最大弹药 | `gmod_maxammo` | 滑块 (0~9999) |
| 物理迭代 | `gmod_physiterations` | 滑块 (0~10) |
| 超时时间 | `sv_timeout` | 滑块 (60~300) |

## 三、关键函数

- `server.processModules()` — 筛选 mtype=`server` 的子模块填充右侧列表
- 子模块通过 `xgui.addSubModule(name, panel, access, "server")` 注册
