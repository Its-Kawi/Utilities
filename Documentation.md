# Utilities

A collection of Roblox Luau modules for events, UI/visual helpers, serialization, input data, Actor communication, and other scripting tasks.

This repository is designed for Roblox Luau. The shared loader also relies on executor-style environment, HTTP, and optional filesystem functions; these modules are not all suitable for a standard Script or LocalScript.

## Start here

The recommended entry point is [Utility/Main.lua](Utility/Main.lua). It creates or reuses the global `QKUtil` instance and exposes the repository modules through one interface.

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Event = util:Event()
local Serializer = util:SimpleSerializer()
```

The loader can also be loaded once by your own bootstrap and reused through `QKUtil`. Each module page includes its own examples and requirements.

## Documentation index

| Module | What it is for |
| --- | --- |
| [Utility Loader](Utility/Documentation.md) | Downloading/caching modules and using the shared HTTP helpers. |
| [Event](Event/Documentation.md) | Events, connections, waiting, racing events, and the shared clock. |
| [Data](Data/Documentation.md) | Named channels for sending and receiving messages between clients. |
| [SimpleSerializer](SimpleSerializer/Documentation.md) | Encoding and decoding Luau values and Roblox datatypes. |
| [ActorBridge](ActorBridge/Documentation.md) | Messages, remote invocation, and synchronized tables across Actor contexts. |
| [ESPLib](ESPLib/Documentation.md) | Labels, highlights, distance text, and tracer overlays for world objects. |
| [EditableCursor](EditableCursor/Documentation.md) | Custom cursor images, effects, and priority handling. |
| [Fire](Fire/Documentation.md) | Proximity-prompt and touch/seat interaction helpers. |
| [Physics](Physics/Documentation.md) | Property spoofers and the separate Desync module. |
| [Typer](Typer/Documentation.md) | A keyboard-position typing simulation with progress callbacks. |
| [Other](Other/Documentation.md) | String formatting, rich text, gradients, and color helpers. |
| [KeyEnums](KeyEnums/Documentation.md) | Roblox input-enum to virtual-key-code lookup table. |
| [WordList](WordList/Documentation.md) | Word collections, letter ordering, rare endings, and word lists. |

## Important conventions

- Loader module names are case-insensitive. Aliases include `ESP` for `ESPLib`, `Cursor` for `EditableCursor`, `Keys` for `KeyEnums`, and `SS` for `SimpleSerializer`.
- Use the syntax shown on each page. Some returned APIs are called with a dot (`.`), while others are methods called with a colon (`:`).
- Modules may cache themselves in the global environment. Reloading a module does not necessarily create a fresh instance.
- Several modules depend on Roblox services or executor-specific functions. Check the Runtime requirements section before using a module.
- Code loaded from a URL is executable code. Only load repository files or other sources you trust.

## Source and implementation

Each module's `Main.lua` is the authoritative reference for its current API. The documentation aims to describe the checked-in implementation; when a behavior depends on the executor, Roblox version, or remote backend, the module page calls that out rather than promising identical behavior everywhere.

See [LICENSE](LICENSE) for license terms.
