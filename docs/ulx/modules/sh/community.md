# community.lua

> **路径**: `lua/ulx/modules/sh/community.lua`
> **运行端**: 共享 (SERVER + CLIENT)
> **职责**: Ultra-ULX 娱乐/社区命令——火箭、爆炸、弹射、玩家颜色、ESP、光环、拖尾、第三人称等

## 一、概述
Ultra-ULX 的**娱乐命令大合集**，包含大量视觉效果和趣味命令：
- launch/rocket/explode — 弹射/火箭/爆炸
- color — 设置玩家颜色
- ESP — 透视效果
- halo — 光环
- trail — 拖尾
- thirdperson — 第三人称视角
- deafen/silence — 静音/消音
- stopsound — 停止所有音效
- cleardecals — 清除弹孔
- url — 打开网页

## 二、命令清单
| 命令 | 默认权限 | 参数 | 说明 |
|------|---------|------|------|
| `ulx launch` | admin | `<players> [力度500]` | 弹射到空中 |
| `ulx rocket` | admin | `<players>` | 火箭发射（着火+飞起） |
| `ulx explode` | superadmin | `<players>` | 引爆目标 |
| `ulx color` | admin | `<players> <r> <g> <b>` | 设置玩家颜色 |
| `ulx esp` | admin | `<players> [开关]` | 透视效果（隔墙可见） |
| `ulx halo` | admin | `<players> [开关]` | 光环效果 |
| `ulx trail` | admin | `<players> [开关]` | 拖尾效果 |
| `ulx thirdperson` | admin | `<players> [开关]` | 第三人称视角 |
| `ulx deafen` | admin | `<players> [音量0-100]` | 降低音量 |
| `ulx silence` | admin | `<players>` | 完全静音 |
| `ulx stopsound` | admin | — | 停止所有音效 |
| `ulx cleardecals` | admin | — | 清除弹孔和涂鸦 |
| `ulx url` | admin | `<players> <URL>` | 在目标浏览器打开 URL |

## 三、与原版 ULX 的差异
- **全部新增** — 原版 ULX 没有这些娱乐命令
- launch/rocket/explode 在社区改版（如 Exsto、Custom ULX）中常见
- ESP/halo/trail 是 Ultra-ULX 独有

## 四、优化建议
1. **explode 安全**：使用 `env_explosion` + `ply:Kill()` — 确认爆炸不会伤害其他玩家或被滥用
2. **url** 极其危险 — 可以让任何管理员在任何玩家浏览器打开任意 URL，可能用于钓鱼
3. **deafen/silence** 使用 `SetDSP` 效果，但在切换地图后可能不恢复
4. **ESP**：透视效果可能被用于作弊

## 五、潜在问题
- **url 命令安全风险极高** — 建议仅 superadmin 可用或直接移除
- color 颜色恢复 hook 监听 `PlayerHurt` 可能不必要且影响性能
- rocket 的 `timer.Simple` 闭包中 `ply:IsValid()` 未检测，若玩家在 0.1 秒内断开可能报错
