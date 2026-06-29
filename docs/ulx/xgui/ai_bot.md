# ai_bot.lua

> **路径**: `lua/ulx/xgui/ai_bot.lua`
> **运行端**: 客户端
> **职责**: 定义 XGUI「AI Bot 管理」标签页（BOT 生成/移除/行为控制 + AI 聊天占位）。

## 一、概述
这是 Ultra-ULX 相对原版 XGUI 新增的客户端模块。它采用与设置模块一致的"属性表（标签页）"布局，左下注册到 `xgui.addModule("ai_bot", ...)`，访问权限 `xgui_managebots`。包含两个子标签：Tab1「BOT 管理」提供 BOT 列表与一组控制按钮；Tab2「AI 聊天」目前仅为占位标签。

## 二、关键内容

### UI 面板 / 控件
- `ai_bot.tabs`：`xlib.makepropertysheet`（600×368），重写 `SetActiveTab` 加入淡入淡出动画，重写 `PerformLayout` 调整 `tabScroller` 位置（10,0 / 宽580）。
- **Tab1 `bot_mgmt`**：
  - `botList`：左侧多选 ListView（175×330），列为「玩家名称」，`refreshBotList()` 遍历 `player.GetAll()` 中 `IsBot()` 者并按 UserID 保持选中。
  - `ctrlPanel`（400×355）右侧控制区：
    - 生成 BOT：`spawnSlider`(1~32) + `spawnBtn` → `RunConsoleCommand("ulx","bot",n)`，1 秒后刷新列表。
    - 移除：`kickSelBtn`（逐个 `_xgui_bot_kick <userid>`）、`kickAllBtn`（`ulx kickbots`）。
    - 行为：`freezeBtn`/`unfreezeBtn`（`_xgui_bot_freeze`/`_xgui_bot_unfreeze`）、`stripWeaponBtn`（`_xgui_bot_strip`）。
    - 血量：`hpSlider`(1~10000) + `hpBtn`（`_xgui_bot_hp <userid> <hp>`）。
  - `refreshBtn`：手动刷新列表。
  - `timer.Create("ULXAIBotListRefresh", 2, 0, ...)`：面板可见时每 2 秒刷新 BOT 列表。
- **Tab2 `ai_chat`**：仅一个居中占位标签 `ai_chat_placeholder`。
- `rebuildTabs()`：在 `onProcessModules` 时清空并重建两个子标签页（确保语言切换标题刷新）。

### 函数 / Hook
- `bot_mgmt.getSelectedBots()`：从 `botList` 选中行提取有效 BOT 玩家实体。
- `bot_mgmt.refreshBotList()`：重建列表并保留上次选中。
- `xgui.hookEvent("onProcessModules", ...)`：`aiBotRebuildTabs`（重建标签）、`aiBotRefreshList`（刷新列表）。
- `xgui.registerRefresh("ai_bot", ...)`：刷新子标签标题、列标题、所有 label/button 文本。

### 模块注册
- `xgui.addModule("ai_bot", ai_bot, "icon16/computer.png", "xgui_managebots")`。

## 三、与原版 XGUI 的差异
- 全新模块，原版 XGUI 无 AI Bot 管理。BOT 操作复用 ULX 的 `ulx bot`/`ulx kickbots` 命令，并新增 `_xgui_bot_*` 控制台命令（由 `server/sv_ai_bot.lua` 处理）。
- AI 聊天标签为预留占位，尚未实现。

## 四、优化建议
- 2 秒定时器在面板不可见时已跳过刷新（`ai_bot:IsVisible()`），可进一步改为仅在模块被打开时启动定时器、关闭时移除，避免闲置判断开销。
- 生成/移除 BOT 后用 `timer.Simple(1, ...)` 刷新列表，1 秒为经验值；可改为监听 `PlayerInitialSpawn`/玩家离开事件驱动刷新，更及时且无延迟。

## 五、潜在问题 / 注意事项
- 客户端直接拼装 `_xgui_bot_* <userid>` 命令，安全性完全依赖服务端 `sv_ai_bot.lua` 的权限校验（已校验 `xgui_managebots` 且仅作用于 `IsBot()` 实体，安全）。
- AI 聊天标签为空壳，若长期不实现建议在文档/UI 上标注「开发中」。
