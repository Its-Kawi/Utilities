# ESPLib

**ESPLib** is a Roblox Luau library for creating and managing ESP-style visual overlays. The module builds on Roblox GUI and drawing-related objects to display information about in-world objects.

## Load

```lua
local Utility = (getgenv and getgenv().QKUtil)
    or loadstring(game:HttpGet("https://raw.githubusercontent.com/Its-Kawi/Utilities/main/Utility/Main.lua"))()

local ESP = Utility:ESPLib()
-- Alias:
-- local ESP = Utility:ESP()
```

## Notes

- The module is generated from a Roblox UI hierarchy and contains its own visual components and event helpers.
- Its implementation exposes lifecycle and event-related methods; consult the source for the exact object/configuration interface.
- Run it in a compatible Roblox Luau environment. It is not a standalone web or desktop library.

**Source:** [Main.lua](Main.lua)
