local global = (getfenv().getgenv or function() return _G end)()
local key = "EditableCursorLib"

if global[key] then
	return global[key]
end

local base = "111611945515467"

local BASE_DECREASE, BIG_DECREASE = 1, 4 -- fixes pixels being weird

local BASE = 128 - BASE_DECREASE
local BIG = 196 - BIG_DECREASE

local EFFECTS = { -- Order, ID, Name, Is Pixelated, Size, Put Behind Base, Default Color | nil
	-- There gonna be +1 order skip for each new category

	GlitchyGlow = { 1, "109237646553064", "Glitchy Glow", true, BIG, true, nil },
	Glitch = { 2, "137064778284738", "Glitch", true, BASE, false, nil },
	GlitchyOutline = { 3, "100747681027577", "Inside Glitchy Outline", true, BASE, false, nil },
	SmallGlitch = { 4, "115837731276292", "Small Glitch", true, BASE, false, nil },

	Glow = { 6, "111303583666486", "Glow", false, BIG, true, nil },
	CenteredGlow = { 7, "117156608404145", "Centered Glow", false, BASE, false, nil },
	InsideGlow = { 8, "82284124866450", "Inside Glow", false, BASE, false, nil },

	Outline = { 10, "137779358107707", "Outline", false, BIG, true, Color3.new(0, 0, 0) },
	CenteredOutline = { 11, "107008327010804", "Centered Outline", false, BASE, false, nil },
	InsideOutline = { 12, "89472362438218", "Inside Outline", false, BASE, false, Color3.new(0, 0, 0) },

	GradientTop = { 14, "125702466733350", "Top Gradient", false, BASE, false, nil },
	GradientBottom = { 15, "78860595216966", "Bottom Gradient", false, BASE, false, nil },

	Normal3D = { 17, "105926903515772", "3D", false, BASE, false, Color3.new(1, 1, 1) },
	Blurred3D = { 18, "110410299371403", "Blurred 3D", false, BASE, false, Color3.new(1, 1, 1) },
	Metallic3D = { 19, "136384212097552", "Metallic 3D", false, BASE, false, Color3.new(1, 1, 1) }
}

BASE += BASE_DECREASE
BIG += BIG_DECREASE

for i, v in EFFECTS do
	local ratio = v[5] / BASE
	v[5] = UDim2.fromScale(ratio, ratio)
end

local plrs = game:GetService("Players")
local plr = plrs.LocalPlayer or plrs.PlayerAdded:Wait()

local cursorsGUI = Instance.new("ScreenGui")
task.spawn(function()
	cursorsGUI.Parent = getfenv().gethui and getfenv().gethui() or game:GetService("CoreGui") or plr:WaitForChild("PlayerGui")
end)

pcall(function()
	cursorsGUI.OnTopOfCoreBlur = true
end)

cursorsGUI.IgnoreGuiInset = false
cursorsGUI.ResetOnSpawn = false
cursorsGUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
cursorsGUI.DisplayOrder = 2147483647
cursorsGUI.Name = "Editable Cursor Library"

local cursor = Instance.new("CanvasGroup", cursorsGUI)
cursor.BackgroundTransparency = 1
cursor.AnchorPoint = Vector2.new(0.25, 0.25)
cursor.Size = UDim2.fromOffset(50, 50) -- that gonna be variable + actual size gonna be x2 smaller
cursor.Name = "Cursor Holder"

local cursorDefault = Instance.new("Frame") do
	cursorDefault.BackgroundTransparency = 1
	cursorDefault.AnchorPoint = Vector2.new(0.5, 0.5)
	cursorDefault.Size = UDim2.fromScale(0.5, 0.5)
	cursorDefault.Position = cursorDefault.Size
	cursorDefault.Visible = false
	cursorDefault.Name = "Cursor"

	local baseImage = Instance.new("ImageLabel", cursorDefault)
	baseImage.BackgroundTransparency = 1
	baseImage.AnchorPoint = Vector2.new(0.5, 0.5)
	baseImage.Size = UDim2.fromScale(1, 1)
	baseImage.Position = UDim2.fromScale(0.5, 0.5)
	baseImage.Image = "rbxassetid://" .. base
	baseImage.ZIndex = 0
	baseImage.Name = "Cursor Image"

	local baseInfront = Instance.new("Frame", cursorDefault)
	baseInfront.Size = UDim2.fromScale(1, 1)
	baseInfront.BackgroundTransparency = 1
	baseInfront.ZIndex = 1
	baseInfront.Name = "Infront"

	local baseBehind = baseInfront:Clone()
	baseBehind.Parent = cursorDefault
	baseBehind.ZIndex = -1
	baseBehind.Name = "Behind"
end

local setmetatable = setmetatable
local insert = table.insert
local find = table.find
local remove = table.remove
local rawset = rawset

local c3n = Color3.new
local v2 = Vector2.new
local U2s = UDim2.fromScale
local U2o = UDim2.fromOffset

