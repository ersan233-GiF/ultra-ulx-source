--[[-------------------------------------------------------------------------
	Ultra XGUI 现代布局 — 接入准备（骨架）
	=====================================================================
	现代化布局尚未正式实施（前端模板未就绪），本文件仅建立
	xgui.layout.modern 接入点。模板就绪后在此填充 workbench 布局原语。

	当前状态：原语为占位实现（返回 nil），不改变现有布局行为。
	设计参考：docs/ULTRA_XGUI_DESIGN_BRIEF_20260706.md
	          docs/XGUI_MODERN_RESET_20260706.md
---------------------------------------------------------------------------]]

xgui.layout.modern = xgui.layout.modern or {}

-- 原语占位（模板就绪后各自实现为返回面板/控件）
-- 统一约定：入参 parent 面板，返回创建的根面板（或 nil=未实现）

-- 工作台外壳：应用根窗口 + 表面层级 + 布局骨架
function xgui.layout.modern.makeWorkbenchShell( parent )
	return nil
end

-- 命令导航：命令面板式侧栏 / 顶部导航
function xgui.layout.modern.makeCommandNav( parent )
	return nil
end

-- 内容舞台：主要数据展示区
function xgui.layout.modern.makeStage( parent )
	return nil
end

-- 工具栏：顶部命令栏（搜索/筛选/全局操作）
function xgui.layout.modern.makeToolbar( parent )
	return nil
end

-- 操作栏：底部/侧边操作按钮组
function xgui.layout.modern.makeActionBar( parent )
	return nil
end

Msg( "[XGUI] modern_layout 接入点已就绪（骨架，未启用）\n" )
