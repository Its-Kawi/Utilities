# Physics

**Physics** provides property-spoofing helpers for Roblox instances and the local player's character.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Physics = util:Physics()
```

## Spoofer API

The spoofer methods are members of `Physics.Spoofer`, not the top-level `Physics` table.

```lua
local spoofer = Physics.Spoofer:Spoof(workspace.Part)
spoofer.CFrame = CFrame.new(0, 5, 0)
spoofer:Set()

-- Restore the captured values after spoofing.
spoofer:Restore()
spoofer:Unlink()
```

- `Physics.Spoofer:Spoof(object)` creates a spoofer for an instance.
- `Physics.Spoofer:SpoofPlayer()` enables and returns the library's local-character spoofer.
- `spoofer:Set()` applies the configured property overrides while saving values for restoration.
- `spoofer:Restore()` restores the saved values.
- `spoofer:Unlink()` removes the spoofer from the library's update queue.
- `Physics.Spoofer.Enabled` enables or disables the update loop.
- `Physics.Spoofer.AdjustCamera` controls the camera adjustment behavior for the player spoofer.

The spoofer proxy exposes configurable properties through its property table; review [Main.lua](Main.lua) for the exact behavior and supported values. This module changes live character physics and should be tested carefully in an appropriate environment.

## Related module: Desync

The loader also registers `Desync`, sourced from [Desync.lua](Desync.lua). Load it with `util:Desync()`. It is a separate module, not a member of the `Physics` return table.

**Sources:** [Main.lua](Main.lua), [Desync.lua](Desync.lua)
