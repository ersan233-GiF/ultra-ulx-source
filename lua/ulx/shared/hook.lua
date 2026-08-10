-- ULib Hook System - 5-level priority hook library
if hook.GetULibTable then return end

local gmod = gmod
local pairs = pairs
local isfunction = isfunction
local isstring = isstring
local isnumber = isnumber
local math = math
local IsValid = IsValid

-- Preserve GMod's original hook functions for entity hooks and base game
local oldHookCall = hook.Call
local oldHookAdd = hook.Add
local oldHookRemove = hook.Remove

-- 优先级常量（全局，兼容旧代码）
HOOK_MONITOR_HIGH = -2
HOOK_HIGH = -1
HOOK_NORMAL = 0
HOOK_LOW = 1
HOOK_MONITOR_LOW = 2

local Hooks = {}
local BackwardsHooks = {}

-- Mount functions onto the global hook table (replaces module("hook"))
local hook_mt = hook
hook_mt.GetTable      = function() return BackwardsHooks end
hook_mt.GetULibTable  = function() return Hooks end
hook_mt.Add           = function(event_name, name, func, priority)
	-- 非字符串名称（实体/表）交给原始 hook.Add 处理，避免丢失 self 上下文
	if not isstring(name) then
		return oldHookAdd and oldHookAdd(event_name, name, func)
	end
	-- 支持匿名函数：如果 name 是函数而没传 func，交换参数
	if not func and isfunction(name) then
		func = name
		name = tostring(func)
	end
	priority = priority or 0
	if not isfunction(func) then return end
	if not isstring(event_name) then return end
	if not isstring(name) then name = tostring(name) end
	if not isnumber(priority) then return end

	priority = math.floor(priority)
	if priority < -2 then priority = -2 end
	if priority > 2 then priority = 2 end

	hook_mt.Remove(event_name, name)

	if Hooks[event_name] == nil then
		Hooks[event_name] = {[-2]={}, [-1]={}, [0]={}, [1]={}, [2]={}}
		BackwardsHooks[event_name] = {}
	end

	Hooks[event_name][priority][name] = {fn=func, isstring=true}
	BackwardsHooks[event_name][name] = func
end
hook_mt.Remove        = function(event_name, name)
	if not isstring(event_name) then return end
	-- 非字符串名称（实体/表）交给原始 hook.Remove 处理
	if not isstring(name) then
		return oldHookRemove and oldHookRemove(event_name, name)
	end
	if not Hooks[event_name] then return end

	for i=-2, 2 do
		Hooks[event_name][i][name] = nil
	end
	BackwardsHooks[event_name][name] = nil
end

hook_mt.Run           = function(name, ...)
	return hook_mt.Call(name, gmod and gmod.GetGamemode() or GAMEMODE or nil, ...)
end
hook_mt.Call          = function(name, gm, ...)
	-- 仅运行字符串键的 ULib 优先级钩子，实体钩子（gmod_hands 等）交由原始 hook.Call 处理
	local HookTable = Hooks[name]
	if HookTable ~= nil then
		for i=-2, 2 do
			for k, v in pairs(HookTable[i]) do
				if v.isstring then
					local ok, a, b, c, d, e, f = pcall(v.fn, ...)
					if not ok then
						-- 钩子函数报错：移除该钩子并输出警告，防止反复崩溃
						hook_mt.Remove(name, k)
						MsgC(Color(255,100,100), "[Ultra ULX] 钩子 [" .. tostring(name) .. "/" .. tostring(k) .. "] 已崩溃并自动移除: " .. tostring(a) .. "\n")
					elseif a ~= nil and i > -2 and i < 2 then
						return a, b, c, d, e, f
					end
				end
			end
		end
	end

	-- 回退到原始 hook.Call 处理 GMod 基础钩子（实体钩子/游戏模式函数/旧注册钩子）
	if oldHookCall then
		return oldHookCall(name, gm, ...)
	end
end
-- 注意：不导入历史钩子到 ULib 表，避免历史钩子在 ULib 表与原生表中重复执行（双重执行 bug）
-- 历史钩子（本插件之前注册的）仍由原生 hook 系统通过 oldHookCall 执行一次
