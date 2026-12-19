# Other

**Other** is a collection of string, rich-text, color, and UTF-8 helpers for Roblox Luau.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Other = util:Other()
```

All examples below use the colon syntax because these functions are defined as methods on the returned library table.

## Split text into UTF-8 characters

```lua
local characters = Other:GetCharacters("café")

for index, character in characters do
    print(index, character)
end
```

`GetCharacters(str)` returns an array containing each UTF-8 codepoint as a string. This is useful when you need to process text by character rather than by byte.

## Format identifier-like text

```lua
print(Other:Smart("helloWorld"))       -- Hello World
print(Other:Smart("HTTPRequest"))      -- HTTP Request
print(Other:Smart("playerLevel42"))    -- Player Level 42
```

`Smart(str)` attempts to split words at capitalization, punctuation/special-character, and letter/number boundaries, then capitalizes the first character. It is a heuristic formatter, not a full natural-language tokenizer.

## Color channel rotation

```lua
local source = Color3.fromRGB(255, 80, 20)
local rotated = Other:RotateColor(source)
```

`RotateColor(color, pattern?)` currently returns the same channel values with the default pattern `{ "G", "B", "R" }`. In the checked-in implementation, each listed channel is copied back to the same named channel, so changing the order does not actually rotate RGB values. A custom pattern that omits a channel can leave a missing component and cause an invalid Color3 construction.

## Rich text helpers

These functions return strings containing Roblox RichText tags. Set `TextLabel.RichText = true` (or the matching text object's RichText property) when displaying the result.

```lua
label.RichText = true

label.Text = Other:RichPaint(
    "Important",
    Color3.fromRGB(255, 100, 100)
)

label.Text = Other:RichGradient(
    "Gradient text",
    Color3.fromRGB(255, 80, 80),
    Color3.fromRGB(80, 160, 255)
)
```

| Function | What it returns |
| --- | --- |
| `RichEscape(text)` | Escapes `&`, angle brackets, quotes, apostrophes, and null characters for RichText. |
| `RichPaint(text, color3)` | Escaped text wrapped in a single color `<font>` tag. |
| `RichGradient(text, color1, color2, offset?)` | Each UTF-8 character wrapped in a color tag interpolated between two Color3 values. The offset shifts the gradient. |
| `RGBGradient(text, offset, speed?, saturation?, value?, mirror?)` | Builds a gradient using HSV colors and the supplied animation offset. |

Example for a changing RGB effect:

```lua
local RunService = game:GetService("RunService")

RunService.RenderStepped:Connect(function()
    label.Text = Other:RGBGradient(
        "Rainbow",
        os.clock(),
        2,
        1,
        1,
        false
    )
end)
```

`RGBGradient` requires a numeric `offset`; optional `speed`, `saturation`, and `value` default to 2, 1, and 1. The `mirror` flag changes the two hue endpoints.

## Memoize helper

`Other:Memoize(fn, skipFirst?)` currently returns `fn` unchanged. The cache implementation is commented out in this source version, so this method does not memoize calls.

**Source:** [Main.lua](Main.lua)
