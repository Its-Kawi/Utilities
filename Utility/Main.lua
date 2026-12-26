local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
local utils = {
	Data = "Util",
	ESPLib = "Util",
	Event = "Util",
	Physics = "Util",
	Typer = "Util",
	Other = "Util",
	Fire = "Util",
	EditableCursor = "Util",
	KeyEnums = "Util",
	SimpleSerializer = "Util",
	WordList = "Util",
	ActorBridge = "Util",

	Desync = "Url",
	UI = "Url"
}

local DEBUG = {
	ShowTimeoutWarnings = true,

	HTTP_GetTimeout = 12.5,
	HTTP_PostTimeout = 12.5,
	
	LogsEnabled = false
}

local prefix = "[QUtil]"
local function debugPrint(...)
	if DEBUG.LogsEnabled then
		print(prefix, ...)
	end
end

local function debugWarn(...)
	if DEBUG.LogsEnabled then
		warn(prefix, ...)
	end
end

local utilGlobalKeys = {
	Data = "DataLibrary",
	ESPLib = "FESPLib",
	Event = "EventLib1",
	Physics = "PhyLib",
	Other = "NFOtherLib",
	Fire = "FIRELIB_omg_UI_lib_name_drop",
	EditableCursor = "EditableCursorLib",
	ActorBridge = "ActorBridgeLib",

	Desync = "DesyncLib",
	UI = "FireLibrary"
}

local ext = ".lua"
local subUrls = {
	Util = GITHUB .. "Utilities/refs/heads/main/"
}

local urls = {
	UI = GITHUB .. "Fire-Library/refs/heads/main/QuickLoader" .. ext,
	Desync = subUrls.Util .. "Physics/Desync" .. ext
}

local shortcuts = {
	ESP = "ESPLib",
	Cursor = "EditableCursor",
	Keys = "KeyEnums",
	SS = "SimpleSerializer"
}

local preload = { "Event", "Typer", "Other", "Fire", "KeyEnums", "SimpleSerializer", "WordList" }

local env = getfenv()
local global = env.getgenv and env.getgenv() or _G
local globalKey = "QKUtil"

if global[globalKey] then
	return global[globalKey]
end

local coreFolder = "QUtil/"
local utilFile = coreFolder .. "Utility" .. ext
local utilVerCheckFile = coreFolder .. "VCheck.txt"
local utilsFolder = coreFolder .. "Utilities/"
local cacheFolder = coreFolder .. "Cache/"
local httpCacheRoute = "HTTPCache"

local wf, rf, mf, IF, If, df, DF, re, lf = env.writefile, env.readfile, env.makefolder, env.isfile or env.is_file, env.isfolder or env.is_folder, env.deletefolder or env.delfolder or env.removefolder, env.deletefile or env.delfile or env.removefile, env.request or env.http_request, env.listfiles
local loadstring, tonumber, game, error, warn, freeze, spawn, pcall, tick, tostring = loadstring, tonumber, game, error, warn, table.freeze, task and task.spawn or spawn, pcall, tick, tostring
local utilityPrefix = "-- This is the main utility loader. Its used for quickly loading moduled without them needing to be downloaded\n"
local pack, remove, unpack, wait = table.pack, table.remove, unpack or table.unpack, task and task.wait or wait

local recurviseDelete; function recurviseDelete(name)
	if If(name) then
		for _, v in lf(name) do
			recurviseDelete(v)
		end
	end

	pcall(df, name)
	pcall(DF, name)
end

local httpCacheFolder = coreFolder .. httpCacheRoute
local httpCachePath = httpCacheFolder .. "/"

local function prepareHttpCacheFolder()
	if IF and IF(httpCacheFolder) then
		pcall(recurviseDelete, httpCacheFolder)
		pcall(DF, httpCacheFolder)
	end

	if mf then
		pcall(mf, httpCacheFolder)
	end
end

prepareHttpCacheFolder()

