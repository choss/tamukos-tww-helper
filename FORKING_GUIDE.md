# Forking Guide - Creating Your Own Version

This guide explains how to create your own version of this addon with a different name and tracking different content.

## Overview

To create your own version, you need to:
1. Change the addon name throughout the codebase
2. Change the SavedVariables name
3. Modify or replace the tracked content
4. Update the TOC file

## Step 1: Choose Your Names

Decide on:
- **Addon Name:** e.g., "MyCustomHelper" (no spaces, alphanumeric only)
- **Display Name:** e.g., "My Custom Helper" (can have spaces)
- **SavedVariables Name:** e.g., "MyCustomHelperSV" (must be unique, no spaces)
- **Global Namespace:** e.g., "MCH" (short abbreviation, 2-4 characters)

## Step 2: Rename the Addon Folder

1. Navigate to your `Interface\AddOns\` directory
2. Rename the folder from `TamukosMidnightHelper` to `YourAddonName`
   - Example: `MyCustomHelper`

## Step 3: Update the TOC File

**File:** `YourAddonName.toc`

### 3.1 Rename the File
Rename `TamukosMidnightHelper.toc` to `YourAddonName.toc`
- Example: `MyCustomHelper.toc`

### 3.2 Edit TOC Contents
```toc
## Interface: 110005
## Title: Your Display Name
## Notes: Your addon description
## Author: Your Name
## Version: 1.0.0
## SavedVariables: YourSavedVariablesName

# Libraries
embeds.xml

# Core files
theme.lua
data.lua
defaults.lua
main.lua
progressbar.lua
config_ui.lua

# Modules
modules\TimerModule.lua
modules\BountifulDelvesModule.lua
modules\FactionModule.lua
modules\GreatVaultModule.lua
modules\CurrencyModule.lua
modules\WeeklyQuestsModule.lua
modules\ProfessionsModule.lua
modules\MythicPlusModule.lua
modules\RaresModule.lua
modules\CharacterStatsModule.lua
```

**Change:**
- `## Title:` - Your addon's display name
- `## Notes:` - Your addon's description
- `## Author:` - Your name
- `## SavedVariables:` - Your saved variables name (e.g., `MyCustomHelperSV`)

## Step 4: Global Find & Replace

Use a text editor with "Find in Files" capability (VS Code, Notepad++, etc.) to replace these strings across ALL Lua files:

### 4.1 Namespace Changes
1. **Find:** `TMH` (the global table)
   **Replace with:** `MCH` (your abbreviation)
   **Files:** All `.lua` files
   **Note:** This is case-sensitive! Make sure to replace exactly `TMH`, not `Thh` or `thh`

2. **Find:** `TamukosHelperSV`
   **Replace with:** `YourSavedVariablesName`
   **Files:** `main.lua`, any file that references saved variables
   **Example:** `MyCustomHelperSV`

3. **Find:** `TamukosMidnightHelper` (addon name in strings)
   **Replace with:** `YourAddonName`
   **Files:** All module files (in `ADDON_LOADED` event handlers)
   **Example:** `MyCustomHelper`

### 4.2 Verification Checklist

After replacing, verify these critical locations:

**main.lua:**
```lua
-- Line 1: Global namespace declaration
MCH = {}  -- Changed from TMH = {}

-- Saved variables initialization
function MCH:InitializeDatabase()
    if not MyCustomHelperSV then  -- Changed from TamukosHelperSV
        MyCustomHelperSV = {}
    end
    self.db = MyCustomHelperSV
```

**All module files:**
```lua
-- In RegisterConfig() function at the bottom
f:SetScript("OnEvent", function(_, event, addonName)
    if addonName == "MyCustomHelper" then  -- Changed from "TamukosMidnightHelper"
        RegisterConfig()
        f:UnregisterEvent("ADDON_LOADED")
    end
end)
```

**progressbar.lua:**
```lua
-- Line 1
local MCH = _G.MCH  -- Changed from local TMH = _G.TMH
```

**config_ui.lua:**
```lua
-- Line 1
local MCH = _G.MCH  -- Changed from local TMH = _G.TMH

-- Early in file
MCH.ConfigUI = {}
```

**All other files:**
- Every reference to `TMH.Something` should now be `MCH.Something`
- Every reference to `TMH:Function()` should now be `MCH:Function()`

## Step 5: Update Slash Commands (Optional)

