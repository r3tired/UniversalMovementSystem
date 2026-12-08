local UserInputService = game:GetService("UserInputService")

local Crouch = { Name = "Crouch" }

function Crouch:Init(ctx)
	self._ctx = ctx
	self._pressed = false
	self._connections = {}
	self._baseSpeed = 16
end

function Crouch:SetCharacter(character)
	local humanoid = character:WaitForChild("Humanoid")
	self._ctx.humanoid = humanoid
	self._baseSpeed = humanoid.WalkSpeed
end

function Crouch:Enable()
	self._baseSpeed = self._ctx.humanoid and self._ctx.humanoid.WalkSpeed or 16
	local key = self._ctx.config.Crouch.Key

	table.insert(self._connections, UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == key then
			self._pressed = not self._pressed
		end
	end))
end

function Crouch:Disable()
	self._pressed = false
	for _, connection in self._connections do
		connection:Disconnect()
	end
	table.clear(self._connections)
	if self._ctx.humanoid then
		self._ctx.humanoid.WalkSpeed = self._baseSpeed
	end
end

function Crouch:Update()
	local humanoid = self._ctx.humanoid
	if not humanoid then
		return
	end

	if self._pressed then
		humanoid.WalkSpeed = self._ctx.config.Crouch.Speed
		if humanoid.MoveDirection.Magnitude > 0.1 then
			self._ctx.state:SetState("Crouch")
		end
	elseif self._ctx.state:Is("Crouch") then
		humanoid.WalkSpeed = self._baseSpeed
		self._ctx.state:SetState(humanoid.MoveDirection.Magnitude > 0.1 and "Walk" or "Idle")
	end
end

return Crouch