local UserInputService = game:GetService("UserInputService")

local Jump = { Name = "Jump" }

function Jump:Init(ctx)
	self._ctx = ctx
	self._connections = {}
end

function Jump:Enable()
	local humanoid = self._ctx.humanoid
	if humanoid then
		humanoid.JumpPower = self._ctx.config.Jump.Power
	end

	table.insert(self._connections, UserInputService.JumpRequest:Connect(function()
		local humanoid = self._ctx.humanoid
		if humanoid and humanoid.FloorMaterial ~= Enum.Material.Air then
			humanoid.Jump = true
			self._ctx.state:SetState("Jump")
		end
	end))
end

function Jump:Disable()
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
end

function Jump:Update()
	local humanoid = self._ctx.humanoid
	if not humanoid then
		return
	end

	if humanoid.FloorMaterial == Enum.Material.Air then
		if self._ctx.state:Is("Walk") or self._ctx.state:Is("Idle") or self._ctx.state:Is("Sprint") then
			self._ctx.state:SetState("Fall")
		end
	elseif self._ctx.state:Is("Fall") or self._ctx.state:Is("Jump") then
		local moving = humanoid.MoveDirection.Magnitude > 0.1
		self._ctx.state:SetState(moving and "Walk" or "Idle")
	end
end

function Jump:OnSettingChanged(property, value)
	if property == "Power" and self._ctx.humanoid then
		self._ctx.humanoid.JumpPower = value
	end
end

return Jump