local testToIgnore
if isfile("ActorBridge/CrashReason.txt") then
	local crashReason = readfile("ActorBridge/CrashReason.txt")
	local cleaned = crashReason:gsub("[\n\r\f\t %z]", "")
	if cleaned ~= "NONE" then
		testToIgnore = cleaned

		warn("⚠️ Previous test may have crashed: " .. crashReason)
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
local timeout = 8

local passes, fails, skipped = 0, 0, 0

local function log(name, success, result)
	local text

	if success == nil then
		skipped += 1
		text = "⏺️ " .. name .. (result and " • " .. tostring(result) or "")
		print(text)
	elseif success then
		passes += 1
		text = "✅ " .. name
		print(text)
	else
		fails += 1
		text = "⛔ " .. name .. " failed: " .. tostring(result or "Unknown error")
		warn(text)
	end

	appendfile("ActorBridge/Test.txt", text .. "\n")
end

local function finish(message)
	local total = passes + fails
	local rate = total > 0 and math.round(passes / total * 100) or 0

	if message then
		warn("⚠️ " .. message)
		appendfile("ActorBridge/Test.txt", "⚠️ " .. message .. "\n")
	end

	print("\n")
	print("ActorBridge Summary")

	if total > 0 then
		print("✅ Tested with a " .. rate .. "% success rate (" .. passes .. " out of " .. total .. ")")
	else
		print("⚠️ No tests were completed")
	end

	print("⛔ " .. fails .. " tests failed")
	if skipped > 0 then
		print("⏺️ " .. skipped .. " tests skipped")
	end
	print("Results saved to ActorBridge/Test.txt")

	appendfile("ActorBridge/Test.txt", "\nActorBridge Summary\n")
	if total > 0 then
		appendfile("ActorBridge/Test.txt", "✅ Tested with a " .. rate .. "% success rate (" .. passes .. " out of " .. total .. ")\n")
	else
		appendfile("ActorBridge/Test.txt", "⚠️ No tests were completed\n")
	end
	appendfile("ActorBridge/Test.txt", "⛔ " .. fails .. " tests failed\n")
	if skipped > 0 then
		appendfile("ActorBridge/Test.txt", "⏺️ " .. skipped .. " tests skipped\n")
	end

	task.wait(5);
	(delfile or deletefile)("ActorBridge/CrashReason.txt")
end

print("\n")
print("ActorBridge Stress Test")
print("✅ - Pass, ⛔ - Failed, ⏺️ - Skipped\n")
appendfile("ActorBridge/Test.txt", "ActorBridge Stress Test\n✅ - Pass, ⛔ - Failed, ⏺️ - Skipped\n\n")

if not run_on_actor or not get_comm_channel or not create_comm_channel then
	return finish("That executor does not support ActorBridge")
end

local newActor = game:FindFirstChildWhichIsA("Actor", true)
if not newActor then
	return finish("That game doesn't have any active actors!")
end