local rmd = Enum.ResamplerMode.Default
local rmp = Enum.ResamplerMode.Pixelated

local clamp = math.clamp
local max = math.max

local function createEffect(effectName)
	local effectData = EFFECTS[effectName]
	local image = Instance.new("ImageLabel")
	image.BackgroundTransparency = 1
	image.AnchorPoint = v2(0.5, 0.5)
	image.Image = "rbxassetid://" .. effectData[2]
	image.Name = effectData[3]
	image.ResampleMode = effectData[4] and rmp or rmd
	image.Size = effectData[5]
	image.Position = U2s(0.5, 0.5)

	return image, effectData[6], effectData[7], effectData[3]
end

local defaultEffectOptions = {
	Order = 0,
	Color = c3n(1, 1, 1),
	Transparency = 0,
	Visible = true,

	Destroy = function(self)
		self.Destroyed = true
		self.Effect:Destroy()

		if self.Cursor then
			local cursorEffects = self.Cursor.Effects
			local me = find(cursorEffects, self)
			if me then
				remove(cursorEffects, me)
			end
		end

		return self
	end,

	Refresh = function(self)
		local eff = self.Effect
		local visible = self.Visible
		local trans = clamp(self.Transparency, 0, 1)

		eff.Visible = visible
		if not visible or trans == 1 then return end

		eff.ImageColor3 = self.Color
		eff.ImageTransparency = trans
		eff.ZIndex = self.Order
	end
}

local function newEffect(effectName, options)
	local options = options or { }	
	local effect, putBehind, defaultColor, name = createEffect(effectName)

	if options.Color == nil then
		options.Color = defaultColor or defaultEffectOptions.Color
	end

	for i, v in defaultEffectOptions do
		if options[i] == nil then
			options[i] = v
		end
	end

	options.NameShort = effectName
	options.Name = name
	options.Effect = effect
	options.PutBehind = putBehind
	options.Destroyed = false

	return options
end

local cursorProxyData = { }
local maxBit32 = (2 ^ 31) - 1
local biggestPriority = -maxBit32 - 1
local activeQueue : { [number]: { } } = { }

local function updateBiggestPriority()
	local biggest = -maxBit32 - 1
	for priority, queue in activeQueue do
		if #queue > 0 then
			biggest = max(biggest, priority)
		end
	end

	biggestPriority = biggest
end

local CursorBase = {
	Destroy = function(proxy)
		local data = cursorProxyData[proxy]
		if not data then return end

		local queue = activeQueue[data._Priority]
		if queue then
			local index = find(queue, proxy)
			if index then
				remove(queue, index)
			end
			if #queue == 0 then
				activeQueue[data._Priority] = nil
			end
		end

		data.Active = false
		data.Destroyed = true
		data.Frame:Destroy()
		cursorProxyData[proxy] = nil
		updateBiggestPriority()
	end
}

for i, v in EFFECTS do
	CursorBase[i] = function(self, options)
		local effect = newEffect(i, options)
		if effect.Destroyed then return end

		effect.Effect.Parent = self.Frame[effect.PutBehind and "Behind" or "Infront"]
		effect.Cursor = self

		insert(self.Effects, effect)

		return self
	end
end

local cursorBase = {
	__index = function(self, index)
		local self = cursorProxyData[self]
		if not self then return end

		local ret = CursorBase[index]
		if ret == nil then ret = self[index] end

		return ret
	end,
	__metatable = "Editable Cursor",
	__tostring = "Cursor",
	__newindex = function(proxy, index, value)
		local data = cursorProxyData[proxy]
		if not data then return end

		if index == "Priority" then
			local oldPriority = data._Priority
			local newPriority = clamp(value, -maxBit32, maxBit32)
			data.Priority = newPriority

			if data.Active then
				local oldQueue = activeQueue[oldPriority]
				if oldQueue then
					local oldIndex = find(oldQueue, proxy)
					if oldIndex then remove(oldQueue, oldIndex) end
					if #oldQueue == 0 then activeQueue[oldPriority] = nil end
				end

				local newQueue = activeQueue[newPriority] or { }
				activeQueue[newPriority] = newQueue
				local existing = find(newQueue, proxy)
				if existing then remove(newQueue, existing) end
				insert(newQueue, 1, proxy)
			end

			data._Priority = newPriority
		elseif index == "Active" then
			local active = not not value and not data.Destroyed
			data.Active = active

			if active then
				local priority = data.Priority
				local queue = activeQueue[priority] or { }
				activeQueue[priority] = queue
				local existing = find(queue, proxy)
				if existing then remove(queue, existing) end
				insert(queue, 1, proxy)
				data._Priority = priority
			else
				local oldQueue = activeQueue[data._Priority]
				if oldQueue then
					local oldIndex = find(oldQueue, proxy)
					if oldIndex then remove(oldQueue, oldIndex) end
					if #oldQueue == 0 then activeQueue[data._Priority] = nil end
				end
				data.Frame.Visible = false
			end
		else
			data[index] = value
		end

		if index == "Priority" or index == "Active" then
			updateBiggestPriority()
		end
	end
}

