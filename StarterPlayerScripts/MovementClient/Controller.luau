local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MovementSystem = ReplicatedStorage:WaitForChild("MovementSystem")
local Config = require(MovementSystem:WaitForChild("Config"))
local Signal = require(MovementSystem:WaitForChild("Signal"))
local StateMachine = require(script.Parent:WaitForChild("StateMachine"))

local Controller = {}
Controller.__index = Controller

local function copyTable(value)
	if type(value) ~= "table" then
		return value
	end

	local copy = {}
	for key, nestedValue in value do
		copy[key] = copyTable(nestedValue)
	end
	return copy
end

function Controller.new(customConfig)
	local config = copyTable(Config)
	if customConfig then
		for moduleName, settings in customConfig do
			config[moduleName] = copyTable(config[moduleName] or {})
			for key, value in settings do
				config[moduleName][key] = value
			end
		end
	end

	local self = setmetatable({
		_modules = {},
		_config = config,
		_running = false,
		_renderConnection = nil,
		SettingChanged = Signal.new(),
		StateChanged = Signal.new(),
	}, Controller)

	self.State = StateMachine.new("Idle")
	self.State.Changed:Connect(function(state, previous)
		self.StateChanged:Fire(state, previous)
	end)

	self._ctx = {
		controller = self,
		config = config,
		player = Players.LocalPlayer,
		character = nil,
		humanoid = nil,
		rootPart = nil,
		camera = workspace.CurrentCamera,
		state = self.State,
		signals = {
			SettingChanged = self.SettingChanged,
			StateChanged = self.StateChanged,
		},
	}

	self:_bindCharacter()
	return self
end

function Controller:_bindCharacter()
	local player = self._ctx.player
	local function setCharacter(character)
		self._ctx.character = character
		self._ctx.humanoid = character:WaitForChild("Humanoid")
		self._ctx.rootPart = character:WaitForChild("HumanoidRootPart")

		for _, module in self._modules do
			if module.SetCharacter then
				module:SetCharacter(character)
			end
		end
	end

	player.CharacterAdded:Connect(setCharacter)
	if player.Character then
		setCharacter(player.Character)
	end
end

function Controller:Register(module)
	assert(type(module) == "table", "Module must be a table")
	assert(type(module.Name) == "string", "Module.Name is required")
	assert(type(module.Init) == "function", "Module:Init is required")
	assert(not self._modules[module.Name], string.format("Module %q is already registered", module.Name))

	self._modules[module.Name] = module
	module._active = false
	module:Init(self._ctx)
	self:_sync(module)
	return module
end

function Controller:Unregister(moduleName)
	local module = self._modules[moduleName]
	if not module then
		return false
	end

	if module._active and module.Disable then
		module._active = false
		module:Disable()
	end
	if module.Destroy then
		module:Destroy()
	end
	self._modules[moduleName] = nil
	return true
end

function Controller:GetSetting(path)
	local segments = string.split(path, ".")
	local value = self._config
	for _, segment in segments do
		if type(value) ~= "table" then
			return nil
		end
		value = value[segment]
	end
	return value
end

function Controller:SetSetting(path, value)
	local segments = string.split(path, ".")
	assert(#segments >= 2, "Setting path must use the format Module.Property")

	local moduleName = segments[1]
	local moduleConfig = self._config[moduleName]
	assert(type(moduleConfig) == "table", string.format("Unknown module setting: %s", moduleName))

	local target = moduleConfig
	for index = 2, #segments - 1 do
		target[segments[index]] = type(target[segments[index]]) == "table"
			and target[segments[index]]
			or {}
		target = target[segments[index]]
	end

	local property = segments[#segments]
	target[property] = value
	self.SettingChanged:Fire(path, value)

	local module = self._modules[moduleName]
	if module then
		self:_sync(module)
		if module.OnSettingChanged then
			module:OnSettingChanged(property, value)
		end
	end
	return true
end

function Controller:_sync(module)
	local moduleConfig = self._config[module.Name]
	local enabled = moduleConfig and moduleConfig.Enabled ~= false

	if enabled and not module._active then
		module._active = true
		if module.Enable then
			module:Enable()
		end
	elseif not enabled and module._active then
		module._active = false
		if module.Disable then
			module:Disable()
		end
	end
end

function Controller:Start()
	if self._running then
		return
	end
	self._running = true

	self._renderConnection = RunService.RenderStepped:Connect(function(dt)
		local humanoid = self._ctx.humanoid
		if humanoid and humanoid.FloorMaterial ~= Enum.Material.Air then
			local state = self.State.State
			if state ~= "Sprint" and state ~= "Crouch" and state ~= "Jump" then
				self.State:SetState(humanoid.MoveDirection.Magnitude > 0.1 and "Walk" or "Idle")
			end
		end

		for _, module in self._modules do
			if module._active and module.Update then
				module:Update(dt)
			end
		end
	end)
end

function Controller:Stop()
	if not self._running then
		return
	end
	self._running = false

	if self._renderConnection then
		self._renderConnection:Disconnect()
		self._renderConnection = nil
	end
end

return Controller