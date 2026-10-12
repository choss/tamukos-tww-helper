# Forking Guide - Creating Your Own Version

This guide explains how to create your own version of this addon with a different name and tracking different content.

## Overview

To create your own version you need to:
1. Give the addon its own name, namespace, SavedVariables and slash commands
2. Modify or replace the tracked content in `data.lua`
3. Test it in game

Step 1 is done by `rename-addon.ps1`. Doing it by hand is possible (see "Renaming by hand" below), but easy to get wrong.

## Step 1: Choose Your Names

Decide on:
- **Addon Name:** e.g. `MyCustomHelper` (letters, digits, underscore; no spaces). Also the folder, TOC and global table name.
- **Display Name:** e.g. `My Custom Helper` (can have spaces)
- **SavedVariables Name:** e.g. `MyCustomHelperDB` (must be unique)
- **Namespace:** e.g. `MCH` (2-4 letters). Used in the code and for the slash commands (`/mch`, `/mchconfig`).

## Step 2: Run the Rename Script

From the repository folder (PowerShell):

```powershell
.\rename-addon.ps1 `
    -NewAddonName "MyCustomHelper" `
    -NewNamespace "MCH" `
    -NewSavedVars "MyCustomHelperDB" `
    -NewTitle "My Custom Helper" `
    -NewAuthor "Your Name"
```

Add `-Force` to skip the confirmation prompt. The script:
- renames the folder `TamukosMidnightHelper` and the TOC file
- replaces the SavedVariables name, the global table `TamukosMidnightHelper`, frame names, `ADDON_LOADED` checks and setting variable names
- renames the namespace `TMH` and the slash commands (`/tmh` → `/mch`, `/tmhconfig` → `/mchconfig`, `/tamukosmidnight` → `/mycustomhelper`)
- replaces the title in the TOC and the settings panel
- writes all files as UTF-8 without BOM (a BOM in front of `## Interface` breaks the TOC)

Review the result with `git diff`.

## Step 3: Customize Tracked Content

All game data lives in `data.lua`. Each table is documented in the file; the most common changes:

**Auto-Visibility Zones:**
```lua
MCH.Data.AutoVisibilityZones = {
    displayName = "Dragonflight Zones",       -- shown in the settings UI
    continentIDs = { 1978 },                   -- Dragon Isles
    zoneIDs = { 2022, 2023, 2024, 2025, 2112 },
    zoneNames = { ["Dragon Isles"] = true },  -- fallback name matching
}
```

**Event Timers:** start and end times come from the game's event scheduler (`C_EventScheduler`, the map's Events list). The data only groups the scheduler's map POI IDs into named events:
```lua
MCH.Data.Timers = {
    myEvent = {
        name = "My Custom Event",
        poiIDs = {1234, 1235},   -- AreaPOI IDs of the event
        sortOrder = 1,
    },
}
```
Add a theme color named after the key in snake_case (`myEvent` → `my_event`) or the event uses the "other" color.

**Bountiful Delves:** the delves are read from the game; list the zones to scan:
```lua
MCH.Data.DelveZones = {
    [1] = {name = "My Zone", zoneID = 2395, abbr = "MZ"},
}
```

**Factions:**
```lua
MCH.Data.Factions = {
    major = {   -- renown factions (C_MajorFactions)
        {id = 1234, name = "My Faction", color = {r = 1, g = 0, b = 0, a = 0.8}},
    },
    minor = {}, -- friendship factions (C_GossipInfo.GetFriendshipReputation)
}
```

**Currencies:**
```lua
MCH.Data.Currency = {
    crests = { name = "Crests", items = { {id = 1234, name = "Tier 1", color = {r = 1, g = 1, b = 1}} }, sortOrder = 1 },
    pvp = { name = "PvP", items = { {id = 1792, name = "Honor", color = {r = 1, g = 0.7, b = 0.3}} }, sortOrder = 2 },
    individual = {
        {id = 1234, name = "My Currency", type = "currency", category = "Essential", color = {r = 1, g = 1, b = 0}, enabled = true},
        {id = 56789, name = "My Item", type = "item", category = "Optional", color = {r = 0, g = 1, b = 1}, enabled = false},
    },
}
```

