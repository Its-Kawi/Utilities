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

cursor.ZIndex = 1

local trailLayer = Instance.new("Frame")
trailLayer.BackgroundTransparency = 1
trailLayer.BorderSizePixel = 0
trailLayer.Size = UDim2.fromScale(1, 1)
trailLayer.Position = UDim2.fromScale(0, 0)
trailLayer.ZIndex = 0
trailLayer.Name = "Cursor Trails"
trailLayer.Parent = cursorsGUI

local clickBubbleFrame = Instance.new("Frame")
clickBubbleFrame.BackgroundTransparency = 0
clickBubbleFrame.Size = UDim2.fromScale(0, 0)
clickBubbleFrame.Visible = false
clickBubbleFrame.Name = "Click Bubble"
clickBubbleFrame.BorderSizePixel = 0
Instance.new("UICorner", clickBubbleFrame).CornerRadius = UDim.new(1, 0)
clickBubbleFrame.AnchorPoint = Vector2.new(0.5, 0.5)
clickBubbleFrame.ZIndex = 1

local clickBubbleLayer = Instance.new("Frame")
clickBubbleLayer.BackgroundTransparency = 1
clickBubbleLayer.BorderSizePixel = 0
clickBubbleLayer.Size = UDim2.fromScale(1, 1)
clickBubbleLayer.Position = UDim2.fromScale(0, 0)
clickBubbleLayer.ZIndex = -1
clickBubbleLayer.Name = "Click Bubbles"
clickBubbleLayer.Parent = cursorsGUI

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
local clock = os.clock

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
	ClickBubble = false,
	ClickBubbleColor = c3n(1, 1, 1),
	ClickBubbleSize = UDim.new(0, 44), -- UDim(scale, pixels)
	
	Order = 0,
	Color = c3n(1, 1, 1),
	Transparency = 0,
	Visible = true,
	
	TrailDuration = 0, -- in seconds
	TrailStep = 8, -- in pixels
	TrailTransparency = 0,
	
	AttachedObject = nil, -- a GuiObject that gonna be attached to a cursor
	AttachedFrameOffset = U2o(0, 0),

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


-- Attached objects --------------------------------------------------------

local attachedState = {
	Object = nil,
	Owner = nil,
	OriginalParent = nil,
}

local function isGuiObject(object)
	return typeof(object) == "Instance" and object:IsA("GuiObject")
end

local function releaseAttachedObject()
	local state = attachedState
	local object = state.Object
	if not object then return end

	local originalParent = state.OriginalParent
	state.Object = nil
	state.Owner = nil
	state.OriginalParent = nil

	if not isGuiObject(object) then return end

	if originalParent and originalParent.Parent ~= nil then
		pcall(function()
			object.Parent = originalParent
		end)
	else
		pcall(function()
			if object.Parent ~= nil then
				object.Parent = nil
			end
		end)
	end
end

local function applyAttachedObject(data, frame)
	local object = data and data.AttachedObject
	if not isGuiObject(object) then
		if attachedState.Object then
			releaseAttachedObject()
		end
		return
	end

	local target = frame:FindFirstChild("Infront") or frame

	if attachedState.Object ~= object then
		releaseAttachedObject()
		local ok, originalParent = pcall(function()
			return object.Parent
		end)
		attachedState.Object = object
		attachedState.Owner = data
		attachedState.OriginalParent = ok and originalParent or nil
	else
		attachedState.Owner = data
	end

	if object.Parent ~= target then
		local ok = pcall(function()
			object.Parent = target
		end)
		if not ok then
			releaseAttachedObject()
			return
		end
	end

	local offset = data.AttachedFrameOffset
	if typeof(offset) ~= "UDim2" then
		offset = U2o(0, 0)
	end

	object.Position = UDim2.new(0.5 + offset.X.Scale, offset.X.Offset, 0.5 + offset.Y.Scale, offset.Y.Offset)
end

-- Trails ------------------------------------------------------------------

local trailList = { }
local trailLastCursor = nil
local trailLastPos = nil
local trailLastDir = nil
local trailPrevMouse = nil

local function applyTrailFade(entry, fade)
	local base = entry.BaseTransparency
	local transparency = clamp(1 - (1 - base) * (1 - fade), 0, 1)
	local trailTransparency = clamp(tonumber(entry.TrailTransparency) or 0, 0, 1)
	entry.Canvas.GroupTransparency = clamp(1 - (1 - transparency) * (1 - trailTransparency), 0, 1)
end

local function refreshTrailFadeAndOrder()
	local count = #trailList
	local divisor = count > 1 and (count - 1) or 1

	for index = 1, count do
		local entry = trailList[index]
		local canvas = entry.Canvas

		canvas.ZIndex = -index

		local fade = count > 1 and (index - 1) / divisor or 0
		applyTrailFade(entry, fade)
	end
end

