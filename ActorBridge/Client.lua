local POST_Speed = 1 / 24

local type = type
local tostring = tostring
local format = string.format
local unpack = table.unpack or unpack

local inew = Instance.new
local typeof = typeof
local error = error
local pcall = pcall
local wait = task.wait or wait
local spawn = task.spawn
local select = select
local tick = tick

local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local ss = util:SimpleSerializer()

local run_on_actor = getfenv().run_on_actor or function() end

local comm_ids = 0
local create_comm_channel = getfenv().create_comm_channel or function()
	comm_ids += 1
	return comm_ids, Instance.new("BindableEvent")
end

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
	return type(data) == "table" and data.__ActorBridge == true and (messageType == nil or data.type == messageType)
end

local function typeEncode(value)
	if type(value) == "number" then
		return tostring(value)
	end

	return format("%q", tostring(value))
end

local sendStackAppended = inew("BindableEvent")
local sendStack = { }
local lastSent = tick()
local insert = table.insert
local remove = table.remove

local function fire(actor, channelCommId, private, ...)
	insert(sendStack, { actor, (format([[
		local actorBridge = _G._ActorBridge
		if not actorBridge then return end

		local bridgeChannel = actorBridge[%s]
		if not bridgeChannel then return end
		
		local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
		local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

		local ss = util:SimpleSerializer()

		local HttpService = game:GetService("HttpService")
		local data = ss.deserialize(...)

		local args = { }
		local n = tonumber(data.n) or 0

		for i = 1, n do
		    local item = data.values and data.values[i]

		    if item and item.__ab_nil ~= true then
		        args[i] = item.value
		    end
		end

		local unpackArgs = table.unpack or unpack
		bridgeChannel.%s:Fire(unpackArgs(args, 1, n))
	]], typeEncode(channelCommId), private and "_" or "___")), ss.serialize(packArgs(...)) })
	sendStackAppended:Fire()
end

local function trySend(row)
	local current = tick()
	if tick() - lastSent < POST_Speed then
		return false
	end

	run_on_actor(unpack(row))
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
		spawn(fire, self.Actor, self.ID, false, ...)
	end,

	Invoke = function(self, ...)
		self:AwaitConnection()

		local id = http:GenerateGUID(false)

		local payload = {
			__ActorBridge = true,
			type = "invoke",
			id = id,
			args = packArgs(...)
		}

		local returned

		local conn
		conn = self._.Event:Connect(function(data)
			if isMessage(data, "invoke2") and data.id == id then
				returned = data.args
				conn:Disconnect()
			end
		end)

		spawn(fire, self.Actor, self.ID, true, payload)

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
	end
}

bridgeBase = { __index = bridgeBase }

local utilInited = false
return {
	new = function(actor)
		local ok = pcall(function()
			if actor.ClassName ~= "Actor" then
				error()
			end
		end)

		if not ok then
			error("Attempt to use ActorBridge with a non-Actor object", 0)
		end

		local channelCommId, received = create_comm_channel()

		local onFireEvent = inew("BindableEvent")
		local onInvokeEvent = inew("BindableEvent")

		local bridge = setmetatable({
			ID = channelCommId,

			Event = onFireEvent,
			Actor = actor,

			_ = onInvokeEvent,

			OnInvoke = function() end,

			Connected = false
		}, bridgeBase)

		received.Event:Connect(function(data)
			local dat = unpackArgs(ss.deserialize(data))
			local message = dat[1]

			if isMessage(message, "invoke") then
				onInvokeEvent:Fire(message)

			elseif isMessage(message, "invoke2") then
				onInvokeEvent:Fire(message)

			elseif isMessage(message, "connected") then
				bridge.Connected = true

				run_on_actor(actor, [[
					local c = _G._ActorBridge[...]
					if not c then return end
					c.Connected = true
				]], channelCommId)
			else
				onFireEvent:Fire(unpack(dat, 1, dat.n))
			end
		end)

		onInvokeEvent.Event:Connect(function(data)
			if not isMessage(data, "invoke") then
				return
			end

			local args = unpackArgs(data.args)
			fire(actor, bridge.ID, true, {
				__ActorBridge = true,
				type = "invoke2",
				id = data.id,
				args = packArgs(pcall(bridge.OnInvoke, unpack(args, 1, args.n)))
			})
		end)

		if not utilInited then
			utilInited = true
			run_on_actor(actor, [[
				local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
				local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()
				util:SimpleSerializer()
			]])
		end

		return bridge
	end,
	newSyncedTable = function(bridge, formerTable)
		local st = bridge.SyncedTable

		if st then
			return st
		end

		bridge:AwaitConnection()

		st = bridge.SyncedTable

		if st then
			return st
		end

		local tbl = type(formerTable) == "table" and formerTable or { }
		local tableKeysCache = { }

		bridge.Event.Event:Connect(function(m, k, v, t)
			if m == "SETMODE" and k ~= nil and (tableKeysCache[k] or 0) < t then
				tbl[k] = v
				tableKeysCache[k] = v ~= nil and t or nil
			end
		end)
		
		local t = tick()
		for i, v in tbl do
			tableKeysCache[i] = t
		end

		bridge:Fire("SET_MODE", "SYNC_TABLE", tbl, t)

		st = setmetatable({ }, {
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

		bridge.SyncedTable = st
		return st
	end
}
