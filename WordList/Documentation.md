# WordList

**WordList** is a static data module containing word collections and letter-related reference lists. It does not perform searches or generate words dynamically.

## Load

```lua
local util = (getfenv().getgenv or function() return _G end)().QKUtil or (function() local url = "https://raw.githubusercontent.com/Its-Kawi/Utilities/refs/heads/main/Utility/Main.lua" local rf, IF = getfenv().readfile or getfenv().read_file, getfenv().isfile or getfenv().is_file return loadstring(rf and IF and IF("QUtil/Utility.lua") and rf("QUtil/Utility.lua") or getfenv().request and getfenv().request({ Url = url, Method = "GET" }).Body or game:HttpGet(url))() end)()

local WordList = util:WordList()
```

## Available data

| Field | Shape | Contents |
| --- | --- | --- |
| `LetterFrequency` | array of letters | One module-defined ordering of the English letters, from the first listed letter to the last. It contains no numeric frequency counts. |
| `Words` | table keyed by first letter | General word lists grouped by initial letter. |
| `RareWordEnds` | table keyed by final letter | Word lists grouped by uncommon ending letters. |
| `SmartWords` | array of strings | A curated list of less common or more advanced vocabulary. |
| `SwearWords` | array of strings | A separate list of profanity. The module also appends these words into the relevant `Words` or `RareWordEnds` group when initialized. |

## Examples

Get words that start with a particular letter:

```lua
local wordsStartingWithQ = WordList.Words.q

for _, word in wordsStartingWithQ do
    print(word)
end
```

Get words ending in a rare letter:

```lua
local wordsEndingInX = WordList.RareWordEnds.x

for _, word in wordsEndingInX do
    print(word)
end
```

Choose an entry from the curated vocabulary list:

```lua
local word = WordList.SmartWords[math.random(1, #WordList.SmartWords)]
print(word)
```

Check whether a letter is earlier in the module's ordering:

```lua
local function rank(letter)
    return table.find(WordList.LetterFrequency, letter:lower())
end

print(rank("s"), rank("x"))
```

`LetterFrequency` is an ordering supplied by this dataset, not a frequency table with counts or a universal linguistic ranking. The lists are static and may contain duplicates between categories; normalize or deduplicate them when building a combined word pool.

**Source:** [Main.lua](Main.lua)
