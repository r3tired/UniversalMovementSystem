local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require(ReplicatedStorage:WaitForChild("MovementSystem"):WaitForChild("Signal"))

local StateMachine = {}
StateMachine.__index = StateMachine

function StateMachine.new(initialState)
	local self = setmetatable({
		State = initialState or "Idle",
		PreviousState = nil,
		Changed = Signal.new(),
	}, StateMachine)
	return self
end

function StateMachine:SetState(state)
	if self.State == state then
		return false
	end

	self.PreviousState = self.State
	self.State = state
	self.Changed:Fire(state, self.PreviousState)
	return true
end

function StateMachine:Is(state)
	return self.State == state
end

return StateMachine