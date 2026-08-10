--[[
	Ultra ULX — 道具自动发现引擎 (Q Menu 原理)
	扫描 weapons.GetList() / scripted_ents.GetList() 自动注册到 XGUI 道具面板

	Type 规则:
	  1 = 纯给予按钮
	  2 = 实体生成 (数量滑块 + 给予 + 生成)
	  3 = 武器+弹药 (主/副弹药, 仅 SMG/AR2 等双弹药武器)
	  4 = 武器 (简单给予 + 生成, 适用于大多数 SWEP)
	  5 = 纯生成 (数量滑块, 无给予)
	  6 = 装置 (单次生成, 回血仪/充电仪等)
]]
local autoRegistered = false
function ulx.autoDiscoverItems()
	if autoRegistered then return end
	autoRegistered = true

	-- ============================================
	-- 1. 自动发现 SWEP 武器 → type 4
	-- ============================================
	local sweps = weapons.GetList()
	local weaponItems = {}
	for _, swep in ipairs(sweps) do
		if (swep.Spawnable == nil or swep.Spawnable == true)
			and swep.ClassName
			and swep.ClassName:find("^weapon_")
			and not swep.ClassName:find("^weapon_base")
			and not swep.ClassName:find("^weapon_tttbase") then
			local class = swep.ClassName
			local name = swep.PrintName or class
			table.insert(weaponItems, {
				class = class,
				name  = name,
				type  = 4,
				access = "",
				model = swep.WorldModel or "",
			})
		end
	end
	if #weaponItems > 0 then
		ulx.registerItems(weaponItems, "[自动] MOD武器", {mounts = {}})
	end

	-- ============================================
	-- 2. 自动发现 SENT 实体 → type 2
	-- ============================================
	-- scripted_ents.GetList() 返回关联表: key 是 class 名, value 含 .t(ENT表). 须用 pairs 且取 key 作 class.
	local sents = scripted_ents.GetList()
	local sentItems = {}
	for class, sent in pairs(sents) do
		local t = sent.t or sent
		-- 放宽为 truthy 判定(部分插件 Spawnable 非布尔 true); class 判空防 _itemIndex[nil] 报错
		if class and t and t.Spawnable then
			table.insert(sentItems, {
				class = class,
				name  = t.PrintName or class,
				type  = 2,
				access = "",
				model = t.Model or "",
			})
		end
	end
	if #sentItems > 0 then
		ulx.registerItems(sentItems, "[自动] MOD实体", {mounts = {}})
	end

	Msg("[ULX] 道具自动发现: " ..
		#weaponItems .. " SWEPs, " ..
		#sentItems .. " SENTs\n")
end

local function runAutoDiscover()
	local ok, err = pcall(ulx.autoDiscoverItems)
	if not ok then
		Msg("[ULX] 道具自动发现跳过: " .. tostring(err) .. "\n")
	end
end

-- 客户端用于 XGUI 展示；服务端用于权限校验和实际生成/给予白名单。
if CLIENT then
	runAutoDiscover()
elseif SERVER then
	runAutoDiscover()
	hook.Add("InitPostEntity", "ULXAutoDiscoverItems", runAutoDiscover)
end
