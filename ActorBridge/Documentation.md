# ActorBridge

**ActorBridge** provides communication helpers for Roblox Actors, including message/event bridging and synchronized table support.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local ActorBridge = util:ActorBridge()
```

## Public interface

The module exposes a constructor:

```lua
local bridge = ActorBridge.new(actor)
```

The bridge implementation supports event-style message delivery, invocation handling, connection state, and synchronized table creation. The main implementation is in [Main.lua](Main.lua); supporting Actor-side and Client-side code is in [Actor.lua](Actor.lua) and [Client.lua](Client.lua).

## Requirements

This module relies on Roblox Actor functionality and environment-specific Actor execution support. Ensure the target environment provides the functions expected by the implementation before using it.

**Sources:** [Main.lua](Main.lua), [Actor.lua](Actor.lua), [Client.lua](Client.lua)
