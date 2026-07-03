AddCSLuaFile()
-- 加载实际斜坡补偿逻辑 (嵌套目录不会被 GMod autorun 自动扫描)
if SERVER then
	include("rngfix/lua/rngfix/sh_rngfix.lua")
	AddCSLuaFile("rngfix/lua/rngfix/sh_rngfix.lua")
end
local function rngfix_Apply()
	-- cvar → 检测到 NaN/inf 时回落的合理默认值 (phys_pushscale 默认为 1, 其余 0 让引擎回落最小值)
	local fixCvars = {
		sv_massreport    = "0",
		sv_minrate       = "0",
		sv_minupdaterate = "0",
		sv_mincmdrate    = "0",
		phys_pushscale   = "1",
	}
	for cv, default in pairs(fixCvars) do
		local val = GetConVarString(cv)
		-- tonumber("nan")/tonumber("inf") 在 GMod 返回 nil, 故需数值化后判 not n 或 n~=n(真正 NaN)
		local n = tonumber(val)
		if val and (val:lower():find("nan") or val:lower():find("inf") or not n or n ~= n) then
			RunConsoleCommand(cv, default)
		end
	end
end
hook.Add("InitPostEntity", "RngFixApply", rngfix_Apply)
hook.Add("OnGamemodeLoaded", "RngFixApply", rngfix_Apply)
