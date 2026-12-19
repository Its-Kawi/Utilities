# ActorBridge

**ActorBridge** provides communication helpers for Roblox Actors, including event/message delivery, invocation handling, and synchronized-table support.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local ActorBridge = util:ActorBridge()
```

## Create a bridge

`ActorBridge.new(value)` accepts either a Roblox `Actor` instance or a string/number ID. An Actor instance creates the client-side bridge; a string or number creates the Actor-side bridge.

```lua
local bridge = ActorBridge.new(actor)
bridge.Event:Connect(function(message)
    print(message)
end)

bridge:AwaitConnection()
bridge:Fire("Hello from the other context")
```

## Public interface

- `ActorBridge.new(actorOrId)` — creates or retrieves a bridge.
- `bridge.Event` — event fired when messages arrive.
- `bridge:Fire(...)` — sends a message to the paired context.
- `bridge:Invoke(...)` — sends an invocation and waits for the response.
- `bridge.OnInvoke` — callback used to handle incoming invocations.
- `bridge:AwaitConnection()` — yields until the bridge is connected and returns the bridge.
- `bridge.Connected` — connection state.
- `ActorBridge.newSyncedTable(bridge, initialTable?)` — creates or returns a synchronized table for a client-side bridge.

The module requires Roblox Actor support and executor/environment-specific facilities for running code in Actor contexts. The client-side implementation also uses filesystem-backed message transport. Ensure the target environment provides the functions expected by the implementation.

**Sources:** [Main.lua](Main.lua), [Actor.lua](Actor.lua), [Client.lua](Client.lua)
