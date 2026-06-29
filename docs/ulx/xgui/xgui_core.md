# xgui_core.lua

> **路径**: `lua/ulx/xgui/xgui_core.lua`
> **运行端**: 共享（客户端为主，含空的客户端 net 接收与空的服务端块）
> **职责**: XGUI 的翻译辅助、面板刷新回调与语言切换钩子的核心入口。

## 一、概述
本文件是 XGUI 模块体系中最先被 `framework/init.lua` 加载的核心文件。它不创建任何 UI 面板，而是提供一组全局工具函数：把 XGUI 的多语言键交给 `ULib.ulx_lang.T` 翻译、维护"面板刷新回调注册表"、并在 `ULXLanguageChanged` 钩子触发时刷新信息栏文本、标签页标题并调用所有已注册的刷新回调。文件末尾还包含一个空的客户端 `net.Receive("UltraULX_CheckImport", ...)` 与一个空的 `if SERVER then end` 块（疑似占位/遗留代码）。

## 二、关键内容

### 函数 / 工具
| 函数 | 作用 |
| --- | --- |
| `xgui.T(key, ...)` | 转发到 `ULib.ulx_lang.T`，XGUI 全局翻译入口。 |
| `xgui.translateGroup(name)` | 翻译用户组名（`group_<name>`，空名返回 `group_none`）。 |
| `xgui.translateCategory(catname)` | 翻译命令分类（`cat_<name>`），未命中则返回原名。 |
| `xgui.translateCommand(fullCmd)` | 去掉 `ulx `/`xgui ` 前缀后翻译命令名（`cmd_<name>`）。 |
| `xgui.translateHelp(fullCmd)` | 翻译命令帮助（`help_<name>`），未命中返回 nil。 |
| `xgui.registerRefresh(name, callback)` | 注册面板刷新回调到 `xgui._refreshCallbacks`。 |
| `xgui.unregisterRefresh(name)` | 注销刷新回调。 |
| `xgui.refreshAllPanels()` | pcall 逐个调用所有刷新回调，失败时 `ErrorNoHalt`。 |
| `xgui.safeSetText(element, text)` | 安全设置控件文本（校验 IsValid）。 |
| `xgui.safeSetLabel(label, text)` | 安全设置标签文本并 `SizeToContents`。 |
| `xgui.refreshLabels(labelsTable)` | 批量刷新 `{panel, key}` 表中的标签文本。 |

### Hook / 事件
- `ULXLanguageChanged` → `"XGUI_CoreRefresh"`：语言切换时，分三段 pcall 更新信息栏版本字符串、各模块 `displayName`（`tab_<name>`）、标签页标题文本并 `InvalidateLayout`，最后调用 `xgui.refreshAllPanels()`。信息栏格式串 `xgui_infobar` 会填入 `ulx.VERSION_STR`（回退 `"v2.69.1"`）、ULX、ULib 版本。

### Net 消息
- 客户端 `net.Receive("UltraULX_CheckImport", function() end)`：空实现，疑似为导入检测流程预留。

## 三、与原版 XGUI 的差异
- 翻译统一走 `ULib.ulx_lang`（Ultra-ULX 的多语言系统），而非原版 XGUI 内置的 `xgui.translate`/英文表。
- 新增 `UltraULX_CheckImport` net 消息占位，配合 Ultra-ULX 的旧数据导入流程。
- 版本回退字符串写死 `v2.69.1`。

## 四、优化建议
- `refreshAllPanels` 与语言切换钩子已用 pcall 包裹，可保留；建议对单次语言切换做去抖（debounce），避免短时间内多次触发导致大量 `SizeToContents`。
- `net.Receive("UltraULX_CheckImport")` 为空，若不再使用应删除，避免无效监听。

## 五、潜在问题 / 注意事项
- 末尾 `if SERVER then end` 空块与空 net 接收是死代码，建议清理或补全实现。
- 版本号回退值 `v2.69.1` 硬编码，升级 ULX 后若 `ulx.VERSION_STR` 缺失会显示错误版本。
