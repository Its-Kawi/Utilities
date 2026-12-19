# ActorBridge

**ActorBridge** moves messages between a client-side script and a Roblox `Actor` execution context. It supports event messages, request/response calls, and a synchronized table.

The module has two bridge constructors. The client side creates a bridge from an `Actor` instance; the Actor side creates its matching bridge from the bridge ID.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local ActorBridge = util:ActorBridge()
```

The loader fetches `Main.lua`, which in turn loads [Client.lua](Client.lua) and [Actor.lua](Actor.lua). Those files are part of the implementation; do not remove them if you use the online loader.

## Create the client-side bridge

Call `ActorBridge.new(actor)` with an actual Roblox `Actor` instance. This form is intended for the client context.

```lua
local actor = workspace:WaitForChild("WorkerActor")
local bridge = ActorBridge.new(actor)

bridge.Event:Connect(function(message, extra)
    print("From Actor:", message, extra)
end)

-- Bootstrap the matching bridge inside the Actor context.
local actorSource = [[
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()
local ActorBridge = util:ActorBridge()
local actorBridge = ActorBridge.new(...)

actorBridge.Event:Connect(function(message, data)
    print("From client:", message, data)
end)

actorBridge:AwaitConnection()
actorBridge:Fire("Ready")
]]

run_on_actor(actor, actorSource, bridge.ID)

bridge:AwaitConnection()
bridge:Fire("Start", { Count = 5 })
```

`bridge:AwaitConnection()` yields until `.Connected` becomes true and then returns the bridge. The client-side bridge assigns its own numeric `.ID`.

## Create the matching Actor-side bridge

The client bridge exposes its generated ID as `.ID`. Pass that value into code running in the Actor, then call `ActorBridge.new(id)` there. The Actor-side constructor accepts a string or number.

The full paired example above uses `run_on_actor(actor, source, bridge.ID)`. `run_on_actor` is an executor/environment facility, not a standard Roblox API. The ID must match on both sides; a mismatch creates a different bridge and the two ends will not exchange messages.

## Send and receive events

Both bridge types expose:

| Member | Description |
| --- | --- |
| `.ID` | Bridge identifier. |
| `.Event` | Event fired with the message arguments received from the other context. |
| `.Connected` | Whether the other side has completed its connection handshake. |
| `.OnInvoke` | Callback invoked when the other side calls `:Invoke()`. |
| `:Fire(...)` | Sends message arguments to the paired bridge. |
| `:Invoke(...)` | Sends a request and yields for the response. |
| `:AwaitConnection()` | Yields until connected, then returns the bridge. |

## Request a result with Invoke

Set `OnInvoke` on the side that should handle the request. Its return values are sent back to the caller.

```lua
-- On the receiving side:
bridge.OnInvoke = function(action, value)
    if action == "Double" then
        return value * 2
    end

    return nil, "Unknown action"
end

-- On the requesting side:
local result = bridge:Invoke("Double", 21)
print(result) -- 42
```

The implementation wraps the callback in `pcall`. If the remote callback errors, the caller receives an error from `:Invoke()`. Invocation waits for a response; do not call it before the bridge can connect.

## Synchronize a table

The client-side module exposes `ActorBridge.newSyncedTable(bridge, initialTable?)`. It waits for the bridge connection, sends the initial table state, and returns a proxy whose top-level key changes are sent to the other side.

```lua
-- Client context:
local state = ActorBridge.newSyncedTable(bridge, {
    Coins = 10,
    Ready = false,
})

state.Coins += 5
state.Ready = true
```

On the Actor side, wait for the synchronized table:

```lua
-- Actor context:
local state = bridge:AwaitSyncedTable()
print(state.Coins, state.Ready)
state.Ready = false
```

The synchronized proxy supports normal top-level indexing, assignment, iteration, and length operations. The sync code batches updates; nested table mutation is not automatically a deep observable operation. Reassign a top-level key after changing a nested table if you need that change transmitted.

## Requirements and troubleshooting

- The client constructor requires an `Actor` instance; the Actor-side constructor requires a string or number ID.
- The environment needs the module's Actor execution support, including `run_on_actor` for the client side.
- The implementation uses filesystem-backed message transport between contexts. The required file APIs and shared folders must be available to the execution environment.
- Both ends must load compatible ActorBridge code and use the same bridge ID.
- `:Invoke()` waits synchronously for its response. Ensure `.OnInvoke` is set on the receiving side.
- Avoid sending unsupported values; the bridge uses SimpleSerializer internally.

**Sources:** [Main.lua](Main.lua), [Actor.lua](Actor.lua), [Client.lua](Client.lua)
