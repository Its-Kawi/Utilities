# Typer

**Typer** returns a function that simulates typing by moving between positions on a keyboard layout. It reports the generated text through callbacks; it does not send actual keyboard input to Roblox or the operating system.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local typeMessage = util:Typer()
```

## Basic usage

```lua
typeMessage(
    "Hello, world!",
    nil,
    function(currentText, lastCharacter)
        print(currentText)
    end,
    function(originalMessage)
        print("Finished:", originalMessage)
    end
)
```

Function signature:

```lua
typeMessage(message, options?, onType?, finished?)
```

| Parameter | Type | Meaning |
| --- | --- | --- |
| `message` | string | Text to simulate. |
| `options` | table? | Optional settings. Missing fields use the defaults below. |
| `onType` | function? | Called as characters are added or removed from the simulated text. |
| `finished` | function? | Called after the simulation finishes. Receives the original message string. |

Callbacks are scheduled with `task.spawn`, so they run asynchronously relative to the main simulation loop.

## Options

| Option | Default | Effect |
| --- | ---: | --- |
| `Speed` | `100` | Controls the delay between key positions. Higher values are faster; `100` removes the movement delay. `0` is the slowest setting in the current formula. |
| `Accuracy` | `95` | Controls the chance of selecting the intended key instead of a nearby key. Higher values reduce simulated mistakes. |
| `AccuracyMinimum` | `100` | Additional value used in the effective-accuracy formula. Defaults are intended to be left unchanged unless you understand that formula. |
| `SlowdownFactor` | `0.75` | Scales the pauses between typing steps and correction steps. |
| `AllowIncorrect` | `true` | Allows the simulator to select a nearby key for a simulated typo. |

Example with fewer simulated mistakes and incorrect neighboring keys disabled:

```lua
typeMessage("Example message", {
    Speed = 85,
    Accuracy = 100,
    AllowIncorrect = false,
}, function(currentText, lastCharacter)
    print(currentText, lastCharacter)
end)
```

The module computes an effective accuracy from both `Accuracy` and `AccuracyMinimum`; they are not independent probability percentages. The intended values are percentage-like numbers, but the code does not clamp them to a range.

## Callback behavior

`onType(currentText, lastCharacter)` is called after a character is appended. When the simulator removes text while correcting a simulated typo, it calls the callback with the updated text and an empty second argument. Use this to redraw a textbox or display.

`finished(originalMessage)` receives the original input string. It is a completion notification, not the final generated text.

## Keyboard layout limitations

The internal layout covers the characters explicitly listed in the source: a US-style set of letters, digits, punctuation, space, and newline. It does not implement a general keyboard layout or arbitrary Unicode input. Characters outside the mapping resolve to a fallback keyboard position, so they may be replaced by an unrelated key rather than preserved.

The function runs its timing loop in the calling thread, while callbacks are spawned separately. Run it from a task/thread that is safe to yield.

**Source:** [Main.lua](Main.lua)
