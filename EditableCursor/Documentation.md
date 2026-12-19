# EditableCursor

**EditableCursor** provides a cursor/effect system with configurable visual effects and priority handling.

## Load

```lua
local Utility = (getgenv and getgenv().QKUtil)
    or loadstring(game:HttpGet("https://raw.githubusercontent.com/Its-Kawi/Utilities/main/Utility/Main.lua"))()

local Cursor = Utility:EditableCursor()
-- Alias:
-- local Cursor = Utility:Cursor()
```

## Public interface

The module exposes a frozen library table. Its source includes effect lifecycle methods such as `Destroy()` and `Refresh()`, a constructor-style `new(effects)` entry point, and `SetActive(cursor, active)` for controlling cursor activity.

The exact effect names and option fields are defined in the source's effect configuration table. Check those definitions before supplying custom effects.

**Source:** [Main.lua](Main.lua)
