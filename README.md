# UniversalMovementSystem

<img width="500" height="426" alt="Nothing to see here" src="https://github.com/user-attachments/assets/4aa8e407-edc2-4e01-8e74-10c1fec9e425" />


UniversalMovementSystem is a Roblox client-side movement framework. Modules are
independent, can be enabled or disabled at runtime, and receive a shared context
with the character, humanoid, camera and state machine.

## Included modules

- `Sprint` - hold LeftShift to sprint.
- `Crouch` - toggle LeftControl to crouch.
- `Jump` - configurable jump power.
- `CameraBob` - humanoid camera offset while moving.
- `CameraFOV` - smooth sprint field of view.
- `Animations` - play the configured Roblox animation tracks by movement state.

## Runtime settings

```lua
local controller = _G.UniversalMovementController

controller:SetSetting("Jump.Enabled", false)
controller:SetSetting("Jump.Power", 60)
controller:SetSetting("CameraBob.Enabled", false)
controller:SetSetting("CameraBob.Intensity", 0.2)
controller:SetSetting("Sprint.Speed", 28)
```

## Add a module

Create a `ModuleScript` in `StarterPlayerScripts/MovementClient/Modules`. The
module must expose `Name` and the lifecycle methods `Init`, `Enable`, `Disable`
and `Update`.

```lua
local MyModule = { Name = "MyModule" }

function MyModule:Init(ctx)
	self._ctx = ctx
end

function MyModule:Enable() end
function MyModule:Disable() end
function MyModule:Update(dt) end

return MyModule
```

The bootstrap file discovers and registers every ModuleScript under `Modules`
automatically. A matching entry in `ReplicatedStorage/MovementSystem/Config`
is required for `Enabled` synchronization.
