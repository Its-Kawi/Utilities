# KeyEnums

**KeyEnums** maps Roblox input enums to numeric virtual-key-style codes.

## Load

```lua
local Utility = (getgenv and getgenv().QKUtil)
    or loadstring(game:HttpGet("https://raw.githubusercontent.com/Its-Kawi/Utilities/main/Utility/Main.lua"))()

local KeyEnums = Utility:KeyEnums()
-- Alias:
-- local KeyEnums = Utility:Keys()
```

## Usage

The returned table is keyed by Roblox `Enum.UserInputType` and `Enum.KeyCode` values:

```lua
local keyCode = KeyEnums[Enum.KeyCode.Return]
local mouseCode = KeyEnums[Enum.UserInputType.MouseButton1]
```

It includes mappings for mouse buttons, control/navigation keys, digits, letters, numpad keys, function keys, lock keys, punctuation, and gamepad buttons. The exact numeric values are listed in [Main.lua](Main.lua).

**Source:** [Main.lua](Main.lua)
