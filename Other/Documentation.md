# Other

**Other** is a collection of general-purpose Roblox Luau helpers, including string formatting, rich-text utilities, color effects, and character iteration.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Other = util:Other()
```

## Public helpers

- `Smart(str)` — formats text by inserting spaces at likely word boundaries and normalizing spacing.
- `GetCharacters(str)` — returns the UTF-8 characters in a string as an array.
- `RotateColor(color, pattern?)` — reorders the RGB channels using the supplied channel pattern; defaults to `{ "G", "B", "R" }`.
- `RichPaint(text, color3)` — escapes rich-text-sensitive characters and wraps the text in a rich-text color tag.
- `RichGradient(text, c1, c2, offset?)` — creates per-character rich-text color tags interpolated between two colors.
- `RGBGradient(str, offset, speed?, saturation?, value?, mirror?)` — generates a rich-text gradient using HSV colors.
- `RichEscape(text)` — escapes characters that have special meaning in Roblox rich text.
- `Memoize(fn, skipFirst?)` — currently returns the supplied function unchanged; the memoization implementation is disabled in this source version.

Color arguments use Roblox `Color3` values. Refer to [Main.lua](Main.lua) for exact argument behavior and implementation details.

**Source:** [Main.lua](Main.lua)
