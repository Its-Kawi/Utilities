local env = getfenv()
local function g(n)
	return env[n]
end

local global = (g("getgenv") or function() return _G end)()
local n = "EventLib1"

if global[n] then
	return global[n]
end

local pack = table.pack
local error = error
local spawn = task.spawn
local freeze = table.freeze
local smt = setmetatable
local insert = table.insert
local remove = table.remove
local rawset = rawset
local unpack = table.unpack
local defer = task.defer
local delay = task.delay
local yield = coroutine.yield
local resume = coroutine.resume
local status = coroutine.status
local running = coroutine.running

local dirt = "_Dirty"
local connected = "Connected"
local susp = "suspended"
local enabled = "Enabled"
local connection = "Connection"
local event = "Event"
local Table = "table"
local clock = "Clock"
local func = "function"
local hash = " #"

local connectionBase = {
	Disconnect = function(self)
		if self.Connected then
			rawset(self, connected, false)
			freeze(self)

			rawset(self.Parent, dirt, true)
		end
	end,
	Fire = function(self, ...)
		if not self.Enabled or not self.Connected or not self.Parent.Enabled then return end
		spawn(self.Callback, ...)
	end
}

connectionBase = { __index = connectionBase, __tostring = function(self) return tostring(self.Callback):gsub(func, connection) end, __newindex = function(self, key, value) if key ~= enabled then error() end rawset(self, key, value) end }
local eventBase = {
	Connect = function(self, func)
		local connection = smt({ Callback = func, Connected = true, Enabled = true, Parent = self }, connectionBase)
		insert(self._Connections, connection)

		return connection
	end,
	Once = function(self, func)
		local con; con = self:Connect(function(...)
			con:Disconnect()
			con = nil

			func(...)
		end)

		return con
	end,
	Wait = function(self)
		local thread = running()
		local result

		self:Once(function(...)
			result = pack(...)

			if thread and status(thread) == susp then
				resume(thread)
			end
		end)

		while not result do
			yield()
		end

		return unpack(result, 1, result.n)
	end,
	Cleanup = function(self)
		if not self._Dirty then return end

		local cons = self._Connections
		for i = #cons, 1, -1 do
			local v = cons[i]
			if not v or not v.Connected then
				remove(cons, i)
			end
		end

		rawset(self, dirt, false)
	end,

	Fire = function(self, ...)
		self:Cleanup()

		local cons = self._Connections
		for i = 1, #cons do
			if cons[i] then
				cons[i]:Fire(...)
			end
		end
	end,
	DisconnectAll = function(self)
		for _, v in self._Connections do
			v:Disconnect()
		end

		self:Cleanup()
	end
}

eventBase = { __index = eventBase, __tostring = function(self) return tostring(self.Name) .. hash .. #self._Connections end, __newindex = function(self, key, value) if key ~= enabled then error() end rawset(self, key, value) end }
local lib = setmetatable({
	new = function(name)
		return smt({
			_Connections = { },
			_Dirty = false,
			Enabled = true,
			Name = name or "Event"
		}, eventBase)
	end,
	RaceEvents = function(self, ...)
		local events = { ... }
		if typeof(events[1]) == Table then
			events = events[1]
		end

		if #events == 0 then return end
		if #events == 1 then return events[1]:Wait() end

		local thread = running()
		local result, winner
		local connections = { }

		for i, v in events do
			connections[#connections + 1] = v:Once(function(...)
				for i, v in connections do
					v:Disconnect()
				end

				winner = i
				result = pack(...)
				if thread and status(thread) == susp then
					resume(thread)
				end
			end)
		end

		while not result do
			yield()
		end

		insert(result, 1, winner)
		return unpack(result, 1, result.n + 1)
	end,
	RaceEventsWithTimeout = function(self, events, timeout)
		local timeoutEvent = self.new()
		local racingEvents = { }
		for i, event in events do
		    racingEvents[i] = event
		end
		racingEvents[#racingEvents + 1] = timeoutEvent

		delay(timeout, timeoutEvent.Fire, timeoutEvent)

		local racing = pack(self:RaceEvents(racingEvents))
		local winner = remove(racing, 1)
		racing.n -= 1

		return winner ~= #racingEvents, racing
	end
}, freeze({
	__call = function(self, ...)
		return self.new(...)
	end,
	__index = function(self, index)
		if index == clock then
			local clock, fakeClock, deferClock = self.new(), self.new(), self.new()
			local race = self.RaceEvents
			local rs = game:GetService("RunService")
			local r1, r2, r3 = rs.RenderStepped, rs.Heartbeat, rs.Stepped
			local last = tick()
			local fire = clock.Fire

			clock:Connect(function(isDefer, dontFire)
				local current = tick()
				fakeClock:Fire(current - last, isDefer)
				last = current

				if dontFire then return end

				race(clock, r1, r2, r3)
				fire(clock, false, false)
				delay(0, fire, clock, false, true)
			end)

			rawset(self, index, fakeClock)
			freeze(self)
			fire(clock, false)

			return fakeClock
		end
	end,
}))

global[n] = lib
return lib
