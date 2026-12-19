# Other

**Other** is a collection of general-purpose Roblox Luau helpers, including string formatting, rich-text utilities, color effects, and memoization.

## Load

```lua
local Utility = (getgenv and getgenv().QKUtil)
    or loadstring(game:HttpGet("https://raw.githubusercontent.com/Its-Kawi/Utilities/main/Utility/Main.lua"))()

local Other = Utility:Other()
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
