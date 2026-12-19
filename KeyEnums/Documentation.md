# KeyEnums

**KeyEnums** maps Roblox input enums to numeric virtual-key-style codes.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local KeyEnums = util:KeyEnums()
-- Alias:
-- local KeyEnums = util:Keys()
```

## Usage

The returned table is keyed by Roblox `Enum.UserInputType` and `Enum.KeyCode` values:

```lua
local keyCode = KeyEnums[Enum.KeyCode.Return]
local mouseCode = KeyEnums[Enum.UserInputType.MouseButton1]
```

It includes mappings for mouse buttons, control/navigation keys, digits, letters, numpad keys, function keys, lock keys, punctuation, and gamepad buttons. The exact numeric values are listed in [Main.lua](Main.lua).

**Source:** [Main.lua](Main.lua)
