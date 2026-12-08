local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Animations = require(ReplicatedStorage:WaitForChild("MovementSystem"):WaitForChild("Animations"))

local AnimationPlayer = { Name = "Animations" }

function AnimationPlayer:Init(ctx)
	self._ctx = ctx
	self._tracks = {}
	self._connection = nil
	if ctx.humanoid then
		self:_load(ctx.humanoid)
	end
end

function AnimationPlayer:SetCharacter(character)
	self:_load(character:WaitForChild("Humanoid"))
end

function AnimationPlayer:_load(humanoid)
	for _, track in self._tracks do
		track:Stop(0)
		track:Destroy()
	end
	table.clear(self._tracks)

	local animator = humanoid:FindFirstChildOfClass("Animator")
	if not animator then
		animator = Instance.new("Animator")
		animator.Parent = humanoid
	end

	for name, settings in Animations do
		if settings.Id ~= "rbxassetid://0" then
			local animation = Instance.new("Animation")
			animation.AnimationId = settings.Id
			local track = animator:LoadAnimation(animation)
			track.Priority = settings.Priority
			track.Looped = settings.Looped
			self._tracks[name] = track
		end
	end

	self:_play("Idle")
end

function AnimationPlayer:_play(name)
	if not self._tracks[name] then
		return
	end

	for trackName, track in self._tracks do
		if trackName ~= name and track.IsPlaying then
			track:Stop(0.12)
		end
	end

	local track = self._tracks[name]
	if not track.IsPlaying then
		track:Play(0.12)
	end
end

function AnimationPlayer:Enable()
	self._connection = self._ctx.state.Changed:Connect(function(state)
		local animationName = state
		if state == "Crouch" then
			animationName = "Walk"
		elseif state == "Sprint" then
			animationName = "Run"
		elseif state == "Fall" then
			animationName = "Fall"
		elseif state == "Jump" then
			animationName = "Jump"
		elseif state == "Walk" then
			animationName = "Walk"
		else
			animationName = "Idle"
		end
		self:_play(animationName)
	end)
	self:_play(self._ctx.state.State)
end

function AnimationPlayer:Disable()
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
	for _, track in self._tracks do
		track:Stop(0.12)
	end
end

return AnimationPlayer