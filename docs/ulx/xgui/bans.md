# bans.lua

> **路径**: `lua/ulx/xgui/bans.lua`
> **运行端**: 客户端
> **职责**: 封禁列表浏览/筛选/分页、封禁详情窗口、封禁/编辑封禁表单。

## 一、概述
客户端封禁管理面板。先 `xgui.prepareDataType("bans")` 声明数据依赖，再构建 ListView（带搜索、排序、永久/不完整记录三态过滤、分页），并通过 `_xgui getBans` 控制台命令向服务端分页拉取数据。右键菜单可查看/编辑/解封；`xgui.ShowBanWindow` 提供新增/编辑封禁表单（含冻结封禁、SteamID 校验、时长换算）。

## 二、关键内容

### UI 面板 / 控件
- `xbans`：主面板。`banlist`（572×310，单选）四列：名称/封禁者/解封时间/原因；双击→详情窗口；右键菜单（详情/编辑/移除）；列点击触发 `sortbox` 排序。
- `searchbox`：搜索框（占位文本 `bans_search`），失焦时更新 `searchFilter` 并重新拉取。
- `sortbox`：排序下拉，7 种排序模式（日期/名称/SteamID/管理员/原因/解封日期/时长），再次点击同项切换升降序。
- `btnPermaFilter` / `btnIncompleteFilter`：三态过滤按钮（显示/隐藏/仅显示 永久封、无元数据记录）。
- `btnBan` / `btnFreezeBan`：弹出玩家菜单发起封禁（`banUserList(doFreeze)`），有 `ulx banid` 权限时额外提供「按 ID 封禁」。
- 分页：`pgleft`/`pageSelector`/`pgright`，每页 17 条。
- `xbans.ShowBanDetailsWindow(bandata)`：详情窗口（285×295），展示名称/SteamID/封禁/解封/时长/剩余/管理员/原因/修改时间/修改人；剩余时间用 `panel.OnTimer` 每秒刷新，到期自动关闭。
- `xgui.ShowBanWindow(ply, ID, doFreeze, isUpdate, bandata)`：新增/编辑封禁表单。编辑模式回填并按时长整除关系换算年/周/天/时/分；提交时校验 SteamID，在线玩家走 `ulx ban`，离线走 `ulx banid`，编辑走 `_xgui updateBan`；新封禁时间会导致已过期时弹确认框。

### 函数 / Net / 命令
- `xbans.retrieveBans()`：`RunConsoleCommand("_xgui","getBans", pageNumber, searchFilter, sortMode, sortAsc, hidePerma, hideIncomplete)`。
- `xbans.RemoveBan(ID, bandata)`：确认对话框后 `ulx unban`。
- `xgui.ConvertTime(seconds)`：把秒数格式化为 `年/周/天 HH:MM:SS`。
- `xgui.registerRefresh("bans", ...)`：刷新列标题、搜索框、排序选项、按钮、过滤按钮文本。

## 三、与原版 XGUI 的差异
- 文本全部走 `xgui.T` 中文化。
- **`xgui.ShowBanWindow` 内部存在大量硬编码中文字符串**：`"编辑封禁"`、`"封禁玩家"`、`"玩家名称:"`、`"SteamID:"`、`"封禁原因:"`、`"封禁时长:"`、`"取消"`、`"更新"`、`"封禁!"`、`"到期封禁"`、`"XGUI 警告"`、`"警告！您指定的新封禁时间将导致此封禁到期。\n确定要继续吗？"` 等。这些未走 `xgui.T`，语言切换时不会翻译，破坏 i18n 一致性。

## 四、优化建议
- 将 `ShowBanWindow` 中所有硬编码中文替换为 `xgui.T` 键，并补入语言文件，恢复完整 i18n。
- 详情窗口 `OnTimer` 用 `timer.Simple(1, panel.OnTimer)` 递归实现，可改用单一命名 timer 并在窗口关闭时 `timer.Remove`，避免递归与遗漏清理。
- `retrieveBans` 每次筛选/翻页都发一条控制台命令，可考虑加输入防抖（搜索框连续输入时）。

## 五、潜在问题 / 注意事项
- **i18n 缺陷**：`ShowBanWindow` 硬编码中文，切换为英文/俄文等语言时该窗口仍显示中文。
- 编辑封禁时若 `banpanel.interval.Choices` 不足 6 项会走 `SetText` 分支，可能导致时长单位与值不匹配，需结合实际语言文件中的 interval 选项数量验证。
- `doFreeze` 流程在无 `ulx freeze` 权限时静默降级（`doFreeze=false`），无提示，用户可能误以为已冻结。
