# Fire

**Fire** contains client-side interaction helpers for Roblox prompts, touch interactions, and seats.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Fire = util:Fire()
```

The library members are plain functions; call them with dot syntax, for example `Fire.fireproximityprompt(prompt)`, not `Fire:fireproximityprompt(prompt)`.

## Fire a ProximityPrompt

```lua
local prompt = workspace.Door.ProximityPrompt

local accepted, reason = Fire.fireproximityprompt(
    prompt,
    2,      -- hitTimes
    true,   -- check distance
    0.5,    -- cooldown in seconds
    1       -- extra allowed distance
)

if not accepted then
    warn("Prompt was not fired; status:", reason)
end
```

Signature:

```lua
Fire.fireproximityprompt(prompt, hitTimes?, distanceCheck?, cooldown?, extraDistance?)
```

| Argument | Meaning |
| --- | --- |
| `prompt` | The ProximityPrompt to trigger. |
| `hitTimes` | Number of activation attempts; defaults to 1. |
| `distanceCheck` | When true, checks the local character/camera position against the prompt's activation distance. |
| `cooldown` | Optional per-prompt cooldown in seconds. |
| `extraDistance` | Extra distance added to `MaxActivationDistance` when checking range; defaults to approximately `0.1`. |

Return values:
- `true` means the request was accepted and the activation work was scheduled.
- `false, 1` means the distance check failed.
- `false, 2` means that prompt is on this library's cooldown.

The helper temporarily adjusts prompt properties while invoking the interaction, then restores them when the prompt remains parented to the helper's temporary part. The actual result still depends on Roblox replication, server-side checks, and the environment's available APIs.

## Touch helpers

`Fire.firetouchinterest(partA, partB, state)` exposes the module's touch helper. The `state` argument accepts `0`, `1`, `false`, or `true`; boolean values are converted to 0/1.

```lua
Fire.firetouchinterest(partA, partB, 1) -- begin touch
Fire.firetouchinterest(partA, partB, 0) -- end touch
```

The helper may temporarily alter or move parts to produce the touch interaction. Do not use it on objects whose state must remain untouched, and do not assume server-side systems will accept a client-generated touch.

`Fire.touchpart(part, useOld?)` attempts to touch `part` with a BasePart from the local character. It errors if the character has no BasePart available. The optional `useOld` flag selects the module's original touch implementation instead of its selected/fallback implementation.

## Sit on a seat

```lua
local seat = workspace.Vehicle.Seat
Fire.sit(seat)
```

The helper returns without action when the seat is missing, the local character has no Humanoid, or the seat is already occupied. Otherwise, it temporarily moves the seat to the character's HumanoidRootPart, performs a touch interaction, and restores the seat's previous pivot. The character therefore needs a HumanoidRootPart for this operation.

## Other member

`Fire.ping` stores the library's current ping estimate. The implementation updates it while its background network check is running; it is not a server-authoritative latency guarantee.

## Runtime requirements

This module expects a local player, character, camera, Workspace, RunService, ProximityPrompt, and executor-compatible interaction APIs. Behavior can vary between executors and games. It does not bypass server-side validation.

**Source:** [Main.lua](Main.lua)