**File:** `data.lua` (near the top, after AutoVisibilityZones)

Find the slash command configuration:
```lua
TMH.Data.SlashCommands = {
    main = {
        "/tmh",
        "/tamukosmidnight",
    },
    config = {
        "/tmhconfig",
        "/tmh config",
    }
}
```

**Change to:**
```lua
MCH.Data.SlashCommands = {
    main = {
        "/mch",
        "/mycustomhelper",
    },
    config = {
        "/mchconfig",
        "/mch config",
    }
}
```

Now your commands will be `/mch debug`, `/mch toggle`, `/mchconfig` to open settings, etc.

## Step 6: Customize Tracked Content

Now you can modify what your addon tracks by editing the data files:

### 6.1 Data Configuration (`data.lua`)

This file contains all the IDs, coordinates, and metadata for tracking. Examples:

**Change Auto-Visibility Zones:**
```lua
MCH.Data.AutoVisibilityZones = {
    -- Display name shown in settings UI
    displayName = "Dragonflight Zones",  -- Your expansion/content name
    -- Root continent map IDs
    continentIDs = {
        1978,  -- Dragon Isles (Dragonflight continent)
    },
    -- Specific zone map IDs
    zoneIDs = {
        2022,  -- The Waking Shores
        2023,  -- Ohn'ahran Plains
        2024,  -- The Azure Span
        2025,  -- Thaldraszus
        2112,  -- Valdrakken (city)
    },
    -- Zone names (fallback matching)
    zoneNames = {
        ["Dragon Isles"] = true,
        ["The Waking Shores"] = true,
        ["Valdrakken"] = true,
    }
}
```

**Change Timer Events:****
```lua
MCH.Data.Timers = {
    myEvent = {
        name = "My Custom Event",
        questID = 12345,        -- Your quest ID
        interval = 7200,        -- 2 hours in seconds
        duration = 600,         -- 10 minutes active
        epoch = {               -- When it starts
            NA = 1234567890,
            EU = 1234567890,
        },
        color = {r = 1.0, g = 0.5, b = 0.0, a = 0.8}
    }
}
```

**Change Tracked Factions:**
```lua
MCH.Data.Factions = {
    major = {
        {id = 1234, name = "My Faction", color = {r = 1, g = 0, b = 0}},
        -- Add your factions here
    },
    minor = {}
}
```

**Change Tracked Currencies:**
```lua
MCH.Data.Currency = {
    individual = {
        {id = 1234, name = "My Currency", type = "currency", color = {r = 1, g = 1, b = 0}, enabled = true},
        {id = 56789, name = "My Item", type = "item", color = {r = 0, g = 1, b = 1}, enabled = true},
    }
}
```

**Change Delves/Locations:**
```lua
MCH.Data.Delves = {
    {name = "My Location 1", delveID = 1234, zone = 1, x = 50.0, y = 50.0},
    {name = "My Location 2", delveID = 5678, zone = 1, x = 60.0, y = 40.0},
}

MCH.Data.DelveZones = {
    [1] = {name = "My Zone", zoneID = 2248, abbr = "MZ"},
}
```

**Change Weekly Quests:**
```lua
MCH.Data.WeeklyQuests = {
    myQuest = {
        name = "My Weekly Quest",
        questIDs = {12345},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = {r = 0, g = 1, b = 0, a = 0.8}
    }
}
```

### 6.2 Visual Styling (`theme.lua`)

Change colors for your modules:
```lua
MCH.Config.colors.modules = {
    mymodule = {r = 1.0, g = 0.0, b = 0.0, a = 0.8},  -- Red
    myevent = {r = 0.0, g = 1.0, b = 0.0, a = 0.8},   -- Green
}
```

### 6.3 Default Settings (`defaults.lua`)

Update default settings for your modules:
```lua
modules = {
    activities = {
        enabled = true,
        myEvent = true,  -- Your custom event
    },
    -- Add your custom modules here
}
```

## Step 7: Remove Unwanted Modules (Optional)

If you don't need certain modules (e.g., you're not tracking professions):

### 7.1 Comment Out in TOC
In `YourAddonName.toc`, add `#` to comment out modules:
```toc
# modules\ProfessionsModule.lua
# modules\MythicPlusModule.lua
```

### 7.2 Remove Module References
You can leave the files in place - if they're not in the TOC, they won't load.

## Step 8: Test Your Addon

