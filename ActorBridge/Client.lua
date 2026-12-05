local POST_Speed = 1 / 24

local env = getfenv()
local is_parallel = (env.is_parallel or function()
	return false
end)

if is_parallel() then
	return { }
end

local type = type
local tostring = tostring
local format = string.format

local _pack = table.pack
local _unpack = table.unpack or unpack
local select = select

local NIL_MARKER = { __ActorBridgeNil = true }

local function isNilMarker(v)
	return type(v) == "table" and v.__ActorBridgeNil == true
end

local function pack(...)
	local allArgs = select("#", ...)
	local packed = { }

	for i = 1, allArgs do
		local v = select(i, ...)
		if v == nil then
			packed[i] = NIL_MARKER
		else
			packed[i] = v
		end
	end

	return packed
end

local function unpack(t, idx)
	local startIdx = idx or 1
	local count = t.n or #t
	if startIdx > count then
		return
	end

	local out = { }
	for i = startIdx, count do
		local v = t[i]
		if not isNilMarker(v) then
			out[i - startIdx + 1] = v
		end
	end

	return _unpack(out, 1, count - startIdx + 1)
end

local typeof = typeof
local error = error
local pcall = pcall
local wait = task.wait or wait
local spawn = task.spawn
local tick = tick
local defer = task.defer
local tonumber = tonumber

local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local ss = util:SimpleSerializer()
local eventLib = util:Event()

local run_on_actor = env.run_on_actor or function() end

local comm_ids = 0
local create_comm_channel = env.create_comm_channel or function()
	comm_ids += 1
	return comm_ids, Instance.new("BindableEvent")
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

local sendStackAppended = eventLib.new()
local sendStack = { }
local lastSent = tick()
local insert = table.insert
local remove = table.remove

local http = game:GetService("HttpService")
local function fire(actor, channelCommId, private, ...)
	local serialized = ss.serialize(pack(...))

	insert(sendStack, { actor, (format([[
		local actorBridge = _G._ActorBridge
		if not actorBridge then return warn("Actor Bridge doesn't exist on Actor's side!") end

		local bridgeChannel = actorBridge[%s]
		if not bridgeChannel then return warn("Bridge channel not found!") end
		
		local hidden = actorBridge._Hidden[bridgeChannel]
		if not hidden then return warn("Hidden bridge channel not found!") end
		
		local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
		local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

		local ss = util:SimpleSerializer()

		local data = ss.deserialize((...))
		local count = data.n or #data
		local out = { }
		for i = 1, count do
			local v = data[i]
			if type(v) ~= "table" or v.__ActorBridgeNil ~= true then
				out[i] = v
			end
		end
		
		hidden.%s:Fire((unpack or table.unpack)(out, 1, count))
	]], typeEncode(channelCommId), private and "OnInvokeEvent" or "Event")), serialized })
	sendStackAppended:Fire()
end

local function trySend(row)
	local current = tick()
	if current - lastSent < POST_Speed then
		return false
	end

	lastSent = current
	run_on_actor(unpack(row))
	return true
end

sendStackAppended:Connect(function()
	local first = sendStack[1]
	if not first then return end

	if trySend(first) then
		remove(sendStack, 1)
	end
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

local hiddenElements = { }

local bridgeBase = {
	Fire = function(self, ...)
		spawn(fire, self.Actor, self.ID, false, ...)
	end,

	Invoke = function(self, ...)
		self:AwaitConnection()

		local id = http:GenerateGUID(false)
		local returned

		local conn; conn = hiddenElements[self].OnInvokeEvent:Connect(function(data)
			if isMessage(data, "invoke2") and data.id == id then
				returned = data.args
				conn:Disconnect()
			end
		end)

		spawn(fire, self.Actor, self.ID, true, {
			__ActorBridge = true,
			type = "invoke",
			id = id,
			args = pack(...)
		})

		while returned == nil do
			wait()
		end

		if not returned[1] then
			local err = returned[2]
			if isNilMarker(err) then
				err = nil
			end
			error(err, 0)
		end

		return unpack(returned, 2)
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
local ac = "Actor"

return {
	new = function(actor)
		local ok = pcall(function()
			if actor.ClassName ~= ac then
				error()
			end
		end)

		if not ok then
			error("Attempt to use ActorBridge with a non-Actor object", 0)
		end

		local channelCommId, received = create_comm_channel()

		local onFireEvent = eventLib.new()
		local onInvokeEvent = eventLib.new()

		local bridge = setmetatable({
			ID = channelCommId,

			Event = onFireEvent,
			Actor = actor,

			OnInvoke = function() end,

			Connected = false
		}, bridgeBase)
		
		hiddenElements[bridge] = { OnInvokeEvent = onInvokeEvent }

		received.Event:Connect(function(data)
			local dat = ss.deserialize(data)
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
				onFireEvent:Fire(unpack(dat))
			end
		end)

		onInvokeEvent:Connect(function(data)
			if not isMessage(data, "invoke") then
				return
			end

			local args = data.args
			fire(actor, bridge.ID, true, {
				__ActorBridge = true,
				type = "invoke2",
				id = data.id,
				args = pack(pcall(bridge.OnInvoke, unpack(args)))
			})
		end)

		if not utilInited then
			utilInited = true
			run_on_actor(actor, [[
				local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
				local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()
				util:SimpleSerializer()
				util:Event()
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

		local t = tick()
		for i, v in tbl do
			tableKeysCache[i] = t
		end

		local tableUpdating = false
		local tableUpdateCache = { }
		local function pushUpdates(t)
			if tableUpdating then return end
			tableUpdating = true

			bridge:Fire("SETMODE", tableUpdateCache, t)
			tableUpdateCache = { }

			wait(POST_Speed)
			tableUpdating = false
		end

		bridge.Event:Connect(function(m, c, t)
			if m == "SETMODE" then
				for k, v in c do
					v = v[1]

					if (tonumber(tableKeysCache[k]) or 0) < t then
						tbl[k] = v
						tableKeysCache[k] = v ~= nil and t or nil
					end
				end
			end
		end)

		bridge:Fire("SET_MODE", "SYNC_TABLE", ss.serialize(tbl), t)

		st = setmetatable({ }, {
			__index = tbl,

			__newindex = function(s, k, v)
				if s[k] ~= v or type(v) == "table" then
					t = tick()
					tableUpdateCache[k] = { v }
					defer(pushUpdates, t)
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
