# xgui/framework/init.lua

> **路径**: `lua/ulx/xgui/framework/init.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: XGUI 框架初始化——设置加载、基础窗口构建、模块加载、信息栏

## 概述
XGUI 框架的初始化入口。负责加载客户端设置、构建主窗口框架（含信息栏和时钟）、加载所有模块文件。

## 关键函数
- `xgui.loadSettings()` — 从 `data/ultra_ulx/xgui_settings.txt` 加载
- `xgui.buildBaseWindow()` — 创建锚点面板 + 信息栏 + 时钟
- `xgui.loadAllModules()` — 顺序加载所有 XGUI 子模块