local function runTest(name, client, actor)
	writefile("ActorBridge/CrashReason.txt", name)

	if name:gsub(" ", "") == testToIgnore then
		log(name, nil, "Skipped because it caused a crash last time")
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

	local actorCallSuccess, actorCallError = pcall(function()
		run_on_actor(newActor, [[
			local function test(id)
				local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
				local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()
				local bridge = util:ActorBridge().new(id)

				]] .. actor .. [[
			end

			local id = ...
			local s, e = pcall(test, id)
			local result = s and e ~= false and "PASS" or "FAIL - " .. tostring(e)
			writefile("ActorBridge/Test_" .. tostring(id), result)
]], newBridge.ID)
	end)

	if not actorCallSuccess then
		actorDone = true
		actorResult = "FAIL - " .. tostring(actorCallError)
		actorSuccess = false
	end

	local start = os.clock()

	while not clientDone or not actorDone do
		if os.clock() - start > timeout then
			break
		end

		if not actorDone and isfile(marker) then
			actorDone = true
			actorResult = readfile(marker)
			actorSuccess = actorResult == "PASS"
		end

		task.wait()
	end

	if not clientDone then
		clientSuccess, clientResult = false, "Timeout"
	end

	if not actorDone then
		actorSuccess, actorResult = false, "Timeout"
	end

	local clientOk = clientSuccess == true and clientResult ~= false
	local actorOk = actorSuccess == true
	local success = clientOk and actorOk

	if success then
		log(name, true)
	else
		local reasons = {}

		if not clientOk then
			local reason = clientSuccess and "Test returned false" or tostring(clientResult or "Unknown error")
			table.insert(reasons, "Client: " .. reason)
		end

		if not actorOk then
			local reason = actorResult and actorResult:gsub("^FAIL %- ", "") or "Unknown error"
			table.insert(reasons, "Actor: " .. reason)
		end

		log(name, false, table.concat(reasons, "; "))
	end

	pcall(function()
		(deletefile or delfile)(marker)
	end)

	return success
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
			while received < 100 and os.clock() - start < 7.5 do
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
			while received < 100 and os.clock() - start < 7.5 do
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
		"Synced Table - Normal Bidirectional Test",
		function(channel)
			local synced = bridge.newSyncedTable(channel, {
				[1] = "first",
				[2] = "second",
				Seed = "client-seed",
				Nested = { Value = 17 },
				RemoveFromClient = "delete-me"
			})

			task.wait(0.08)

			synced.ClientValue = "client-update"
			synced.ClientNested = { Value = "client-nested" }
			synced.RemoveFromClient = nil

			local start = os.clock()
			while not synced.ActorReady and os.clock() - start < 10 do
				task.wait()
			end

			assert(synced.ActorReady == true, "Actor did not finish the synced-table test")
			assert(synced.ActorValue == "actor-update", "Actor value was not replicated to the client")
			assert(synced.ActorNumber == 456, "Actor number was not replicated to the client")
			assert(type(synced.ActorNested) == "table" and synced.ActorNested.Value == "actor-nested", "Actor table value was not replicated")
			assert(synced.RemoveFromActor == nil, "Actor-side deletion was not replicated")
			assert(synced.ClientAck == true, "Actor did not acknowledge the client updates")
			assert(synced.RemoveFromClient == nil, "Client-side deletion was not retained")
			assert(#synced == 2, "Synced table length did not match the initial array")

			local foundActorValue = false
			for key, value in synced do
				if key == "ActorValue" and value == "actor-update" then
					foundActorValue = true
				end
			end
			assert(foundActorValue, "Synced table iteration did not expose replicated keys")

			return true
		end,
		[[
			local synced = bridge:AwaitSyncedTable()

			assert(synced.Seed == "client-seed", "Initial string value was not synchronized")
			assert(type(synced.Nested) == "table" and synced.Nested.Value == 17, "Initial nested table was not synchronized")
			assert(#synced == 2, "Initial array length was not synchronized")

			local start = os.clock()
			while not (
				synced.ClientValue == "client-update"
				and type(synced.ClientNested) == "table"
				and synced.ClientNested.Value == "client-nested"
				and synced.RemoveFromClient == nil
			) and os.clock() - start < 10 do
				task.wait()
			end

			assert(synced.ClientValue == "client-update", "Client string update was not received")
			assert(synced.ClientNested.Value == "client-nested", "Client table update was not received")
			assert(synced.RemoveFromClient == nil, "Client-side deletion was not received")

			synced.ActorValue = "actor-update"
			synced.ActorNumber = 456
			synced.ActorNested = { Value = "actor-nested" }
			synced.RemoveFromActor = "delete-me"

			task.wait(0.08)
			synced.RemoveFromActor = nil
			synced.ClientAck = true
			synced.ActorReady = true

			return true
		]]
	},
	{
		"Synced Table - Stress Test (Bulk Updates and Deletions)",
		function(channel)
			local count = 64
			local synced = bridge.newSyncedTable(channel, {})

			task.wait(0.08)
			synced.StressStart = true

			for i = 1, count do
				synced["Client_" .. i] = {
					Index = i,
					Payload = string.rep("C", 96) .. tostring(i)
				}
			end
			synced.ClientStressSent = true

			local start = os.clock()
			while not synced.ActorStressValidated and os.clock() - start < 12 do
				task.wait()
			end

			assert(synced.ActorStressValidated == true, "Actor did not validate the bulk client updates")

			for i = 1, count do
				local value = synced["Actor_" .. i]
				assert(type(value) == "table", "Missing actor stress entry " .. i)
				assert(value.Index == i, "Incorrect actor stress index " .. i)
				assert(value.Payload == string.rep("A", 96) .. tostring(i), "Corrupt actor stress payload " .. i)
			end

			for i = 2, count, 2 do
				synced["Client_" .. i] = nil
			end
			
			synced.ClientDeletesSent = true

			start = os.clock()
			while not synced.ActorDeletesDone and os.clock() - start < 8 do
				task.wait()
			end

			assert(synced.ActorDeletesDone == true, "Actor did not finish the deletion stress phase")

			for i = 1, count do
				local clientValue = synced["Client_" .. i]
				local actorValue = synced["Actor_" .. i]

				if i % 2 == 0 then
					assert(clientValue == nil, "Client deletion was not replicated for entry " .. i)
					assert(actorValue == nil, "Actor deletion was not replicated for entry " .. i)
				else
					assert(type(clientValue) == "table" and clientValue.Index == i, "Odd client entry was changed unexpectedly: " .. i)
					assert(type(actorValue) == "table" and actorValue.Index == i, "Odd actor entry was changed unexpectedly: " .. i)
				end
			end

			return true
		end,
		[[
			local count = 64
			local synced = bridge:AwaitSyncedTable()

			local start = os.clock()
			while not synced.StressStart and os.clock() - start < 8 do
				task.wait()
			end
			assert(synced.StressStart == true, "Client did not start the stress test")

			for i = 1, count do
				synced["Actor_" .. i] = {
					Index = i,
					Payload = string.rep("A", 96) .. tostring(i)
				}
			end
			synced.ActorStressReady = true

			local function hasAllClientEntries()
				for i = 1, count do
					local value = synced["Client_" .. i]
					if type(value) ~= "table" or value.Index ~= i or value.Payload ~= string.rep("C", 96) .. tostring(i) then
						return false
					end
				end
				return true
			end

			start = os.clock()
			while (not synced.ClientStressSent or not hasAllClientEntries()) and os.clock() - start < 12 do
				task.wait()
			end

			assert(synced.ClientStressSent == true, "Client did not finish sending its stress entries")
			assert(hasAllClientEntries(), "One or more client stress entries were missing or corrupted")

			synced.ActorStressValidated = true

			start = os.clock()
			while not synced.ClientDeletesSent and os.clock() - start < 8 do
				task.wait()
			end
			assert(synced.ClientDeletesSent == true, "Client did not start the deletion phase")

			for i = 2, count, 2 do
				assert(synced["Client_" .. i] == nil, "Client deletion was not received for entry " .. i)
				synced["Actor_" .. i] = nil
			end

			synced.ActorDeletesDone = true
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

for _, test in tests do
	runTest(unpack(test))
	task.wait(1)
end

finish()
