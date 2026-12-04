local POST_Speed = 1 / 24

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

local unpack = unpack
local pcall = pcall
local wait = task.wait
local type = type
local spawn = task.spawn
local select = select
local tick = tick

local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local ss = util:SimpleSerializer()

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

local sendStackAppended = inew("BindableEvent")
local sendStack = { }
local lastSent = tick()
local insert = table.insert
local remove = table.remove

local function send(self, ...)
	insert(sendStack, { self, ss.serialize(packArgs(...)) })
	sendStackAppended:Fire()
end

local function trySend(row)
	local current = tick()
	if tick() - lastSent < POST_Speed then
		return false
	end
	
	row[1].__:Fire(row[2])
	return true
end

sendStackAppended.Event:Connect(function()
	local first = sendStack[1]
	if not first then return end
	
	trySend(first)
end)

spawn(function()
	while wait(POST_Speed / 2.1) do
		if #sendStack > 0 then
			local first = sendStack[1]
			if not first then return end

			if trySend(first) then
				remove(sendStack, 1)
			end
		end
	end
end)

local http = game:GetService("HttpService")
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

			local mode, tbl, t = ...

			if mode == "SYNC_TABLE" then
				tbl = type(tbl) == "table" and tbl or { }
				
				local tableKeysCache = { }
				for i, v in tbl do
					tableKeysCache[i] = t
				end

				bridge.SyncedTable = setmetatable({ }, {
					__index = tbl,

					__newindex = function(s, k, v)
						if s[k] ~= v or type(v) == "table" then
							t = tick()
							bridge:Fire("SETMODE", k, v, t)
							tbl[k] = v
							tableKeysCache[k] = t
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

				lastModeConn = event.Event:Connect(function(m, k, v, t)
					if m == "SETMODE" and k ~= nil and (tableKeysCache[k] or 0) < t then
						tbl[k] = v
						tableKeysCache[k] = v ~= nil and t or nil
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
