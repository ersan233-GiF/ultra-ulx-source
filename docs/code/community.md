# ulx/modules/sh/community.lua - 社区娱乐命令

> **路径**: `lua/ulx/modules/sh/community.lua`
> **类型**: SHARED
> **分类**: 娱乐/工具/聊天/移动/管理
> **网络消息**: 15 个自定义 net 消息

## 功能概述

社区扩展命令集合，包含 20+ 个管理/娱乐命令，是 Ultra ULX 中最大的功能模块之一。

## 命令列表

### 娱乐 (CAT)
| 命令 | 权限 | 说明 |
|------|------|------|
| `ulx launch` | admin | 将目标弹射到空中 |
| `ulx rocket` | admin | 将目标火箭发射升空(带火焰特效) |
| `ulx explode` | admin | 引爆目标 |
| `ulx ignite` | admin | 点燃目标 (!!unignite 熄灭) |
| `ulx unigniteall` | admin | 熄灭所有火焰 |
| `ulx playsound` | admin | 播放音效 |
| `ulx stopsound` | admin | 停止所有音效 |
| `ulx trail` | admin | 给目标添加拖尾特效 |
| `ulx halo` | admin | 给目标添加光环 |
| `ulx esp` | admin | 透视目标 |
| `ulx color` | admin | 改变目标颜色 |
| `ulx thirdperson` | admin | 切换目标第三人称 |
| `ulx toggleview` | admin | 切换目标视角锁定 |

### 工具 (CAT_T)
| 命令 | 权限 | 说明 |
|------|------|------|
| `ulx url` | superadmin | 在目标客户端打开网页 (已添加白名单) |
| `ulx aliases` | admin | 查看目标 SteamID 和 IP |
| `ulx removeragdolls` | admin | 清除所有布娃娃 |
| `ulx cleardecals` | admin | 清除弹孔/血迹 |

### 聊天 (CAT_C)
| 命令 | 权限 | 说明 |
|------|------|------|
| `ulx deafen` | admin | 屏蔽目标聊天/语音 (!!undeafen 解除) |
| `ulx silence` | admin | 静默目标 |

### 移动 (CAT_M)
| 命令 | 权限 | 说明 |
|------|------|------|
| `ulx freeze` | admin | 冻结目标 |
| `ulx unfreeze` | admin | 解冻目标 |

### 管理 (CAT_A)
| 命令 | 权限 | 说明 |
|------|------|------|
| `ulx tspeed` | admin | 设置时间倍速 |
| `ulx rsay` | admin | 发送管理员公告 |

## 网络消息定义

服务端初始化时注册 15 个 `util.AddNetworkString`:
- `ulx_community_esp` — ESP 透视效果
- `ulx_community_halo` — 光环效果
- `ulx_community_trail` — 拖尾效果
- `ulx_community_thirdperson` — 第三人称切换
- `ulx_community_toggleview` — 视角锁定
- `ulx_community_color` — 颜色修改
- `ulx_community_stopsound` — 停止音效
- `ulx_community_url` — 打开网页
- `ulx_community_deafen` — 屏蔽
- `ulx_community_silence` — 静默
- `ulx_community_rocket` — 火箭特效
- `ulx_community_explode` — 爆炸特效
- `ulx_community_cleardecals` — 清除弹孔
- `ulx_coord_display` — 坐标显示
- `ulx_coord_data` — 坐标数据

## 已修复的问题

### #1: ulx url 无限制 — 钓鱼风险 (严重)
- **问题**: 任意 URL 可在目标浏览器打开，可能用于钓鱼攻击
- **修复**: 添加 URL 域名白名单
  - 仅允许 Steam、GitHub、YouTube、Wikipedia 等信任域名
  - 不在白名单中的 URL 拒绝执行并提示管理员
  - 操作日志记录实际 URL

```lua
local URL_WHITELIST = {
    "^https?://[%w%.%-]*steampowered%.com/",
    "^https?://[%w%.%-]*steamcommunity%.com/",
    "^https?://[%w%.%-]*github%.com/",
    "^https?://[%w%.%-]*google%.com/",
    "^https?://[%w%.%-]*youtube%.com/",
    "^https?://[%w%.%-]*bilibili%.com/",
    "^https?://[%w%.%-]*wikipedia%.org/",
    "^https?://[%w%.%-]*facepunch%.com/",
    "^https?://[%w%.%-]*gmod%.com/",
}
```

## 潜在问题

1. **特效持久性**: trail/halo/esp 效果在玩家重连后消失，需服务端重新发送
2. **性能**: ignite 的 `ents.FindByClass('entityflame')` 在大地图上可能遍历大量实体
3. **deafen 实现**: 使用 `SetNWBool`，依赖客户端配合（无服务端强制能力）
