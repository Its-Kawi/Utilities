# Fire

**Fire** is a Roblox utility library containing interaction helpers for in-world objects.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Fire = util:Fire()
```

## Included helpers

The source exposes helpers including:

- `fireproximityprompt(...)` — handles firing a `ProximityPrompt` with configurable hit count, distance checking, cooldown, and extra distance parameters.
- `sit(seatPart)` — provides a seat interaction helper.

The implementation also contains internal timing and position utilities used by these operations. Refer to the source for the complete parameter behavior.

**Source:** [Main.lua](Main.lua)
