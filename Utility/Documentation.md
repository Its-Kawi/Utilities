# Utility Loader

`Utility/Main.lua` is the entry point for the repository. It creates the shared `QKUtil` object, downloads registered modules, caches their source, and exposes HTTP helpers.

## Load the utility

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()
```

The loader stores the instance in the global environment under `QKUtil`. Running the loader again returns that existing instance.

The loader expects a Roblox Luau environment with `getfenv`, `loadstring`, `game`, `task`, `debug.info`, and `HttpService` / `EncodingService`. Executor-provided HTTP and filesystem functions enable its request and disk-cache paths.

## Load modules

The normal form is a colon call using the registered module name:

```lua
local Event = util:Event()
local Serializer = util:SimpleSerializer()

-- Aliases:
local ESP = util:ESP() -- same module as ESPLib
local Cursor = util:Cursor() -- same module as EditableCursor
local Keys = util:Keys() -- same module as KeyEnums
local SS = util:SS() -- same module as SimpleSerializer
```

You can also use `util:Load(name, ...)`:

```lua
local Event = util:Load("Event")
local Typer = util:Load("Typer")
```

Module names are case-insensitive. Aliases are `ESP` → `ESPLib`, `Cursor` → `EditableCursor`, `Keys` → `KeyEnums`, and `SS` → `SimpleSerializer`.

The loader caches module functions and their returned values. Repeated calls normally return the cached module result rather than creating a new library instance.

## Compile without immediately executing

`util:Download(name)` returns a compiled function for the requested module. Call that function to execute the module:

```lua
local loadEvent = util:Download("Event")
local Event = loadEvent()
```

Use this when you need to separate fetching/compilation from execution. The loader retries module downloads that fail transiently; an unavailable module can therefore keep retrying while the loader is trying to resolve it.

## Registered modules

| Name | Source file |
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

`Desync` and `UI` are URL-backed entries rather than ordinary folders with a `Main.lua` module in this repository.

## HTTP helpers

All HTTP helpers use colon syntax.

### GET

```lua
local body, success, statusCode = util:HttpGet(
    "https://example.com/data",
    { ["Accept"] = "application/json" }
)

if success then
    print("HTTP", statusCode)
    print(body)
else
    warn("GET failed:", statusCode, body)
end
```

`HttpGet(url, headers?, retry?)` returns `body, success, statusCode`. GET responses are cached using the URL and request headers as the cache key; successful responses are retained for up to four hours. When a cached response exists, the loader can return it immediately while refreshing it in the background.

`HttpGetAsync(url, headers?, retry?)` performs the request through the timeout-aware worker and can be used when you do not want the cached `HttpGet` path.

### POST

```lua
local body, success, statusCode = util:HttpPost(
    "https://example.com/submit",
    "example payload",
    { ["Content-Type"] = "text/plain" }
)

if not success then
    warn("POST failed:", statusCode, body)
end
```

`HttpPost(url, body, headers?, retry?)` returns the same three values as GET. POST results are not cached. `HttpPostAsync()` uses the timeout-aware worker.

### Headers, timeout, and retry

- The optional headers table is forwarded to the request implementation.
- A numeric `headers.Timeout` value sets the request timeout; the loader removes that helper field before sending the remaining headers.
- The default timeout is about 3.5 seconds for async GET and 5 seconds for async POST.
- `retry` can be a number of attempts or `true` for repeated attempts. With `true`, the retry loop can continue indefinitely while the request keeps failing.

Use retrying requests only when an indefinite retry is acceptable for the calling task.

## Run a function with a timeout

```lua
local result = util:CallWithTimeout(function(value)
    return value * 2
end, 2, 21)

print(result) -- 42
```

Signature: `util:CallWithTimeout(fn, timeout?, ...)`.

The function runs in a spawned task. If it finishes within the timeout, its return values are returned. If it exceeds the timeout, the loader returns nil and can emit a warning when `util.Debug.ShowTimeoutWarnings` is enabled. The spawned function is not cancelled when the wait times out, so it may continue running.

## Cache behavior

The loader has several separate caches:

- **Global loader instance:** stored as `QKUtil`.
- **Compiled module source:** cached in memory and, when filesystem APIs are available, under `QUtil/Utilities/`.
- **Module result:** cached in memory after the module function is executed.
- **GET responses:** cached in memory and optionally persisted in `QUtil/HTTPCache` for up to four hours.
- **Cache timestamps:** stored under `QUtil/Cache/`.

The loader starts downloading registered modules in the background. It also executes selected modules as preloads: `Event`, `Typer`, `Other`, `Fire`, `KeyEnums`, `SimpleSerializer`, and `WordList`.

## Clear the disk cache

```lua
util:DeleteCache()
```

This removes the `QUtil` on-disk cache folder and the cached `FireLibrary/Library.lua` file so they can be downloaded again. It does not unload modules already running in the current environment or reset their in-memory results.

Filesystem caching is optional. The loader checks for functions such as `writefile`, `readfile`, `makefolder`, `isfile`, `isfolder`, and `listfiles`; without the required set, it can still use the available HTTP path but persistent cache features are unavailable.

## Introspection and debug settings

| Member | Description |
| --- | --- |
| `util.Modules` | Frozen array of registered module names. |
| `util.Utils` | Alias for `util.Modules`. |
| `util.Utililites` | Legacy misspelled alias for `util.Modules`. |
| `util.Debug.ShowTimeoutWarnings` | Enables/disables warning output for timed-out calls. |

The spelling `Utililites` is intentionally kept for compatibility with existing scripts.

## Security note

`util:Load(url)` compiles and executes the downloaded response as Lua code. Module downloads do the same for repository source files. A valid HTTP response is not proof that its code is safe. Only load URLs and repository revisions you trust.

**Source:** [Main.lua](Main.lua)
