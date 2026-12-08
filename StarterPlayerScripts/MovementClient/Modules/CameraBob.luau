local CameraBob = { Name = "CameraBob" }

function CameraBob:Init(ctx)
	self._ctx = ctx
	self._time = 0
	self._originalOffset = Vector3.new()
end

function CameraBob:Enable()
	local humanoid = self._ctx.humanoid
	if humanoid then
		self._originalOffset = humanoid.CameraOffset
	end
end

function CameraBob:Disable()
	local humanoid = self._ctx.humanoid
	if humanoid then
		humanoid.CameraOffset = self._originalOffset
	end
end

function CameraBob:SetCharacter(character)
	local humanoid = character:WaitForChild("Humanoid")
	self._ctx.humanoid = humanoid
	self._originalOffset = humanoid.CameraOffset
end

function CameraBob:Update(dt)
	local humanoid = self._ctx.humanoid
	if not humanoid then
		return
	end

	if humanoid.MoveDirection.Magnitude < 0.1 then
		humanoid.CameraOffset = humanoid.CameraOffset:Lerp(self._originalOffset, math.min(1, dt * 10))
		return
	end

	local cfg = self._ctx.config.CameraBob
	self._time += dt * cfg.Frequency
	local bob = math.sin(self._time) * cfg.Intensity
	local offset = self._originalOffset + Vector3.new(bob * 0.35, math.abs(math.sin(self._time)) * cfg.Intensity * -0.5, 0)
	humanoid.CameraOffset = humanoid.CameraOffset:Lerp(offset, math.min(1, dt * 12))
end

return CameraBob