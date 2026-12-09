local env = getfenv()
local function g(n)
	return env[n]
end

local global = (g("getgenv") or function() return _G end)()

if global.DesyncLib then
	return global.DesyncLib
end

local GITHUB = "https://raw.githubusercontent.com/Its-Kawi/"
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = GITHUB .. "Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local physics = util:Physics()
local spoofer = physics.Spoofer
local clock = util:Event().Clock

if global.DesyncLib then
	return global.DesyncLib
end

local plrSpoofer = spoofer:SpoofPlayer()
plrSpoofer.Enabled = false

local rs = game:GetService("RunService")

local library = {
	Enabled = false,
	Delay = 1,
	RandomLagTime = 0,
	Show = false,
	DontResetValues = false,
	ClearHistoryOnDeath = true,
	
	OverrideVelocity = nil,
	OverrideRotVelocity = nil,
	
	Physics = physics,
	Spoofer = spoofer,
	PlayerSpoofer = plrSpoofer,
}

local insert, remove, clear = table.insert, table.remove, table.clear
local tick = tick
local wait = task.wait
local random = math.random
local workspace = workspace

local plr = game:GetService("Players").LocalPlayer
local fakeHrp = Instance.new("Part")
fakeHrp.Transparency = 0.5
fakeHrp.CanCollide = false
fakeHrp.CanTouch = false
fakeHrp.CanQuery = false
fakeHrp.Anchored = true
fakeHrp.Name = "Desync display"

local history = { }
local historyHead = 1
local historyTail = 0

local function clearHistory()
	clear(history)
	historyHead = 1
	historyTail = 0
end

local function makeRecord(hrp)
	historyTail += 1
	history[historyTail] = { hrp.CFrame, hrp.AssemblyLinearVelocity, hrp.AssemblyAngularVelocity, tick() }
end

local parent = workspace:FindFirstChildOfClass("Terrain") or workspace
local resetState = false

if parent == workspace then
	local con; con = workspace.DescendantAdded:Connect(function(ch)
		if ch:IsA("Terrain") then
			parent = ch
			con:Disconnect()
		end
	end)
end

task.spawn(function()
	while true do
		local random = random()
		if random * library.RandomLagTime > 0 then
			local start = tick()
			while tick() - start < random * library.RandomLagTime do
				wait()
			end
		end
		
		while true do
			local _, skip = clock:Wait()
			if skip then continue end
			
			if historyHead > historyTail or library.Delay <= 0 then
				if not library.Enabled and not resetState then
					resetState = true
					fakeHrp.Parent = nil

					if not library.DontResetValues then
						plrSpoofer.CFrame, plrSpoofer.Velocity, plrSpoofer.RotVelocity = nil, nil, nil
					end
				end

				break
			end

			local record
			local now = tick()

			while historyHead <= historyTail do
				local candidate = history[historyHead]

				if candidate[4] + library.Delay < now then
					history[historyHead] = nil
					historyHead += 1
					record = candidate
				else
					break
				end
			end

			if record then
				plrSpoofer.CFrame = record[1]
				plrSpoofer.Velocity = library.OverrideVelocity or record[2]
				plrSpoofer.RotVelocity = library.OverrideRotVelocity or record[3]

				if library.Show then
					fakeHrp.CFrame = record[1]
					fakeHrp.Parent = parent
				elseif fakeHrp.Parent then
					fakeHrp.Parent = nil
				end
			end

			if historyHead > historyTail then
				historyHead = 1
				historyTail = 0
			end
		end
	end
end)

rs.RenderStepped:Connect(function()
	if library.Enabled then
		plrSpoofer.Enabled = true
		
		if library.Delay > 0 then	
			local hrp = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				resetState = false
				
				if library.Show then
					fakeHrp.Size = hrp.Size
				end
				
				makeRecord(hrp)
			elseif library.ClearHistoryOnDeath then
				clearHistory()
			end
		else
			clearHistory()
		end
	end
end)

global.DesyncLib = library
return library
