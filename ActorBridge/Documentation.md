# ActorBridge

**ActorBridge** provides communication helpers for Roblox Actors, including message/event bridging and synchronized table support.

## Load

```lua
local Utility = (getgenv and getgenv().QKUtil)
    or loadstring(game:HttpGet("https://raw.githubusercontent.com/Its-Kawi/Utilities/main/Utility/Main.lua"))()

local ActorBridge = Utility:ActorBridge()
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
