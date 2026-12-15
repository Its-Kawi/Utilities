-- [[ GENERATED WITH InfernoHub/Scriptify STUDIO PLUGIN ]] --
-- Scriptify Version: 1.4

--

-- Create objects
local parent = nil;
local objects = {
    ["Instance0"] = Instance.new("ModuleScript");
    ["Instance1"] = Instance.new("BillboardGui");
    ["Instance2"] = Instance.new("Frame");
    ["Instance3"] = Instance.new("UICorner");
    ["Instance4"] = Instance.new("UIStroke");
    ["Instance5"] = Instance.new("UIGradient");
    ["Instance6"] = Instance.new("TextLabel");
    ["Instance7"] = Instance.new("UIStroke");
    ["Instance8"] = Instance.new("Highlight");
    ["Instance9"] = Instance.new("TextLabel");
    ["Instance10"] = Instance.new("UIStroke");
    ["Instance11"] = Instance.new("ModuleScript");
};

do -- Set properties
    objects["Instance0"]["Parent"] = parent;
    objects["Instance0"]["Name"] = "ESPLib";

    objects["Instance1"]["LightInfluence"] = 1;
    objects["Instance1"]["Name"] = "ESPObject";
    objects["Instance1"]["Active"] = true;
    objects["Instance1"]["Parent"] = objects["Instance0"];
    objects["Instance1"]["ZIndexBehavior"] = Enum.ZIndexBehavior.Sibling;
    objects["Instance1"]["AlwaysOnTop"] = true;
    objects["Instance1"]["Size"] = UDim2.new(0, 20, 0, 20);

    objects["Instance2"]["AnchorPoint"] = Vector2.new(0.5, 0.5);
    objects["Instance2"]["BorderColor3"] = Color3.new(0, 0, 0);
    objects["Instance2"]["Name"] = "Circle";
    objects["Instance2"]["Position"] = UDim2.new(0.5, 0, 0.5, 2);
    objects["Instance2"]["Parent"] = objects["Instance1"];
    objects["Instance2"]["Size"] = UDim2.new(1, -8, 1, -8);
    objects["Instance2"]["BorderSizePixel"] = 0;
    objects["Instance2"]["BackgroundColor3"] = Color3.new(1, 1, 1);

    objects["Instance3"]["Parent"] = objects["Instance2"];

    objects["Instance4"]["Thickness"] = 2;
    objects["Instance4"]["Parent"] = objects["Instance2"];

    objects["Instance5"]["Rotation"] = 90;
    objects["Instance5"]["Parent"] = objects["Instance2"];
    objects["Instance5"]["Color"] = ColorSequence.new({
    [1] = ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
    [2] = ColorSequenceKeypoint.new(1, Color3.new(0.686275, 0.686275, 0.686275))
});

    objects["Instance6"]["FontSize"] = Enum.FontSize.Size14;
    objects["Instance6"]["Parent"] = objects["Instance1"];
    objects["Instance6"]["AnchorPoint"] = Vector2.new(0.5, 0);
    objects["Instance6"]["BorderSizePixel"] = 0;
    objects["Instance6"]["Size"] = UDim2.new(0, 10000, 0, 10000);
    objects["Instance6"]["RichText"] = true;
    objects["Instance6"]["TextColor3"] = Color3.new(1, 1, 1);
    objects["Instance6"]["BorderColor3"] = Color3.new(0, 0, 0);
    objects["Instance6"]["Text"] = "Point zero";
    objects["Instance6"]["TextWrap"] = true;
    objects["Instance6"]["TextWrapped"] = true;
    objects["Instance6"]["BackgroundTransparency"] = 1;
    objects["Instance6"]["Position"] = UDim2.new(0.5, 0, 1, -1);
    objects["Instance6"]["TextSize"] = 14;
    objects["Instance6"]["TextYAlignment"] = Enum.TextYAlignment.Top;
    objects["Instance6"]["FontFace"] = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal, true);
    objects["Instance6"]["BackgroundColor3"] = Color3.new(1, 1, 1);

    objects["Instance7"]["Thickness"] = 2;
    objects["Instance7"]["Parent"] = objects["Instance6"];

    objects["Instance8"]["Parent"] = objects["Instance1"];
    objects["Instance8"]["FillColor"] = Color3.new(1, 1, 1);
    objects["Instance8"]["FillTransparency"] = 0.75;
    objects["Instance8"]["Enabled"] = false;

    objects["Instance9"]["FontSize"] = Enum.FontSize.Size12;
    objects["Instance9"]["Parent"] = objects["Instance1"];
    objects["Instance9"]["AnchorPoint"] = Vector2.new(0.5, 1);
    objects["Instance9"]["BorderSizePixel"] = 0;
    objects["Instance9"]["Size"] = UDim2.new(0, 10000, 0, 10000);
    objects["Instance9"]["RichText"] = true;
    objects["Instance9"]["TextColor3"] = Color3.new(1, 1, 1);
    objects["Instance9"]["BorderColor3"] = Color3.new(0, 0, 0);
    objects["Instance9"]["Text"] = "<font transparency=\"0.25\">World's 0, 0, 0 point</font>";
    objects["Instance9"]["TextWrap"] = true;
    objects["Instance9"]["Name"] = "TopTextLabel";
    objects["Instance9"]["TextWrapped"] = true;
    objects["Instance9"]["BackgroundTransparency"] = 1;
    objects["Instance9"]["Position"] = UDim2.new(0.5, 0, 0, 2);
    objects["Instance9"]["TextSize"] = 12;
    objects["Instance9"]["TextYAlignment"] = Enum.TextYAlignment.Bottom;
    objects["Instance9"]["FontFace"] = Font.new("rbxasset://fonts/families/SourceSansPro.json", Enum.FontWeight.Bold, Enum.FontStyle.Normal, true);
    objects["Instance9"]["BackgroundColor3"] = Color3.new(1, 1, 1);

    objects["Instance10"]["Thickness"] = 2;
    objects["Instance10"]["Parent"] = objects["Instance9"];

    objects["Instance11"]["Parent"] = objects["Instance0"];
    objects["Instance11"]["Name"] = "Event";
