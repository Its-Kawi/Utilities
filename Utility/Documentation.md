# Utility Loader

This directory contains the main loader for the **Utilities** repository. `Main.lua` initializes the utility environment, downloads and loads the registered modules, and provides a shared interface for module access and HTTP requests.

## Quick start

Load the entry point in a Roblox environment that supports `loadstring` and the required executor APIs:

```lua
local Utility = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua"
))()

-- Load a module through the loader.
local Event = Utility:Event()

-- Short aliases are supported too.
local ESP = Utility:ESP()
local Serializer = Utility:SS()
```

The loader stores its main instance in the environment as `QKUtil`. If it has already been initialized, running `Main.lua` again returns that existing instance instead of creating another one.

## Available modules

Modules are loaded by name. Most are sourced from their own `Main.lua` file in the repository.

| Module | Source |
| --- | --- |
| `Data` | [Data/Main.lua](../Data/Main.lua) |
| `ESPLib` | [ESPLib/Main.lua](../ESPLib/Main.lua) |
| `Event` | [Event/Main.lua](../Event/Main.lua) |
| `Physics` | [Physics/Main.lua](../Physics/Main.lua) |
| `Typer` | [Typer/Main.lua](../Typer/Main.lua) |
| `Other` | [Other/Main.lua](../Other/Main.lua) |
| `Fire` | [Fire/Main.lua](../Fire/Main.lua) |
| `EditableCursor` | [EditableCursor/Main.lua](../EditableCursor/Main.lua) |
| `KeyEnums` | [KeyEnums/Main.lua](../KeyEnums/Main.lua) |
| `SimpleSerializer` | [SimpleSerializer/Main.lua](../SimpleSerializer/Main.lua) |
| `WordList` | [WordList/Main.lua](../WordList/Main.lua) |
| `ActorBridge` | [ActorBridge/Main.lua](../ActorBridge/Main.lua) |
| `Desync` | [Physics/Desync.lua](../Physics/Desync.lua) |
| `UI` | [Fire-Library QuickLoader](https://github.com/Its-Kawi/Fire-Library) |

### Module aliases

These shortcuts resolve to the corresponding module names:

| Alias | Module |
| --- | --- |
| `ESP` | `ESPLib` |
| `Cursor` | `EditableCursor` |
| `Keys` | `KeyEnums` |
| `SS` | `SimpleSerializer` |

Module-name lookup is case-insensitive.

## Loader API

All methods below are called with the colon syntax (`:`).

| Member | Description |
| --- | --- |
| `Utility:Load(name, ...)` | Loads a registered module and forwards the supplied arguments. When passed an HTTP URL, fetches and executes the returned Lua source instead. |
| `Utility:Download(name)` | Returns the compiled loader function for a module. Call the returned function to execute the module. |
| `Utility:DeleteCache()` | Deletes the loader's on-disk cache and the cached Fire Library file. It does not reset modules already running in the current environment. |
| `Utility:HttpGet(url, headers?, retry?)` | Performs a GET request and returns `body, success, statusCode`. Successful responses are cached for up to four hours. |
| `Utility:HttpGetAsync(url, headers?, retry?)` | Performs a GET request through the timeout-aware worker. |
| `Utility:HttpPost(url, body, headers?, retry?)` | Performs a POST request and returns `body, success, statusCode`. |
| `Utility:HttpPostAsync(url, body, headers?, retry?)` | Performs a POST request through the timeout-aware worker. |
| `Utility:CallWithTimeout(fn, timeout, ...)` | Runs a function in a spawned task and waits up to the specified timeout. |
| `Utility.Modules` | Frozen list of registered module names. |
| `Utility.Utils` | Alias for `Utility.Modules`. |
| `Utility.Utililites` | Legacy misspelled alias for `Utility.Modules`. |
| `Utility.Debug` | Debug settings table. `ShowTimeoutWarnings` controls timeout warning output. |

### Loading modules

Use the module name as a method to load and retrieve its result:

```lua
local Data = Utility:Data()
local Event = Utility:Load("Event")
```

For direct control over compilation and execution, use `Download`:

```lua
local loadEvent = Utility:Download("Event")
local Event = loadEvent()
```

The loader caches module results in memory, so subsequent calls for the same module return the cached result.

### HTTP requests

```lua
local body, success, statusCode = Utility:HttpGet(
    "https://example.com/data",
    { ["Accept"] = "application/json" }
)

if success then
    print(statusCode, body)
end

local response, posted, postStatus = Utility:HttpPost(
    "https://example.com/submit",
    "example payload",
    { ["Content-Type"] = "text/plain" }
)
```

The optional headers table can include `Timeout`; the loader reads that value as the request timeout. The GET cache uses the URL and request headers as its key and expires entries after four hours. POST requests are not cached. The optional retry argument controls whether and how failed requests are retried.

## Caching and initialization

- The main loader instance is reused through the global `QKUtil` key.
- Downloaded module source is cached under `QUtil/Utilities/`, with cache timestamps under `QUtil/Cache/`.
- HTTP GET responses are persisted in `QUtil/HTTPCache` and expire after four hours.
- The loader starts downloading registered modules in the background. `Event`, `Typer`, `Other`, `Fire`, `KeyEnums`, `SimpleSerializer`, and `WordList` are also preloaded.
- `Utility:DeleteCache()` removes the on-disk loader cache and the cached `FireLibrary/Library.lua` file so that it can be fetched again.

## Runtime requirements

This loader is intended for a Roblox environment with executor-style capabilities. It relies on Roblox services such as `HttpService` and `EncodingService`, as well as runtime features including:

- `loadstring`, `getfenv`, `game`, and `debug.info`.
- `task.spawn` / `task.wait` (or compatible `spawn` / `wait` functions).
- An HTTP implementation through `request` / `http_request`, or Roblox's `game:HttpGet` and `game:HttpPost`.
- File-system functions for persistent caching, when available (such as `writefile`, `readfile`, `makefolder`, `isfile`, and `listfiles`).

Some caching behavior is optional and depends on which file-system and HTTP functions the environment provides. This loader is not intended to run as an ordinary Roblox Script or LocalScript without those capabilities.

## Security note

`Utility:Load(url)` and the module downloader execute Lua source returned by the specified URL. Only load code from sources you trust.
