print("Test will run in a short bit...")

local testToIgnore
if isfile("ActorBridge/CrashReason.txt") then
	local crashReason = readfile("ActorBridge/CrashReason.txt")
	local cleaned = crashReason:gsub("\n\r\f\t \0", "")
	if cleaned ~= "NONE" then
		testToIgnore = cleaned

		warn("Previous test possible crash reason: " .. crashReason)		
		warn()

		task.wait(5)
	end
end

makefolder("ActorBridge")
writefile("ActorBridge/Test.txt", "")
writefile("ActorBridge/CrashReason.txt", "NONE")

local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local bridge = util:ActorBridge()
local timeout = 15

local function log(name, side, success, result)
	local text = name .. " [" .. side .. "]: " .. (success and "PASS" or "FAIL - " .. tostring(result));
	(success and print or warn)(text)
	appendfile("ActorBridge/Test.txt", text .. "\n")
end

local function finish(final)
	print()
	warn("=== " .. identifyexecutor() .. " actor bridge test results:")
	print("    " .. final)
	print("    You can also see test results in Workspace/ActorBridge/Test.txt")

	appendfile("ActorBridge/Test.txt", "\n" .. final)
	task.wait(5);
	(delfile or deletefile)("ActorBridge/CrashReason.txt")
end

if not run_on_actor or not get_comm_channel or not create_comm_channel then
	return finish("That executor does not support ActorBridge")
end

local newActor = game:FindFirstChildWhichIsA("Actor", true)
if not newActor then
	return finish("That game doesn't have any active actors!")
end

print("Running the test...")
print()
warn("===")
print()

local function runTest(name, client, actor)
	writefile("ActorBridge/CrashReason.txt", name)

	if name:gsub(" ", "") == testToIgnore then
		log(name, "Client", false, "Test skipped because it caused a crash last time")
		log(name, "Actor", false, "Test skipped because it caused a crash last time")
		return false
	end

	local newBridge = bridge.new(newActor)
	local marker = "ActorBridge/Test_" .. tostring(newBridge.ID)
	local clientDone, actorDone = false, false
	local clientResult, actorResult
	local clientSuccess, actorSuccess

	pcall(function()
		(deletefile or delfile)(marker)
	end)

	task.spawn(function()
		clientSuccess, clientResult = pcall(client, newBridge)
		clientDone = true
	end)

	run_on_actor(newActor, [[
local function test(id)
local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()
local bridge = util:ActorBridge().new(id)

]] .. actor .. [[
end

local id, name = ...
local s, e = pcall(test, id)
local result = s and e ~= false and "PASS" or "FAIL - " .. tostring(e)
local text = name .. " [Actor]: " .. result;
(s and e and print or warn)(text)
appendfile("ActorBridge/Test.txt", text .. "\n")
writefile("ActorBridge/Test_" .. tostring(id), result)
]], newBridge.ID, name)

	local start = os.clock()

	while not clientDone or not actorDone do
		if os.clock() - start > timeout then
			break
		end

		if isfile(marker) then
			actorDone = true
			actorResult = readfile(marker)
			actorSuccess = actorResult:find("PASS")
		end

		task.wait()
	end

	if not clientDone then
		clientSuccess, clientResult = false, "Timeout"
	end

	if not actorDone then
		actorSuccess, actorResult = false, "Timeout"
	end

	log(name, "Client", clientSuccess and clientResult ~= false, clientResult)

	pcall(function()
		(deletefile or delfile)(marker)
	end)

	newActor:Destroy()

	return clientSuccess and clientResult ~= false and actorSuccess
end

