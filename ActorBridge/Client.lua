local type = type
local tostring = tostring
local format = string.format

local pack = table.pack
local unpack = table.unpack or unpack
local next = next

local wait = wait
local inew = Instance.new
local typeof = typeof
local error = error
local pcall = pcall

local http = game:GetService("HttpService")
local pack = table.pack
local unpack = unpack

local run_on_actor = getfenv().run_on_actor or function() end
local create_comm_channel = getfenv().create_comm_channel or function()
	return Instance.new("BindableEvent"), http:GenerateGUID(false)
end

local function typeEncode(v)
	local t = type(v)
	local s = tostring(v)

	if t == "number" then
		return s
	else
		return format("%q", s)
	end
end

local function fire(actor, channelCommId, private, ...)
	run_on_actor(actor, "local actorBridge = _G._ActorBridge\nif not actorBridge then return end\nlocal bridgeChannel = actorBridge[" .. typeEncode(channelCommId) .. "]\nif not bridgeChannel then return end\nlocal d = game:GetService('HttpService'):JSONDecode(...)\nbridgeChannel." .. (private and "_" or "____") .. ":Fire(unpack(d, 1, d.n))", http:JSONEncode(pack(...)))
end

local bridgeBase = {
	Fire = function(self, ...)
		fire(self.Actor, self.ID, false, ...)
	end,
	Invoke = function(self, ...)
		self:AwaitConnection()

		local id = http:GenerateGUID(false)
		local payload = { type = "invoke", id = id, args = pack(...) }

		local returned
		local conn; conn = self._.Event:Connect(function(data)
			if type(data) == "table" and data.type == "invoke2" and data.id == id then
				returned = data.args
				conn:Disconnect()
			end
		end)

		fire(self.Actor, self.ID, true, payload)
		while not returned do wait()end

		if not returned[1] then error(returned[2], 0) end
		return unpack(returned, 2, returned.n)
	end,
	AwaitConnection = function(self)
		while not self.Connected do
			self._Connected.Event:Wait()
		end

		return self
	end
}

bridgeBase = { __index = bridgeBase }

local function newBridge(actor)
	local s, e = pcall(function()
		if actor.ClassName ~= "Actor" then
			error()
		end
	end)

	if not s then
		return error("Attempt to use ActorBridge with a non-Actor object", 0)
	end

	local channelCommId, received = create_comm_channel()

	local onFireEvent = inew("BindableEvent")
	local onInvokeEvent = inew("BindableEvent")
	local connectedEvent = inew("BindableEvent")

	local bridge = setmetatable({
		ID = channelCommId,

		Event = onFireEvent,
		Actor = actor,

		_ = onInvokeEvent,
		_Connected = connectedEvent,

		OnInvoke = function() end,

		Connected = false
	}, bridgeBase)

	received.Event:Connect(function(data)
		local dat = http:JSONDecode(data)

		if type(dat[1]) == "table" then
			local d = dat[1]
			if d.type == "invoke" then
				if type(d.args) == "table" then
					onInvokeEvent:Fire(d)
				end
			elseif d.type == "invoke2" then
				onInvokeEvent:Fire(d)
			elseif d.type == "connected" then
				bridge.Connected = true
				connectedEvent:Fire()

				run_on_actor(actor, "local c = _G._ActorBridge[...]\nif not c then return end\nc.Connected = true\nc._Connected:Fire()", channelCommId)
			else
				onFireEvent:Fire(unpack(dat, 1, dat.n))
			end
		else
			onFireEvent:Fire(unpack(dat, 1, dat.n))
		end
	end)

	onInvokeEvent.Event:Connect(function(data)
		if type(data) ~= "table" or data.type ~= "invoke" then return end

		local args = data.args or { }
		fire(actor, bridge.ID, true, { type = "invoke2", id = data.id, args = pack(pcall(bridge.OnInvoke, unpack(args, 1, args.n or #args))) })
	end)

	return bridge
end

return {
	new = newBridge,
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

		bridge.Event.Event:Connect(function(m, k, v)
			if m == "SETMODE" and k ~= nil then
				tbl[k] = v
			end
		end)

		bridge:Fire("SET_MODE", "SYNC_TABLE", tbl)
		st = setmetatable({ }, {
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

		bridge.SyncedTable = st
		return st, bridge
	end
}
