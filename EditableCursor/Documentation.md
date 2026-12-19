# EditableCursor

**EditableCursor** creates custom cursor visuals with selectable image effects and priority-based activation.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Cursor = util:EditableCursor()
-- Alias: util:Cursor()
```

## Create and activate a cursor

```lua
local cursor = Cursor.new()
cursor:Glitch()
cursor.Priority = 1
Cursor:SetActive(cursor, true)

-- Later:
Cursor:SetActive(cursor, false)
cursor:Destroy()
```

Each cursor starts inactive. Its `Active`, `Priority`, `Size`, `Centered`, `Color`, `Image`, `Blurry`, and `Transparency` properties control its display and behavior. Higher-priority active cursors take precedence.

## Effects

The library exposes effect constructors on `Cursor` and effect-adding methods on each cursor. Available effect names include:

- `GlitchyGlow`, `Glitch`, `GlitchyOutline`, `SmallGlitch`
- `Glow`, `CenteredGlow`, `InsideGlow`
- `Outline`, `CenteredOutline`, `InsideOutline`
- `GradientTop`, `GradientBottom`
- `Normal3D`, `Blurred3D`, `Metallic3D`

For example, `Cursor:Glitch({ Color = Color3.new(1, 0, 0) })` creates an effect configuration, while `cursor:Glitch(options)` adds that effect to a cursor. Effect options include `Order`, `Color`, `Transparency`, and `Visible`.

Effect objects provide `:Refresh()` and `:Destroy()`. Cursor objects provide `:Destroy()`. `Cursor:SetActive(cursor, active)` activates or deactivates a cursor.

**Source:** [Main.lua](Main.lua)