local function spawnTrailEntry(x, y, data, liveFrame, now)
	local size = data.Size

	local canvas = Instance.new("CanvasGroup")
	canvas.Name = "Cursor Trail"
	canvas.BackgroundTransparency = 1
	canvas.AnchorPoint = v2(0.25, 0.25)
	canvas.Size = U2o(size * 2, size * 2)
	canvas.Position = U2o(x, y)
	canvas.GroupTransparency = 1
	canvas.ZIndex = -1
	canvas.Parent = trailLayer

	local copy = liveFrame:Clone()
	copy.Visible = true
	copy.Parent = canvas

	insert(trailList, 1, {
		Canvas = canvas,
		Frame = copy,
		BaseTransparency = clamp(tonumber(data.Transparency) or 0, 0, 1),
		TrailTransparency = clamp(tonumber(data.TrailTransparency) or 0, 0, 1),
		Duration = data.TrailDuration,
		SpawnTime = now,
	})
end

local function trailCurvePoint(p0, m0, p1, m1, t)
	local t2 = t * t
	local t3 = t2 * t
	return p0 * (2 * t3 - 3 * t2 + 1)
		+ m0 * (t3 - 2 * t2 + t)
		+ p1 * (-2 * t3 + 3 * t2)
		+ m1 * (t3 - t2)
end

local function trailCurveTangent(p0, m0, p1, m1, t)
	local t2 = t * t
	return p0 * (6 * t2 - 6 * t)
		+ m0 * (3 * t2 - 4 * t + 1)
		+ p1 * (-6 * t2 + 6 * t)
		+ m1 * (3 * t2 - 2 * t)
end

local function updateTrails(data, liveFrame, now, mouseX, mouseY)
	local changed = false

	for i = #trailList, 1, -1 do
		local entry = trailList[i]
		if now - entry.SpawnTime >= entry.Duration then
			remove(trailList, i)
			entry.Canvas:Destroy()
			changed = true
		end
	end

	if data and liveFrame then
		local duration = tonumber(data.TrailDuration) or 0
		local step = tonumber(data.TrailStep) or 8
		if step < 1 then step = 1 end

		local position = v2(mouseX, mouseY)

		if trailLastCursor ~= data or not trailLastPos then
			trailLastCursor = data
			trailLastPos = position
			trailLastDir = nil
			trailPrevMouse = position
		elseif duration > 0 then
			local previousMouse = trailPrevMouse or position
			local moveDelta = position - previousMouse
			local moveDistance = moveDelta.Magnitude
			local currentDir = moveDistance > 0.001 and moveDelta / moveDistance or trailLastDir
			trailPrevMouse = position

			local delta = position - trailLastPos
			local distance = delta.Magnitude

			if distance >= step then
				local startPoint = trailLastPos
				local chordDir = delta / distance
				local startDir = trailLastDir or chordDir
				local endDir = currentDir or chordDir

				local tension = distance * 0.5
				local m0 = startDir * tension
				local m1 = endDir * tension

				local subdivisions = clamp(math.ceil(distance / max(step * 0.25, 1)), 8, 128)
				local prevPoint = startPoint
				local prevT = 0
				local lengthSoFar = 0
				local nextSpawnAt = step
				local spawned = 0
				local lastSpawnPoint = startPoint
				local lastSpawnT = 0

				for i = 1, subdivisions do
					if spawned >= 256 then break end

					local t = i / subdivisions
					local point = trailCurvePoint(startPoint, m0, position, m1, t)
					local segmentLength = (point - prevPoint).Magnitude

					while segmentLength > 0 and lengthSoFar + segmentLength >= nextSpawnAt and spawned < 256 do
						local fraction = (nextSpawnAt - lengthSoFar) / segmentLength
						local spawnPoint = prevPoint + (point - prevPoint) * fraction
						local spawnT = prevT + (t - prevT) * fraction

						spawnTrailEntry(spawnPoint.X, spawnPoint.Y, data, liveFrame, now)
						spawned += 1
						changed = true

						lastSpawnPoint = spawnPoint
						lastSpawnT = spawnT
						nextSpawnAt += step
					end

					lengthSoFar += segmentLength
					prevPoint = point
					prevT = t
				end

				if spawned > 0 then
					trailLastPos = lastSpawnPoint

					local tangent = trailCurveTangent(startPoint, m0, position, m1, lastSpawnT)
					local tangentLength = tangent.Magnitude
					if tangentLength > 0.001 then
						trailLastDir = tangent / tangentLength
					elseif currentDir then
						trailLastDir = currentDir
					else
						trailLastDir = chordDir
					end
				end

				if spawned >= 256 then
					trailLastPos = position
					trailLastDir = currentDir or chordDir
				end
			end
		else
			trailLastPos = position
			trailLastDir = nil
			trailPrevMouse = position
		end
	else
		trailLastCursor = nil
		trailLastPos = nil
		trailLastDir = nil
		trailPrevMouse = nil
	end

	if changed then
		refreshTrailFadeAndOrder()
	end
end

-- Click bubbles ------------------------------------------------------------

local CLICK_BUBBLE_DURATION = 0.4
local DEFAULT_CLICK_BUBBLE_SIZE = UDim.new(0, 44)