end;
local ___args = table.pack(...); local ___up = unpack;

-- Set modules
local o_require = require; local require; local cache = { };
local modules do
    modules = { };
    require = function(object)
        if modules[object] then
            local ret = cache[object] or modules[object](___up(___args));
            cache[object] = ret;
            return ret;
        end
        return o_require(object);
    end;

    getfenv().require = require;

    modules[objects["Instance11"]] = function(...)
        local script = objects["Instance11"];
local env = getfenv()
local function g(n)
    return env[n]
end

local global = (g("getgenv") or function() return _G end)()
local n = "EventLib1"

if global[n] then
    return global[n]
end

local pack = table.pack
local error = error
local spawn = task.spawn
local freeze = table.freeze
local smt = setmetatable
local insert = table.insert
local remove = table.remove
local rawset = rawset
local unpack = table.unpack
local defer = task.defer
local delay = task.delay
local yield = coroutine.yield
local resume = coroutine.resume
local status = coroutine.status
local running = coroutine.running

local dirt = "_Dirty"
local connected = "Connected"
local susp = "suspended"
local enabled = "Enabled"
local connection = "Connection"
local event = "Event"
local Table = "table"
local clock = "Clock"
local func = "function"
local hash = " #"

local connectionBase = {
    Disconnect = function(self)
        if self.Connected then
            rawset(self, connected, false)
            freeze(self)

            rawset(self.Parent, dirt, true)
        end
    end,
    Fire = function(self, ...)
        if not self.Enabled or not self.Connected or not self.Parent.Enabled then return end
        spawn(self.Callback, ...)
    end
}

