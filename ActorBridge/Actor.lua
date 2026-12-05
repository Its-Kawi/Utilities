print("bruh :|")

local env = getfenv()
local is_parallel = (env.is_parallel or function()
	return true
end)

if not is_parallel() then
	return { }
end

local POST_Speed = 1 / 24

local g = _G
local handle = g._ActorBridge

if not handle then
	handle = { }
	g._ActorBridge = handle
end

local get_comm_channel = env.get_comm_channel or function()
	return Instance.new("BindableEvent")
end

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

local pcall = pcall
local wait = task.wait
local type = type
local spawn = task.spawn
local tick = tick
local defer = task.defer
local tonumber = tonumber

local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local ss = util:SimpleSerializer()
local eventLib = util:Event()

local function isMessage(data, messageType)
	return type(data) == "table" and data.__ActorBridge == true and (messageType == nil or data.type == messageType)
end

local sendStackAppended = eventLib.new()
local sendStack = { }
local lastSent = tick()
local insert = table.insert
local remove = table.remove

local hiddenElements = { }
handle._Hidden = hiddenElements

local http = game:GetService("HttpService")
local function send(self, ...)
	local serialized = ss.serialize(pack(...))
	insert(sendStack, { self, serialized })
	sendStackAppended:Fire()
end

local function trySend(row)
	local current = tick()
	if current - lastSent < POST_Speed then
		return false
	end

	lastSent = current
	hiddenElements[row[1]].ChannelCommunication:Fire(row[2])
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

local bridgeBase = {
	Fire = function(self, ...)
		spawn(send, self, ...)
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

		self:Fire({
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

return {
	new = function(id)
		if type(id) ~= "string" and type(id) ~= "number" then
			error("Attempt to use ActorBridge with invalid ID type (string or number expected)", 0)
		end

		local existing = handle[id]

		if existing then
			return existing
		end

		local channelComm = get_comm_channel(id)

		local ev = eventLib.new()
		local event = eventLib.new()
		local invokeEvent = eventLib.new()

		local bridge = setmetatable({
			ID = id,
			Event = event,

			OnInvoke = function() end,

			Connected = false
		}, bridgeBase)

		handle[id] = bridge
		hiddenElements[bridge] = { ChannelCommunication = channelComm, OnInvokeEvent = invokeEvent, Event = ev }

		local lastModeConn
		ev:Connect(function(...)
			if ... == "SET_MODE" then
				bridge.SyncedTable = nil

				if lastModeConn then
					lastModeConn:Disconnect()
					lastModeConn = nil
				end

				local _, mode, tbl, t = ...

				if mode == "SYNC_TABLE" then
					tbl = ss.deserialize(tbl)
					tbl = type(tbl) == "table" and tbl or { }

					local tableKeysCache = { }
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

						wait()
						tableUpdating = false
					end

					bridge.SyncedTable = setmetatable({ }, {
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

					lastModeConn = event:Connect(function(m, c, t)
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
				end

				return
			end

			if isMessage((...), "invoke") or isMessage((...), "invoke2") then
				invokeEvent:Fire(...)
			elseif isMessage((...), "connected") then
				bridge.Connected = true
			else
				event:Fire(...)
			end
		end)

		invokeEvent:Connect(function(data)
			if not isMessage(data, "invoke") then
				return
			end

			local args = data.args
			spawn(send, bridge, {
				__ActorBridge = true,
				type = "invoke2",
				id = data.id,
				args = pack(pcall(bridge.OnInvoke, unpack(args)))
			})
		end)

		spawn(send, bridge, {
			__ActorBridge = true,
			type = "connected"
		})

		return bridge
	end
}
