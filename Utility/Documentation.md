# Utility Loader

This directory contains the main loader for the **Utilities** repository. `Main.lua` initializes the utility environment, downloads and loads the registered modules, and provides a shared interface for module access and HTTP requests.

## Quick start

Load the entry point in a Roblox environment that supports `loadstring` and the required executor APIs:

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

-- Load a module through the loader.
local Event = util:Event()

-- Short aliases are supported too.
local ESP = util:ESP()
local Serializer = util:SS()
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
| `util:Load(name, ...)` | Loads a registered module and forwards the supplied arguments. When passed an HTTP URL, fetches and executes the returned Lua source instead. |
| `util:Download(name)` | Returns the compiled loader function for a module. Call the returned function to execute the module. |
| `util:DeleteCache()` | Deletes the loader's on-disk cache and the cached Fire Library file. It does not reset modules already running in the current environment. |
| `util:HttpGet(url, headers?, retry?)` | Performs a GET request and returns `body, success, statusCode`. Successful responses are cached for up to four hours. |
| `util:HttpGetAsync(url, headers?, retry?)` | Performs a GET request through the timeout-aware worker. |
| `util:HttpPost(url, body, headers?, retry?)` | Performs a POST request and returns `body, success, statusCode`. |
| `util:HttpPostAsync(url, body, headers?, retry?)` | Performs a POST request through the timeout-aware worker. |
| `util:CallWithTimeout(fn, timeout, ...)` | Runs a function in a spawned task and waits up to the specified timeout. |
| `Utility.Modules` | Frozen list of registered module names. |
| `Utility.Utils` | Alias for `Utility.Modules`. |
| `Utility.Utililites` | Legacy misspelled alias for `Utility.Modules`. |
| `Utility.Debug` | Debug settings table. `ShowTimeoutWarnings` controls timeout warning output. |

### Loading modules

Use the module name as a method to load and retrieve its result:

```lua
local Data = util:Data()
local Event = util:Load("Event")
```

For direct control over compilation and execution, use `Download`:

```lua
local loadEvent = util:Download("Event")
local Event = loadEvent()
```

The loader caches module results in memory, so subsequent calls for the same module return the cached result.

### HTTP requests

```lua
local body, success, statusCode = util:HttpGet(
    "https://example.com/data",
    { ["Accept"] = "application/json" }
)

if success then
    print(statusCode, body)
end

local response, posted, postStatus = util:HttpPost(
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
- `util:DeleteCache()` removes the on-disk loader cache and the cached `FireLibrary/Library.lua` file so that it can be fetched again.

## Runtime requirements

This loader is intended for a Roblox environment with executor-style capabilities. It relies on Roblox services such as `HttpService` and `EncodingService`, as well as runtime features including:

- `loadstring`, `getfenv`, `game`, and `debug.info`.
- `task.spawn` / `task.wait` (or compatible `spawn` / `wait` functions).
- An HTTP implementation through `request` / `http_request`, or Roblox's `game:HttpGet` and `game:HttpPost`.
- File-system functions for persistent caching, when available (such as `writefile`, `readfile`, `makefolder`, `isfile`, and `listfiles`).

Some caching behavior is optional and depends on which file-system and HTTP functions the environment provides. This loader is not intended to run as an ordinary Roblox Script or LocalScript without those capabilities.

## Security note

`util:Load(url)` and the module downloader execute Lua source returned by the specified URL. Only load code from sources you trust.