connectionBase = { __index = connectionBase, __tostring = function(self) return tostring(self.Callback):gsub(func, connection) end, __newindex = function(self, key, value) if key ~= enabled then error() end rawset(self, key, value) end }
local eventBase = {
    Connect = function(self, func)
        local connection = smt({ Callback = func, Connected = true, Enabled = true, Parent = self }, connectionBase)
        insert(self._Connections, connection)

        return connection
    end,
    Once = function(self, func)
        local con; con = self:Connect(function(...)
            con:Disconnect()
            con = nil

            func(...)
        end)

        return con
    end,
    Wait = function(self)
        local thread = running()
        local result

        self:Once(function(...)
            result = pack(...)

            if thread and status(thread) == susp then
                resume(thread)
            end
        end)

        while not result do
            yield()
        end

        return unpack(result, 1, result.n)
    end,
    Cleanup = function(self)
        if not self._Dirty then return end

        local cons = self._Connections
        for i = #cons, 1, -1 do
            local v = cons[i]
            if not v or not v.Connected then
                remove(cons, i)
            end
        end

        rawset(self, dirt, false)
    end,

    Fire = function(self, ...)
        self:Cleanup()

        local cons = self._Connections
        for i = 1, #cons do
            if cons[i] then
                cons[i]:Fire(...)
            end
        end
    end,
    DisconnectAll = function(self)
        for _, v in self._Connections do
            v:Disconnect()
        end

        self:Cleanup()
    end
}