local clickBubbles = { }

local function spawnClickBubble(x, y, data)
	if not data or not data.ClickBubble then return end

	local color = data.ClickBubbleColor
	if typeof(color) ~= "Color3" then
		color = c3n(1, 1, 1)
	end

	local size = data.ClickBubbleSize
	if typeof(size) ~= "UDim" then
		size = DEFAULT_CLICK_BUBBLE_SIZE
	end

	local frame = clickBubbleFrame:Clone()
	frame.AnchorPoint = v2(0.5, 0.5)
	frame.Position = U2o(x, y)
	frame.Size = UDim2.new(0, 0, 0, 0)
	frame.BackgroundColor3 = color
	frame.BackgroundTransparency = 0
	frame.Visible = true
	frame.ZIndex = 1
	frame.Parent = clickBubbleLayer

	insert(clickBubbles, {
		Frame = frame,
		StartTime = clock(),
		Duration = CLICK_BUBBLE_DURATION,
		SizeScale = size.Scale,
		SizeOffset = size.Offset,
	})
end

local function updateClickBubbles(now)
	for i = #clickBubbles, 1, -1 do
		local bubble = clickBubbles[i]
		local t = (now - bubble.StartTime) / bubble.Duration

		if t >= 1 then
			bubble.Frame:Destroy()
			remove(clickBubbles, i)
		else
			local eased = 1 - (1 - t) * (1 - t)
			local scale = bubble.SizeScale * eased
			local offset = bubble.SizeOffset * eased
			bubble.Frame.Size = UDim2.new(scale, offset, scale, offset)
			bubble.Frame.BackgroundTransparency = clamp(t, 0, 1)
		end
	end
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

		if attachedState.Owner == data then
			releaseAttachedObject()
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
			Blurry = false,
			
			ClickBubble = false,
			ClickBubbleColor = c3n(1, 1, 1),
			ClickBubbleSize = UDim.new(0, 44),

			TrailDuration = 0,
			TrailStep = 8,
			TrailTransparency = 0,

			AttachedObject = nil,
			AttachedFrameOffset = U2o(0, 0)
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

task.spawn(function()
	local mouse = plr:GetMouse()
	local guiServ = game:GetService("GuiService")
	local uis = game:GetService("UserInputService")

	local windowActive = true
	local mouseActive = true

	local function isTouchMode()
		local preferred = uis.PreferredInput
		if preferred == Enum.PreferredInput.Touch then
			return true
		end
		if preferred == Enum.PreferredInput.KeyboardAndMouse or preferred == Enum.PreferredInput.Gamepad then
			return false
		end
		return uis.TouchEnabled and not uis.MouseEnabled
	end

	local function getActiveCursorData()
		local queue = activeQueue[biggestPriority]
		local currentCursor = queue and queue[1]
		if not currentCursor then return nil end
		return cursorProxyData[currentCursor]
	end

	uis.WindowFocused:Connect(function()
		windowActive = true
		mouseActive = true
	end)

	uis.WindowFocusReleased:Connect(function()
		windowActive = false
	end)

	local uitmv = Enum.UserInputType.MouseMovement
	local uitmb1 = Enum.UserInputType.MouseButton1
	local uitt = Enum.UserInputType.Touch
	uis.InputBegan:Connect(function(inp)
		local inputType = inp.UserInputType
		if inputType == uitmv then
			mouseActive = true
		elseif inputType == uitmb1 then
			local data = getActiveCursorData()
			if data then
				spawnClickBubble(mouse.X, mouse.Y, data)
			end
		elseif inputType == uitt then
			local data = getActiveCursorData()
			if data then
				spawnClickBubble(inp.Position.X, inp.Position.Y, data)
			end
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
			applyAttachedObject(nil, nil)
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

		local isActive = uis.MouseEnabled and mouseActive and windowActive and not guiServ.MenuIsOpen and currentCursor.Active and not isTouchMode()
		local frame = currentCursor.Frame
		frame.Visible = isActive
		frame.AnchorPoint = currentCursor.Centered and v2(1, 1) or v2(0.5, 0.5)

		local currentData = cursorProxyData[currentCursor]
		if currentData then
			applyAttachedObject(currentData, frame)
		else
			applyAttachedObject(nil, nil)
		end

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
		return true, currentData, frame
	end

	local set = true
	local function cycle()
		local touchMode = isTouchMode()
		cursor.Visible = not touchMode
		trailLayer.Visible = not touchMode

		local active, currentData, currentFrame = refreshCursor()
		local now = clock()
		updateClickBubbles(now)

		if active then
			set = false
			uis.MouseIconEnabled = false
			updateTrails(currentData, currentFrame, now, mouse.X, mouse.Y)
		else
			if not set then
				set = true
				uis.MouseIconEnabled = true
			end
			updateTrails(nil, nil, now)
		end
	end

	game:GetService("RunService").PreRender:Connect(cycle)
	-- while wait(1) do cycle() end
end)

global[key] = cursorLib
table.freeze(cursorLib.Effects)
return table.freeze(cursorLib)
