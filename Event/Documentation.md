# Event

A lightweight event library for Roblox Luau. It provides event objects, connection objects, one-shot listeners, yielding waits, and helpers for racing multiple events.

## Load through the Utilities loader

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()
local Event = util:Event()
```

The loader caches the module instance. The module also caches itself in the environment under `EventLib1`.

## Create and use an event

```lua
local event = Event.new()
-- Equivalent:
-- local event = Event()

local connection = event:Connect(function(message)
    print(message)
end)

event:Fire("Hello")
connection:Disconnect()
```

## Event API

| Member | Description |
| --- | --- |
| `:Connect(callback)` | Adds a listener and returns a connection. |
| `:Once(callback)` | Adds a listener that disconnects itself before invoking the callback. |
| `:Wait()` | Yields until the event fires, then returns its arguments. |
| `:Fire(...)` | Schedules each enabled, connected listener with `task.spawn`. |
| `:DisconnectAll()` | Disconnects all listeners on the event. |
| `:Cleanup()` | Removes disconnected connections from the event's internal list when cleanup is needed. |
| `.Enabled` | Enables or disables firing on the event. |

## Connection API

| Member | Description |
| --- | --- |
| `:Disconnect()` | Disconnects the listener. |
| `:Fire(...)` | Schedules this listener if it and its parent event are enabled. |
| `.Enabled` | Enables or disables this listener. |
| `.Connected` | Current connection state; treat this as library-managed state. |
| `.Callback` | The listener callback. |
| `.Parent` | The event that owns the connection. |

Callbacks are scheduled asynchronously with `task.spawn`; they do not run inline in the call to `:Fire()`. This does not guarantee thread safety or that callbacks cannot yield or error. `:Wait()` yields the calling thread until a fire occurs.

## Event helpers

### RaceEvents

`Event:RaceEvents(event1, event2, ...)` waits for the first event to fire. It returns the winning event's 1-based position followed by the event's fired arguments. It also accepts a single array of events.

```lua
local winner, value = Event:RaceEvents(eventA, eventB)
print("Winner index:", winner, "Value:", value)
```

With no events, it returns nothing. With one event, it returns that event's `:Wait()` results directly.

### RaceEventsWithTimeout

`Event:RaceEventsWithTimeout(events, timeout)` adds a timeout event to the supplied events array and races them. It returns a boolean indicating whether a non-timeout event won, followed by a packed table containing the winning event's arguments (with an `n` field recording the argument count).

**Note:** The implementation copies the supplied events into an internal array before adding the timeout event, so your original list is not modified.

### Clock

`Event.Clock` is a continuously fired event driven by Roblox RunService timing signals and deferred scheduling. Its callback receives a delta-time value and an `isDefer` flag. Exact scheduling behavior depends on the current implementation and Roblox runtime.

```lua
Event.Clock:Connect(function(deltaTime, isDefer)
    -- Runs on clock updates.
end)
```

## Runtime requirements

This module uses Roblox APIs including `Instance.new("BindableEvent")`, `task.spawn`, `task.defer`, `task.delay`, `RunService`, and `tick`. It is intended for Roblox Luau, not generic Lua.

**Source:** [Main.lua](Main.lua)
