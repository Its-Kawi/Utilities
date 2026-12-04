local g = _G
local handle = g._ActorBridge

if not handle then
	handle = { }
	g._ActorBridge = handle
end

local inew = Instance.new
local env = getfenv()

local get_comm_channel = env.get_comm_channel or function()
	return Instance.new("BindableEvent")
end

local unpack = table.unpack or unpack
local pcall = pcall
local wait = task.wait or wait
local type = type
local spawn = task.spawn
local select = select

local http = game:GetService("HttpService")

local function packArgs(...)
	local n = select("#", ...)
	local values = { }

	for i = 1, n do
		local value = select(i, ...)

		if value == nil then
			values[i] = { __ab_nil = true }
		else
			values[i] = { value = value }
		end
	end

	return {
		n = n,
		values = values
	}
end

local function unpackArgs(p)
	local n = type(p) == "table" and tonumber(p.n) or 0
	local values = type(p) == "table" and p.values or nil
	local result = { }

	for i = 1, n do
		local item = values and values[i]

		if item and item.__ab_nil ~= true then
			result[i] = item.value
		end
	end

	result.n = n
	return result
end

local function isMessage(data, messageType)
	return type(data) == "table"
		and data.__ActorBridge == true
		and (messageType == nil or data.type == messageType)
end

local function send(self, ...)
	self.__:Fire(http:JSONEncode(packArgs(...)))
end

local bridgeBase = {
	Fire = function(self, ...)
		spawn(send, self, ...)
	end,

	Invoke = function(self, ...)
		self:AwaitConnection()

		local id = http:GenerateGUID(false)
		local returned

		local conn
		conn = self._.Event:Connect(function(data)
			if isMessage(data, "invoke2") and data.id == id then
				returned = data.args
				conn:Disconnect()
			end
		end)

		self:Fire({
			__ActorBridge = true,
			type = "invoke",
			id = id,
			args = packArgs(...)
		})

		while returned == nil do
			wait()
		end

		local results = unpackArgs(returned)

		if not results[1] then
			error(results[2], 0)
		end

		return unpack(results, 2, results.n)
	end,

	AwaitConnection = function(self)
		while not self.Connected do
			wait()
		end

		return self
	end,

	AwaitSyncedTable = function(self)
		self:AwaitConnection()

		while not self.SyncedTable do
			wait()
		end

		return self.SyncedTable
	end
}

bridgeBase = { __index = bridgeBase }

local function newChannel(id)
	local existing = handle[id]

	if existing then
		return existing
	end

	local channelComm = get_comm_channel(id)

	local ev = inew("BindableEvent")
	local event = inew("BindableEvent")
	local invokeEvent = inew("BindableEvent")

	local bridge = setmetatable({
		ID = id,

		Event = event,

		_ = invokeEvent,
		__ = channelComm,
		___ = ev,

		OnInvoke = function() end,

		Connected = false
	}, bridgeBase)

	handle[id] = bridge

	local lastModeConn
	ev.Event:Connect(function(data, ...)
		if data == "SET_MODE" then
			bridge.SyncedTable = nil

			if lastModeConn then
				lastModeConn:Disconnect()
				lastModeConn = nil
			end

			local mode, tbl = ...

			if mode == "SYNC_TABLE" then
				tbl = type(tbl) == "table" and tbl or {}

				bridge.SyncedTable = setmetatable({ }, {
					__index = tbl,

					__newindex = function(s, k, v)
						if s[k] ~= v or type(v) == "table" then
							bridge:Fire("SETMODE", k, v)
							tbl[k] = v
						end
					end,

					__iter = function()
						return next, tbl, nil
					end,

					__pairs = function()
						return next, tbl, nil
					end,

					__len = function()
						return #tbl
					end
				})

				lastModeConn = event.Event:Connect(function(m, k, v)
					if m == "SETMODE" and k ~= nil then
						tbl[k] = v
					end
				end)
			end

			return
		end

		if isMessage(data, "invoke") or isMessage(data, "invoke2") then
			invokeEvent:Fire(data, ...)
		elseif isMessage(data, "connected") then
			bridge.Connected = true
		else
			event:Fire(data, ...)
		end
	end)

	invokeEvent.Event:Connect(function(data)
		if not isMessage(data, "invoke") then
			return
		end

		local args = unpackArgs(data.args)
		spawn(send, bridge, {
			__ActorBridge = true,
			type = "invoke2",
			id = data.id,
			args = packArgs(pcall(bridge.OnInvoke, unpack(args, 1, args.n)))
		})
	end)

	spawn(send, bridge, {
		__ActorBridge = true,
		type = "connected"
	})

	return bridge
end

return {
	new = newChannel
}
