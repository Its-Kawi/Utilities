# Physics

**Physics** provides property spoofers for Roblox BaseParts and a player-character spoofer. The module runs a loop that applies configured values and later restores the captured values.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local Physics = util:Physics()
```

## Create a spoofer for a part

```lua
local spoofer = Physics.Spoofer:Spoof(workspace.Part)

spoofer.CFrame = CFrame.new(0, 5, 0)
spoofer.Velocity = Vector3.new(0, 10, 0)
spoofer:Set()

-- Restore the values captured before Set:
spoofer:Restore()

-- Remove it from the automatic update queue when finished:
spoofer:Unlink()
```

The `Spoof()` constructor expects an Instance with `CFrame`, `AssemblyLinearVelocity`, and `AssemblyAngularVelocity` properties (normally a BasePart). It returns a proxy object tracked by the module.

## Spoofer properties

| Property | Meaning |
| --- | --- |
| `Object` | The BasePart being modified. Assigning a non-Instance clears it. |
| `Enabled` | Enables this individual spoofer; defaults to true. |
| `CFrame` | CFrame value to apply instead of the part's current CFrame. |
| `OffsetCFrame` | CFrame multiplied after the selected CFrame. |
| `Velocity` | Assembly linear velocity override. |
| `OffsetVelocity` | Vector3 added to the selected linear velocity. |
| `RotVelocity` | Assembly angular velocity override. |
| `OffsetRotVelocity` | Vector3 added to the selected angular velocity. |

The implementation adds small random offsets while applying values. The configured properties are read from the proxy; setting `CFrame`, `Velocity`, or the other override fields does not directly set the object's property until the spoofer runs or you call `:Set()`.

## Player spoofer

`Physics.Spoofer:SpoofPlayer()` enables and returns the module's shared local-player spoofer.

```lua
local playerSpoofer = Physics.Spoofer:SpoofPlayer()
playerSpoofer.CFrame = CFrame.new(0, 8, 0)
playerSpoofer.Enabled = true
```

The player spoofer follows the local character's HumanoidRootPart as characters spawn and despawn.

## Module-level controls and events

| Member | Description |
| --- | --- |
| `Physics.Spoofer.Enabled` | Master switch for the automatic spoof/restore loop. |
| `Physics.Spoofer.AdjustCamera` | Enables the player-spoofer camera adjustment behavior. |
| `Physics.Spoofer.Objects` | Array of tracked spoofer proxies. |
| `Physics.Spoofer.BeforeSpoofing` | Event fired before the module applies the queued spoofers. |
| `Physics.Spoofer.AfterSpoofing` | Event fired after the apply pass. |
| `Physics.Spoofer.AfterSpoofCycle` | Event fired after the restore phase. |

Each spoofer also has `BeforeSet`, `AfterSet`, `BeforeRestore`, and `AfterRestore` events.

```lua
playerSpoofer.BeforeSet:Connect(function()
    print("Applying player spoof")
end)
```

## Lifecycle guidance

- Set `spoofer.Enabled = false` to keep a tracked spoofer from being applied.
- Call `:Restore()` before removing a spoofer when you need its captured values restored.
- Call `:Unlink()` to remove it from the module's update queue.
- Set `Physics.Spoofer.Enabled = false` to stop the automatic update loop for all queued spoofers.

This module modifies live physics properties and depends on Roblox client execution timing. Network ownership and server-side simulation determine what other clients or the server observe; local property changes are not a guarantee of replicated movement.

## Related module: Desync

Desync is a separate loader module, not a member of the Physics return table. Load it using `util:Desync()`.

```lua
local Desync = util:Desync()

Desync.Delay = 1
Desync.RandomLagTime = 0
Desync.Show = true
Desync.Enabled = true

-- Stop the effect:
Desync.Enabled = false
```

| Setting | Default | Description |
| --- | --- | --- |
| `Enabled` | `false` | Enables the desync history/replay loop. |
| `Delay` | `1` | How old a recorded character state must be before it is applied. Values at or below zero clear the history. |
| `RandomLagTime` | `0` | Maximum additional random wait factor used by the worker loop. |
| `Show` | `false` | Shows a translucent marker at the historical recorded position. |
| `DontResetValues` | `false` | Prevents the module from clearing the player-spoofer override values when disabled. |
| `ClearHistoryOnDeath` | `true` | Clears recorded states when the character is unavailable. |
| `OverrideVelocity` | `nil` | Optional Vector3 used instead of the recorded linear velocity. |
| `OverrideRotVelocity` | `nil` | Optional Vector3 used instead of the recorded angular velocity. |

The module records the local HumanoidRootPart state during RenderStepped and applies older records through the Physics player spoofer. It exposes `Physics`, `Spoofer`, and `PlayerSpoofer` references to the underlying objects. The effect is client/runtime-dependent and does not guarantee server replication. See [Desync.lua](Desync.lua) for the implementation.

**Sources:** [Main.lua](Main.lua), [Desync.lua](Desync.lua)
