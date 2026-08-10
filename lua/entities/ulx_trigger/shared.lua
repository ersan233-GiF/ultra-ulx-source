ENT.Type 	= "anim"
ENT.Base 	= "base_anim"
ENT.Author 	= "justa"
AddCSLuaFile()
if (SERVER) then
	function ENT:SetPositions(sPos, ePos)
		self.min = sPos 
		self.max = ePos
	end
	function ENT:Initialize()
		-- Initialize 在 Spawn 时即触发, 可能早于 SetPositions; 缺失边界时给默认值防 nil 相减崩溃
		self.min = self.min or Vector(0, 0, 0)
		self.max = self.max or Vector(0, 0, 0)
		self:SetSolid(SOLID_BBOX)
		-- PhysicsInitBox 接受包围盒的 min/max 角点(非尺寸向量), 须与 SetCollisionBounds 一致
		self:PhysicsInitBox(self.min, self.max)
		self:SetCollisionBounds(self.min, self.max)
		self:SetTrigger(true)
		self:DrawShadow(false)
		self:SetNotSolid(true)
		self:SetNoDraw(true)
		self._obj_physics = self:GetPhysicsObject()
		if (self._obj_physics) and self._obj_physics:IsValid() then
			self._obj_physics:Sleep()
			self._obj_physics:EnableCollisions(false)
		end
	end
	function ENT:Touch(e)
	end
	function ENT:StartTouch(e)
		e.TouchingTrigger = true 
	end
	function ENT:EndTouch(e)
		if not IsValid(e) then return end
		-- 提供标准 hook 接口(原为隐式全局 OnPlayerTeleported), 并保留全局兼容
		hook.Run("OnPlayerTeleported", e)
		if OnPlayerTeleported then OnPlayerTeleported(e) end
		e.TouchingTrigger = false
	end
end
