-- ============================================================
-- Ultra ULX BHOP Module — Community-Standard Approach
-- ============================================================
--  DESIGN (matches 99% of workshop bhop addons):
--    OPTIONAL LEGACY GLOBAL LAYER (reference-counted):
--      Disabled by default to avoid leaking air acceleration to
--      players who were not granted BHop.
--
--    PER-PLAYER LAYER (SetupMove, minimal):
--      Speed cap removal (SetMaxSpeed only, no velocity touch)
--      Stamina removal (strip IN_SPEED, no velocity touch)
--      Speed limit (hard cap, only when limit > 0)
--      ZERO velocity manipulation → engine handles all movement
--
--    CLIENT:
--      CreateMove one-tick auto-jump while the user holds jump.
--
--  KEY INSIGHT:
--    The default mode keeps BHop authorization per-player and avoids
--    global movement CVars. Server owners who want the old workshop-
--    style global air acceleration can opt in with
--    ulx_bhop_global_airaccelerate 1.
-- ============================================================
local L   = ULib.ulx_lang
local CAT = "cat_movement"

-- ============================================================
-- Tuning constants
-- ============================================================
local MAX_SPEED = 10000 -- Effectively unlimited

-- ============================================================
-- Utility: horizontal speed
-- ============================================================
local function hSpeed(v)
	return math.sqrt(v.x * v.x + v.y * v.y)
end

