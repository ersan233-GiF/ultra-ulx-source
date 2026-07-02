-- ============================================================
-- Ultra ULX BHOP Module — Per-Player Bunny Hop System
--
-- Design: Zero global CVar changes. Only bhop-specific physics
-- (air accel, friction, slope, speed cap, active-jump) are
-- simulated per-player. Server base movement is NEVER overridden.
-- Other players are completely unaffected.
--
-- Active-jump: server-side AddKey(IN_JUMP) every ground tick
-- while holding jump. Combined with client CreateMove auto-jump,
-- this guarantees jump fires at the earliest possible moment
-- regardless of crouch state — the engine decides when.
-- ============================================================
local L = ULib.ulx_lang
local CAT = L.T("cat_movement")

-- ============================================================
-- BHOP Physics Constants
-- ============================================================
local BHOP_AIR_ACCELERATE   = 2000   -- air strafe sensitivity
local BHOP_GROUND_FRICTION  = 4      -- target friction (server default=8)
local BHOP_SLOPE_EFFICIENCY = 0.4    -- gravity→horizontal conversion (0~1)
local BHOP_MAX_SPEED        = 10000  -- speed cap removal
local BHOP_AIR_SPEED_CAP    = 30     -- Source engine air wishspeed cap
local BHOP_SLOPE_MIN_Z      = 0.7    -- minimum standable slope normal.z