local cursorLib = {
	new = function(effects)
		local newCursor = cursorDefault:Clone()
		newCursor.Parent = cursor

		local proxy = newproxy(true)
		local meta = getmetatable(proxy)
		local cursorData = {
			Active = false,
			Destroyed = false,

			Transparency = 0,

			Priority = 0,
			_Priority = 0,

			Size = 20, -- in pixels

			Centered = false,
			Effects = effects or { },

			Frame = newCursor,
			CursorImage = newCursor:FindFirstChildOfClass("ImageLabel"),
			Color = c3n(1, 1, 1),

			Image = "",
			Blurry = false
		}

		cursorProxyData[proxy] = cursorData
		for i, v in cursorBase do
			meta[i] = v
		end


		local effects = proxy.Effects
		for i = #effects, 1, -1 do
			local v = effects[i]
			if not v.Destroyed then
				v.Effect.Parent = newCursor[v.PutBehind and "Behind" or "Infront"]
				v.Cursor = proxy
			else
				remove(effects, i)
			end
		end

		return proxy
	end,
	SetActive = function(self, cursor, active)
		cursor.Active = false

		if active or active == nil then
			cursor.Active = true
		end

		return cursor
	end,

	Effects = { }
}

for i, v in EFFECTS do
	cursorLib[i] = function(self, options)
		return newEffect(i, options)
	end

	cursorLib.Effects[i] = table.freeze({ Order = v[1], Name = v[2], })
end

task.spawn(function() -- HANDLE CURSORS
	local mouse = plr:GetMouse()
	local guiServ = game:GetService("GuiService")
	local uis = game:GetService("UserInputService")

	local windowActive = true
	local mouseActive = true

	uis.WindowFocused:Connect(function()
		windowActive = true
		mouseActive = true
	end)

	uis.WindowFocusReleased:Connect(function()
		windowActive = false
	end)

	local uitmv = Enum.UserInputType.MouseMovement
	uis.InputBegan:Connect(function(inp)
		if inp.UserInputType == uitmv then
			mouseActive = true
		end
	end)

	uis.InputEnded:Connect(function(inp)
		if inp.UserInputType == uitmv then
			mouseActive = false
		end
	end)

	local lastCursor, lastImage, lastBlurry
	local function refreshCursor()
		local queue = activeQueue[biggestPriority]
		local currentCursor = queue and queue[1]
		if not currentCursor then
			if lastCursor then
				lastCursor.Frame.Visible = false
			end
			lastCursor, lastImage, lastBlurry = nil, nil, nil
			return false
		end

		if lastCursor and lastCursor ~= currentCursor then
			lastCursor.Frame.Visible = false
		end

		cursor.Position = U2o(mouse.X, mouse.Y)
		cursor.GroupTransparency = currentCursor.Transparency
		cursor.Size = U2o(currentCursor.Size * 2, currentCursor.Size * 2)

		local isActive = uis.MouseEnabled and mouseActive and windowActive and not guiServ.MenuIsOpen and currentCursor.Active
		local frame = currentCursor.Frame
		frame.Visible = isActive
		frame.AnchorPoint = currentCursor.Centered and v2(1, 1) or v2(0.5, 0.5)

		if not isActive then
			lastCursor, lastImage, lastBlurry = nil, nil, nil
			return false
		end

		local cursorImage = currentCursor.CursorImage
		cursorImage.ImageColor3 = currentCursor.Color

		local image = currentCursor.Image
		local useCustomImage = image:gsub("[\n\r\f\t\0 ]", "") ~= ""
		if lastCursor ~= currentCursor or lastImage ~= image or lastBlurry ~= currentCursor.Blurry then
			if useCustomImage then
				for _, child in frame:GetChildren() do
					child.Visible = false
				end
				cursorImage.Visible = true
				cursorImage.Image = image
				cursorImage.ResampleMode = currentCursor.Blurry and rmd or rmp
			else
				for _, child in frame:GetChildren() do
					child.Visible = true
				end
				cursorImage.Image = "rbxassetid://" .. base
				cursorImage.ResampleMode = rmd
			end
		end

		if not useCustomImage then
			local effects = currentCursor.Effects
			for i = #effects, 1, -1 do
				local effect = effects[i]
				if not effect.Destroyed then
					effect:Refresh()
				else
					remove(effects, i)
				end
			end
		end

		lastCursor, lastImage, lastBlurry = currentCursor, image, currentCursor.Blurry
		return true
	end

	local set = true
	local function cycle()
		if refreshCursor() then
			set = false
			uis.MouseIconEnabled = false
		else
			if not set then
				set = true
				uis.MouseIconEnabled = true
			end
		end
	end

	game:GetService("RunService").PreRender:Connect(cycle)
	-- while wait(1) do cycle() end
end)

global[key] = cursorLib
table.freeze(cursorLib.Effects)
return table.freeze(cursorLib)