**Weekly Quests:**
```lua
MCH.Data.WeeklyQuests = {
    myQuest = {
        name = "My Weekly Quest",
        questIDs = {12345, 12346},  -- any of these counts
        required = 1,               -- how many must be done
        showProgress = false,       -- true shows "1/2"
        isWeekend = false,
        sortOrder = 1,
        color = {r = 0, g = 1, b = 0, a = 0.8},
        -- questNames = {[12345] = "Variant A"}  -- optional: show which variant is active
    },
}
```

**Professions, Mythic+ abbreviations and Rares:** see `MCH.Data.Professions`, `MCH.Data.DungeonAbbreviations`, `MCH.Data.Rares` and `MCH.Data.RareZones` in `data.lua`.

Colors live in `theme.lua` and default settings in `defaults.lua`.

## Step 4: Remove Unwanted Modules (Optional)

Comment modules out in the TOC; files that aren't listed don't load:
```toc
# modules\ProfessionsModule.lua
# modules\MythicPlusModule.lua
```

## Step 5: Test Your Addon

1. Copy the renamed folder to `Interface\AddOns\` and `/reload`
2. Check for errors: install BugSack or use `/console scriptErrors 1`
3. Try your slash commands (`/mch debug`, `/mch toggle`, `/mchconfig`)
4. Change a setting, `/reload`, and check that it persists. The settings are saved per character in `WTF\Account\<Account>\<Realm>\<Character>\SavedVariables\MyCustomHelper.lua`

## Renaming by hand

If you can't run PowerShell, replace these in all `.lua` files, the TOC and the folder name, in this order:

| Find | Replace with | Why |
|------|--------------|-----|
| `TamukosMidnightHelperDB` | `MyCustomHelperDB` | SavedVariables (TOC and `main.lua`) |
| `TamukosMidnightHelper` | `MyCustomHelper` | Folder, TOC, global table, frame names, `ADDON_LOADED` checks, setting names |
| `SLASH_TAMUKOSMIDNIGHT`, `SlashCmdList["TAMUKOSMIDNIGHT"]` | `SLASH_MYCUSTOMHELPER`, `SlashCmdList["MYCUSTOMHELPER"]` | Main slash command (both must match) |
| `SLASH_TMHCONFIG`, `SlashCmdList["TMHCONFIG"]` | `SLASH_MCHCONFIG`, `SlashCmdList["MCHCONFIG"]` | Config slash command |
| `"/tmh"`, `"/tmhconfig"`, `"/tamukosmidnight"` (in `data.lua`) | `"/mch"`, `"/mchconfig"`, `"/mycustomhelper"` | Slash command texts |
| `Tamuko's Midnight Helper` | `My Custom Helper` | Title |
| `TMH` (whole word, case-sensitive) | `MCH` | Namespace |

Two addons must not share the global table, frame names or SavedVariables name, otherwise they overwrite each other.

## Common Issues

### Addon doesn't load
- Check the TOC filename matches the folder name exactly
- Verify the `## Interface:` version matches the game version
- Make sure the TOC has no BOM (save as UTF-8 without BOM)

### Settings don't save
- `## SavedVariablesPerCharacter:` in the TOC must match `SAVED_VARS_NAME` in `main.lua` exactly

### Slash command does nothing
- `SLASH_<NAME>1` and `SlashCmdList["<NAME>"]` must use the same `<NAME>`
- Slash commands can't contain spaces

### Module doesn't appear
- Check the module isn't commented out in the TOC
- Check its `ADDON_LOADED` handler compares against the new addon name

## Advanced: Creating Custom Modules

See `ARCHITECTURE.md` for the module pattern. In short:

1. Create `modules/YourModule.lua` with `Initialize()`, `Enable()`, `Disable()` and `Update()`
2. Register it with `MCH:RegisterModule("yourmodule", YourModule)`
3. Add a `RegisterConfig()` function at the bottom
4. Add the file to the TOC, default settings to `defaults.lua`, data to `data.lua` and colors to `theme.lua`
5. Add the module to the `moduleOrder` tables in `main.lua` and `config_ui.lua`

## Need Help?

1. Check `ARCHITECTURE.md` for design patterns
2. Look at existing modules for examples
3. Use `/mch debug` to check module status
4. Check Lua errors with BugSack or `/console scriptErrors 1`
