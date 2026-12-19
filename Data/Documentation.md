# Data

**Data** is a named-channel messaging module. A channel can send structured values or raw strings and expose events for incoming messages.

> **Source note:** `Data/Main.lua` is obfuscated. The examples below describe the public API currently documented for this build; details that cannot be inspected directly are identified as backend- or environment-dependent.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Data = util:Data()
```

The module is also available as [Main.lua](Main.lua) for direct loading. Using the shared loader is preferable when the rest of the Utilities repository is already initialized.

## Create or retrieve a channel

A channel name is the key used by scripts that need to communicate. Both sides must use the same name.

```lua
local channel = Data.new("MyChannel")

-- Retrieve the local channel object by name.
-- If it is not cached in this environment, it is created.
local sameChannel = Data.get("MyChannel")
```

`Data.fromExisting("MyChannel")` is an alias for retrieving a channel by name.

## Send messages

Use `:Send()` for values handled by the module's serializer. Use `:SendRaw()` when the payload is already a string.

```lua
channel:Send({
    Type = "Notice",
    Text = "Hello from this client",
    Count = 3,
})

channel:SendRaw("ready")
```

Both methods accept an optional recipient after the payload. The recipient may be a Roblox `Player` or an encoded target string.

```lua
channel:Send({ Type = "PrivateNotice" }, targetPlayer)
channel:SendRaw("private text", targetPlayer)
```

With no target, the library sends without an explicit recipient restriction. Do not assume that channel names or encoded IDs make messages private or authenticated.

## Send method variants

| Method | Intended behavior |
| --- | --- |
| `:Send(data, target?)` | Sends a structured value through the normal send path. |
| `:SendAsync(data, target?)` | Retries structured sends until a send succeeds. |
| `:SendAsyncUnsafe(data, target?)` | Makes one structured-send attempt without the retry loop. |
| `:SendRaw(text, target?)` | Sends a raw string through the normal send path. |
| `:SendRawAsync(text, target?)` | Retries raw-string sends until a send succeeds. |
| `:SendRawAsyncUnsafe(text, target?)` | Makes one raw-send attempt without the retry loop. |

The retrying variants can keep waiting while the remote service is unavailable. Use them only when that retry behavior is appropriate for the calling task.

## Receive messages

Connect to `OnMessage` for structured values and `OnMessageRaw` for raw strings. Each event callback receives the payload, the resolved sender when available, and the complete message record.

```lua
channel.OnMessage:Connect(function(data, sender, message)
    print("Structured payload:", data)
    print("Sender:", sender and sender.Name or "unknown")
    print("Message id:", message.MessageId)
end)

channel.OnMessageRaw:Connect(function(text, sender, message)
    print("Raw payload:", text)
end)
```

Use `MessageReceived` when one callback should receive both structured and raw message records:

```lua
channel.MessageReceived:Connect(function(message)
    print(message.ChannelName, message.Text, message.IsRaw)
end)
```

The message record contains fields such as `Hash`, `Sender`, `IsServerMessage`, `Message`, `Text`, `Timestamp`, `Took`, `MessageId`, `IsRaw`, `ViaHTTP`, and `ChannelName`. A sender can be `nil` when it cannot be resolved to a local `Player`.

## Channel state and configuration

| Member | Meaning |
| --- | --- |
| `.Enabled` | Enables or suppresses delivery of the channel's listening events. |
| `.Ping` | Read-only timing value reported by the channel. |
| `.ChannelName` | Read-only channel name. |
| `.Disconnected` | Read-only state set after local disconnection. |
| `.HTTPMode` | Read-only indicator that HTTP transport is being used. |
| `.WebSocketMode` | Read-only indicator that WebSocket transport is being used. |
| `:Disconnect()` | Disconnects this local channel listener and stops further message-event delivery. |

`Disconnect()` does not delete the remote channel. Call it when the local script no longer needs to receive messages.

The library-level settings include:

| Setting | Meaning |
| --- | --- |
| `Data.PollingSpeed` | HTTP polling interval in seconds; the documented default is `0.35`. |
| `Data.Ping` | Latest library-level timing value. |
| `Data.DisableWebSockets` | Set to `true` to disable WebSocket connections and use the available HTTP path. |

```lua
Data.PollingSpeed = 0.5
Data.DisableWebSockets = true
```

A shorter polling interval increases request frequency. WebSocket support depends on the execution environment and remote service.

## Validate a player identifier

```lua
local isValid = Data:Validate(userId, encodedHash)
```

This checks whether the supplied user ID matches the encoded player identifier and returns a boolean.

## Practical checklist

1. Use the same channel name on both communicating sides.
2. Connect listeners before expecting incoming messages.
3. Keep structured payloads to values supported by the library's serializer; use `:SendRaw()` for plain strings.
4. Handle a missing `sender` and do not trust incoming fields without validating them.
5. Disconnect local listeners when they are no longer needed.

The transport and delivery behavior depends on the remote backend, network availability, and the APIs exposed by the current environment. This module is not a secure messaging or authentication system.

**Source:** [Main.lua](Main.lua)
