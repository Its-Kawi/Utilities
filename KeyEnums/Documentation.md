# KeyEnums

**KeyEnums** is a lookup table that maps Roblox input enums to numeric virtual-key-style codes. It does not listen for input or simulate key presses.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local KeyEnums = util:KeyEnums()
-- Alias: util:Keys()
```

## Look up a code

The table accepts both `Enum.KeyCode` values and mouse-button `Enum.UserInputType` values.

```lua
local enterCode = KeyEnums[Enum.KeyCode.Return]       -- 0x0D
local leftCode = KeyEnums[Enum.KeyCode.Left]          -- 0x25
local mouseCode = KeyEnums[Enum.UserInputType.MouseButton1] -- 0x01

print(enterCode)
```

The values are numbers. You can format them as hexadecimal with `string.format("0x%02X", code)`.

## Available mappings

| Group | Mapped values |
| --- | --- |
| Mouse | MouseButton1, MouseButton2, MouseButton3 |
| Control | Backspace, Tab, Clear, Return, Shift, Control, Alt, Pause, CapsLock, Escape, Space |
| Navigation | PageUp, PageDown, End, Home, arrows, Print, Insert, Delete |
| Digits | Zero through Nine |
| Letters | A through Z |
| Numpad | Keypad digits, Multiply, Plus, Minus, Period, Divide |
| Function | F1 through F15 |
| Lock | NumLock, ScrollLock |
| Punctuation | Semicolon, Equals, Comma, Minus, Period, Slash, Backquote, brackets, BackSlash, Quote |
| Gamepad | ButtonA/B/X/Y, shoulder/trigger buttons, D-pad, Start, Select, L3, R3 |

## Handle unmapped input

Not every Roblox enum is present in the lookup table. An unknown key returns `nil`, so check before using it:

```lua
local code = KeyEnums[input.KeyCode]

if code then
    print(("Virtual key code: 0x%02X"):format(code))
else
    print("No mapping for", input.KeyCode)
end
```

Mouse buttons are keyed by `input.UserInputType`, not `input.KeyCode`. Keyboard and gamepad buttons are keyed by `input.KeyCode`.

**Source:** [Main.lua](Main.lua)
