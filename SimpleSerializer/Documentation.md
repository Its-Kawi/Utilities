# SimpleSerializer

**SimpleSerializer** converts supported Luau values into a compact binary-style string and reconstructs them later. It is intended for Roblox Luau and includes encoders for several Roblox datatypes.

Serialization is an encoding format, not encryption. It does not authenticate data or make untrusted input safe.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Serializer = util:SimpleSerializer()
```

You can also place [Main.lua](Main.lua) in a ModuleScript and use `require()` when working in a normal Roblox project.

## Basic round trip

```lua
local original = {
    Name = "Ada",
    Level = 12,
    Active = true,
    Position = Vector3.new(10, 5, 20),
    Spawn = CFrame.new(0, 10, 0),
    Color = Color3.fromRGB(90, 170, 255),
}

local encoded = Serializer.serialize(original)
local restored = Serializer.deserialize(encoded)

print(typeof(encoded))       -- string
print(restored.Name)         -- Ada
print(restored.Position)     -- Vector3
print(restored.Spawn)        -- CFrame
print(restored.Color)        -- Color3
```

The public API is two lowercase functions:

| Function | Input | Result |
| --- | --- | --- |
| `Serializer.serialize(value)` | A supported Luau/Roblox value. | Encoded string. |
| `Serializer.deserialize(data)` | Encoded string or Roblox `buffer`. | Reconstructed value. |

Neither function returns a separate success flag. Use `pcall` when input may be invalid.

```lua
local ok, encodedOrError = pcall(Serializer.serialize, original)
if not ok then
    warn("Could not serialize:", encodedOrError)
    return
end

local decodedOk, valueOrError = pcall(Serializer.deserialize, encodedOrError)
if not decodedOk then
    warn("Could not deserialize:", valueOrError)
    return
end

local restored = valueOrError
```

## Supported values

The implementation has encoders for these built-in Luau types:

| Type | Notes |
| --- | --- |
| `nil` | Supported as a top-level value. A table cannot retain a key whose value is nil. |
| `boolean` | `true` and `false`. |
| `number` | Integers, floating-point values, NaN, and positive/negative infinity have dedicated encodings. |
| `string` | Empty, short, and longer strings are encoded separately. |
| `table` | Lists and dictionaries are encoded recursively, provided the contents are supported and acyclic. |
| `buffer` | Encoded as its byte contents. |
| `Color3` | Encoded using 8-bit RGB channel values. |
| `Instance` | Encoded as a path from `game` when it is a descendant of `game`. |
| `Enum` / `EnumItem` | Encoded by enum type/name and resolved in the environment during decoding. |
| `Content` | URI-backed content is supported; `Content.none` is also represented. |
| `function` | Only functions resolvable by their name in the current environment can be represented. Arbitrary closures are not serialized as source code. |

The custom Roblox datatype encoders include:

| Type | Reconstructed with |
| --- | --- |
| `CFrame` | `CFrame.new(...)` |
| `Vector2` | `Vector2.new(...)` |
| `Vector3` | `Vector3.new(...)` |
| `Vector2int16` | `Vector2int16.new(...)` |
| `Vector3int16` | `Vector3int16.new(...)` |
| `UDim` | `UDim.new(...)` |
| `UDim2` | `UDim2.new(...)` |
| `ColorSequence` | `ColorSequence.new(...)` |
| `ColorSequenceKeypoint` | `ColorSequenceKeypoint.new(...)` |

The encoder dispatches by `typeof(value)`. A value without a matching encoder may fail or be represented as nil, depending on the type.

## Working with buffers

`serialize()` returns a string. Convert it to a Roblox buffer when another API expects binary buffer data:

```lua
local encoded = Serializer.serialize({
    Message = "Hello",
    Value = 123,
})

local dataBuffer = buffer.fromstring(encoded)
local restored = Serializer.deserialize(dataBuffer)

print(restored.Message)
print(restored.Value)
```

`deserialize()` accepts either the serialized string or a buffer. You do not need to convert the data to a buffer unless it is useful for your own pipeline.

## Tables and keys

Tables can contain arrays and dictionaries. Both keys and values are encoded, so table keys must be supported values too.

Cyclic tables are not supported:

```lua
local data = {}
data.Self = data

local ok, err = pcall(Serializer.serialize, data)
assert(not ok, "A cyclic table should fail serialization")
```

A top-level nil can be serialized, but assigning nil to a table field removes that field in Luau. There is therefore no key/value pair to restore for a nil-valued field.

## Roblox Instance references

An Instance is encoded as a path from `game`. During decoding, the serializer starts at `game`, resolves the first path segment as a service or child, then searches for each following child by name.

This is a reference lookup, not a clone of the Instance. The decoded value can be nil when the referenced service/child is missing, renamed, moved, or otherwise cannot be found. Instances outside the `game` hierarchy are not encoded as reusable references.

```lua
local encoded = Serializer.serialize(workspace:FindFirstChild("Part"))
local restoredPart = Serializer.deserialize(encoded)

if restoredPart then
    print(restoredPart:GetFullName())
end
```

## Enums, Content, and functions

Enum values are reconstructed from their names in the decoding environment. This makes them dependent on the enum still existing in that Roblox runtime.

URI-backed `Content` values are recreated from their stored URI. `Content.none` remains none.

Function support is deliberately limited: the encoder checks whether the function is available in the environment under its function name. It does not turn arbitrary closures, upvalues, or anonymous functions into portable code. Do not rely on serialized function references surviving across sessions or different environments.

## Error handling and safety

- Invalid or malformed serialized input causes `deserialize()` to raise an error.
- The decoder accepts only a string or Roblox buffer.
- Cyclic tables cannot be serialized.
- Table keys must be serializable.
- Instance references depend on the same path being present when the data is decoded.
- Function and enum references depend on the decoding environment.
- Color3 channels are stored as 8-bit RGB values, so the original floating-point channel values are quantized.
- Successful decoding does not mean the result is trusted or safe to use.

For persisted data, consider including your own version field and testing older saved payloads whenever the serializer changes.

## SimpleSerializer or JSON?

Use SimpleSerializer when you need its supported Roblox-specific datatypes or want its compact encoded string. Use `HttpService:JSONEncode()` and `JSONDecode()` when you need human-readable data or a format commonly understood by web services.

Neither format validates whether decoded data is appropriate for your game. Validate data after decoding, especially when it came from a remote player or external service.

**Source:** [Main.lua](Main.lua)
