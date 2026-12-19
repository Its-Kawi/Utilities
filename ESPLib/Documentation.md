# ESPLib

**ESPLib** creates on-screen overlays for Roblox world objects. An overlay can show a label, a second line of text, distance, a highlight, and a tracer from a configurable screen position.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local ESP = util:ESPLib()
-- Alias: util:ESP()
```

## Important: enable a class first

Every ESP object belongs to a class. A class controls shared defaults for all overlays assigned to it.

New class settings start with `Visible = false`. An ESP object also starts with its own `Visible = true`, but it will not render until the class is enabled.

```lua
ESP:InitClass("NPC", {
    Visible = true,
    Color = Color3.fromRGB(255, 90, 90),
    Tracers = true,
    ShowDistance = true,
})
```

## Create an overlay

`ESP.new` is called with dot syntax. It takes the world object, an optional settings table, and an optional class name.

```lua
local npc = workspace:WaitForChild("NPC")

local overlay = ESP.new(npc, {
    Class = "NPC",
    Text = "Guard",
    TopText = "Enemy",
    Highlight = true,
    Tracer = true,
})
```

An object can be a Model, BasePart, Attachment, Folder, or Camera. For a Folder, the displayed position is calculated from its Model/BasePart children.

The `Class` setting can be provided in the settings table or as the third argument to `ESP.new(object, settings, className)`.

## Per-object settings

These are the primary settings copied onto each overlay when it is created:

| Setting | Default | Description |
| --- | --- | --- |
| `Visible` | `true` | Whether this overlay is eligible to render. The class must also be visible. |
| `Class` | `"_Default"` | Name of the shared class settings group. |
| `Text` | `""` | Main label displayed below the marker. |
| `TopText` | `""` | Text displayed above the marker. |
| `Highlight` | `true` | Enables the Roblox Highlight component. |
| `HighlightAdornee` | `false` | Optional Instance to use as the Highlight adornee; otherwise the tracked object is used. |
| `Tracer` | `false` | Enables the tracer for this overlay, independent of the shared tracer toggle. |
| `ShowDistance` | `false` | Shows distance for this overlay. |
| `Color` | inherited | Optional per-object color override. |
| `RGB` | `false` | Enables the animated RGB color for this overlay. |
| `Adornee` | `false` | Optional Instance whose world position should be used instead of the tracked object's position. |
| `DontDelete` | `false` | Prevents automatic destruction when the tracked object leaves Workspace. |
| `DistanceGradient` | inherited | Optional distance-gradient table: `{ maxDistance, nearColor, farColor }`. |
| `RotationLevel` | none | Blends the base color toward a rotated RGB-channel color. |

You can edit settings directly through the overlay object:

```lua
overlay.Text = "Updated label"
overlay.TopText = "Level 12"
overlay.Color = Color3.fromRGB(100, 200, 255)
overlay.Highlight = false
overlay:Refresh()
```

Changes are applied through the overlay's settings proxy. Use `:Refresh()` after batching several changes or when you want to force an update.

## Shared class settings

Access a class using `ESP.ClassSettings[className]`, or initialize it with `:InitClass()`.

| Class setting | Default | Description |
| --- | --- | --- |
| `Visible` | `false` | Must be true for overlays in this class to display. |
| `Color` | white | Shared color for overlays without a per-object override. |
| `Tracers` | `false` | Enables class tracers when global `ESP.Tracers` is true. |
| `RGB` | `false` | Enables animated RGB for the class. |
| `ShowDistance` | `false` | Allows distance display when global `ESP.ShowDistance` is true. |
| `Changed` | event | Fires with `(propertyName, newValue)` when a setting changes. |
| `Objects` | table | Tracks the overlays assigned to this class. |

Per-overlay `Tracer = true` and `ShowDistance = true` can enable those features without relying on the class/global combination.

## Global settings

| Setting | Default | Description |
| --- | --- | --- |
| `RGB` | `false` | Global animated RGB toggle. |
| `RGBSpeed` | `1` | Speed multiplier for the RGB cycle. |
| `RGBWhite` | `0` | Blends the RGB color toward white; range is intended to be 0–1. |
| `Tracers` | `true` | Master toggle for class-enabled tracers. |
| `ShowDistance` | `true` | Master toggle for class-enabled distance display. |
| `FromPoint` | `"Bottom"` | Tracer origin: `"Bottom"`, `"Top"`, `"Center"`, a `Vector2`, a `UDim2`, or another value (which falls back to the mouse position). |
| `DistanceGradient` | `{100, red, green}` | Shared `{ maxDistance, nearColor, farColor }` gradient. |
| `Performant` | `false` | Skips updates for objects outside the viewport bounds. |
| `Event` | event | Fires when a class settings table is first created. |

Example: put the tracer origin at a normalized screen position:

```lua
ESP.FromPoint = Vector2.new(0.5, 0.8)
ESP.Performant = true
```

## Remove overlays

```lua
overlay:Destroy()
```

The library also destroys an overlay automatically when its tracked object is removed from Workspace, unless `DontDelete = true`. Destroyed overlays should not be reused.

## Runtime notes

ESPLib uses Roblox GUI instances and Highlight objects for its visuals. It creates its overlay GUI under CoreGui when available, otherwise under the local player's PlayerGui. It expects a local player, camera, RunService, and a client-side Roblox environment.

**Source:** [Main.lua](Main.lua)
