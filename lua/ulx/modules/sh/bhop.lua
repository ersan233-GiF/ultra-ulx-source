local CAT = "移动"
if SERVER then
	util.AddNetworkString("ulx_bhop")
	local bhopCount = 0
	local savedCvars = {}
	local BHOP_CVARS  = { "sv_airaccelerate", "sv_accelerate", "sv_friction", "sv_gravity", "sv_maxspeed", "sv_maxvelocity" }
	local BHOP_VALUES = { "150", "8", "5", "600", "320", "3500" }
	local function applyCvars()
		if bhopCount == 1 then
			for i, cv in ipairs(BHOP_CVARS) do
				savedCvars[cv] = GetConVarString(cv) or ""
				RunConsoleCommand(cv, BHOP_VALUES[i])
			end
		end
	end
	local function restoreCvars()
		if bhopCount <= 0 then return end
		bhopCount = bhopCount - 1
		if bhopCount == 0 then
			for _, cv in ipairs(BHOP_CVARS) do
				if savedCvars[cv] and savedCvars[cv] ~= "" then RunConsoleCommand(cv, savedCvars[cv]) end
			end
			savedCvars = {}
		end
	end
	hook.Add("ShutDown", "ULXBHopRestore", function()
		if bhopCount > 0 then
			for i, cv in ipairs(BHOP_CVARS) do RunConsoleCommand(cv, savedCvars[cv] or BHOP_VALUES[i]) end
		end
	end)
	local bhopActive = {}
	function ulx.bhop(calling_ply, target_plys, speedlimit, should_disable)
		local active = not should_disable
		speedlimit = tonumber(speedlimit) or 0
		for _, ply in ipairs(target_plys) do
			local sid = ply:SteamID64()
			if active then
				if bhopActive[sid] == nil then
					bhopCount = bhopCount + 1
					applyCvars()
				end
				bhopActive[sid] = speedlimit
				local hint = speedlimit > 0 and (" 限速=" .. speedlimit) or " 不限速"
				ULib.tsayColor(ply, true, Color(100,255,100), "[BHop] 自动连跳已开启" .. hint .. "，按住空格即可跳跃，输入 !unbhop 可关闭")
			else
				if bhopActive[sid] ~= nil then
					bhopActive[sid] = nil
					restoreCvars()
					ULib.tsayColor(ply, true, Color(255,180,100), "[BHop] 自动连跳已关闭，CVar 已恢复")
				end
			end
			net.Start("ulx_bhop")
			net.WriteBool(active)
			net.WriteUInt(speedlimit, 16)
			net.Send(ply)
		end
		ulx.fancyLogAdmin(calling_ply, true, "#A 对 #T " .. (active and "开启" or "关闭") .. "了自动连跳", target_plys)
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
			local sid = p:SteamID64()
			if a then
				if bhopActive[sid] == nil then
					bhopCount = bhopCount + 1
					applyCvars()
				end
				bhopActive[sid] = sl
			else
				if bhopActive[sid] ~= nil then
					bhopActive[sid] = nil
					restoreCvars()
				end
			end
			net.Start("ulx_bhop")
			net.WriteBool(a)
			net.WriteUInt(sl, 16)
			net.Send(p)
		end
	end)
	-- SetupMove #1: 解除速度上限 + 限速
	hook.Add("SetupMove", "ULXBHopPhys", function(ply, mv)
		local sl = bhopActive[ply:SteamID64()]
		if sl == nil then return end
		if not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() then return end
		mv:SetMaxSpeed(10000)
		mv:SetMaxClientSpeed(10000)
		if sl > 0 then
			local v = mv:GetVelocity()
			local h = math.sqrt(v.x * v.x + v.y * v.y)
			if h > sl then
				local s = sl / h
				mv:SetVelocity(Vector(v.x * s, v.y * s, v.z))
			end
		end
	end)
	-- SetupMove #2: 自动连跳 (空中取消跳跃键防止引擎减速)
	hook.Add("SetupMove", "ULXBHopAuto", function(ply, mv, cmd)
		local sl = bhopActive[ply:SteamID64()]
		if sl == nil then return end
		if not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() then return end
		if not ply:IsOnGround() and bit.band(cmd:GetButtons(), IN_JUMP) ~= 0 then
			cmd:SetButtons(bit.band(cmd:GetButtons(), bit.bnot(IN_JUMP)))
		end
	end)
	-- SetupMove #3: 斜坡补偿 + 重力势能加速 + 防卡脚
	local lastGround, lastVel = {}, {}
	hook.Add("SetupMove", "ULXBHopSlope", function(ply, mv)
		local sl = bhopActive[ply:SteamID64()]
		if sl == nil then return end
		if not ply:Alive() or ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() then return end
		local onGround = ply:IsOnGround()
		local wasOnGround = lastGround[ply]
		local cv = mv:GetVelocity()
		local ch = math.sqrt(cv.x * cv.x + cv.y * cv.y)

		-- 落地瞬间: 斜坡补偿 + 重力势能→水平速度
		if onGround and not wasOnGround then
			local pos = ply:GetPos()
			local tr = util.TraceHull({
				start = pos, endpos = Vector(pos.x, pos.y, pos.z - 256),
				mins = ply:OBBMins(), maxs = ply:OBBMaxs(),
				mask = MASK_PLAYERSOLID_BRUSHONLY, filter = ply
			})
			if tr.Hit then
				local nz = tr.HitNormal.z
				if nz < 0.99 and nz > 0.5 then
					-- 斜坡角度 (0=水平, 1=垂直)
					local slopeAngle = math.acos(nz)
					-- 重力势能转换: 落地垂直速度 × sin(坡角) → 水平加速
					-- 仅在下坡时生效 (速度方向与坡面法线在水平面投影一致)
					local lv = lastVel[ply]
					if lv then
						local lh = math.sqrt(lv.x * lv.x + lv.y * lv.y)
						if lh > 50 then
							-- 沿斜坡方向的水平速度保持 (防止上坡过度减速)
							local boost = 1.0 + slopeAngle * 0.8
							local newH = math.min(lh * boost, lh * 1.4)
							local ratio = newH / math.max(ch, 1)
							mv:SetVelocity(Vector(cv.x * ratio, cv.y * ratio, cv.z))
						end
					end
				end
				-- 滑坡卡脚修正: 静止时沿坡面方向轻微推动
				if nz < 0.95 and ch < 50 then
					local slideDir = Vector(tr.HitNormal.y, -tr.HitNormal.x, 0):GetNormalized()
					mv:SetVelocity(slideDir * 80)
				end
			end
		end
		lastGround[ply] = onGround
		lastVel[ply] = cv
	end)
	hook.Add("PlayerDisconnected", "ULXBHopDisc", function(ply)
		local sid = ply:SteamID64()
		if bhopActive[sid] ~= nil then
			restoreCvars()
		end
		bhopActive[sid] = nil
	end)
