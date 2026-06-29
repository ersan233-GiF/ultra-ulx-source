# ulx_cl_lib.lua

> **路径**: `lua/ulx/client/ulx_cl_lib.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: ULX 客户端库——自动补全数据接收、盲屏效果、投票 UI

## 一、概述
客户端 ULX 功能集，包含：
1. 服务端推送的自动补全数据接收（地图、模式、投票地图、封禁原因）
2. **盲屏效果**（`ulx blind` 命令对应的白/黑遮罩）
3. 音效路径补全
4. **投票 UI**（屏幕 UI + 数字键绑定）

## 二、关键内容

### 自动补全数据
服务端通过 `ULib.clientRPC` 推送以下数据到客户端：
- `ulx.populateClMaps(maps)` → `ulx.maps`
- `ulx.populateClGamemodes(gamemodes)` → `ulx.gamemodes`
- `ulx.populateClVotemaps(votemaps)` → `ulx.votemaps`
- `ulx.populateKickReasons(reasons)` → `ulx.common_kick_reasons`

### 盲屏效果
- `ulx.blindUser(bool, amt)` — 绘制全屏半透明遮罩（0-255 alpha）
- 通过 net 消息 `ulx_blind` 触发

### 投票 UI
- `ulx_vote` net 消息驱动
- 屏幕左上角显示投票标题和选项（最多 10 个）
- 使用数字键 1-9,0 进行投票
- 超时自动关闭
- 半透明圆角背景面板

### 音效补全
- `ulx.soundComplete(ply, args)` — 在 `sound/` 目录搜索匹配文件用于控制台补全

## 三、与原版 ULX 的差异
- **投票 UI** 是 Ultra-ULX 的新增功能（带有中文界面）
- 盲屏效果是 Ultra-ULX 的新增
- 原版 ULX 没有音效补全

## 四、优化建议
1. **投票 UI 代码质量**：`optionsDraw` 中硬编码了 `ScrH()*0.4` 等位置，且未使用 `surface.SetTextPos` 等标准 VGUI API
2. **盲屏效果**：直接用 `draw.RoundedBox` 绘制，没有提供配置选项（如颜色自定义）
3. **投票数字键**：bind 名称硬编码（`slot1`~`slot10`），若用户自定义了键位绑定会失效

## 五、潜在问题
- `optionsDraw` 中的 `lines` 数组拼接逻辑每帧都在执行 `table.concat`，效率不高
- 投票超时后理论上 `cleanupVote` 会清理，但如果 timer 创建失败可能有 UI 残留
