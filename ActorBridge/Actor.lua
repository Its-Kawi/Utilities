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

local pack = table.pack
local unpack = table.unpack or unpack
local pcall = pcall
local wait = wait
local type = type

local http = game:GetService("HttpService")

local bridgeBase = {
	Fire = function(self, ...)
		self.__:Fire(http:JSONEncode(pack(...)))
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

		self:Fire(payload)
		while not returned do wait() end

		if not returned[1] then error(returned[2], 0) end
		return unpack(returned, 2, returned.n)
	end,
	AwaitConnection = function(self)
		while not self.Connected do
			self._Connected.Event:Wait()
		end

		return self
	end,
	AwaitSyncedTable = function(self)
		self:AwaitConnection()
		
		local st = self.SyncedTable
		while not st do
			self.___.Event:Wait()
			st = self.SyncedTable
		end
		
		return st
	end
}

bridgeBase = { __index = bridgeBase }

local function newChannel(id)
	local bridge = handle[id]
	if bridge then return bridge end

	local channelComm = get_comm_channel(id)

	local ev = inew("BindableEvent")
	local event = inew("BindableEvent")
	local invokeEvent = inew("BindableEvent")
	local connectedEvent = inew("BindableEvent")
	local syncedTableSet = inew("BindableEvent")

	bridge = setmetatable({
		ID = id,
		
		Event = event,
		
		_ = invokeEvent,
		__ = channelComm,
		___ = syncedTableSet,
		____ = ev,

		_Connected = connectedEvent,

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
				tbl = type(tbl) == "table" and tbl or { }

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
				
				syncedTableSet:Fire()
			end

			return
		end
		
		if type(data) ~= "table" then
			event:Fire(data, ...)
			return
		end

		if data.type == "invoke" then
			invokeEvent:Fire(data, ...)
		elseif data.type == "invoke2" then
			invokeEvent:Fire(data, ...)
		elseif data.type == "connected" then
			bridge.Connected = true
			connectedEvent:Fire()
		else
			event:Fire(data, ...)
		end
	end)

	invokeEvent.Event:Connect(function(data)
		if type(data) ~= "table" then
			return
		end

		if data.type == "invoke" then
			local args = data.args or { }
			bridge.__:Fire({
				type = "invoke2",
				id = data.id,
				args = pack(pcall(bridge.OnInvoke, unpack(args, 1, args.n or #args)))
			})
		end
	end)

	bridge:Fire({ type = "connected" })
	return bridge
end

return {
	new = newChannel
}
