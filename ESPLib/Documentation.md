# ESPLib

**ESPLib** is a Roblox Luau library for creating and managing ESP-style visual overlays. The module builds its overlays from Roblox GUI instances and highlights; the current source uses its GUI fallback rather than Roblox's Drawing API.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local ESP = util:ESPLib()
-- Alias:
-- local ESP = util:ESP()
```

## Notes

- The module is generated from a Roblox UI hierarchy and contains its own visual components and event helpers.
- Its implementation exposes lifecycle and event-related methods; consult the source for the exact object/configuration interface.
- Run it in a compatible Roblox Luau environment. It is not a standalone web or desktop library.

**Source:** [Main.lua](Main.lua)