local cacheDeleted = false
local function deleteCache()
	if cacheDeleted then return end

	cacheDeleted = true
	pcall(recurviseDelete, coreFolder:sub(1, -2))
	pcall(recurviseDelete, "FireLibrary/Library" .. ext) -- force UI library to update
end

local canUseTimeout = true
local function httpGet(url, headers, retry, t)
	debugPrint("[HTTP GET]", url)
	
	local tries = 0
	local allowed = tonumber(retry) or retry == true and 1 / 0 or 1

	local r, s, c
	while tries <= allowed do
		tries += 1

		if re then
			r = re({ Url = url, Method = "GET", Headers = headers, Timeout = canUseTimeout and t or nil })
			s = r.Success and r.StatusCode < 400
			c = r.StatusCode
			r = r.Body or ""
		else
			s, r = pcall(game.HttpGet, game, url, true)
		end 

		if not retry or s then
			return r, s, c or s and 200 or 400
		end

		if tries <= allowed then
			wait()
		end
	end

	return r, s, c or s and 200 or 400
end

local insert = table.insert
local function call(fn, ret, ...)
	local r = pack(pcall(fn, ...))
	ret.d = true

	if r[1] then
		local l = #r
		for i = 2, l do
			insert(ret, r[i])
		end

		ret.n = l - 1
	else
		ret.e = { r[2] }
	end
end

local info = debug.info
local http = game:GetService("HttpService")

local function functionCallWithTimeout(fn, timeout, ...)
	timeout = timeout or 5
	if timeout <= 0 then
		return fn(...)
	end
	
	local ret = { }
	spawn(call, fn, ret, ...)

	local t = tick()
	while not ret.d and tick() - t < timeout do
		wait()
	end

	if ret.d then
		if ret.e then
			error(ret.e[1], 0)
		end

		return unpack(ret, 1, ret.n)
	end

	if DEBUG.ShowTimeoutWarnings then
		local n = info(fn, "n")
		local packed = pack(...)
		packed.n = nil
		local e = http:JSONEncode(packed):sub(2, -2)
		if #e == 0 then
			e = "<none>"
		end

		warn(prefix, "Function", "'" .. (n:gsub("\n\r\f\t \0", "") == "" and "<anonymous>" or n) .. "'", "has timed out after", timeout, "seconds!\nArguments:", e, "\nTimed out after:", tick() - t, "seconds")
	end
end

local expiryTime = 60 * 60 * 4 -- 4 hours
if wf and rf and mf and df and IF and DF and lf and If then
	local isf = IF(utilVerCheckFile)
	if isf and tick() - tonumber(rf(utilVerCheckFile)) > expiryTime then
		local self, s = httpGet(subUrls.Util .. "Utility/Main" .. ext)
		if s then
			local loadTest = loadstring(self)

			if loadTest then
				deleteCache()
				cacheDeleted = false

				while If(coreFolder:sub(1, -2)) or IF("FireLibrary/Library" .. ext) do
					wait()
				end

				if not cacheDeleted then
					pcall(wf, utilFile, utilityPrefix .. self)
					pcall(wf, utilVerCheckFile, tostring(tick()))
				end

				return loadTest()
			end
		end
	end

	spawn(function()
		local self, s = httpGet(subUrls.Util .. "Utility/Main" .. ext)
		if s and loadstring(self) and not cacheDeleted then
			pcall(mf, coreFolder:sub(1, -2))
			pcall(mf, utilsFolder:sub(1, -2))
			pcall(mf, cacheFolder:sub(1, -2))
			pcall(mf, httpCacheFolder)
			pcall(wf, utilFile, utilityPrefix .. self)
			pcall(wf, utilVerCheckFile, tostring(tick()))
		end
	end)

	if not cacheDeleted then
		pcall(mf, coreFolder:sub(1, -2))
		pcall(mf, utilsFolder:sub(1, -2))
		pcall(mf, cacheFolder:sub(1, -2))
		pcall(mf, httpCacheFolder)
	end
end

if global[globalKey] then
	return global[globalKey]
