-- кожен модуль повертає таблицю з цими методами
local Module = {}
Module.Name = "CameraBob"

function Module:Init(ctx) end      -- один раз: ctx має config, character, signals, state
function Module:Enable() end       -- коли Enabled = true
function Module:Disable() end      -- коли Enabled = false (прибрати ефекти!)
function Module:Update(dt) end     -- щокадру, лише поки увімкнений

return Module