# Fire

**Fire** is a Roblox utility library containing interaction helpers for in-world objects.

## Load

```lua
local Utility = (getgenv and getgenv().QKUtil)
    or loadstring(game:HttpGet("https://raw.githubusercontent.com/Its-Kawi/Utilities/main/Utility/Main.lua"))()

local Fire = Utility:Fire()
```

## Included helpers

The source exposes helpers including:

- `fireproximityprompt(...)` — handles firing a `ProximityPrompt` with configurable hit count, distance checking, cooldown, and extra distance parameters.
- `sit(seatPart)` — provides a seat interaction helper.

The implementation also contains internal timing and position utilities used by these operations. Refer to the source for the complete parameter behavior.

**Source:** [Main.lua](Main.lua)