if SERVER then
	util.AddNetworkString("ulx_bhop")

	local bhopActive   = {} -- SteamID64 → speedlimit (0=unlimited, nil=inactive)
	local plySIDs      = {} -- SteamID64 cache
	local lastOnGround = {} -- air→ground transition detection
	local lastAirTime  = {} -- CurTime() of last air frame; gates bhop-only physics

	-- ============================================================
	-- PIPE: Two-way real-time debug channel
	--   ulx_bhop_pipe 1  →  writes bhop_pipe.log every tick
	--   ulx_bhop_pipe 0  →  stops, deletes log
	--   Game watches bhop_cmd.txt every 0.5s, executes content, deletes it
	-- ============================================================
	local PIPE_OUT  = "bhop_pipe.log"   -- garrysmod/data/bhop_pipe.log
	local PIPE_IN   = "bhop_cmd.txt"    -- garrysmod/data/bhop_cmd.txt
	local pipeEnabled = false
	local pipeTicks    = 0
	local pipeLastWrite = 0

	concommand.Add("ulx_bhop_pipe", function(ply, cmd, args)
		local val = tonumber(args[1] or "0") or 0
		if val == 1 then
			if not pipeEnabled then
				pipeEnabled = true
				pipeTicks = 0
				file.Write(PIPE_OUT, "# BHOP PIPE START\n")
				Msg("[BHOP-PIPE] 管道已开启 → garrysmod/data/bhop_pipe.log\n")
			end
		else
			if pipeEnabled then
				pipeEnabled = false
				file.Delete(PIPE_OUT)
				Msg("[BHOP-PIPE] 管道已关闭\n")
			end
		end
	end)

	local function pipeWrite(ply, state, obbZ, hs, vz, crouching, onGround, sentJump)
		if not pipeEnabled then return end
		pipeTicks = pipeTicks + 1
		if pipeTicks > 5000 then pipeEnabled = false; Msg("[BHOP-PIPE] 自动停止(5000行)\n"); return end
		local now = SysTime()
		if now - pipeLastWrite < 0.03 then return end
		pipeLastWrite = now
		local nick = IsValid(ply) and ply:Nick():gsub("|", "/") or "?"
		file.Append(PIPE_OUT, string.format("%s|%s|%.0f|%.0f|%.0f|%s|%s|%s\n",
			nick, state, obbZ, hs, vz,
			tostring(crouching), tostring(onGround), tostring(sentJump)))
	end

	-- Command input watcher: reads bhop_cmd.txt, executes, deletes
	timer.Create("ULXBHopPipeCmd", 0.5, 0, function()
		if not pipeEnabled then return end
		local content = file.Read(PIPE_IN, "DATA")
		if content and content ~= "" then
			local ok, err = pcall(function()
				RunString(content, PIPE_IN)
			end)
			if not ok then
				file.Append(PIPE_OUT, "# CMD-ERROR: " .. tostring(err) .. "\n")
			end
			file.Delete(PIPE_IN)
		end
	end)

	hook.Add("ShutDown", "ULXBHopPipeStop", function()
		timer.Remove("ULXBHopPipeCmd")
		if pipeEnabled then file.Delete(PIPE_OUT) end
	end)

	function ulx.bhop(calling_ply, target_plys, speedlimit, should_disable)
		local active = not should_disable
		speedlimit = tonumber(speedlimit) or 0
		for _, ply in ipairs(target_plys) do
			local sid = plySIDs[ply] or ply:SteamID64()
			plySIDs[ply] = sid
			if active then
				bhopActive[sid] = speedlimit
				if speedlimit > 0 then
					ULib.tsayColor(ply, true, Color(100,255,100), L.T("bhop_enabled_limit", speedlimit))
				else
					ULib.tsayColor(ply, true, Color(100,255,100), L.T("bhop_enabled"))
				end
			else
				if bhopActive[sid] ~= nil then
					bhopActive[sid] = nil
					ULib.tsayColor(ply, true, Color(255,180,100), L.T("bhop_disabled"))
				end
			end
			net.Start("ulx_bhop")
			net.WriteBool(active)
			net.WriteUInt(speedlimit, 16)
			net.Send(ply)
		end
		ulx.fancyLogAdmin(calling_ply, true, active and L.T("bhop_enable_log") or L.T("bhop_disable_log"), target_plys)
	end

	net.Receive("ulx_bhop", function(len, ply)
		if not ply:query("ulx bhop") then return end
		local n = net.ReadUInt(8)
		local targets = {}
		for _ = 1, n do
			local p = player.GetBySteamID64(net.ReadString())
			if IsValid(p) then targets[#targets + 1] = p end
		end
		if #targets == 0 then return end
		local a = net.ReadBool()
		local sl = net.ReadUInt(16)
		for _, p in ipairs(targets) do
			local sid = plySIDs[p] or p:SteamID64()
			plySIDs[p] = sid
			if a then bhopActive[sid] = sl else bhopActive[sid] = nil end
			net.Start("ulx_bhop")
			net.WriteBool(a)
			net.WriteUInt(sl, 16)
			net.Send(p)
		end
	end)

	-- ============================================================
	-- SetupMove: per-player physics + active-jump
	-- ============================================================
	hook.Add("SetupMove", "ULXBHop", function(ply, mv, cmd)
		local sid = plySIDs[ply] or ply:SteamID64()
		plySIDs[ply] = sid
		local sl = bhopActive[sid]
		if sl == nil then return end

		if not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK
		   or ply:InVehicle() or ply:WaterLevel() > 1 then
			lastOnGround[sid] = nil
			lastAirTime[sid] = nil
			return
		end

		local onGround    = bit.band(ply:GetFlags(), FL_ONGROUND) == FL_ONGROUND
		local pressingJump = cmd and bit.band(cmd:GetButtons(), IN_JUMP) ~= 0

		-- ============================================================
		-- [Active Jump] Unconditional, high-frequency. Like scroll-wheel:
		-- every single ground tick while holding jump → AddKey(IN_JUMP).
		-- The engine fires the jump when physically able (collision box,
		-- duck cooldown, etc.). Combined with client CreateMove, this
		-- guarantees zero missed jumps regardless of crouch or terrain.
		-- ============================================================
		if onGround and pressingJump then
			cmd:AddKey(IN_JUMP)
			local dbgV = mv:GetVelocity()
			pipeWrite(ply, "JUMP", ply:OBBMaxs().z,
				math.sqrt(dbgV.x*dbgV.x + dbgV.y*dbgV.y), dbgV.z,
				ply:Crouching(), true, true)
		end

		-- [Layer 0] Remove engine speed cap
		mv:SetMaxSpeed(BHOP_MAX_SPEED)
		mv:SetMaxClientSpeed(BHOP_MAX_SPEED)
		local vel = mv:GetVelocity()

		-- [Layer 1] AIR
		if not onGround then
			if cmd then
				local btns = cmd:GetButtons()
				if bit.band(btns, IN_JUMP) ~= 0 then
					cmd:SetButtons(bit.band(btns, bit.bnot(IN_JUMP)))
				end
			end
			local ang = mv:GetMoveAngles()
			local fwd, right = ang:Forward(), ang:Right()
			fwd.z = 0; fwd:Normalize()
			right.z = 0; right:Normalize()
			local fmove, smove = mv:GetForwardSpeed(), mv:GetSideSpeed()
			local wishvel = fwd * fmove + right * smove
			wishvel.z = 0
			local wishspd = wishvel:Length()
			if wishspd > 0 then
				if wishspd > BHOP_AIR_SPEED_CAP then
					wishvel = wishvel * (BHOP_AIR_SPEED_CAP / wishspd)
					wishspd = BHOP_AIR_SPEED_CAP
				end
				local wishdir = wishvel / wishspd
				local currentspeed = vel.x * wishdir.x + vel.y * wishdir.y
				local addspeed = wishspd - currentspeed
				if addspeed > 0 then
					local accelspeed = BHOP_AIR_ACCELERATE * wishspd * FrameTime()
					if accelspeed > addspeed then accelspeed = addspeed end
					vel = Vector(vel.x + wishdir.x * accelspeed, vel.y + wishdir.y * accelspeed, vel.z)
					mv:SetVelocity(vel)
				end
			end
		end

		-- [Layer 2] GROUND
		if onGround then
			local justLanded = (lastOnGround[sid] == false)
			local wasRecentlyAirborne = lastAirTime[sid] and (CurTime() - lastAirTime[sid] < 0.3)
			if justLanded and wasRecentlyAirborne then
				local vertSpeed = math.abs(vel.z)
				if vertSpeed > 50 then
					local pos = ply:GetPos()
					local tr = util.TraceHull({
						start  = pos,
						endpos = Vector(pos.x, pos.y, pos.z - 256),
						mins   = ply:OBBMins(),
						maxs   = ply:OBBMaxs(),
						mask   = MASK_PLAYERSOLID_BRUSHONLY,
						filter = ply
					})
					if tr.Hit and tr.HitNormal.z >= BHOP_SLOPE_MIN_Z and tr.HitNormal.z < 1.0 then
						local dx, dy = -tr.HitNormal.x, -tr.HitNormal.y
						local dh = math.sqrt(dx * dx + dy * dy)
						if dh > 0.01 then
							dx, dy = dx / dh, dy / dh
							local steepness = math.sqrt(1.0 - tr.HitNormal.z * tr.HitNormal.z)
							local boost = vertSpeed * steepness * BHOP_SLOPE_EFFICIENCY
							vel = Vector(vel.x + dx * boost, vel.y + dy * boost, vel.z)
							mv:SetVelocity(vel)
						end
					end
				end
			end
			if not justLanded and wasRecentlyAirborne then
				local hspeed = math.sqrt(vel.x * vel.x + vel.y * vel.y)
				local fmove = mv:GetForwardSpeed()
				local smove = mv:GetSideSpeed()
				local hasInput = math.abs(fmove) > 0 or math.abs(smove) > 0
				if hspeed > 100 and hasInput then
					local dt = FrameTime()
					local compensate = (1.0 - BHOP_GROUND_FRICTION * dt) / math.max(1.0 - 8.0 * dt, 0.01)
					compensate = math.Clamp(compensate, 1.0, 1.1)
					vel = Vector(vel.x * compensate, vel.y * compensate, vel.z)
					mv:SetVelocity(vel)
				end
			end
			if sl > 0 then
				local h = math.sqrt(vel.x * vel.x + vel.y * vel.y)
				if h > sl then
					local scale = sl / h
					mv:SetVelocity(Vector(vel.x * scale, vel.y * scale, vel.z))
				end
			end
		else
			lastAirTime[sid] = CurTime()
			pipeWrite(ply, "AIR", ply:OBBMaxs().z,
				math.sqrt(vel.x*vel.x + vel.y*vel.y), vel.z,
				ply:Crouching(), false, false)
		end

		lastOnGround[sid] = onGround
		if onGround then
			local dbgV = mv:GetVelocity()
			pipeWrite(ply, "GRND", ply:OBBMaxs().z,
				math.sqrt(dbgV.x*dbgV.x + dbgV.y*dbgV.y), dbgV.z,
				ply:Crouching(), true, false)
		end
	end)

	hook.Add("PlayerDisconnected", "ULXBHopDisc", function(ply)
		local sid = plySIDs[ply] or ply:SteamID64()
		bhopActive[sid]   = nil
		plySIDs[ply]      = nil
		lastOnGround[sid] = nil
		lastAirTime[sid]  = nil
	end)

else -- CLIENT
	local bhopActive = false

	net.Receive("ulx_bhop", function()
		bhopActive = net.ReadBool()
		net.ReadUInt(16)
	end)

	hook.Add("CreateMove", "ULXBHopCM", function(cmd)
		if not bhopActive then return end
		local ply = LocalPlayer()
		if not IsValid(ply) or not ply:Alive() then return end
		if ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() or ply:WaterLevel() > 1 then
			return
		end
		if not cmd:KeyDown(IN_JUMP) then return end

		-- Unconditional: ground → AddKey, air → RemoveKey.
		-- Like scroll-wheel jump — never misses a tick.
		if bit.band(ply:GetFlags(), FL_ONGROUND) == FL_ONGROUND then
			cmd:AddKey(IN_JUMP)
		else
			cmd:RemoveKey(IN_JUMP)
		end
	end)
end

if not ulx.bhop then function ulx.bhop() end end
local bhopCmd = ulx.command(CAT, "ulx bhop", ulx.bhop, "!bhop")
bhopCmd:addParam{ type = ULib.cmds.PlayersArg }
bhopCmd:addParam{ type = ULib.cmds.NumArg, min = 0, max = 5000, default = 0, hint = L.T("hint_speedlimit"), ULib.cmds.optional, ULib.cmds.round }
bhopCmd:addParam{ type = ULib.cmds.BoolArg, invisible = true }
bhopCmd:defaultAccess(ULib.ACCESS_ADMIN)
bhopCmd:help( L.T("cmd_bhop_help") )
bhopCmd:setOpposite("ulx unbhop", {_, _, _, true}, "!unbhop")
if not UltraULX_SilentReRegister then Msg( L.T("bhop_loaded") .. "\n" ) end
