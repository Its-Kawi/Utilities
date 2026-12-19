# Typer

**Typer** is a Luau typing-simulation function. It takes a message and produces a sequence of keyboard-like input positions, with optional callbacks for typing progress.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local typeMessage = util:Typer()
```

## Function signature

```lua
typeMessage(message, options, onType, finished)
```

- `message`: text to type.
- `options`: configuration table controlling the typing behavior.
- `onType`: callback invoked as characters are processed.
- `finished`: completion callback.

The module models keyboard layout positions and uses those positions to calculate key transitions. Consult [Main.lua](Main.lua) for the supported options and callback arguments.

**Source:** [Main.lua](Main.lua)
