# Typer

**Typer** is a Luau typing-simulation function. It takes a message and produces a sequence of keyboard-like input positions, with optional callbacks for typing progress.

## Load

```lua
local Utility = (getgenv and getgenv().QKUtil)
    or loadstring(game:HttpGet("https://raw.githubusercontent.com/Its-Kawi/Utilities/main/Utility/Main.lua"))()

local typeMessage = Utility:Typer()
```

## Function signature

```lua
typeMessage(message, options, onType, finished)
```

- `message`: text to type.
- `options`: configuration table controlling the typing behavior.
- `onType`: callback invoked as characters are processed.
- `finished`: completion callback.

The module models keyboard layout positions and uses those positions to calculate key transitions. Consult [Main.lua](Main.lua) for the supported options and callback arguments.

**Source:** [Main.lua](Main.lua)