if SERVER then
	util.AddNetworkString("ulx_bhop")

	-- ============================================================
	-- Global CVar management (reference-counted)
	-- ============================================================
	local bhopCount  = 0
	local savedCvars = {}
	-- NOTE: 主流 Garry's Mod 分支（Source 2013）并不存在
	-- sv_enablebunnyhopping —— 连跳加速机制是原生的，不受该 convar 门控。
	-- 手感差异主要来自 sv_airaccelerate：
	--   GMod 默认 10 ≈ 沙盒弱气控；CS:S 默认 100 = 起源引擎强气控连跳。
	-- 因此 REQUIRED 列表在此引擎上自动跳过（convar 不存在时守卫），
	-- 若运行于存在该 convar 的移植/衍生引擎则一并开启，保持健壮。
	-- 只要有一个玩家开启 bhop 就全局启用，全部关闭时恢复原值。
	local REQUIRED_CVARS  = { "sv_enablebunnyhopping" }
	local REQUIRED_VALUES = { "1"                     }
	-- LEGACY (opt-in)：起源引擎风格全局空气加速。
	-- ulx_bhop_global_airaccelerate 1 → sv_airaccelerate=300（CS:S 手感）
	local LEGACY_CVARS  = { "sv_airaccelerate" }
	local LEGACY_VALUES = { "300"              }
	local globalAirAccel = CreateConVar("ulx_bhop_global_airaccelerate", "0", FCVAR_ARCHIVE, "Legacy mode: temporarily set sv_airaccelerate globally while ULX BHop is active.")

	local function saveAndSet(cv, value)
		if not GetConVar(cv) then return false end -- 缺失 convar 直接跳过（如 GMod 无 sv_enablebunnyhopping）
		if savedCvars[cv] == nil then
			savedCvars[cv] = GetConVarString(cv) or value
		end
		RunConsoleCommand(cv, value)
		return true
	end

	local function applyGlobalCvars()
		bhopCount = bhopCount + 1
		if bhopCount ~= 1 then return end
		for i, cv in ipairs(REQUIRED_CVARS) do
			saveAndSet(cv, REQUIRED_VALUES[i])
		end
		if globalAirAccel:GetBool() then
			for i, cv in ipairs(LEGACY_CVARS) do
				saveAndSet(cv, LEGACY_VALUES[i])
			end
		end
	end

	local function restoreGlobalCvars()
		bhopCount = math.max(bhopCount - 1, 0)
		if bhopCount == 0 then
			for _, cv in ipairs(REQUIRED_CVARS) do
				if savedCvars[cv] then RunConsoleCommand(cv, savedCvars[cv]) end
			end
			if globalAirAccel:GetBool() then
				for _, cv in ipairs(LEGACY_CVARS) do
					if savedCvars[cv] then RunConsoleCommand(cv, savedCvars[cv]) end
				end
			end
			savedCvars = {}
		end
	end

	-- Safety: restore on shutdown
	hook.Add("ShutDown", "ULXBHopRestore", function()
		for _, cv in pairs(savedCvars) do
			RunConsoleCommand(cv, savedCvars[cv])
		end
		savedCvars = {}
	end)

	-- ============================================================
	-- Per-player state
	-- active[sid] = speedlimit (0=unlimited, nil=off)
	-- ============================================================
	local active   = {}
	local sidCache = {}

	local function getPlayerKey(ply)
		local sid = sidCache[ply]
		if sid then return sid end

		if ply:IsBot() then
			sid = "BOT:" .. ply:UserID()
		else
			sid = ply:SteamID64()
			if not sid or sid == "" or sid == "0" then sid = ply:SteamID() end
			if not sid or sid == "" then sid = tostring(ply:UserID()) end
		end

		sidCache[ply] = sid
		return sid
	end

	-- ============================================================
	-- ulx.bhop(calling_ply, targets, speedlimit, should_disable)
	-- ============================================================
	function ulx.bhop(calling_ply, target_plys, speedlimit, should_disable)
		local enable = not should_disable
		speedlimit = tonumber(speedlimit) or 0

		for _, ply in ipairs(target_plys) do
			local sid = getPlayerKey(ply)

			if enable then
				if active[sid] == nil then
					applyGlobalCvars()
				end
				active[sid] = speedlimit
				ULib.tsayColor(ply, true, Color(100, 255, 100),
					speedlimit > 0 and L.T("bhop_enabled_limit", speedlimit) or L.T("bhop_enabled"))
			else
				if active[sid] ~= nil then
					active[sid] = nil
					restoreGlobalCvars()
					ULib.tsayColor(ply, true, Color(255, 180, 100), L.T("bhop_disabled"))
				end
			end

			net.Start("ulx_bhop")
			net.WriteBool(enable)
			net.WriteUInt(speedlimit, 16)
			net.Send(ply)
		end

		ulx.fancyLogKeyedSilent(calling_ply, enable and "bhop_enable_log" or "bhop_disable_log", target_plys)
	end

	-- ============================================================
	-- XGUI → Server relay (admin client sends batch toggle)
	-- ============================================================
	local function validateXGUITargets(admin, steamIDs)
		local selectors = {}
		local seen = {}

		for _, sid64 in ipairs(steamIDs) do
			local ply = player.GetBySteamID64(sid64)
			if IsValid(ply) and not seen[ply] then
				local id = ULib.getUniqueIDForPlayer(ply)
				if id then
					selectors[#selectors + 1] = "$" .. id
					seen[ply] = true
				end
			end
		end

		if #selectors == 0 then return {} end

		local parser = ULib.cmds.PlayersArg()
		local targets, err = parser:parseAndValidate(admin, table.concat(selectors, ","), { cmd = "ulx bhop", type = ULib.cmds.PlayersArg })
		if not targets then
			ULib.tsayError(admin, err or L.T("cmd_cannot_target_any"), true)
			return {}
		end

		return targets
	end

	-- ============================================================
	-- SetupMove: per-player movement (minimal, community standard)
	-- Default mode does not change global movement CVars. We only do:
	--   1. Speed cap removal (SetMaxSpeed, no velocity touch)
	--   2. Stamina removal (strip IN_SPEED, no velocity touch)
	--   3. Speed limit (only active when limit > 0)
	-- ============================================================
	hook.Add("SetupMove", "ULXBHop", function(ply, mv, cmd)
		local sid = getPlayerKey(ply)
		local limit = active[sid]
		if limit == nil then return end

		if not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK
			or ply:InVehicle() or ply:WaterLevel() > 1 then return end

		-- ── 1. Speed cap removal ──
		mv:SetMaxSpeed(MAX_SPEED)
		mv:SetMaxClientSpeed(MAX_SPEED)

		-- ── 2. Stamina removal ──
		if ply:OnGround() then
			local buttons = mv:GetButtons()
			if bit.band(buttons, IN_SPEED) ~= 0 then
				mv:SetButtons(bit.band(buttons, bit.bnot(IN_SPEED)))
			end
		end

		-- ── 3. Speed limit (hard cap, only when set) ──
		if limit > 0 then
			local vel = mv:GetVelocity()
			local h = hSpeed(vel)
			if h > limit then
				local scale = limit / h
				mv:SetVelocity(Vector(vel.x * scale, vel.y * scale, vel.z))
			end
		end
	end)

	-- ============================================================
	-- Cleanup on disconnect
	-- ============================================================
	hook.Add("PlayerDisconnected", "ULXBHopDisc", function(ply)
		local sid = getPlayerKey(ply)
		if active[sid] ~= nil then
			active[sid] = nil
			restoreGlobalCvars()
		end
		sidCache[ply] = nil
	end)

else -- ============================================================
	-- CLIENT: Auto-jump system + prediction-matching SetupMove
	-- ============================================================
	local bhopActive = false
	local speedLimit = 0

	net.Receive("ulx_bhop", function()
		bhopActive = net.ReadBool()
		speedLimit = net.ReadUInt(16)
	end)

	-- 镜像服务端 SetupMove，使本地预测与服务端一致
	-- （否则服务端解除限速而客户端预测仍限速 → 橡皮筋抖动）
	hook.Add("SetupMove", "ULXBHopClient", function(ply, mv, cmd)
		if not bhopActive or ply ~= LocalPlayer() then return end
		if not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK
			or ply:InVehicle() or ply:WaterLevel() > 1 then return end

		mv:SetMaxSpeed(MAX_SPEED)
		mv:SetMaxClientSpeed(MAX_SPEED)

		if ply:OnGround() then
			local buttons = mv:GetButtons()
			if bit.band(buttons, IN_SPEED) ~= 0 then
				mv:SetButtons(bit.band(buttons, bit.bnot(IN_SPEED)))
			end
		end

		if speedLimit > 0 then
			local vel = mv:GetVelocity()
			local h = hSpeed(vel)
			if h > speedLimit then
				local scale = speedLimit / h
				mv:SetVelocity(Vector(vel.x * scale, vel.y * scale, vel.z))
			end
		end
	end)

	-- ============================================================
	-- CreateMove: scroll-wheel style auto-jump
	-- ============================================================
	hook.Add("CreateMove", "ULXBHopCM", function(cmd)
		if not bhopActive then return end
		if not cmd:KeyDown(IN_JUMP) then return end

		local ply = LocalPlayer()
		if not IsValid(ply) or not ply:Alive() then return end
		if ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() or ply:WaterLevel() > 1 then
			return
		end

		if ply:OnGround() then
			cmd:AddKey(IN_JUMP)
		else
			cmd:RemoveKey(IN_JUMP)
		end
	end)
end

-- ============================================================
-- Command registration (admin-only)
-- ============================================================
if not ulx.bhop then function ulx.bhop() end end
local bhopCmd = ulx.command(CAT, "ulx bhop", ulx.bhop, "!bhop")
bhopCmd:addParam{ type = ULib.cmds.PlayersArg }
bhopCmd:addParam{ type = ULib.cmds.NumArg, min = 0, max = 5000, default = 0, hint = L.T("hint_speedlimit"), ULib.cmds.optional, ULib.cmds.round }
bhopCmd:addParam{ type = ULib.cmds.BoolArg, invisible = true }
bhopCmd:defaultAccess(ULib.ACCESS_ADMIN)
bhopCmd:help(L.T("cmd_bhop_help"))
bhopCmd:setOpposite("ulx unbhop", {_, _, _, true}, "!unbhop")
if not ulx._silentReReg then Msg(L.T("bhop_loaded") .. "\n") end
