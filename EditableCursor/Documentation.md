# EditableCursor

**EditableCursor** provides a cursor/effect system with configurable visual effects and priority handling.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Cursor = util:EditableCursor()
-- Alias:
-- local Cursor = util:Cursor()
```

## Public interface

The module exposes a frozen library table. Its source includes effect lifecycle methods such as `Destroy()` and `Refresh()`, a constructor-style `new(effects)` entry point, and `SetActive(cursor, active)` for controlling cursor activity.

The exact effect names and option fields are defined in the source's effect configuration table. Check those definitions before supplying custom effects.

**Source:** [Main.lua](Main.lua)
