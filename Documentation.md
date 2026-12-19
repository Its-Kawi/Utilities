# Utilities

A collection of Roblox Luau utility modules. The repository includes a shared loader, standalone modules, and module-specific documentation.

## Quick start

The recommended entry point is [Utility/Main.lua](Utility/Main.lua). It exposes modules through the shared `QKUtil` loader.

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Event = util:Event()
local ESP = util:ESPLib() -- Alias: util:ESP()
```

The loader caches its instance in the global `QKUtil` key. The loader and most modules require a Roblox Luau environment with executor-style APIs; they are not ordinary standalone Lua libraries.

## Modules

| Module | Documentation |
| --- | --- |
| ActorBridge | [Documentation](ActorBridge/Documentation.md) |
| Data | [Documentation](Data/Documentation.md) |
| ESPLib | [Documentation](ESPLib/Documentation.md) |
| EditableCursor | [Documentation](EditableCursor/Documentation.md) |
| Event | [Documentation](Event/Documentation.md) |
| Fire | [Documentation](Fire/Documentation.md) |
| KeyEnums | [Documentation](KeyEnums/Documentation.md) |
| Other | [Documentation](Other/Documentation.md) |
| Physics | [Documentation](Physics/Documentation.md) |
| SimpleSerializer | [Documentation](SimpleSerializer/Documentation.md) |
| Typer | [Documentation](Typer/Documentation.md) |
| Utility Loader | [Documentation](Utility/Documentation.md) |
| WordList | [Documentation](WordList/Documentation.md) |

## Notes

- Module-specific documentation describes each module's intended interface and runtime requirements.
- `Physics/Desync.lua` is exposed through the loader as `util:Desync()`; see [Physics documentation](Physics/Documentation.md).
- `Utility:Load(url)` executes downloaded Lua source. Only load code from sources you trust.
- Some modules depend on executor-only APIs or Roblox services. Check each module's documentation before use.

## License

See [LICENSE](LICENSE).
