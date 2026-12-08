local CameraFOV = { Name = "CameraFOV" }

function CameraFOV:Init(ctx)
	self._ctx = ctx
end

function CameraFOV:Enable()
	local camera = self._ctx.camera
	if camera then
		camera.FieldOfView = self._ctx.config.CameraFOV.Base
	end
end

function CameraFOV:Disable()
	local camera = self._ctx.camera
	if camera then
		camera.FieldOfView = 70
	end
end

function CameraFOV:Update(dt)
	local camera = self._ctx.camera
	if not camera then
		return
	end

	local cfg = self._ctx.config.CameraFOV
	local target = cfg.Base
	if self._ctx.state:Is("Sprint") then
		target += cfg.SprintBoost
	end

	camera.FieldOfView = camera.FieldOfView:Lerp(target, math.min(1, dt * cfg.TransitionSpeed))
end

return CameraFOV