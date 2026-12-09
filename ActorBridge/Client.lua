local POST_Speed = 0.075
local IDLE_POLL_SPEED = 0.25
local BUSY_POLL_SPEED = 0.1
local MAX_FRAME_SIZE = 99999999
local FILE_STALE_TIME = 30

local env = getfenv()
local is_parallel = (env.is_parallel or function()
	return false
end)

local global = env.getgenv and env.getgenv() or _G
local key = "_ACTORBRIDGE_client"

if type(global[key]) == "table" then
	return global[key]
end

global[key] = nil

local makefolder, writefile, readfile, delfile, delfolder, listfiles, isfile, isfolder = env.makefolder, env.writefile, env.readfile, env.delfile or env.deletefile, env.delfolder or env.deletefolder or env.removefolder, env.listfiles, env.isfile, env.isfolder
if not makefolder or not writefile or not readfile or not delfile or not delfolder or not listfiles or not isfile or not isfolder or is_parallel() then
	global[key] = { }
	return global[key]
end

local pcall = pcall
local spawn = task.spawn
local wait = task.wait or wait
local defer = task.defer
local tick = tick
local tonumber = tonumber
local tostring = tostring
local type = type
local typeof = typeof
local floor = math.floor
local max = math.max
local select = select
local error = error
local next = next
local _unpack = table.unpack or unpack
local sort = table.sort
local insert = table.insert

local function quickSafeCall(fn, ...)
	spawn(pcall, fn, ...)
end

