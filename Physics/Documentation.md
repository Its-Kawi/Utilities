# Physics

**Physics** provides physics/property utilities for Roblox instances, including property spoofing helpers.

## Load

```lua
local Utility = (getgenv and getgenv().QKUtil)
    or loadstring(game:HttpGet("https://raw.githubusercontent.com/Its-Kawi/Utilities/main/Utility/Main.lua"))()

local Physics = Utility:Physics()
```

## Public interface

The module exposes:

- `Physics:Spoof(object)` — creates a property-spoofer proxy for an object.
- `Physics:SpoofPlayer()` — creates a player/character-related spoofer.
- Spoofer lifecycle methods including `Set()`, `Restore()`, and `Unlink()`.

The module also tracks character updates internally. The precise properties and behavior supported by each spoofer are implementation-defined; review [Main.lua](Main.lua) before use.

## Related module: Desync

The loader also registers `Desync`, sourced from [Desync.lua](Desync.lua). Load it with `Utility:Desync()`. It is a separate physics-related module and is not the same as `Physics`.

**Sources:** [Main.lua](Main.lua), [Desync.lua](Desync.lua)
