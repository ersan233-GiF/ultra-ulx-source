# xgui/settings/client.lua

> **路径**: `lua/ulx/xgui/settings/client.lua`
> **运行端**: 客户端 (CLIENT)
> **职责**: XGUI「客户端设置」标签页——管理员可配置的客户端选项

## 一、概述

在 XGUI 中注册 `client` 设置模块（mtype=`client`）。通过左侧分类列表切换不同的客户端设置子面板，每个子面板具有滑入/滑出动画。

## 二、UI 结构

- `client.catList`：左侧分类列表 (150×302)
- `client.panel`：右侧内容区 (425×322)，子面板通过 `pnlSlide` 动画切入/切出
- `btnSaveClient`：底部保存按钮

## 三、关键函数

| 函数 | 说明 |
|------|------|
| `client.processModules()` | 从 `xgui.modules.submodule` 中筛选 mtype=`client` 的子模块并填充列表 |
| `xgui.openClientModule(name)` | 通过名称打开指定客户端设置子面板 |
| `client.catList.OnRowSelected()` | 列表项选中时播放滑入动画切换面板 |

## 四、子模块加载

子模块通过 `xgui.addSubModule(name, panel, access, "client")` 注册到客户端设置下。
