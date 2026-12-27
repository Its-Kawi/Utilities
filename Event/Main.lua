local env = getfenv()
local global = (env.getgenv or function() return _G end)()

local CACHE_KEY = "EventLib1"
local cached = global[CACHE_KEY]
if cached then
	return cached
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
local delay = task.delay
local cancel = task.cancel
local yield = coroutine.yield
local resume = coroutine.resume
local status = coroutine.status
local running = coroutine.running
local clear = table.clear
local typeOf = type
local selectFn = select
local pcallFn = pcall
local tickClock = tick
local getService = game.GetService

local connectionBase = {
	Disconnect = function(self)
		if self.Connected then
			rawset(self, "Connected", false)
			freeze(self)
			rawset(self.Parent, "_Dirty", true)
		end
	end,
	Fire = function(self, ...)
		if not self.Enabled or not self.Connected or not self.Parent.Enabled then return end
		if self.Once then self:Disconnect() end
		spawn(self.Callback, ...)
	end,
}
connectionBase = {
	__index = connectionBase,
	__tostring = function() return "Connection" end,
	__newindex = function(self, key, value)
		if key ~= "Enabled" then error() end
		rawset(self, key, value)
	end,
}

local function cleanup(self)
	if not self._Dirty then return end
	local cons = self._Connections
	local write = 0

	for read = 1, #cons do
		local v = cons[read]
		if v and v.Connected then
			write += 1
			if write ~= read then
				cons[write] = v
			end
		end
	end

	for i = #cons, write + 1, -1 do
		cons[i] = nil
	end

	rawset(self, "_Dirty", false)
end

local function newConnection(self, func, once)
	if typeOf(func) ~= "function" then
		error("Connect expects a function", 2)
	end

	local conn = smt({
		Callback = func,
		Connected = true,
		Enabled = true,
		Parent = self,
	}, connectionBase)

	if once then
		rawset(conn, "Once", true)
	end

	local cons = self._Connections
	cons[#cons + 1] = conn

	return conn
end

local function connect(self, func)
	return newConnection(self, func, false)
end

local function once(self, func)
	return newConnection(self, func, true)
end

local function waitEvent(self)
	local thread = running()
	local result

	once(self, function(...)
		result = pack(...)
		if thread and status(thread) == "suspended" then
			resume(thread)
		end
	end)

	while not result do
		yield()
	end

	return unpack(result, 1, result.n)
end

local function fireEvent(self, ...)
	cleanup(self)
	local cons = self._Connections
	local count = #cons

	for i = 1, count do
		local c = cons[i]

		if c and c.Enabled and c.Connected and self.Enabled then
			if c.Once then
				rawset(c, "Connected", false)
				freeze(c)
				rawset(self, "_Dirty", true)
			end

			spawn(c.Callback, ...)
		end
	end
end

local function disconnectAll(self)
	local cons = self._Connections
	for i = 1, #cons do
		local c = cons[i]
		if c and c.Connected then
			rawset(c, "Connected", false)
			freeze(c)
		end
	end

	clear(cons)
	rawset(self, "_Dirty", false)
end

local eventBase = {
	Connect = connect,
	Once = once,
	Wait = waitEvent,
	Cleanup = cleanup,
	Fire = fireEvent,
	DisconnectAll = disconnectAll,
}

eventBase = {
	__index = eventBase,
	__tostring = function() return "Event" end,
	__newindex = function(self, key, value)
		if key ~= "Enabled" then error() end
		rawset(self, key, value)
	end,
}

local function raceEvents(self, ...)
	local argCount = selectFn("#", ...)
	local events
	if argCount == 1 then
		local first = ...
		if typeOf(first) == "table" and first._Connections == nil then
			events = first
		else
			events = { first }
		end
	else
		events = { ... }
	end

	local count = #events
	if count == 0 then return end
	if count == 1 then return events[1]:Wait() end

	local thread = running()
	local result
	local winner
	local connections = { }

	for i = 1, count do
		local conn = events[i]:Once(function(...)
			if result then return end
			winner = i
			result = pack(...)

			for j = 1, #connections do
				local other = connections[j]
				if other then other:Disconnect() end
			end

			if thread and status(thread) == "suspended" then
				resume(thread)
			end
		end)

		connections[i] = conn
	end

	while not result do
		yield()
	end

	insert(result, 1, winner)
	return unpack(result, 1, result.n + 1)
end

local function raceEventsWithTimeout(self, events, timeout)
	local timeoutEvent = self.new()
	local racingEvents = { }
	local eventCount = #events

	for i = 1, eventCount do
		racingEvents[i] = events[i]
	end

	local timeoutIndex = eventCount + 1
	racingEvents[timeoutIndex] = timeoutEvent

	local timeoutThread = delay(timeout, timeoutEvent.Fire, timeoutEvent)
	local racing = pack(raceEvents(self, racingEvents))
	local winner = remove(racing, 1)
	racing.n -= 1

	local didNotTimeout = winner ~= timeoutIndex
	if didNotTimeout and timeoutThread then
		pcallFn(cancel, timeoutThread)
	end

	return didNotTimeout, racing
end

local lib = smt({
	new = function()
		return smt({
			_Connections = { },
			_Dirty = false,
			Enabled = true,
		}, eventBase)
	end,
	RaceEvents = raceEvents,
	RaceEventsWithTimeout = raceEventsWithTimeout,
}, freeze({
	__call = function(self, ...) return self.new(...) end,
	__index = function(self, idx)
		if idx == "Clock" then
			local clock, fakeClock = self.new(), self.new()
			local race = self.RaceEvents
			local rs = getService(game, "RunService")
			local r1, r2, r3 = rs.RenderStepped, rs.Heartbeat, rs.Stepped
			local last = tickClock()
			local fire = clock.Fire

			clock:Connect(function()
				local current = tickClock()
				fire(fakeClock, current - last)
				last = current
				race(clock, r1, r2, r3)
				fire(clock, false, false)
			end)

			spawn(function()
				local wait = task.wait
				while wait() do
					local current = tickClock()
					fire(fakeClock, current - last)
					last = current
				end
			end)

			rawset(self, idx, fakeClock)
			fire(clock)

			return fakeClock
		end

		return rawget(self, idx)
	end,
}))

global[CACHE_KEY] = lib
return lib
