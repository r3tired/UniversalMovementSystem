local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({
		_bindings = {},
		_disconnected = {},
	}, Signal)
end

function Signal:Connect(callback)
	assert(type(callback) == "function", "Signal callback must be a function")

	local connection = {
		Callback = callback,
		Connected = true,
	}

	table.insert(self._bindings, connection)

	function connection:Disconnect()
		if not connection.Connected then
			return
		end

		connection.Connected = false
		for index, binding in self._bindings do
			if binding == connection then
				table.remove(self._bindings, index)
				break
			end
		end
	end

	return connection
end

function Signal:Fire(...)
	for index = #self._bindings, 1, -1 do
		local connection = self._bindings[index]
		if connection.Connected then
			task.spawn(connection.Callback, ...)
		else
			table.remove(self._bindings, index)
		end
	end
end

function Signal:Wait()
	local thread = coroutine.running()
	local connection
	connection = self:Connect(function(...)
		connection:Disconnect()
		task.spawn(thread, ...)
	end)
	return coroutine.yield()
end

function Signal:DisconnectAll()
	for _, connection in self._bindings do
		connection.Connected = false
	end
	table.clear(self._bindings)
end

return Signal