local tests = {
	{
		"Basic Connection Test",
		function(bridge)
			bridge:AwaitConnection()
			assert(bridge.Connected)
			return true
		end,
		[[
			bridge:AwaitConnection()
			assert(bridge.Connected)
			return true
		]]
	},
	{
		"Client To Actor Transfer",
		function(bridge)
			bridge:AwaitConnection()
			bridge:Fire("Hello", 123, true, { Value = "Client" })
			return true
		end,
		[[
			local received = false
			bridge.Event.Event:Connect(function(a, b, c, d)
				assert(a == "Hello")
				assert(b == 123)
				assert(c == true)
				assert(type(d) == "table" and d.Value == "Client")
				received = true
			end)

			bridge:AwaitConnection()

			local start = os.clock()
			while not received and os.clock() - start < 5 do
				task.wait()
			end

			assert(received, "Client message was not received")
			return true
		]]
	},
	{
		"Actor To Client Transfer",
		function(bridge)
			local received = false

			bridge.Event.Event:Connect(function(a, b, c, d)
				assert(a == "Hello")
				assert(b == 456)
				assert(c == false)
				assert(type(d) == "table" and d.Value == "Actor")
				received = true
			end)

			bridge:AwaitConnection()

			local start = os.clock()
			while not received and os.clock() - start < 5 do
				task.wait()
			end

			assert(received, "Actor message was not received")
			return true
		end,
		[[
			bridge:AwaitConnection()
			bridge:Fire("Hello", 456, false, { Value = "Actor" })
			return true
		]]
	},
	{
		"Rapid Bidirectional Transfer",
		function(bridge)
			local received = 0

			bridge.Event.Event:Connect(function(id, value)
				assert(value == id * 2)
				received = received + 1
			end)

			bridge:AwaitConnection()

			for i = 1, 100 do
				bridge:Fire(i, i * 2)
			end

			local start = os.clock()
			while received < 100 and os.clock() - start < 5 do
				task.wait()
			end

			assert(received == 100, "Missing client messages: " .. received .. "/100")
			return true
		end,
		[[
			bridge:AwaitConnection()

			local received = 0

			bridge.Event.Event:Connect(function(id, value)
				assert(value == id * 2)
				received = received + 1
			end)

			for i = 1, 100 do
				bridge:Fire(i, i * 2)
			end

			local start = os.clock()
			while received < 100 and os.clock() - start < 5 do
				task.wait()
			end

			assert(received == 100, "Missing actor messages: " .. received .. "/100")
			return true
		]]
	},

	{
		"Client Invoke Test",
		function(bridge)
			local ready = false

			bridge.Event.Event:Connect(function(message)
				if message == "__READY" then
					ready = true
				end
			end)

			bridge:AwaitConnection()

			local start = os.clock()
			while not ready and os.clock() - start < 5 do
				task.wait()
			end

			assert(ready, "Actor readiness timeout")

			bridge:Fire("__ACK")

			local a, b, c = bridge:Invoke(10, 20)

			assert(a == 30)
			assert(b == "Success")
			assert(c == true)

			return true
		end,
		[[
			local acknowledged = false

			bridge.Event.Event:Connect(function(message)
				if message == "__ACK" then
					acknowledged = true
				end
			end)

			bridge:AwaitConnection()

			bridge.OnInvoke = function(a, b)
				return a + b, "Success", true
			end

			local start = os.clock()
			while not acknowledged and os.clock() - start < 5 do
				bridge:Fire("__READY")
				task.wait(0.1)
			end

			assert(acknowledged, "Client acknowledgement timeout")
			return true
		]]
	},

	{
		"Actor Invoke Test",
		function(bridge)
			local ready = false

			bridge.Event.Event:Connect(function(message)
				if message == "__READY" then
					ready = true
				end
			end)

			bridge.OnInvoke = function(a, b)
				return a * b, "Actor"
			end

			bridge:AwaitConnection()

			local start = os.clock()
			while not ready and os.clock() - start < 5 do
				task.wait()
			end

			assert(ready, "Actor readiness timeout")

			bridge:Fire("__ACK")
			return true
		end,
		[[
			local acknowledged = false

			bridge.Event.Event:Connect(function(message)
				if message == "__ACK" then
					acknowledged = true
				end
			end)

			bridge:AwaitConnection()

			local start = os.clock()
			while not acknowledged and os.clock() - start < 5 do
				bridge:Fire("__READY")
				task.wait(0.1)
			end

			assert(acknowledged, "Client acknowledgement timeout")

			local a, b = bridge:Invoke(6, 7)

			assert(a == 42)
			assert(b == "Actor")

			return true
		]]
	},
	{
		"Invoke Error Propagation",
		function(bridge)
			bridge.OnInvoke = function()
				error("Expected Invoke Error")
			end

			bridge:AwaitConnection()

			local success, result = pcall(function()
				bridge:Invoke()
			end)

			assert(not success, "Invoke should have propagated an error")
			assert(string.find(tostring(result), "Expected Invoke Error"), tostring(result))

			return true
		end,
		[[
			bridge.OnInvoke = function()
				error("Expected Invoke Error")
			end
			
			local success, result = pcall(function()
				bridge:Invoke()
			end)
			
			bridge:AwaitConnection()

			assert(not success, "Invoke should have propagated an error")
			assert(string.find(tostring(result), "Expected Invoke Error"), tostring(result))

			return true
		]]
	},
	{
		"Multiple Concurrent Invokes",
		function(bridge)
			bridge:AwaitConnection()

			bridge.OnInvoke = function(id)
				task.wait(math.random() * 0.25)
				return id, id * 2
			end

			local completed = 0
			local failed = nil

			for i = 1, 20 do
				task.spawn(function()
					local success, a, b = pcall(function()
						return bridge:Invoke(i)
					end)

					if not success or a ~= i or b ~= i * 2 then
						failed = "Incorrect invoke result for " .. i
					end

					completed = completed + 1
				end)
			end

			local start = os.clock()
			while completed < 20 and os.clock() - start < 10 do
				task.wait()
			end

			assert(completed == 20, "Concurrent invokes timed out")
			assert(not failed, failed)

			return true
		end,
		[[
			bridge:AwaitConnection()

			bridge.OnInvoke = function(id)
				task.wait(math.random() * 0.25)
				return id, id * 2
			end

			local completed = 0
			local failed = nil

			for i = 1, 20 do
				task.spawn(function()
					local success, a, b = pcall(function()
						return bridge:Invoke(i)
					end)

					if not success or a ~= i or b ~= i * 2 then
						failed = "Incorrect invoke result for " .. i
					end

					completed = completed + 1
				end)
			end

			local start = os.clock()
			while completed < 20 and os.clock() - start < 10 do
				task.wait()
			end

			assert(completed == 20, "Concurrent invokes timed out")
			assert(not failed, failed)

			return true
		]]
	},
	{
		"Nil Argument Preservation",
		function(bridge)
			bridge.OnInvoke = function(...)
				local args = table.pack(...)
				assert(args.n == 5)
				assert(args[1] == "A")
				assert(args[2] == nil)
				assert(args[3] == "C")
				assert(args[4] == nil)
				assert(args[5] == "E")
				return "OK"
			end

			bridge:AwaitConnection()

			assert(bridge:Invoke("A", nil, "C", nil, "E") == "OK")
			return true
		end,
		[[
			bridge.OnInvoke = function(...)
				local args = table.pack(...)
				assert(args.n == 5)
				assert(args[1] == "A")
				assert(args[2] == nil)
				assert(args[3] == "C")
				assert(args[4] == nil)
				assert(args[5] == "E")
				return "OK"
			end
			
			bridge:AwaitConnection()

			local args = table.pack(bridge:Invoke("A", nil, "C", nil, "E"))

			assert(args.n == 1 and args[1] == "OK")
			return true
		]]
	},
	{
		"Large Data Transfer",
		function(bridge)
			bridge:AwaitConnection()

			local data = string.rep("ActorBridge_Test", 10000)
			local received = false

			bridge.Event.Event:Connect(function(value)
				assert(value == data)
				received = true
			end)

			bridge:Fire(data)

			local start = os.clock()
			while not received and os.clock() - start < 10 do
				task.wait()
			end

			assert(received, "Large message was not received")
			return true
		end,
		[[
			bridge:AwaitConnection()

			local data = string.rep("ActorBridge_Test", 10000)
			bridge:Fire(data)

			return true
		]]
	}
}

local passed = 0

for _, test in tests do
	local success = runTest(unpack(test))

	if success then
		passed += 1
	end

	task.wait(1)
end

finish("Completed: " .. passed .. "/" .. #tests .. " tests passed")