eventBase = { __index = eventBase, __tostring = function(self) return tostring(self.Name) .. hash .. #self._Connections end, __newindex = function(self, key, value) if key ~= enabled then error() end rawset(self, key, value) end }
local lib = setmetatable({
    new = function(name)
        return smt({
            _Connections = { },
            _Dirty = false,
            Enabled = true,
            Name = name or "Event"
        }, eventBase)
    end,
    RaceEvents = function(self, ...)
        local events = { ... }
        if typeof(events[1]) == Table then
            events = events[1]
        end

        if #events == 0 then return end
        if #events == 1 then return events[1]:Wait() end

        local thread = running()
        local result, winner
        local connections = { }

        for i, v in events do
            connections[#connections + 1] = v:Once(function(...)
                for i, v in connections do
                    v:Disconnect()
                end

                winner = i
                result = pack(...)
                if thread and status(thread) == susp then
                    resume(thread)
                end
            end)
        end

        while not result do
            yield()
        end

        insert(result, 1, winner)
        return unpack(result, 1, result.n + 1)
    end,
    RaceEventsWithTimeout = function(self, events, timeout)
        local timeoutEvent = self.new()
        local racingEvents = { }
        for i, event in events do
            racingEvents[i] = event
        end
        racingEvents[#racingEvents + 1] = timeoutEvent

        delay(timeout, timeoutEvent.Fire, timeoutEvent)

        local racing = pack(self:RaceEvents(racingEvents))
        local winner = remove(racing, 1)
        racing.n -= 1

        return winner ~= #racingEvents, racing
    end
}, freeze({
    __call = function(self, ...)
        return self.new(...)
    end,
    __index = function(self, index)
        if index == clock then
            local clock, fakeClock, deferClock = self.new(), self.new(), self.new()
            local race = self.RaceEvents
            local rs = game:GetService("RunService")
            local r1, r2, r3 = rs.RenderStepped, rs.Heartbeat, rs.Stepped
            local last = tick()
            local fire = clock.Fire

            clock:Connect(function(isDefer, dontFire)
                local current = tick()
                fakeClock:Fire(current - last, isDefer)
                last = current

                if dontFire then return end

                race(clock, r1, r2, r3)
                fire(clock, false, false)
                delay(0, fire, clock, false, true)
            end)

            rawset(self, index, fakeClock)
            freeze(self)
            fire(clock, false)

            return fakeClock
        end
    end,
}))

global[n] = lib
return lib
    end;

    modules[objects["Instance0"]] = function(...)
        local script = objects["Instance0"];
local ESPObj = script.ESPObject
local getfenv = getfenv
local env = getfenv()
env = env.getgenv and env.getgenv() or env

local global = env.getgenv and env.getgenv() or _G
local n = "FESPLib"

local v = global[n]
if v then
    ESPObj:Destroy()
    script:Destroy()

    return v
end

script.Parent, ESPObj.Parent = nil, nil

local inew = Instance.new
local workspace, game = workspace, game

local holder = inew("Folder", game:GetService("CoreGui") or workspace)
holder.Name = "ESPLib"

local event = require(script.Event)
local ESPs = { }

local rawset, rawget = rawset, rawget
local setmetatable = setmetatable
local tick = tick
local v2 = Vector2.new
local hsv = Color3.fromHSV
local c3n = Color3.new
local typeof = typeof
local concat = table.concat
local pack, unpack = table.pack, table.unpack
local pcall = pcall
local u2 = UDim2.new
local v3 = Vector3.new
local round = math.round
local clamp = math.clamp

local plr = game:GetService("Players").LocalPlayer
local mouse = plr:GetMouse()

local drawing = env.Drawing or env.drawing
local fromPoint = v2(0, 0)
local maxX, maxY = 0, 0

local guiServ = game:GetService("GuiService")
local opened = guiServ.MenuIsOpen

guiServ.MenuOpened:Connect(function()
    opened = true
end)

guiServ.MenuClosed:Connect(function()
    opened = false
end)

local function memoize(fn)
    --[[local cache = setmetatable({ }, { __mode = "k" })

    return function(...)
        local args = pack(...)
        local key = args.n ~= 0 and concat(args, "\0") or ""

        local result = cache[key]
        if result then
            return unpack(result, 1, result.n)
        end

        result = pack(fn(...))
        cache[key] = result

        return unpack(result, 1, result.n)
    end]]

    return fn
end

local deg, atan2 = memoize(math.deg), memoize(math.atan2)

local dnew = --drawing and drawing.new or
    nil

local topb = inew("ScreenGui", holder.Parent == workspace and plr:WaitForChild("PlayerGui", 9e9) or holder.Parent)
topb.Name = "TopbarMeasurer"
topb.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets

local dh = not dnew and inew("ScreenGui", topb.Parent)
if dh then
    dh.DisplayOrder = 2147483645
    dh.ResetOnSpawn = false
    -- dh.IgnoreGuiInset = true
    dh.ClipToDeviceSafeArea = false
    dh.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

    pcall(function()
        dh.OnTopOfCoreBlur = true
    end)
end

local newLine = dnew and function()
    return dnew("Line")
end or function()
    local line = inew("Frame", dh)
    line.BorderSizePixel = 0
    line.Size = u2(0, 1, 0, 1)
    line.AnchorPoint = v2(0.5, 0.5)

    return line
end

local updateLine = dnew and function(line, visible, to, color)
    line.Visible = visible
    if not visible then return end

    line.From = fromPoint
    line.To = to
    line.Color = color
    line.Thickness = 1
end or function(line, visible, to, color)
    line.Visible = visible
    if not visible then return end

    local direction = (to - fromPoint)
    local center = (to + fromPoint) / 2
    line.Position = u2(0, center.X, 0, center.Y)
    line.Rotation = deg(atan2(direction.Y, direction.X))
    line.Size =  u2(0, direction.Magnitude, 0, 1)
    line.BackgroundColor3 = color
end

local refresh
local markDirty

local dirtyProperties = {
    Visible = "visibility",
    Highlight = "highlight",
    HighlightAdornee = "highlightAdornee",
    Adornee = "position",

    Color = "color",
    RGB = "color",
    RotationLevel = "color",

    Text = "text",
    TopText = "text",

    ShowDistance = "distance",
    DistanceGradient = "distance",

    Tracer = "tracer",
    Tracers = "tracer",
}

markDirty = function(self, property)
    local dirty = rawget(self, "_dirty")

    if not dirty then
        dirty = {}
        rawset(self, "_dirty", dirty)
    end

    local flag = dirtyProperties[property]

    if flag then
        dirty[flag] = true
    else
        dirty.all = true
    end
end

local classSettingsUpdate = function(self, idx, val)
    local values = rawget(self, "_values")

    if values[idx] == val then
        return
    end

    values[idx] = val
    values.Changed:Fire(idx, val)
    
    for _, objectESP in values.Objects do
        markDirty(objectESP, idx)
    end
end

local classSettingsMeta = {
    __index = function(self, idx)
        return rawget(self, "_values")[idx]
    end,

    __newindex = classSettingsUpdate
}

local onUpdate = function(self, idx, val)
    rawset(self, idx, val)
    self.Changed:Fire(idx, val)

    for _, v in self.Objects do
        refresh(v)
    end
end

local time = tick()
local lastTick = tick()

local currentRGBColor = hsv(time % 1, 1, 1)

onUpdate = { __newindex = onUpdate }

local ev = event.new()
local base = {
    RGBSpeed = 1,
    RGBWhite = 0, -- 0-1
    RGB = false,
    Tracers = true,
    FromPoint = "Bottom",
    Performant = false,
    ShowDistance = true,
    Event = ev,
    -- FPS = 30, -- good balance between laggy and smooth | but I decided to abandon it
    DistanceGradient = { 100, c3n(1, 0.4, 0.4), c3n(0.4, 1, 0.4) },
    ClassSettings = setmetatable({}, {
        __index = function(self, idx)
            local tbl = rawget(self, idx)

            if not tbl then
                local objects = ESPs[idx] or {}
                ESPs[idx] = objects

                local values = {
                    Tracers = false,
                    RGB = false,
                    Objects = objects,
                    Visible = false,
                    Changed = event.new(),
                    Color = c3n(1, 1, 1),
                    ShowDistance = false,
                }

                tbl = setmetatable({
                    _values = values
                }, classSettingsMeta)

                rawset(self, idx, tbl)
                ev:Fire(idx, tbl)
            end

            return tbl
        end,

        __newindex = error
    }),
    InitClass = function(self, class, options)
        local class = self.ClassSettings[class]
        for i, v in options do
            class[i] = v
        end

        return class
    end
}

local cam = workspace.CurrentCamera
local f = 50
local myPos = cam and cam.CFrame or CFrame.new()
local target
local espCache = { }

game:GetService("RunService").Stepped:Connect(function()
    if next(espCache) == nil then return end

    local currentTick = tick()
    time += (currentTick - lastTick) * base.RGBSpeed
    lastTick = currentTick
    target = plr and plr.Character or cam

    currentRGBColor = hsv(time % 1, 1, 1):Lerp(c3n(1, 1, 1), base.RGBWhite)
    cam = workspace.CurrentCamera or cam.Parent == workspace and cam or nil

    maxX = (cam and cam.ViewportSize.X or topb.AbsoluteSize.X) + f
    maxY = (cam and cam.ViewportSize.Y or 0) + f

    if base.FromPoint == "Bottom" then
        fromPoint = cam and v2(cam.ViewportSize.X / 2, cam.ViewportSize.Y - topb.AbsoluteSize.Y) or v2(0, 0)
    elseif base.FromPoint == "Top" then
        fromPoint = cam and v2(cam.ViewportSize.X / 2, -topb.AbsoluteSize.Y) or v2(0, 0)
    elseif base.FromPoint == "Center" then
        fromPoint = cam and v2(cam.ViewportSize.X / 2, cam.ViewportSize.Y / 2 - topb.AbsoluteSize.Y) or v2(0, 0)
    elseif typeof(base.FromPoint) == "Vector2" then
        if base.FromPoint.X <= 1 and base.FromPoint.Y <= 1 and (round(base.FromPoint.X) ~= base.FromPoint.X or base.FromPoint.X % 1 == 0) and (round(base.FromPoint.Y) ~= base.FromPoint.Y or base.FromPoint.Y % 1 == 0) then
            fromPoint = v2(base.FromPoint.X * cam.ViewportSize.X, base.FromPoint.Y * cam.ViewportSize.Y - topb.AbsoluteSize.Y)
        else
            fromPoint = base.FromPoint - v2(0, topb.AbsoluteSize.Y)
        end
    elseif typeof(base.FromPoint) == "UDim2" then
        local u = base.FromPoint
        fromPoint = cam and v2(u.X.Scale * cam.ViewportSize.X + u.X.Offset, u.Y.Scale * cam.ViewportSize.Y + u.Y.Offset - topb.AbsoluteSize.Y) or v2(0, 0)
    else
        fromPoint = v2(mouse.X, mouse.Y)
    end

    myPos = plr and plr.Character and plr.Character:GetPivot().Position or cam and cam.CFrame.Position or myPos
end)

task.spawn(function()
    local wait = task.wait

    while wait(1 / 30) do
        if next(espCache) ~= nil then
            for _, v in espCache do
                refresh(v)
            end
        end
    end
end)

local function destroy(self)
    self = self.Self or self
    if self.Destroyed then return end

    if self.Object then
        ESPs[self.Settings.Class][self.Object] = nil
        espCache[self.Object] = nil
    end

    self.ESP:Destroy()
    self.Line:Destroy()

    for i, v in self.Connections do
        if v.Connected then
            v:Disconnect()
            self.Connections[i] = nil
        end
    end

    rawset(self, "Destroyed", true)
    rawset(self, "ESP", nil)
    rawset(self, "Connections", nil)
    rawset(self, "Line", nil)
end

local function getVector2(pos)
    if not cam then return nil end

    local v3 = cam:WorldToViewportPoint(pos)
    if v3.Z < 0 or base.Performant and (v3.X < -f or v3.X > maxX or v3.Y < -f or v3.Y > maxY) then return nil end

    return v2(v3.X, v3.Y - topb.AbsoluteSize.Y)
end

local getPosition; getPosition = function(obj)
    if obj:IsA("Attachment") then
        return obj.WorldPosition
    elseif obj:IsA("Folder") then
        local pos = v3()
        local total = 0

        for _, v in obj:GetChildren() do
            if v:IsA("Model") or v:IsA("BasePart") then
                pos += getPosition(v)
                total += 1
            end
        end

        return total > 0 and pos / total or v3()
    elseif obj:IsA("Camera") then
        return obj.CFrame.Position
    end

    return obj:GetPivot().Position
end

local function paintRichText(text, color3)
    return "<font color=\"#" .. c3n(clamp(color3.R, 0, 1), clamp(color3.G, 0, 1), clamp(color3.B, 0, 1)):ToHex() .. "\">" .. text .. "</font>"
end

local function rotateRGB(col)
    return c3n(col.G, col.R, col.B)
end

local null = ""
local newline = "\n"

refresh = function(self, pos, vec)
    self = self.Self or self

    if self.Destroyed then
        return
    end

    local esp = self.ESP
    local settings = self.Settings
    local obj = self.Object
    local line = self.Line

    if not obj then
        return destroy(self)
    end

    obj = typeof(settings.Adornee) == "Instance"
        and settings.Adornee
        or obj

    pos = pos or getPosition(obj)
    vec = vec or getVector2(pos)

    local classSettings = base.ClassSettings[settings.Class]

    local dirty = rawget(self, "_dirty") or {}
    local all = dirty.all or not rawget(self, "_initialized")

    local visible = not not (
        vec
            and settings.Visible
            and classSettings.Visible
    )

    esp.Enabled = visible

    local highlight = esp.Highlight

    if not visible then
        highlight.Enabled = false
        updateLine(line, false)

        rawset(self, "_wasVisible", false)
        return
    end
    
    if not rawget(self, "_wasVisible") then
        all = true
    end

    rawset(self, "_wasVisible", true)

    esp.StudsOffsetWorldSpace = pos
    highlight.Enabled = settings.Highlight
    if all or dirty.highlightAdornee or dirty.position then
        highlight.Adornee =
            typeof(settings.HighlightAdornee) == "Instance"
            and settings.HighlightAdornee
            or obj
    end

    local rgbActive = not not (
        settings.RGB
            or base.RGB
            or classSettings.RGB
    )

    local updateColor =
        all
        or dirty.color
        or rgbActive
        or rawget(self, "_wasRGB") ~= rgbActive

    local color = rawget(self, "_lastColor")

    if updateColor then
        if rgbActive then
            color = currentRGBColor
        else
            color = settings.Color
                or classSettings.Color
                or c3n(1, 1, 1)

            local rotationLevel = settings.RotationLevel

            if rotationLevel then
                color = color:Lerp(
                    rotateRGB(color),
                    rotationLevel
                )
            end
        end

        esp.Circle.BackgroundColor3 = color

        highlight.FillColor = color
        highlight.OutlineColor = color

        esp.TextLabel.TextColor3 = color
        esp.TopTextLabel.TextColor3 = color

        rawset(self, "_lastColor", color)
        rawset(self, "_wasRGB", rgbActive)
    end

    color = color or c3n(1, 1, 1)

    local text = esp.TextLabel
    local topText = esp.TopTextLabel

    if all or dirty.text then
        text.Text = settings.Text
    end

    local showDistance =
        settings.ShowDistance
        or (
            classSettings.ShowDistance
            and base.ShowDistance
            and target
        )

    local afterText = null

    local now = tick()

    local nextDistanceUpdate =
        rawget(self, "_nextDistanceUpdate") or 0

    local shouldUpdateDistance =
        showDistance
        and (all or dirty.distance or now >= nextDistanceUpdate)

    local afterText = rawget(self, "_distanceText") or ""

    if shouldUpdateDistance then
        local dist = (myPos - pos).Magnitude

        local gradient =
            settings.DistanceGradient
            or classSettings.DistanceGradient
            or base.DistanceGradient

        afterText = newline .. paintRichText("[ " .. (dist >= 10 and round(dist) or ("%.1f"):format(dist)) .. " ]",gradient[2]:Lerp(gradient[3], clamp(dist / gradient[1], 0, 1)))

        rawset(self, "_distanceText", afterText)
        rawset(self, "_nextDistanceUpdate", now + 0.1)
    elseif not showDistance then
        afterText = ""
        rawset(self, "_distanceText", "")
    end

    local wasShowingDistance =
        rawget(self, "_wasShowingDistance")

    if all
        or dirty.text
        or dirty.distance
        or shouldUpdateDistance
        or wasShowingDistance ~= showDistance
    then
        topText.Text = settings.TopText .. afterText
    end

    rawset(self, "_wasShowingDistance", showDistance)

    local tracerEnabled =
        not opened
        and (
            settings.Tracer
            or classSettings.Tracers and base.Tracers
        )

    updateLine(line, tracerEnabled, vec, color)

    -- All requested updates have been processed.
    rawset(self, "_dirty", {})
    rawset(self, "_initialized", true)
end

local ESPBaseSettings = {
    Highlight = true,
    HighlightAdornee = false,
    Tracer = false,
    Text = "",
    TopText = "",
    Visible = true,
    ShowDistance = false,
    RGB = false,
    Adornee = false,
    DontDelete = false,
    Class = "_Default",

    Refresh = refresh,
    Destroy = destroy
}

local objectBase = {
    __index = function(self, idx)
        local st = self.Settings[idx]

        if st ~= nil then
            return st
        end

        return rawget(self, idx)
    end,

    __newindex = function(self, idx, val)
        local settings = self.Settings
        local old = settings[idx]

        if old == val then
            return
        end

        settings[idx] = val

        if idx == "Class" then
            local object = self.Object

            if ESPs[old] then
                ESPs[old][object] = nil
            end

            ESPs[val] = ESPs[val] or {}
            ESPs[val][object] = self
        end

        markDirty(self, idx)
        refresh(self)
    end
}

local function newObject(object, settings, class)
    settings = settings or { }
    for i, v in ESPBaseSettings do
        if settings[i] == nil then
            settings[i] = v
        end
    end

    if class then
        settings.Class = class
    end

    settings.Settings = settings

    local v = espCache[object]
    if v then
        if ESPs[v.Settings.Class] then
            ESPs[v.Settings.Class][object] = nil
        end

        ESPs[settings.Class] = ESPs[settings.Class] or {}
        ESPs[settings.Class][object] = v

        settings.Self = v

        rawset(v, "Settings", settings)
        rawset(v, "_dirty", { all = true })
        rawset(v, "_wasVisible", nil)
        rawset(v, "_initialized", nil)

        refresh(v)

        return v
    end

    local espObj = ESPObj:Clone()
    espObj.Parent = holder

    local tracerLine = newLine()
    updateLine(tracerLine, false)

    v = setmetatable({ Object = object, Settings = settings, ESP = espObj, Line = tracerLine, Destroy = destroy, _dirty = { all = true }, Connections = { object.AncestryChanged:Connect(function()
        if not object:IsDescendantOf(workspace) and not v.DontDelete then
            v:Destroy()
        end
    end), object:GetPropertyChangedSignal("Parent"):Connect(function()
        if not object:IsDescendantOf(workspace) and not v.DontDelete then
            v:Destroy()
        end
    end) }}, objectBase)

    settings.Self = v

    ESPs[settings.Class] = ESPs[settings.Class] or { }
    ESPs[settings.Class][object] = v
    espCache[object] = v

    if object:IsDescendantOf(workspace) or v.DontDelete then
        refresh(v)
    else
        v:Destroy()
    end

    return v
end

base.new = newObject
global[n] = base

return base
    end;
end;

-- YOUR CODE DOWN HERE --

local obj = objects["Instance0"];
return require(obj)
