local global = getfenv().getgenv and getfenv().getgenv() or _G
local key = "ActorBridgeLib"

if global[key] then
	return global[key]
end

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

local is_parallel = getfenv().is_parallel or function()
	return false
end

local typeof = typeof
local lib = setmetatable({
    new = function(a)
        local t = typeof(a)
        if t == "string" or t == "number" then
            return context2.new(a)
        else
            return context1.new(a)
        end
    end
}, {
	__index = function(self, index)
		return (is_parallel() and context2 or context1)[index]
	end
})

global[key] = lib

local wait = task.wait
while not context1 or not context2 do wait() end

return lib