else
	local bhopActive = false
	local groundTicks = 0
	net.Receive("ulx_bhop", function()
		bhopActive = net.ReadBool()
		net.ReadUInt(16)
		if not bhopActive then groundTicks = 0 end
	end)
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
				cmd:RemoveKey(IN_JUMP)
				groundTicks = 0
			else
				cmd:AddKey(IN_JUMP)
			end
		else
			groundTicks = 0
			cmd:RemoveKey(IN_JUMP)
		end
	end)
end
if not ulx.bhop then function ulx.bhop() end end
local bhopCmd = ulx.command(CAT, "ulx bhop", ulx.bhop, "!bhop")
bhopCmd:addParam{ type = ULib.cmds.PlayersArg }
bhopCmd:addParam{ type = ULib.cmds.NumArg, min = 0, max = 5000, default = 0, hint = "限速", ULib.cmds.optional, ULib.cmds.round }
bhopCmd:addParam{ type = ULib.cmds.BoolArg, invisible = true }
bhopCmd:defaultAccess(ULib.ACCESS_ADMIN)
bhopCmd:help("按住空格自动连跳")
bhopCmd:setOpposite("ulx unbhop", {_, _, _, true}, "!unbhop")
if not UltraULX_SilentReRegister then Msg("[ULX] 自动连跳已加载\n") end
