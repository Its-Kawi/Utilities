# Other

**Other** is a collection of general-purpose Roblox Luau helpers, including string formatting, rich-text utilities, color effects, and memoization.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Other = util:Other()
```

## Public helpers

The source includes methods such as:

- `Smart(str)` — normalizes spacing in text.
- `RotateColor(color, pattern)` — transforms/rotates a color using a pattern.
- `RichPaint(text, color3)` — wraps escaped text in a rich-text color tag.
- `RichGradient(text, c1, c2, offset)` — creates rich-text gradient output.
- `RGBGradient(str, offset, speed, saturation, value, mirror)` — generates an animated-style RGB gradient string.
- `RichEscape(text)` — escapes characters that have special meaning in rich text.
- `Memoize(...) ` — exposes the module's memoization helper.

Refer to the implementation for accepted color/pattern formats and optional arguments.

**Source:** [Main.lua](Main.lua)
