--[[-------------------------------------------------------------------------
	Ultra XGUI 主题内核 — 接入准备（骨架）
	=====================================================================
	⚠️ 项目决策（2026-08-11）：UI 保持原版（旧式布局），现代版暂不启用
	（现代版 UI bug 太多，待前端模板与稳定性达标后再评估）。
	本文件仅建立 xgui.theme 接入点，**不得改变现有视觉行为**。
	模板就绪且获准启用后，再在此填充：token 定义、皮肤注册、角色绘制
	（toolbar / nav / stage / card / header / list / input / modal / focus）。

	当前状态：只定义占位结构与安全回退，不改变任何现有视觉行为。
	设计参考：docs/ULTRA_XGUI_DESIGN_BRIEF_20260706.md
	          docs/ULTRA_XGUI_RESET_PLAN_20260706.md
---------------------------------------------------------------------------]]

xgui.theme = xgui.theme or {}

-- 设计 token 占位（模板就绪后替换为实际 Color() 值）
-- 当前全部为 nil，xgui.theme.get() 会回退到 fallback 参数，保持现状
xgui.theme.tokens = {
	canvas         = nil, -- 根背景   → Color( 7, 8, 10 )
	surface1       = nil, -- 主面板   → Color( 13, 14, 16 )
	surface2       = nil, -- 活动行   → Color( 18, 19, 22 )
	surface3       = nil, -- 焦点控件 → Color( 25, 27, 31 )
	hairline       = nil, -- 默认1px  → Color( 38, 42, 49 )
	hairlineStrong = nil, -- 焦点边   → Color( 70, 78, 92 )
	ink            = nil, -- 主文本   → Color( 244, 246, 248 )
	muted          = nil, -- 次级文本 → Color( 148, 156, 170 )
	faint          = nil, -- 禁用/元  → Color( 96, 104, 118 )
	accent         = nil, -- 主操作色 → Color( 94, 106, 210 )
	success        = nil, -- 成功     → Color( 62, 180, 120 )
	warning        = nil, -- 警告     → Color( 230, 170, 72 )
	danger         = nil, -- 危险     → Color( 220, 76, 76 )
}

-- 接入点：模板就绪后实现皮肤注册 / 角色绘制
-- name    : 角色名（如 "toolbar"、"nav"、"card"、"header"）
-- painter : function( panel, w, h ) 绘制回调
function xgui.theme.register( name, painter )
	-- 占位：未来实现。当前仅记录，避免意外调用报错。
	xgui.theme._registry = xgui.theme._registry or {}
	xgui.theme._registry[ name ] = painter
end

-- 接入点：token 解析（未启用时回退 fallback，保持现有视觉）
function xgui.theme.get( token, fallback )
	local v = xgui.theme.tokens and xgui.theme.tokens[ token ]
	if v ~= nil then
		return v
	end
	return fallback
end

-- 接入点：查询已注册的角色绘制
function xgui.theme.getPainter( name )
	local reg = xgui.theme._registry
	if reg and reg[ name ] then
		return reg[ name ]
	end
	return nil
end

Msg( "[XGUI] theme 接入点已就绪（骨架，未启用）\n" )
