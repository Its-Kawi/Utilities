local env = getfenv()
local global = env.getgenv and env.getgenv() or _G
local key = "ActorBridgeLib"

if global[key] then
	return global[key]
end

local wait = task.wait

local lib
local function awaitSelf(n)
	local self
	local d = false

	local fc; fc = function(...)
		if not self then
			self = lib[n]
			if self ~= fc then
				d = true
			end
		end

		if d then
			return self(...)
		else
			while wait() do
				local new = lib[n]
				if new ~= self then
					d = true
					self = new
					return self(...)
				end
			end
		end
	end

	return fc
end

lib = {
	new = awaitSelf("new"),
	newSyncedTable = awaitSelf("newSyncedTable")
}

global[key] = lib

local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local repo = GITHUB .. "Utilities/refs/heads/main/ActorBridge/"

local clientContext, actorContext
local loadingClient, loadingActor = false, false

local function loadClient()
	if clientContext and clientContext.new then
		return clientContext
	end

	if global._ACTORBRIDGE_client and global._ACTORBRIDGE_client.new then
		clientContext = global._ACTORBRIDGE_client
		return clientContext
	end

	if loadingClient then
		while not clientContext do wait() end
		return clientContext
	end

	loadingClient = true
	local ok, result = pcall(function()
		local source = util:HttpGet(repo .. "Client.lua", { Timeout = 0 }, true)
		local chunk, compileError = loadstring(source)
		
		if not chunk then
			error("ActorBridge Client.lua failed to compile: " .. tostring(compileError), 0)
		end
		
		return chunk()
	end)
	
	loadingClient = false

	if not ok then
		error(result, 0)
	end

	clientContext = result
	return clientContext
end

local function loadActor()
	if actorContext and actorContext.new then
		return actorContext
	end

	if global._ACTORBRIDGE_actor and global._ACTORBRIDGE_actor.new then
		actorContext = global._ACTORBRIDGE_actor
		return actorContext
	end

	if loadingActor then
		while not actorContext do wait() end
		return actorContext
	end

	loadingActor = true

	local previousGlobal = global.is_parallel
	local previousEnv = env.is_parallel
	local forceParallel = function()
		return true
	end
	
	global.is_parallel = forceParallel
	env.is_parallel = forceParallel

	local ok, result = pcall(function()
		local source = util:HttpGet(repo .. "Actor.lua", { Timeout = 0 }, true)
		local chunk, compileError = loadstring(source)
		if not chunk then
			error("ActorBridge Actor.lua failed to compile: " .. tostring(compileError), 0)
		end
		return chunk()
	end)

	global.is_parallel = previousGlobal
	env.is_parallel = previousEnv
	loadingActor = false

	if not ok then
		error(result, 0)
	end

	actorContext = result
	return actorContext
end

local typeof = typeof
lib.new = function(a)
	local t = typeof(a)

	if t == "string" or t == "number" then
		local context = loadActor()
		while not context or not context.new do
			wait()
		end

		return context.new(a)
	else
		local context = loadClient()
		while not context or not context.new do
			wait()
		end

		return context.new(a)
	end
end

lib.newSyncedTable = function(...)
	local context = loadClient()
	while not context or not context.newSyncedTable do
		wait()
	end

	return context.newSyncedTable(...)
end

spawn(function()
	local makefolder, writefile = env.makefolder, env.writefile
	if not makefolder or not writefile then return end

	makefolder("ActorBridge")
	makefolder("ActorBridge/Client")
	makefolder("ActorBridge/Actor")
	writefile("ActorBridge/READ ME.txt", "This folder primarily being used for travelling data between some contexts with maximal executor support.\nDeleting that folder or any other folder might cause for severe issues to happen")
end)

return lib