local function safeCall(fn, ...)
	while true do
		local res = { pcall(fn, ...) }
		if res[1] then
			return _unpack(res, 2, #res)
		end
		
		wait()
	end
end

local function rquickSafeCall(fn, ...)
	spawn(safeCall, fn, ...)
end

local function ensureFolder(path)
	while not isfolder(path) do
		pcall(makefolder, path)
		
		if not isfolder(path) then
			wait()
		end
	end
end

local f = "ActorBridge/Client"
local f2 = "ActorBridge/Actor"

ensureFolder("ActorBridge")
ensureFolder(f)
ensureFolder(f2)

local k = "/" .. ((game.JobId:gsub("-", "") .. game.PlaceId):reverse():sub(8, 24):reverse())
f ..= k
f2 ..= k

ensureFolder(f)
ensureFolder(f2)

local recurviseDelete; function recurviseDelete(name)
	if isfolder(name) then
		for _, v in listfiles(name) do
			recurviseDelete(v)
		end

		quickSafeCall(delfolder, name)
	elseif isfile(name) then
		quickSafeCall(delfile, name)
	end
end

local function updateAge()
	local age = tostring(tick())
	safeCall(writefile, f .. "/Age", age)
	rquickSafeCall(writefile, f2 .. "/Age", age)
end

updateAge()

for i, v in listfiles("ActorBridge/Actor") do
	v = (v:gsub("\\", "/"))
	if isfolder(v) then
		if isfile(v .. "/Age") then
			local num = tonumber(safeCall(readfile, v .. "/Age"))
			if not num or tick() - num > FILE_STALE_TIME and v ~= f2 then
				recurviseDelete(v)
			end
		elseif v ~= f2 then
			recurviseDelete(v)
		end
	else
		recurviseDelete(v)
	end
end

spawn(function()
	while wait(10) do
		updateAge()
	end
end)

local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local ss = util:SimpleSerializer()
local eventLib = util:Event()

if type(global[key]) == "table" then
	return global[key]
end

local function isMessage(data, messageType)
	return type(data) == "table" and data.__ActorBridge == true and (messageType == nil or data.type == messageType)
end

local hiddenElements = { }
local http = game:GetService("HttpService")
local function generateKey()
	return (http:GenerateGUID(false):gsub("-", "")):lower()
end

local NIL_MARKER = { __ActorBridgeNil = true }

local function isNilMarker(v)
	return type(v) == "table" and v.__ActorBridgeNil == true
end

local function pack(...)
	local allArgs = select("#", ...)
	local packed = { n = allArgs }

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

local messageEvent = eventLib.new()

local outgoing = { }
local outgoingCount = 0
local flushRunning = false
local batchSequence = 0

local function flushOutgoing()
	wait(POST_Speed)

	while outgoingCount > 0 do
		local messages = outgoing
		local count = outgoingCount
		outgoing = { }
		outgoingCount = 0

		local serialized = ss.serialize({ n = count, messages = messages })
		if #serialized <= MAX_FRAME_SIZE then
			batchSequence += 1
			safeCall(writefile, f2 .. "/" .. ("%020d_%08d_%s.msg"):format(floor(tick() * 1000), batchSequence, generateKey()), ("%08d"):format(#serialized) .. serialized)
		else
			warn("ActorBridge [CLIENT]: outgoing batch exceeds the 8-byte frame length limit")
		end

		if outgoingCount > 0 then
			wait(POST_Speed)
		end
	end

	flushRunning = false
	if outgoingCount > 0 and not flushRunning then
		flushRunning = true
		spawn(flushOutgoing)
	end
end

local function send(self, ...)
	outgoingCount += 1
	outgoing[outgoingCount] = { tick(), self.ID, pack(...) }

	if not flushRunning then
		flushRunning = true
		spawn(flushOutgoing)
	end
end

local function decodeFrame(frame: string)
	if type(frame) ~= "string" or #frame < 8 then
		return nil
	end

	local header = frame:sub(1, 8)
	if not header:match("^%d%d%d%d%d%d%d%d$") then
		return nil
	end

	local length = tonumber(header)
	if not length or length < 1 or length > MAX_FRAME_SIZE or #frame < 8 + length then
		return nil
	end

	return frame:sub(9, 8 + length)
end

local function receiveBatch(batch)
	if type(batch) ~= "table" or type(batch.messages) ~= "table" then
		return
	end

	local messages = batch.messages
	for i = 1, tonumber(batch.n) or #messages do
		local message = messages[i]
		if type(message) == "table" and type(message[1]) == "number" and (type(message[2]) == "number" or type(message[2]) == "string") and type(message[3]) == "table" and tick() - message[1] < FILE_STALE_TIME then
			messageEvent:Fire(message[2], message[3])
		end
	end
end

local incompleteSince = { }
spawn(function()
	while true do
		local messageFiles = { }
		
		ensureFolder(f)		
		for i, v in listfiles(f) do
			v = (v:gsub("\\", "/"))
			if v:sub(-4) == ".msg" then
				insert(messageFiles, v)
			end
		end

		sort(messageFiles)

		for i, v in messageFiles do
			local content = decodeFrame(safeCall(readfile, v))
			if content then
				incompleteSince[v] = nil
				local ok, decoded = pcall(ss.deserialize, content)
				delfile(v)

				if ok then
					receiveBatch(decoded)
				end
			else
				local firstSeen = incompleteSince[v] or tick()
				incompleteSince[v] = firstSeen

				if tick() - firstSeen > FILE_STALE_TIME then
					quickSafeCall(delfile, v)
					incompleteSince[v] = nil
				end
			end
		end
		
		wait(#messageFiles > 0 and BUSY_POLL_SPEED or IDLE_POLL_SPEED)
	end
end)

local ids = 0
local utilInited = false
local run_on_actor = env.run_on_actor
local ac = "Actor"

local bridgeBase = {
	Fire = function(self, ...)
		send(self, ...)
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

		send(self, {
			__ActorBridge = true,
			type = "invoke",
			id = id,
			args = pack(...)
		})

		while returned == nil do wait() end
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
		while not self.Connected do wait() end
		return self
	end
}

bridgeBase = { __index = bridgeBase }

local lib = {
	new = function(actor)
		if not actor or actor.ClassName ~= ac then
			error("Attempt to use ActorBridge with a non-Actor object", 0)
		end

		ids += 1
		local channelCommId = ids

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

		messageEvent:Connect(function(id, data)
			if id ~= channelCommId then return end

			local message = data[1]
			if isMessage(message, "invoke") or isMessage(message, "invoke2") then
				onInvokeEvent:Fire(message)
			elseif isMessage(message, "connected") then
				bridge.Connected = true
				run_on_actor(actor, [[
					local c = _G._ActorBridge[...]
					if not c then return end
					c.Connected = true
				]], channelCommId)
			else
				onFireEvent:Fire(unpack(data))
			end
		end)

		onInvokeEvent:Connect(function(data)
			if not isMessage(data, "invoke") then
				return
			end

			spawn(function()
				local args = data.args
				local result = pack(pcall(bridge.OnInvoke, unpack(args)))
				send(bridge, {
					__ActorBridge = true,
					type = "invoke2",
					id = data.id,
					args = result
				})
			end)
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
		if bridge.SyncedTable then
			return bridge.SyncedTable
		end

		bridge:AwaitConnection()
		if bridge.SyncedTable then
			return bridge.SyncedTable
		end

		local tbl = type(formerTable) == "table" and formerTable or { }
		local logicalClock = 0
		local SIDE_ID = 1
		local initialVersion = { logicalClock, SIDE_ID }
		local tableKeysCache = { }

		for i, v in tbl do
			tableKeysCache[i] = initialVersion
		end

		local function isNewer(version, previous)
			if type(version) ~= "table" or type(version[1]) ~= "number" or type(version[2]) ~= "number" then
				return false
			end

			if not previous then
				return true
			end

			if version[1] ~= previous[1] then
				return version[1] > previous[1]
			end

			return version[2] > previous[2]
		end

		local tableUpdating = false
		local tableUpdateCache = { }

		local function pushUpdates()
			if tableUpdating then return end
			tableUpdating = true

			defer(function()
				while next(tableUpdateCache) ~= nil do
					local cache = tableUpdateCache
					tableUpdateCache = { }

					bridge:Fire("SETMODE", cache)
					wait(POST_Speed)
				end

				tableUpdating = false
				if next(tableUpdateCache) ~= nil then
					pushUpdates()
				end
			end)
		end

		bridge.Event:Connect(function(m, changes)
			if m ~= "SETMODE" or type(changes) ~= "table" then
				return
			end

			for k, v in changes do
				if type(v) == "table" then
					local value = v[1]
					local version = v[2]
					if type(version) == "table" then
						logicalClock = max(logicalClock, tonumber(version[1]) or 0)
					end

					if isNewer(version, tableKeysCache[k]) then
						if isNilMarker(value) then
							tbl[k] = nil
						else
							tbl[k] = value
						end
						tableKeysCache[k] = version
					end
				end
			end
		end)

		local synced = setmetatable({ }, {
			__index = tbl,

			__newindex = function(s, k, v)
				if s[k] ~= v or type(v) == "table" then
					logicalClock += 1
					
					local version = { logicalClock, SIDE_ID }
					local value = v == nil and NIL_MARKER or v

					tableUpdateCache[k] = { value, version }
					tbl[k] = v
					tableKeysCache[k] = version
					
					pushUpdates()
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

		bridge.SyncedTable = synced
		bridge:Fire("SET_MODE", "SYNC_TABLE", ss.serialize(tbl), initialVersion)
		return synced
	end
}

global[key] = lib
return lib
