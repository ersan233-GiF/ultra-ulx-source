--[[
	Ultra ULX — 开发调试套件
	基于 GMod 社区最佳实践:
	  - pcall 保护加载 (ULX 标准)
	  - 模块热重载 (include 去重)
	  - 语言包即时重载
	  - 单模块/全模块测试开关
	  - 快速诊断命令
	使用: 控制台输入 ulx_devhelp 查看帮助
]]
local devCvar = GetConVar("developer")
local isDev = devCvar and devCvar:GetInt() > 0
if SERVER then
	ulx.DEV = isDev
end
if not isDev then return end

local CAT = "开发"
local L = ULib.ulx_lang
if SERVER then
	-- ============================================
	-- 开发环境检测
	-- ============================================
	ulx.DEV = true

	-- ============================================
	-- 模块热重载 (不重启服务器)
	-- ============================================
	local reloaded = {}
	function ulx.reloadModule( modulePath )
		local full = "ulx/modules/" .. modulePath
		-- 记录重载次数防无限循环
		reloaded[full] = (reloaded[full] or 0) + 1
		if reloaded[full] > 3 then
			ErrorNoHalt("[Dev] Recursive reload detected for " .. full .. ", skipped\n")
			return false
		end
		Msg("[Dev] Reloading: " .. full .. " (#" .. reloaded[full] .. ")\n")
		local ok, err = pcall(include, full)
		if not ok then
			ErrorNoHalt("[Dev] RELOAD FAILED: " .. full .. "\n  " .. tostring(err) .. "\n")
			return false
		end
		Msg("[Dev] OK: " .. full .. "\n")
		return true
	end

	-- ============================================
	-- 语言包即时重载
	-- ============================================
	function ulx.reloadLanguage( lang )
		lang = lang or ULib.ulx_lang.current or "zh-cn"
		Msg("[Dev] Reloading language: " .. lang .. "\n")
		ULib.ulx_lang.switch(lang)
		Msg("[Dev] Language reloaded. Keys: " .. table.Count(ULib.ulx_lang.data or {}) .. "\n")
	end

	-- ============================================
	-- 单命令测试运行器
	-- ============================================
	function ulx.testCommand( ply, cmdStr, ... )
		local args = {...}
		Msg("[Dev] Testing: " .. cmdStr .. " " .. table.concat(args, " ") .. "\n")
		local cmd = ULib.cmds.translatedCmds[cmdStr]
		if not cmd then
			Msg("[Dev] Command not found: " .. cmdStr .. "\n")
			return
		end
		ULib.pcallError(cmd.fn, ply, unpack(args))
	end
end

-- ============================================
-- 客户端 XGUI 快速刷新
-- ============================================
if CLIENT then
	function ulx.quickRefresh()
		if xgui and xgui.processModules then
			xgui.processModules()
			chat.AddText(Color(100,255,100), "[Dev] XGUI refreshed")
		end
	end
end

-- ============================================
-- 开发控制台命令
-- ============================================
if SERVER then
	concommand.Add("ulx_reload", function(ply, _, args)
		if ply:IsValid() and not ply:IsSuperAdmin() then return end
		local target = args[1]
		if not target or target == "all" then
			-- 重载所有模块
			local dirs = {"sh", "sv"}
			for _, dir in ipairs(dirs) do
				local files = file.Find("ulx/modules/" .. dir .. "/*.lua", "LUA")
				table.sort(files)
				for _, f in ipairs(files) do
					ulx.reloadModule(dir .. "/" .. f)
				end
			end
			Msg("[Dev] All modules reloaded.\n")
		else
			-- 重载指定模块 (如 "ulx_reload sh/fun.lua")
			ulx.reloadModule(target)
		end
		-- 重载语言
		ulx.reloadLanguage()
	end)

	concommand.Add("ulx_lang_reload", function(ply, _, args)
		if ply:IsValid() and not ply:IsSuperAdmin() then return end
		ulx.reloadLanguage(args[1])
	end)

	concommand.Add("ulx_test", function(ply, _, args)
		if ply:IsValid() and not ply:IsSuperAdmin() then return end
		if #args < 1 then
			Msg("[Dev] Usage: ulx_test <cmd> [args...]\n")
			Msg("[Dev] Example: ulx_test ulx_slap @bPlayer 20\n")
			return
		end
		local cmd = "ulx " .. args[1]
		local cmdArgs = {}
		for i=2, #args do table.insert(cmdArgs, args[i]) end
		-- 模拟目标玩家 (使用控制台调用者或第一个玩家)
		local tester = ply
		if not tester:IsValid() then
			local plys = player.GetAll()
			tester = plys[1]
		end
		if not tester or not tester:IsValid() then
			Msg("[Dev] No valid player to test with.\n")
			return
		end
		ulx.testCommand(tester, cmd, unpack(cmdArgs))
	end)

	-- 快速诊断
	concommand.Add("ulx_diag", function(ply)
		if ply:IsValid() and not ply:IsSuperAdmin() then return end
		Msg("\n===== Ultra ULX Diagnostics =====\n")
		Msg("ULX: v" .. string.format("%.2f", ulx.version) .. "\n")
		Msg("ULib: " .. (ULib.pluginVersionStr and ULib.pluginVersionStr("ULib") or "?") .. "\n")
		Msg("Language: " .. (ULib.ulx_lang.current or "?") .. "\n")
		Msg("Lang keys: " .. table.Count(ULib.ulx_lang.data or {}) .. "\n")
		Msg("Dev mode: " .. tostring(ulx.DEV) .. "\n")
		Msg("Players: " .. #player.GetAll() .. "\n")
		Msg("Modules loaded: " .. table.Count(ulx.modulePaths or {}) .. "\n")
		-- 检查语言文件
		for _, lang in ipairs(ULib.ulx_lang.available) do
			local path = "ulx/language/" .. lang .. ".lua"
			Msg("  " .. lang .. ".lua: " .. (file.Exists(path, "LUA") and "OK" or "MISSING") .. "\n")
		end
		Msg("==================================\n")
	end)
end