1. **Reload WoW:** `/reload`
2. **Check for Errors:** Install BugSack or use `/console scriptErrors 1`
3. **Test Commands:** Try your slash commands (`/mch debug`, `/mch toggle`)
4. **Verify SavedVariables:** 
   - Make a change in settings
   - `/reload`
   - Check if settings persist
   - Look in `WTF\Account\YOURACCOUNTNAME\SavedVariables\YourAddonName.lua`

## Step 9: Clean Up (Optional)

Remove files you don't need:
- `ARCHITECTURE.md` (unless you want to keep it)
- `PROJECT_STATE.md` (project-specific documentation)
- `FORKING_GUIDE.md` (this file)
- `Haldu.json` (original WeakAura source)

## Common Issues

### Issue: Addon doesn't load
**Fix:** 
- Check TOC filename matches folder name exactly
- Verify `## Interface:` version number is correct
- Check for Lua syntax errors (missing `end`, mismatched quotes)

### Issue: Settings don't save
**Fix:**
- Verify `## SavedVariables:` in TOC matches the variable name in `main.lua`
- Check spelling is exact (case-sensitive)

### Issue: Module doesn't appear
**Fix:**
- Check module is not commented out in TOC
- Verify `MCH:RegisterModule("modulename", Module)` is called
- Check module's `RegisterConfig()` function uses correct addon name in `ADDON_LOADED` event

### Issue: Bars show "TMH" or old namespace
**Fix:**
- You missed some references in Find & Replace
- Search for `TMH` again (case-sensitive)
- Check `:Print()` statements and error messages

## Quick Reference: Files to Edit

| File | What to Change | Find | Replace With |
|------|---------------|------|--------------|
| **Folder** | Rename folder | `TamukosMidnightHelper` | `YourAddonName` |
| **TOC File** | Rename & edit | `TamukosMidnightHelper.toc` | `YourAddonName.toc` |
| TOC: SavedVariables | Variable name | `TamukosHelperSV` | `YourSavedVariablesName` |
| TOC: Title | Display name | `Tamuko's Midnight Helper` | `Your Addon Title` |
| **All .lua files** | Global namespace | `TMH` | `MCH` (your abbreviation) |
| **main.lua** | SavedVariables ref | `TamukosHelperSV` | `YourSavedVariablesName` |
| **data.lua** | Slash commands | `"/tmh"`, `"/tamukosmidnight"` | `"/mch"`, `"/yourcmd"` |
| **All modules** | Addon name check | `"TamukosMidnightHelper"` | `"YourAddonName"` |
| **data.lua** | Zone tracking | `AutoVisibilityZones.displayName` | Your expansion name |
| **data.lua** | Zone IDs | `continentIDs`, `zoneIDs` | Your zone map IDs |
| **data.lua** | Tracked content | (All data tables) | Your custom data |
| **theme.lua** | Colors/styling | (Color definitions) | Your custom colors |
| **defaults.lua** | Default settings | (Module settings) | Your custom defaults |

## Example: Complete Transformation

**Before:**
```lua
-- main.lua
TMH = {}
TamukosHelperSV = {}
TMH:Print("Tamuko's Midnight Helper loaded")

-- TimerModule.lua
if addonName == "TamukosMidnightHelper" then
```

**After:**
```lua
-- main.lua
MCH = {}
MyCustomHelperSV = {}
MCH:Print("My Custom Helper loaded")

-- TimerModule.lua
if addonName == "MyCustomHelper" then
```

## Advanced: Creating Custom Modules

If you want to add completely new modules, see `ARCHITECTURE.md` for the module creation pattern. The basic structure:

1. Create `modules/YourModule.lua`
2. Define module table with `Initialize()`, `Enable()`, `Disable()`, `Update()` functions
3. Register with `MCH:RegisterModule("yourmodule", YourModule)`
4. Add `RegisterConfig()` function at the bottom
5. Add module to TOC file
6. Add default settings to `defaults.lua`
7. Add data to `data.lua` if needed
8. Add colors to `theme.lua` if needed

## Need Help?

1. Check `ARCHITECTURE.md` for design patterns
2. Look at existing modules for examples
3. Use `/mch debug` to check module status
4. Check Lua errors with BugSack or `/console scriptErrors 1`
5. Verify SavedVariables file in `WTF/Account/YOURACCOUNTNAME/SavedVariables/`

---

**Good luck with your custom addon!** 🎮
