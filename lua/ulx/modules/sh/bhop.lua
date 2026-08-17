-- ============================================================
-- Ultra ULX BHOP Module — 参考服手感移植版
-- ============================================================
--  DESIGN (git a0c0ca6 90% 手感机制 + 参考服 A2S 实测配方):
--
--   全局层 (引用计数, 可关):
--     sv_airaccelerate=2000  sv_maxspeed=10000  sv_accelerate=5
--     sv_friction=4  sv_stopspeed=75  sv_gravity=800  sv_stepsize=18
--     ulx_bhop_global_airaccelerate 0 = 不碰全局 convar;
--     任一 ulx_bhop_* 设 0 = 不接管该项
--
--   每玩家物理 (Flow/Luna 机制):
--     走跑 250 / 跳力 290 / 重力倍率 1 / 阶梯 18 / 最大速度 10000
--     (启用时应用, 关闭/断开时恢复原值)
--
--   自动连跳 (Flow 规范 + groundTicks 反卡):
--     客户端 CreateMove: 空中松键(制造 0→1 边沿) / 贴地按键 /
--     贴地 >15 tick 未离地 → 松一拍重建沿 (上坡滑动防卡)
--     服务端 SetupMove: 空中清 IN_JUMP (引擎不减速)
--
--   上下坡 (rngfix 能量守恒式):
--     落地瞬间 TraceHull 探坡; 坡角在 [0.7,1.0) 时把落地前速度
--     沿坡面法线 ClipVelocity 投影 (垂直分量自然转为沿坡水平分量,
--     无任意倍率), 仅当投影水平速高于当前水平速时应用
--
--   状态同步: 客户端进图立即 + 3s 轮询请求 bhop 状态 (防 net 丢失)
--   命令: ulx bhop / !bhop (ULib 语言键, 含 XGUI 中继)
-- ============================================================
local L   = ULib.ulx_lang
local CAT = "cat_movement"

-- ============================================================
-- Utility: horizontal speed
-- ============================================================
local function hSpeed(v)
	return math.sqrt(v.x * v.x + v.y * v.y)
end

