# Physics

**Physics** provides physics/property utilities for Roblox instances, including property spoofing helpers.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Physics = util:Physics()
```

## Public interface

The module exposes:

- `Physics:Spoof(object)` — creates a property-spoofer proxy for an object.
- `Physics:SpoofPlayer()` — creates a player/character-related spoofer.
- Spoofer lifecycle methods including `Set()`, `Restore()`, and `Unlink()`.

The module also tracks character updates internally. The precise properties and behavior supported by each spoofer are implementation-defined; review [Main.lua](Main.lua) before use.

## Related module: Desync

The loader also registers `Desync`, sourced from [Desync.lua](Desync.lua). Load it with `util:Desync()`. It is a separate physics-related module and is not the same as `Physics`.

**Sources:** [Main.lua](Main.lua), [Desync.lua](Desync.lua)
