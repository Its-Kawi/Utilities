# WordList

**WordList** is a static word-data module containing word collections and letter-related reference data.

## Load

```lua
local Utility = (getgenv and getgenv().QKUtil)
    or loadstring(game:HttpGet("https://raw.githubusercontent.com/Its-Kawi/Utilities/main/Utility/Main.lua"))()

local WordList = Utility:WordList()
```

## Data

The returned table includes:

- `LetterFrequency` — an ordered list of letters by the frequency ordering encoded in the module.
- `RareWordEnds` — word collections grouped by uncommon final letters, including `x` and other rare endings.

This module supplies data rather than a separate service or class. Inspect [Main.lua](Main.lua) for the full datasets and their exact table structure.

**Source:** [Main.lua](Main.lua)