end

local function tableSearch(key, table)
	for k, v in table do
		if k:lower() == key:lower() then
			return k, v
		end
	end
end

local function getModuleInfo(name)
	if name:sub(1, 4):lower() == "http" then
		return name, "Download"
	end

	local _, full = tableSearch(name, shortcuts)
	full = full or name
	if not full then error("Module not found: " .. name, 0) end

	local _, moduleType = tableSearch(full, utils)
	if not moduleType then error("Module not found: " .. full, 0) end

	return full, moduleType
end

local ecs = game:GetService("EncodingService")
local md5 = Enum.HashAlgorithm.Md5

local _hx = function(a) return ("%02x"):format(a:byte()) end
local function hash(str)
	return ecs:ComputeStringHash(str, md5):gsub(".", _hx)
end

local downloadModule
local function getUrl(moduleName, moduleType)
	return moduleType == "Download" and moduleName or moduleType == "Url" and urls[moduleName] or subUrls[moduleType] .. moduleName .. "/Main" .. ext
end

local moduleCache = { }
local function try(moduleName, moduleType, doUpdate)
	local url = getUrl(moduleName, moduleType)
	local filePath = utilsFolder .. hash(url) .. ext

	if IF and IF(filePath) then
		local fn = loadstring(rf(filePath))
		if fn then
			moduleCache[moduleName] = fn
			return fn
		end
	end

	local gkey = utilGlobalKeys[moduleName]
	if gkey then
		local found = global[gkey]
		if found then
			if doUpdate then
				spawn(downloadModule, moduleName, true)
			end

			local fn = function() return found end
			moduleCache[moduleName] = fn
			return fn
		end
	end
end

local function updCheck(hash)
	local extFile = cacheFolder .. hash
	if IF(extFile) then
		local n = tonumber(rf(extFile))
		if n and tick() - n > expiryTime then
			pcall(recurviseDelete, extFile)
			pcall(recurviseDelete, utilsFolder .. hash .. ext)
		end
	end
end

function downloadModule(name, forceDownload)
	local moduleName, moduleType = getModuleInfo(name)
	if not forceDownload then
		local cached = moduleCache[moduleName]
		if cached then return cached end
	end

	local url = getUrl(moduleName, moduleType)
	local hash = hash(url)

	pcall(updCheck, hash)

	if not forceDownload then local ret = try(moduleName, moduleType, true) if ret then moduleCache[moduleName] = ret return ret end end
	local moduleContents = httpGet(url, nil, true)
	if not forceDownload then local ret = try(moduleName, moduleType, true) if ret then moduleCache[moduleName] = ret return ret end end

	local loadTest = loadstring(moduleContents)
	if loadTest then
		if not cacheDeleted then
			pcall(wf, utilsFolder .. hash .. ext, "-- " .. moduleName .. ext .."\n" .. moduleContents)
			pcall(wf, cacheFolder .. hash, tostring(tick()))
		end

		moduleCache[moduleName] = loadTest
		return loadTest
	else
		error("Module failed to load: " .. moduleContents, 0)
	end
end

local function bruteforceLoadModule(name)
	if typeof(name) ~= "string" then return end

	while true do
		local success, func = pcall(downloadModule, name)
		if success then
			return func
		end

		debugWarn("Downloading", name, "failed:", func)
		wait()

		if func:find("not found") then
			return function() return error(func, 0) end
		end
	end
end

