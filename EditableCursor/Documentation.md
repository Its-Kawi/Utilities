# EditableCursor

**EditableCursor** creates custom cursor visuals. A cursor can use the built-in pointer image or a custom image, stack visual effects, and compete with other cursors using priorities.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Cursor = util:EditableCursor()
-- Alias: util:Cursor()
```

## Create a cursor and add an effect

```lua
local cursor = Cursor.new()

cursor:Glitch({
    Color = Color3.fromRGB(100, 220, 255),
    Transparency = 0.15,
    Order = 2,
})

cursor.Size = 24
cursor.Priority = 10
Cursor:SetActive(cursor, true)

-- Disable it later:
Cursor:SetActive(cursor, false)
cursor:Destroy()
```

Cursors start inactive. `Cursor:SetActive(cursor, true)` activates one; passing false deactivates it. When multiple cursors are active, the highest-priority cursor is selected. If priorities tie, the most recently activated/queued cursor is first in that priority queue.

## Cursor properties

| Property | Default | Description |
| --- | --- | --- |
| `Active` | `false` | Whether the cursor is in the active queue. |
| `Priority` | `0` | Priority used to choose between active cursors. |
| `Size` | `20` | Cursor display size in pixels; the internal holder is twice this value. |
| `Centered` | `false` | Changes the cursor frame's anchor behavior. |
| `Transparency` | `0` | Group transparency for the cursor. |
| `Color` | white | Tint for the base/custom cursor image. |
| `Image` | `""` | Optional custom image URL/content string. A non-empty value replaces the built-in effect stack. |
| `Blurry` | `false` | Changes the custom image resampling mode. |
| `Effects` | `{}` | Array of effect objects attached to this cursor. |

Cursor objects also expose `:Destroy()`. Destroy a cursor when it is no longer needed.

## Available effects

Add one or more of these using the method on a cursor:

| Effect method | Appearance |
| --- | --- |
| `GlitchyGlow()` | Pixelated glow effect. |
| `Glitch()` | Pixelated glitch image. |
| `GlitchyOutline()` | Pixelated inner outline. |
| `SmallGlitch()` | Smaller pixelated glitch. |
| `Glow()` | Soft glow. |
| `CenteredGlow()` | Centered glow. |
| `InsideGlow()` | Inner glow. |
| `Outline()` | Outer outline. |
| `CenteredOutline()` | Centered outline. |
| `InsideOutline()` | Inner outline. |
| `GradientTop()` | Top gradient. |
| `GradientBottom()` | Bottom gradient. |
| `Normal3D()` | 3D-style effect. |
| `Blurred3D()` | Blurred 3D-style effect. |
| `Metallic3D()` | Metallic 3D-style effect. |

For a complete list at runtime, inspect `Cursor.Effects`; it contains metadata for each effect.

## Effect options and lifecycle

A cursor effect accepts an optional options table:

| Option | Default | Description |
| --- | --- | --- |
| `Order` | `0` | ZIndex/order of the effect layer. |
| `Color` | effect-dependent or white | Image tint. |
| `Transparency` | `0` | Image transparency, clamped to 0–1 during refresh. |
| `Visible` | `true` | Whether the effect is visible. |

Effect objects expose `:Refresh()` and `:Destroy()`.

You can also create an effect object separately and pass it to a new cursor:

```lua
local glow = Cursor:Glow({
    Color = Color3.fromRGB(255, 180, 80),
    Order = 1,
})

local cursor = Cursor.new({ glow })
Cursor:SetActive(cursor, true)
```

Use the module-level effect constructor with colon syntax (for example `Cursor:Glow(options)`). It returns an effect object; the same effect can then be included in the `effects` array passed to `Cursor.new(effects)`.

## Custom image

```lua
local cursor = Cursor.new()
cursor.Image = "rbxassetid://1234567890"
cursor.Color = Color3.fromRGB(255, 255, 255)
cursor.Blurry = false
Cursor:SetActive(cursor, true)
```

A non-empty custom `Image` replaces the built-in cursor/effect visuals while it is active. Clear `Image` to return to the base cursor with its effects.

## Runtime behavior

The library creates a ScreenGui under `gethui()` when available, otherwise under CoreGui or the local player's PlayerGui. It tracks mouse movement and window/menu focus, and temporarily disables Roblox's native mouse icon while a custom cursor is displayed. The effect image assets must be accessible to the client.

**Source:** [Main.lua](Main.lua)
