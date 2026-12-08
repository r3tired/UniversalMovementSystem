local Controller = require(script.Parent.Controller)

local controller = Controller.new()

local modulesFolder = script.Parent:WaitForChild("Modules")
for _, moduleScript in modulesFolder:GetChildren() do
	if moduleScript:IsA("ModuleScript") then
		local module = require(moduleScript)
		controller:Register(module)
	end
end

controller.Start(controller)

_G.UniversalMovementController = controller