local modules = { }
for module in utils do
	modules[#modules + 1] = module
end

freeze(modules)

local find = table.find
spawn(function()
	local function cacheModule(module)
		if cacheDeleted then return end
		pcall(downloadModule, module, true)
		if cacheDeleted then return end
		local s, f = pcall(bruteforceLoadModule, module)

		if s and find(preload, module) and not cacheDeleted then
			pcall(f)
		end
	end

	for i, module in modules do
		spawn(cacheModule, module)
	end
end)

spawn(function()
	canUseTimeout = pcall(re, { Url = "https://example.org", Method = "GET", Timeout = 5 })
end)

local returnCache = { }
local moduleResultCache = { }
local httpGetCache = { }
local cacheExpiry = 60 * 60 * 4

local floor = math.floor
local buzyCacheKeys = { }

local function httpCacheCode(ok, code)
	if not ok then return nil end

	local n = tonumber(code)
	if not n or n < 100 or n > 999 then
		n = 200
	end

	n = floor(n)
	if n < 200 or n >= 400 then return nil end

	return n
end

local function httpCacheFile(cacheKey)
	return httpCachePath .. hash(cacheKey) .. ".cache"
end

local function removeHttpCache(cacheKey)
	if DF then
		pcall(DF, httpCacheFile(cacheKey))
	end
end

local function writeHttpCache(cacheKey, body, status)
	if not wf or not mf then return end

	local path = httpCacheFile(cacheKey)
	local data = tostring(floor(tick())) .. "|" .. tostring(status) .. "\n" .. body

	pcall(mf, httpCacheFolder)
	pcall(wf, path, data)
end

local function readHttpCache(cacheKey)
	local path = httpCacheFile(cacheKey)
	if not IF or not rf or not IF(path) then return nil end

	local ok, data = pcall(rf, path)
	if not ok or typeof(data) ~= "string" then
		removeHttpCache(cacheKey)
		return nil
	end

	local separator = data:find("\n", 1, true)
	if not separator then
		removeHttpCache(cacheKey)
		return nil
	end

	local timestamp, status = data:sub(1, separator - 1):match("^(%d+)|(%d%d%d)$")
	timestamp = tonumber(timestamp)
	status = tonumber(status)

	if not timestamp or not status or status < 200 or status >= 400 then
		removeHttpCache(cacheKey)
		return nil
	end

	if timestamp <= 0 or timestamp > tick() + 86400 then
		removeHttpCache(cacheKey)
		return nil
	end

	if tick() - timestamp >= cacheExpiry then
		removeHttpCache(cacheKey)
		return nil
	end

	local body = data:sub(separator + 1)
	local entry = { timestamp, body, status }

	httpGetCache[cacheKey] = entry
	return entry
end

local function deleteHttpCache(cacheKey)
	httpGetCache[cacheKey] = nil
	removeHttpCache(cacheKey)
end

local inf = 1 / 0
local function getTimeout(headers, otherwise)
	local isT = typeof(headers) == "table"
	local t = tonumber(isT and headers.Timeout or 5)

	if isT then
		headers.Timeout = nil
	end
	
	return t and t <= 0 and inf or t or otherwise or 5, isT
end

local function httpPost(url, body, headers, retry, t)
	debugWarn("[HTTP POST]", url)
	
	local tries = 0
	local allowed = tonumber(retry) or retry == true and 1 / 0 or 1

	local r, s, c
	while tries <= allowed do
		tries += 1

		if re then
			r = re({ Url = url, Method = "POST", Body = body, Headers = headers, Timeout = canUseTimeout and t or nil })
			s = r.Success and r.StatusCode < 400
			c = r.StatusCode
			r = r.Body or ""
		else
			s, r = pcall(game.HttpPost, game, url, body)
		end

		if not retry or s then
			return r, s, c or s and 200 or 400
		end

		if tries <= allowed then
			wait()
		end
	end

	return r or "", s, c or s and 200 or 400
end

DEBUG.deletecache = deleteCache

local clone = function(t)
	local newT = { }
	for i, v in t do
		newT[i] = v
	end
	
	return newT
end

local function getSummary(table: { any })
	local function getStringSummary(str: string)
		local sum = #str
		for i = 1, sum do
			sum += str:byte(i)
		end
		
		return sum
	end
	
	local summary = 0
	for i, v in table do
		local iSum = 0
		local vSum = 0
		
		if tonumber(i) then
			iSum += tonumber(i) * 1024
		else
			iSum += getStringSummary(tostring(i)) * 1024
		end
		
		if tonumber(v) then
			vSum += tonumber(v) * 65536
		else
			vSum += getStringSummary(tostring(v)) * 65536
		end
		
		summary += iSum + vSum + 1
	end
	
	return ("%x"):format(summary)
end

local util = setmetatable({
	Download = function(self, name) if not self.Modules then error("Call via ':' next time!", 0) end return bruteforceLoadModule(name) end,
	DeleteCache = deleteCache,
	Modules = modules,
	Utililites = modules,
	Utils = modules,
	Debug = DEBUG,

	Load = function(self, key, ...)
		return key:sub(1, 4) == "http" and loadstring((self:HttpGet(key)))(...) or self[key](self, ...)
	end,

	HttpGetAsync = function(self, url, headers, retry, _cacheKey)
		if _cacheKey then
			buzyCacheKeys[_cacheKey] = true
		end
		
		headers = clone(headers or { })

		local t = getTimeout(headers, DEBUG.HTTP_GetTimeout)
		local a, b, c = self:CallWithTimeout(httpGet, t, url, headers, retry, t)
		if b == nil then
			a, b, c = "", false, 400
		end

		if _cacheKey then
			local status = httpCacheCode(b, c)
			if status then
				local body = typeof(a) == "string" and a or tostring(a or "")
				a, c = body, status
				httpGetCache[_cacheKey] = { floor(tick()), body, status }
				writeHttpCache(_cacheKey, body, status)
			end
			buzyCacheKeys[_cacheKey] = nil
		end

		return a, b, c
	end,
	HttpPostAsync = function(self, url, body, headers, retry)
		headers = clone(headers or { })
		
		local t = getTimeout(headers, DEBUG.HTTP_PostTimeout)
		local a, b, c = self:CallWithTimeout(httpPost, t, url, body, headers, retry, t)
		if b == nil then
			a, b, c = "", false, 400
		end

		return a, b, c
	end,
	HttpPost = function(self, ...)
		return self:HttpPostAsync(...)
	end,
	HttpGet = function(self, url, headers, retry)
		headers = clone(headers or { })
		
		local cacheKey = url .. getSummary(headers)
		local cached = httpGetCache[cacheKey]

		if cached and tick() - cached[1] >= cacheExpiry then
			deleteHttpCache(cacheKey)
			cached = nil
		end

		if not cached then
			cached = readHttpCache(cacheKey)
		end

		if cached then
			if not buzyCacheKeys[cacheKey] then
				spawn(self.HttpGetAsync, self, url, headers, retry, cacheKey)
			end

			return cached[2], true, cached[3]
		end

		httpGetCache[cacheKey] = nil
		return self:HttpGetAsync(url, headers, retry, cacheKey)
	end,
	CallWithTimeout = function(self, fn, tm, ...)
		return functionCallWithTimeout(fn, tm, ...)
	end,
}, freeze({
	__index = function(self, name)
		local safeName = name:gsub("[\n\r\f\t\0 ]", ""):lower()
		safeName = safeName:sub(1, 1):upper() .. safeName:sub(2)

		local c = returnCache[safeName]
		if c then return c end

		local retF = function(self, ...)
			local moduleName = getModuleInfo(name)
			local cached = moduleResultCache[moduleName]

			if cached then
				return unpack(cached, 1, cached.n)
			end

			local results = pack(self:Download(name)(...))
			moduleResultCache[moduleName] = results

			return unpack(results, 1, results.n)
		end

		returnCache[safeName] = retF

		return retF
	end,
	__newindex = error,
	__metatable = getmetatable(game)
}))

global[globalKey] = util

wait()

global.qHttpGet = function(url, headers)
	if typeof(headers) == "table" then
		headers.Timeout = nil
	else
		headers = { NoCache = true }
	end
	
	local noCache = not not headers.NoCache
	headers.NoCache = nil
	
	return util[noCache and "HttpGetAsync" or "HttpGet"](util, url, headers, true)
end

return util
