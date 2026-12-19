# WordList

**WordList** is a static word-data module containing word collections and letter-related reference data.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local WordList = util:WordList()
```

## Data

The returned table includes:

- `LetterFrequency` — an ordered list of letters by the frequency ordering encoded in the module.
- `RareWordEnds` — word collections grouped by uncommon final letters, including `x` and other rare endings.

This module supplies data rather than a separate service or class. Inspect [Main.lua](Main.lua) for the full datasets and their exact table structure.

**Source:** [Main.lua](Main.lua)