if SERVER then
	util.AddNetworkString("ulx_bhop")
	util.AddNetworkString("ulx_bhop_sync")
	util.AddNetworkString("ulx_bhop_state")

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
	-- 起源手感核心: 空气加速。CS:S=100，沙盒=10，专业 bhop 服常用 1000-2000。
	-- 实测参考: 热门 bhop 服 "BunnyHop 兔子跳 - 1服" sv_airaccelerate=2000 / sv_maxspeed=10000。
	-- 原理: 走路速度由玩家自身 maxspeed(walk/run speed) 决定，不受 sv_maxspeed 影响；
	--   sv_maxspeed 是空中期望速度上限——保持高值才能让连跳在空中加速。
	--   (旧版 bhop.lua 用 mv:SetMaxSpeed(10000) 改玩家 maxspeed → 走路也 10000，已移除)
	-- bhop 激活期间全局管理 sv_airaccelerate + sv_maxspeed, 全部关闭时恢复原值。
	-- 管理员可调:
	--   ulx_bhop_global_airaccelerate 0 = 不碰全局 convar
	--   ulx_bhop_airaccelerate <值>     = 气控强度 (100≈起源/CS:S, 2000≈专业 bhop 服)
	--   ulx_bhop_maxspeed <值>          = 空中加速上限 (默认 10000)
	-- ── 参考服完整配方 (BunnyHop 兔子跳 - 1服 [128Tick] A2S 实测) ──
	--   sv_airaccelerate=2000  sv_maxspeed=10000  sv_accelerate=5
	--   sv_friction=4  sv_stopspeed=75  sv_gravity=800  sv_stepsize=18
	--   任一 convar 设 0 = 不接管该项 (保持服务器原值)
	local AIRACCEL_CVAR = "sv_airaccelerate"
	local MAXSPEED_CVAR = "sv_maxspeed"
	local globalAirAccel = CreateConVar("ulx_bhop_global_airaccelerate", "1", FCVAR_ARCHIVE, "While BHop is active, tune global movement cvars (sv_airaccelerate/sv_maxspeed/gravity/stopspeed...). Set 0 to keep server defaults.")
	local airAccelValue  = CreateConVar("ulx_bhop_airaccelerate", "2000", FCVAR_ARCHIVE, "sv_airaccelerate while BHop active. CS:S=100 (classic), pro bhop servers=2000 (default). 0=don't touch.")
	local maxSpeedValue  = CreateConVar("ulx_bhop_maxspeed", "10000", FCVAR_ARCHIVE, "sv_maxspeed while BHop active (air wishspeed cap; does NOT affect walk speed). 0=don't touch.")
	local accelValue     = CreateConVar("ulx_bhop_accelerate", "5",   FCVAR_ARCHIVE, "sv_accelerate while BHop active (reference server: 5). 0=don't touch.")
	local frictionValue  = CreateConVar("ulx_bhop_friction", "4",    FCVAR_ARCHIVE, "sv_friction while BHop active (reference server: 4). 0=don't touch.")
	local stopSpeedValue = CreateConVar("ulx_bhop_stopspeed", "75",  FCVAR_ARCHIVE, "sv_stopspeed while BHop active (reference: 75, sandbox default 100). 0=don't touch.")
	local gravityValue   = CreateConVar("ulx_bhop_gravity", "800",   FCVAR_ARCHIVE, "sv_gravity while BHop active (reference: 800, sandbox default 600). 0=don't touch (gamemode controls gravity).")
	local stepSizeValue  = CreateConVar("ulx_bhop_stepsize", "18",   FCVAR_ARCHIVE, "sv_stepsize while BHop active (reference: 18). 0=don't touch.")

	local GLOBAL_SET = {
		{ AIRACCEL_CVAR, airAccelValue },
		{ MAXSPEED_CVAR, maxSpeedValue },
		{ "sv_accelerate", accelValue },
		{ "sv_friction", frictionValue },
		{ "sv_stopspeed", stopSpeedValue },
		{ "sv_gravity", gravityValue },
		{ "sv_stepsize", stepSizeValue },
	}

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
			for _, pair in ipairs(GLOBAL_SET) do
				local v = pair[2]:GetFloat()
				if v > 0 then saveAndSet(pair[1], tostring(v)) end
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
				for _, pair in ipairs(GLOBAL_SET) do
					if savedCvars[pair[1]] then RunConsoleCommand(pair[1], savedCvars[pair[1]]) end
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
	-- 每玩家物理参数 (参考服: JumpPower=290 / RunWalk=250 / StepSize=18 / MaxSpeed=10000)
	-- 启用 bhop 时应用, 关闭/重生时恢复 — 与参考服一致 (a0c0ca6 90% 手感)
	-- ============================================================
	local playerPhys = {}
	local function savePhysics(ply)
		local sid = getPlayerKey(ply)
		if playerPhys[sid] then return end
		playerPhys[sid] = {
			run  = ply:GetRunSpeed(),
			walk = ply:GetWalkSpeed(),
			jump = ply:GetJumpPower(),
			grav = ply:GetGravity(),
			step = ply:GetStepSize(),
			max  = ply:GetMaxSpeed(),
		}
	end
	local function restorePhysics(ply)
		local sid = getPlayerKey(ply)
		local p = playerPhys[sid]
		if not p then return end
		ply:SetRunSpeed(p.run)
		ply:SetWalkSpeed(p.walk)
		ply:SetJumpPower(p.jump)
		ply:SetGravity(p.grav)
		ply:SetStepSize(p.step)
		ply:SetMaxSpeed(p.max)
		playerPhys[sid] = nil
	end
	local function applyPhysics(ply)
		-- 参考服参数: JumpPower 290 / 走跑 250 / 阶梯 18 / 最大速度 10000 (空中加速上限)
		ply:SetRunSpeed(250)
		ply:SetWalkSpeed(250)
		ply:SetJumpPower(290)
		ply:SetGravity(1)
		ply:SetStepSize(18)
		ply:SetMaxSpeed(10000)
	end

	-- 客户端状态同步: 客户端加载/重生时请求当前 bhop 状态 (防 net 消息丢失导致不同步)
	net.Receive("ulx_bhop_sync", function(len, ply)
		if not IsValid(ply) then return end
		local sid = getPlayerKey(ply)
		local limit = active[sid]
		net.Start("ulx_bhop_state")
		net.WriteBool(limit ~= nil)
		net.WriteUInt(limit or 0, 16)
		net.Send(ply)
	end)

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
					savePhysics(ply)
					applyGlobalCvars()
				end
				active[sid] = speedlimit
				applyPhysics(ply)
				ULib.tsayColor(ply, true, Color(100, 255, 100),
					speedlimit > 0 and L.T("bhop_enabled_limit", speedlimit) or L.T("bhop_enabled"))
			else
				if active[sid] ~= nil then
					restorePhysics(ply)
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
	-- SetupMove #1: 解除速度上限 + 限速 + 耐力移除 (a0c0ca6 90% 机制)
	-- ============================================================
	hook.Add("SetupMove", "ULXBHopPhys", function(ply, mv, cmd)
		local sid = getPlayerKey(ply)
		local limit = active[sid]
		if limit == nil then return end
		if not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() then return end

		mv:SetMaxSpeed(10000)
		mv:SetMaxClientSpeed(10000)

		-- Stamina removal
		if ply:OnGround() then
			local buttons = mv:GetButtons()
			if bit.band(buttons, IN_SPEED) ~= 0 then
				mv:SetButtons(bit.band(buttons, bit.bnot(IN_SPEED)))
			end
		end

		-- 限速 (仅贴地时)
		if limit > 0 and bit.band(ply:GetFlags(), FL_ONGROUND) == FL_ONGROUND then
			local v = mv:GetVelocity()
			local h = math.sqrt(v.x * v.x + v.y * v.y)
			if h > limit then
				local s = limit / h
				mv:SetVelocity(Vector(v.x * s, v.y * s, v.z))
			end
		end
	end)

	-- ============================================================
	-- SetupMove #2: 自动连跳辅助 — 空中取消跳跃键防止引擎减速 (a0c0ca6)
	-- ============================================================
	hook.Add("SetupMove", "ULXBHopAuto", function(ply, mv, cmd)
		local sid = getPlayerKey(ply)
		if active[sid] == nil then return end
		if not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() then return end
		if not ply:IsOnGround() and bit.band(cmd:GetButtons(), IN_JUMP) ~= 0 then
			cmd:SetButtons(bit.band(cmd:GetButtons(), bit.bnot(IN_JUMP)))
		end
	end)

	-- ============================================================
	-- SetupMove #3: 斜坡补偿/上下坡修正 (rngfix 能量守恒式)
	--   落地斜坡: 把落地前速度沿坡面法线投影 (垂直速度自然转为
	--   沿坡水平分量 — 下坡重力势能→动能, 物理精确)。
	--   仅当投影水平速大于当前时才应用。
	--   旧实现用任意倍率 (lh/ch 封顶 1.3) — 高速时一次瞬间 +30%
	--   速度造成"动量平移"突跳, 已废弃。
	-- ============================================================
	local function ClipVelocity(vel, nrm, overbounce)
		overbounce = overbounce or 1.0
		local backoff = vel:Dot(nrm) * overbounce
		local out = vel - nrm * backoff
		local adjust = out:Dot(nrm)
		if adjust < 0 then out = out - nrm * adjust end
		return out
	end

	local lastGround, lastVel = {}, {}
	hook.Add("SetupMove", "ULXBHopSlope", function(ply, mv)
		local sid = getPlayerKey(ply)
		if active[sid] == nil then return end
		if not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() then return end

		local onGround = ply:IsOnGround()
		local wasOnGround = lastGround[ply]
		local cv = mv:GetVelocity()
		local ch2 = cv.x * cv.x + cv.y * cv.y

		-- 落地瞬间: 斜坡投影补偿 (能量守恒, 无任意倍率)
		if onGround and not wasOnGround then
			local pos = ply:GetPos()
			local trace = util.TraceHull({
				start = pos,
				endpos = Vector(pos.x, pos.y, pos.z - 256),
				mins = ply:OBBMins(),
				maxs = ply:OBBMaxs(),
				mask = MASK_PLAYERSOLID_BRUSHONLY,
				filter = ply
			})
			if trace.Hit and trace.HitNormal.z < 1.0 and trace.HitNormal.z >= 0.7 then
				local lv = lastVel[ply]
				if lv then
					-- 落地前速度投影到坡面: 垂直分量自然转为沿坡水平分量
					local proj = ClipVelocity(lv, trace.HitNormal)
					proj.z = 0
					-- 仅当投影保速/提速时应用 (rngfix downhill 条件)
					if proj.x * proj.x + proj.y * proj.y > ch2 then
						mv:SetVelocity(proj)
					end
				end
			end
		end

		lastGround[ply] = onGround
		lastVel[ply] = mv:GetVelocity()
	end)

	-- 重生时重新应用物理参数
	hook.Add("PlayerSpawn", "ULXBHopSpawn", function(ply)
		if active[getPlayerKey(ply)] ~= nil then
			timer.Simple(0.1, function()
				if IsValid(ply) then applyPhysics(ply) end
			end)
		end
	end)

	-- ============================================================
	-- Cleanup on disconnect
	-- ============================================================
	hook.Add("PlayerDisconnected", "ULXBHopDisc", function(ply)
		local sid = getPlayerKey(ply)
		if active[sid] ~= nil then
			restorePhysics(ply)
			active[sid] = nil
			restoreGlobalCvars()
		end
		-- 清理斜坡状态与缓存 (防内存泄漏)
		lastGround[ply] = nil
		lastVel[ply] = nil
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

	-- 状态同步: 客户端加载/重生时向服务端请求当前 bhop 状态 (防 net 消息丢失导致不同步)
	-- 周期性 3s 请求 + InitPostEntity 立即请求, 保证客户端与服务器状态收敛
	net.Receive("ulx_bhop_state", function()
		bhopActive = net.ReadBool()
		speedLimit = net.ReadUInt(16)
	end)
	hook.Add("InitPostEntity", "ULXBHopStateSync", function()
		net.Start("ulx_bhop_sync")
		net.SendToServer()
		if not timer.Exists("ULXBHopStateSync") then
			timer.Create("ULXBHopStateSync", 3, 0, function()
				net.Start("ulx_bhop_sync")
				net.SendToServer()
			end)
		end
	end)

	-- 镜像服务端 SetupMove，使本地预测与服务端一致
-- （否则服务端解除限速而客户端预测仍限速 → 橡皮筋抖动）
	hook.Add("SetupMove", "ULXBHopClient", function(ply, mv, cmd)
		if not bhopActive or ply ~= LocalPlayer() then return end
		if not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK
			or ply:InVehicle() or ply:WaterLevel() > 1 then return end

		-- 与服务端 ULXBHopPhys 一致: 解除速度上限 + 耐力移除
		mv:SetMaxSpeed(10000)
		mv:SetMaxClientSpeed(10000)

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
	-- CreateMove: 自动连跳 (a0c0ca6 90% 机制 — groundTicks 反卡)
	--   贴地+按住跳跃: AddKey (引擎边沿跳跃); 贴地超过 15 tick 未离地
	--   (上坡滑动/卡住) → 松开一拍重建 0→1 按压沿。
	--   空中 → RemoveKey (制造下次落地的新边沿)。
	-- ============================================================
	local groundTicks = 0
	hook.Add("CreateMove", "ULXBHopCM", function(cmd)
		if not bhopActive then groundTicks = 0; return end
		local ply = LocalPlayer()
		if not IsValid(ply) or not ply:Alive() then groundTicks = 0; return end
		if ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() or ply:WaterLevel() > 1 then
			groundTicks = 0; return
		end
		if not cmd:KeyDown(IN_JUMP) then groundTicks = 0; return end

		if bit.band(ply:GetFlags(), FL_ONGROUND) == FL_ONGROUND then
			groundTicks = groundTicks + 1
			if groundTicks > 15 then
				-- 贴地过久 (上坡滑动/卡住) → 松开一拍重建沿
				cmd:RemoveKey(IN_JUMP)
				groundTicks = 0
			else
				cmd:AddKey(IN_JUMP)
			end
		else
			-- 空中 → 松开, 为下次落地制造新按压沿
			groundTicks = 0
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
