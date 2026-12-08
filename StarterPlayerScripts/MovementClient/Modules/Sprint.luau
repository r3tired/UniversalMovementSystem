local UserInputService = game:GetService("UserInputService")

local Sprint = { Name = "Sprint" }

function Sprint:Init(ctx)
	self._ctx = ctx
	self._pressed = false
	self._connections = {}
	self._baseSpeed = 16
end

function Sprint:SetCharacter(character)
	local humanoid = character:WaitForChild("Humanoid")
	self._ctx.humanoid = humanoid
	self._baseSpeed = humanoid.WalkSpeed
end

function Sprint:Enable()
	self._baseSpeed = self._ctx.humanoid and self._ctx.humanoid.WalkSpeed or 16
	local key = self._ctx.config.Sprint.Key

	table.insert(self._connections, UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == key then
			self._pressed = true
		end
	end))
	table.insert(self._connections, UserInputService.InputEnded:Connect(function(input)
		if input.KeyCode == key then
			self._pressed = false
		end
	end))
end

function Sprint:Disable()
	self._pressed = false
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	if self._ctx.humanoid then
		self._ctx.humanoid.WalkSpeed = self._baseSpeed
	end
end

function Sprint:Update()
	local humanoid = self._ctx.humanoid
	if not humanoid then
		return
	end

	local moving = humanoid.MoveDirection.Magnitude > 0.1
	if self._pressed and humanoid.FloorMaterial ~= Enum.Material.Air and moving then
		humanoid.WalkSpeed = self._ctx.config.Sprint.Speed
		self._ctx.state:SetState("Sprint")
	else
		humanoid.WalkSpeed = self._baseSpeed
		if self._ctx.state:Is("Sprint") then
			self._ctx.state:SetState(moving and "Walk" or "Idle")
		end
	end
end

function Sprint:OnSettingChanged(property)
	if property == "Speed" and self._ctx.humanoid and not self._pressed then
		self._ctx.humanoid.WalkSpeed = self._baseSpeed
	end
end

return Sprint