ULib.ulx_lang = ULib.ulx_lang or {}
local L = ULib.ulx_lang
L.available = { "zh-cn", "en", "ru", "lzh" }
L.names = {
	["zh-cn"] = "简体中文",
	["en"]    = "English",
	["lzh"]   = "文言文",
	["ru"]    = "Русский",
}
L.data = L.data or {}
L.current = L.current or "zh-cn"
-- zh-cn 回退表: 当当前语言的键缺失时, 自动用中文渲染
L.fallbackData = L.fallbackData or {}
L.fallbackLang = "zh-cn"
function L.T( key, ... )
	if key == nil then return "" end
	local str = L.data[key]
	if str == nil and L.fallbackData then
		str = L.fallbackData[key] -- 回退到 zh-cn
	end
	if str == nil then str = key end -- 终极回退: 显示键名本身
	if ... then
		-- Convert ULX format specifiers (#i, #s, #A, #T) to Lua format (%g, %s)
		-- so string.format can process them for per-player client-side rendering
		local lua_str = str
			:gsub( "#([%.%d]*)f", "%%%1f" ) -- #.1f, #.2f → %.1f, %.2f (precision float)
			:gsub( "#[%.%d]*i", "%%g" )   -- #i, #.2i → %g (decimal-safe)
			:gsub( "#[%.%d]*d", "%%g" )   -- #d → %g
			:gsub( "#s", "%%s" )          -- #s → %s
			:gsub( "#[%.%d]*g", "%%g" )   -- #g → %g
			:gsub( "#A", "%%s" )          -- #A → %s (no player obj on client)
			:gsub( "#T", "%%s" )          -- #T → %s
			:gsub( "#P", "%%s" )          -- #P → %s
		-- Build args with generic names for player refs (client can't resolve players)
		local n = select( "#", ... )
		local clean_args = { ... }
		-- Replace nil args (from #A/#T that weren't passed to keyedBroadcast) with generic terms
		for i = 1, n do
			if clean_args[i] == nil then
				clean_args[i] = ""  -- empty string for missing player refs
			end
		end
		local ok, result = pcall( string.format, lua_str, unpack( clean_args, 1, n ) )
		if ok then str = result end
	end
	return str
end
-- 客户端初始化时加载 zh-cn 作为回退表
if CLIENT and L.current ~= "zh-cn" then
	L.fallbackData = L.fallbackData or {}
	local origData = L.data
	L.data = {}
	pcall(include, "ulx/language/zh-cn.lua")
	L.fallbackData = L.data
	L.data = origData
end
function L.load( lang )
	if not L.names[lang] then
		ErrorNoHalt("[ULX] Attempted to load unknown language: " .. tostring(lang) .. "\n")
		return
	end
	local newData = {}
	local oldData = L.data
	L.data = newData
	local ok, err = pcall( include, "ulx/language/" .. lang .. ".lua" )
	if not ok then
		L.data = oldData
		ErrorNoHalt("[ULX] Failed to load language file '" .. lang .. "': " .. tostring(err) .. "\n")
		return
	end
	L.current = lang
end
function L.switch( lang )
	local prev = L.current
	L.load( lang )
	if prev ~= lang then
		hook.Call( "ULXLanguageChanged", nil, lang )
	end
end
if CLIENT then
	function L.saveClientLang( lang )
		file.CreateDir( "ultra_ulx" )
		file.Write( "ultra_ulx/language.txt", lang )
		if xgui and xgui.settings then
			xgui.settings.language = lang
			if xgui.saveClientSettings then xgui.saveClientSettings() end
		end
	end
	function L.loadCachedLang()
		local loaded = false
		local ok, err = pcall( function()
			if file.Exists( "ultra_ulx/language.txt", "DATA" ) then
				local lang = file.Read( "ultra_ulx/language.txt", "DATA" ):Trim()
				if L.names[lang] then
					L.switch( lang )
					loaded = true
					return
				end
			end
			if xgui and xgui.settings and xgui.settings.language then
				local lang = xgui.settings.language
				if L.names[lang] then
					L.switch( lang )
					loaded = true
					return
				end
			end
		end )
		if not ok then
			ErrorNoHalt("[ULX] Language cache load failed: " .. tostring(err) .. "\n")
		end
		if not loaded then
			L.switch( "zh-cn" )
		end
	end
	L.loadCachedLang()
	concommand.Add( "ulx_lang", function( _, _, args )
		local lang = args[1]
		if lang and L.names[lang] then
			L.switch( lang )
			L.saveClientLang( lang )
		end
	end )
	-- 本地化消息接收: 服务端只传key+params, 客户端按自己的语言渲染
	net.Receive("ulx_localized_msg", function()
		local key = net.ReadString()
		local params = net.ReadTable() or {}
		local text = L.T(key, unpack(params))
		chat.AddText(ULib.COLOR_ACCENT, text)
	end)
end
-- 服务端: 发送本地化消息(只传键, 不预翻译)
if SERVER then
	util.AddNetworkString("ulx_localized_msg")

	-- 语言热重载 (开发用)
	concommand.Add("ulx_reload_lang", function(ply, _, args)
		if not IsValid(ply) or ply:IsSuperAdmin() then
			local lang = args[1] or L.current
			L.load(lang)
			ULib.tsayColor(ply, true, ULib.COLOR_SUCCESS, "[ULX] Language '" .. lang .. "' reloaded (" .. (L.data and table.Count(L.data) or 0) .. " keys)")
			Msg("[ULX] Language '" .. lang .. "' reloaded (" .. (L.data and table.Count(L.data) or 0) .. " keys)\n")
		end
	end)

	function L.keyedBroadcast(key, ...)
		local params = {...}
		net.Start("ulx_localized_msg")
		net.WriteString(key)
		net.WriteTable(params)
		net.Broadcast()
	end
	-- 受限广播: 只发给指定玩家列表 (用于私有/隐藏回显)
	function L.keyedBroadcastFiltered(key, recipients, ...)
		local params = {...}
		net.Start("ulx_localized_msg")
		net.WriteString(key)
		net.WriteTable(params)
		if recipients and #recipients > 0 then
			net.Send(recipients)
		end
	end
	function L.keyedTsay(ply, key, ...)
		local params = {...}
		net.Start("ulx_localized_msg")
		net.WriteString(key)
		net.WriteTable(params)
		if IsValid(ply) then net.Send(ply) else net.Broadcast() end
	end
end
