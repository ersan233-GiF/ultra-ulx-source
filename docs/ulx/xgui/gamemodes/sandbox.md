# xgui/gamemodes/sandbox.lua

> **路径**: `lua/ulx/xgui/gamemodes/sandbox.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: XGUI「沙盒限制」标签页——Sandbox 各项限制的图形化管理面板

## 一、概述

在 XGUI 中注册 `sandbox` 模块（mtype=`server`），使管理员可通过 GUI 管理 GMod Sandbox 的各项限制设置。

权限要求：`xgui_sandbox`（默认 `superadmin`）。

## 二、UI 控件

左侧边栏 (160×322 滚动面板)：

| 控件 | 对应 CVar |
|------|-----------|
| 武器生成 | `sbox_weapons` / `rep_sbox_weapons` |
| 无敌模式 | `sbox_godmode` / `rep_sbox_godmode` |
| PVP | `sbox_playershurtplayers` / `rep_sbox_playershurtplayers` |
| 穿墙模式 | `sbox_noclip` / `rep_sbox_noclip` |
| 骨骼操控 NPC | `sbox_bonemanip_npc` / `rep_sbox_bonemanip_npc` |
| 骨骼操控 玩家 | `sbox_bonemanip_player` / `rep_sbox_bonemanip_player` |
| 骨骼操控 全部 | `sbox_bonemanip_misc` / `rep_sbox_bonemanip_misc` |
| 物理枪限制 | `physgun_limited` / `rep_physgun_limited` |
| 最大距离 | `physgun_maxrange` (滑块 128-8192) |
| 传送距离 | `physgun_teleportDistance` (滑块 0-10000) |
| 最大速度 | `physgun_maxSpeed` (滑块 0-10000) |
| 最大角速度 | `physgun_maxAngular` (滑块 0-10000) |
| 到达时间 | `physgun_timeToArrive` (滑块 0-2) |
| 布娃娃到达时间 | `physgun_timeToArriveRagdoll` (滑块 0-2) |
| 持久化 | `sbox_persist` / `rep_sbox_persist` |

右侧 (410×322) 显示各玩家组的沙盒限制（每个组的各项限制滑块）。

## 三、关键函数

- `sbox_settings.processLimits()` — 解析 `xgui.data.sboxlimits` 并创建每组的限制滑块
- `sbox_settings.sendLimits()` — 保存所有组的沙盒限制更改
