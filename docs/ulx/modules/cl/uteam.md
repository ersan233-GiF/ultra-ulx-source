# uteam.lua (client)

> **路径**: `lua/ulx/modules/cl/uteam.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: UTeam 客户端数据接收——团队列表同步

## 一、概述
接收服务端推送的 UTeam 团队数据并设置到客户端。调用 `team.SetUp()` 注册团队。

## 二、关键内容
- `ulx.populateClTeams(teams)` — 接收团队数据表并逐个 `team.SetUp`
- 团队数据包含 `index`、`name`、`color`

## 三、与原版 ULX 的差异
- 完全沿用原版

## 四、优化建议
- 无特别优化需求
