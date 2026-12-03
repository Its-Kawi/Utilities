local global = getfenv().getgenv and getfenv().getgenv() or _G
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
local context1, context2

spawn(function()
	context1 = loadstring((util:HttpGet(repo .. "Client.lua", nil, true)))()
end)

spawn(function()
	context2 = loadstring((util:HttpGet(repo .. "Actor.lua", nil, true)))()
end)

while not context1 or not context2 do wait() end

local typeof = typeof
lib.new = function(a)
    local t = typeof(a)
    if t == "string" or t == "number" then
        return context2.new(a)
    else
        return context1.new(a)
    end
end

lib.newSyncedTable = context1.newSyncedTable

print("run_on_actor:", not not run_on_actor)
print("get_comm_channel:", not not get_comm_channel)
print("create_comm_channel:", not not create_comm_channel)
print("is_parallel:", not not is_parallel)
warn()

return lib
