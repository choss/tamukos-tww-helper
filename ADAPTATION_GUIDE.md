# Adaptation Guide - Using for Different Expansions

This guide explains what needs to be changed to adapt this addon for different WoW expansions (Dragonflight, Shadowlands, etc.) while keeping the same addon name.

## Overview

The addon is now designed to be expansion-agnostic through configurable zone data. You can adapt it for any expansion by updating just the `data.lua` file.

## Quick Start: Change to a Different Expansion

### Option 1: Just Change Zones (Keep Everything Else)

If you want to keep the addon name "Tamuko's Midnight Helper" but track different zones:

**Edit `data.lua` only:**

```lua
TMH.Data.AutoVisibilityZones = {
    -- This name appears in settings UI
    displayName = "Dragonflight Zones",  -- Change this
    
    -- Root continent map IDs
    continentIDs = {
        1978,  -- Dragon Isles (change to your continent)
    },
    
    -- Specific zone map IDs
    zoneIDs = {
        2022,  -- The Waking Shores (change to your zones)
        2023,  -- Ohn'ahran Plains
        2024,  -- The Azure Span
        2025,  -- Thaldraszus
        2112,  -- Valdrakken (capital city)
    },
    
    -- Zone names (fallback)
    zoneNames = {
        ["Dragon Isles"] = true,  -- Change to your zone names
        ["The Waking Shores"] = true,
        ["Valdrakken"] = true,
    }
}
```

**Result:** Settings will now show:
- "Show in Dragonflight Zones" instead of "Show in Quel'Thalas"
- "Show Outside Dragonflight Zones" instead of "Show Outside Quel'Thalas"

### Optionally Change Slash Commands:

Edit the slash commands in [data.lua](data.lua):
```lua
TMH.Data.SlashCommands = {
    main = {
        "/dfh",            -- Change primary command
        "/dfhelper",       -- Change secondary command  
    },
    config = {
        "/dfhconfig",      -- one word only; "/dfh config" is handled by the main command
    }
}
```

**Note:** If you keep the addon name "TamukosMidnightHelper", you might want to keep `/tmh` for consistency.

### Option 2: Completely New Addon (Fork It)

To create a completely separate addon (e.g., "MyDFHelper"), use the rename script:

```powershell
.\rename-addon.ps1 `
    -NewAddonName "MyDFHelper" `
    -NewNamespace "DFH" `
    -NewSavedVars "MyDFHelperDB" `
    -NewTitle "My Dragonflight Helper" `
    -NewAuthor "YourName"
```

Then edit `data.lua` in the new addon to track Dragonflight zones.

## Finding Map IDs and Zone Information

### Method 1: In-Game Commands

1. **Get current zone map ID:**
   ```lua
   /dump C_Map.GetBestMapForUnit("player")
   ```
   Returns: `2395` (your current zone's map ID)

2. **Get zone info:**
   ```lua
   /dump C_Map.GetMapInfo(2395)
   ```
   Returns: Table with `mapID`, `name`, `parentMapID`, `mapType`

3. **Walk up to continent:**
   ```lua
   /dump C_Map.GetMapInfo(C_Map.GetMapInfo(2395).parentMapID)
   ```
   Keep running with each parent until you find the continent

### Method 2: WoW API Sites

- **Wowhead:** Check zone pages for map IDs
- **WoWpedia:** Map ID lists for each expansion
- **wago.tools:** The game's own `UiMap` table (https://wago.tools/db2/UiMap)

### Method 3: Browse All Maps

```lua
-- Print all map info (warning: very long list!)
/run for i=1,3000 do local info=C_Map.GetMapInfo(i); if info then print(i, info.name, info.mapType) end end
```

## Example: Shadowlands Configuration

```lua
TMH.Data.AutoVisibilityZones = {
    displayName = "Shadowlands",
    
    continentIDs = {
        1550,  -- Shadowlands (root)
    },
    
    zoneIDs = {
        1525,  -- Revendreth
        1533,  -- Bastion
        1536,  -- Maldraxxus
        1565,  -- Ardenweald
        1543,  -- The Maw
        1670,  -- Oribos (capital)
    },
    
    zoneNames = {
        ["Shadowlands"] = true,
        ["Revendreth"] = true,
        ["Bastion"] = true,
        ["Maldraxxus"] = true,
        ["Ardenweald"] = true,
        ["The Maw"] = true,
        ["Oribos"] = true,
    }
}
```

## Example: Dragonflight Configuration

```lua
TMH.Data.AutoVisibilityZones = {
    displayName = "Dragon Isles",
    
    continentIDs = {
        1978,  -- Dragon Isles
    },
    
    zoneIDs = {
        2022,  -- The Waking Shores
        2023,  -- Ohn'ahran Plains
        2024,  -- The Azure Span
        2025,  -- Thaldraszus
        2112,  -- Valdrakken
        2151,  -- The Forbidden Reach
        2200,  -- Zaralek Cavern
        2239,  -- Emerald Dream
    },
    
    zoneNames = {
        ["Dragon Isles"] = true,
        ["The Waking Shores"] = true,
        ["Ohn'ahran Plains"] = true,
        ["The Azure Span"] = true,
        ["Thaldraszus"] = true,
        ["Valdrakken"] = true,
        ["The Forbidden Reach"] = true,
        ["Zaralek Cavern"] = true,
        ["Emerald Dream"] = true,
    }
}
```

## How Auto-Visibility Works

The auto-visibility system checks zones using this logic:

1. **Direct Zone Match:** Is your current map ID in `zoneIDs`?
2. **Continent Match:** Walk up parent maps - is any parent in `continentIDs`?
3. **Name Match:** Does any map name in the hierarchy match `zoneNames`?

This means:
- If you're in a **city** within the continent, it still matches (via parent chain)
- If you're in a **subzone**, it still matches (via parent chain)
- If map IDs change, name matching provides a fallback

## Common Map IDs by Expansion

### Midnight (Current)
- **2537** - Quel'Thalas (continent)
- **2395** - Eversong Woods
- **2393** - Silvermoon City (city)
- **2437** - Zul'Aman
- **2413** - Harandar
- **2405** - Voidstorm
- **2424** - Isle of Quel'Danas
- **2512** - The Coiled Isle (Season 2)

### The War Within
- **2274** - Khaz Algar (continent)
- **2248** - Isle of Dorn
- **2214** - The Ringing Deeps
- **2215** - Hallowfall
- **2213** - Azj-Kahet
- **2339** - Dornogal (city)

### Dragonflight
- **1978** - Dragon Isles (continent)
- **2022** - The Waking Shores
- **2023** - Ohn'ahran Plains
- **2024** - The Azure Span
- **2025** - Thaldraszus
- **2112** - Valdrakken (city)

### Shadowlands
- **1550** - Shadowlands (root)
- **1525** - Revendreth
- **1533** - Bastion
- **1536** - Maldraxxus
- **1565** - Ardenweald
- **1543** - The Maw
- **1670** - Oribos (city)

### Battle for Azeroth
- **875** - Zandalar (Horde continent)
- **876** - Kul Tiras (Alliance continent)
- **1161** - Boralus (Alliance city)
- **1163** - Dazar'alor (Horde city)

### Legion
- **619** - Broken Isles (continent)
- **627** - Dalaran (Legion)
- **630** - Azsuna
- **641** - Val'sharah
- **650** - Highmountain
- **634** - Stormheim

## Testing Your Configuration

After updating `data.lua`:

1. **/reload** in-game
2. Open settings: `/tmh config` (or Options → AddOns → Tamuko's Midnight Helper)
3. Check "Auto Visibility" section:
   - Should show "Show in [Your displayName]"
   - Should show "Show Outside [Your displayName]"
4. Enable "Auto Visibility" and "Show in [zones]"
5. Test by traveling:
   - Go to your configured zones → addon should show
   - Leave those zones → addon should hide
   - Enable "Show Outside [zones]" → addon shows everywhere

## Updating Other Content

If you're adapting for a different expansion, you'll also want to update:

### Tracked Content (`data.lua`)

- **Timers:** Replace the event POI IDs in `TMH.Data.Timers` (the schedule itself comes from the game)
- **Delve zones:** List your expansion's zones in `TMH.Data.DelveZones` (delves are read from the game)
- **Currencies:** Change to your expansion's currencies
- **Factions:** Update reputation factions
- **Weekly Quests:** Change quest IDs
- **Rares:** Replace `TMH.Data.Rares` and `TMH.Data.RareZones`
- **Professions:** Replace the activity quest IDs in `TMH.Data.Professions`
- **Mythic+:** Add new dungeons to `TMH.Data.DungeonAbbreviations`

### Visual Theme (`theme.lua`)

- Update colors to match your expansion's aesthetic
- Example: Shadowlands = darker blues/purples, Dragonflight = gold/blue

### Default Settings (`defaults.lua`)

- Adjust which modules are enabled by default
- Update default positions if needed

## Migration Path: Midnight → Dragonflight Example

```powershell
# 1. Create a copy for Dragonflight
.\rename-addon.ps1 `
    -NewAddonName "TamukosDFHelper" `
    -NewNamespace "TDH" `
    -NewSavedVars "TamukosDFHelperDB" `
    -NewTitle "Tamuko's DF Helper" `
    -NewAuthor "Tamuko"

# 2. Edit new addon's data.lua
# - Change AutoVisibilityZones to Dragonflight zones (see above)
# - Update timers, currencies, etc. for Dragonflight content

# 3. Test in WoW
# - /reload
# - Use /tdh debug to verify it loaded
# - Travel to Dragon Isles to test zone detection
```

Now you have two addons:
- **TamukosMidnightHelper** - Tracks Midnight content
- **TamukosDFHelper** - Tracks Dragonflight content

Both can run simultaneously!

## Files That Reference Zones

Only these files use the zone configuration:

1. **data.lua** - Zone definitions (what you edit)
2. **auto_visibility.lua** - Zone detection logic (don't touch)
3. **defaults.lua** - Auto-visibility defaults (optional: change enabled state)

You **don't need to edit** auto_visibility.lua - it automatically reads from `data.lua`.

## Troubleshooting

### Zone detection not working
- **/dump C_Map.GetBestMapForUnit("player")** in the zone
- Add that map ID to `zoneIDs`
- Or add the zone name to `zoneNames`

### Settings still show "Quel'Thalas"
- Check `displayName` in `data.lua`
- **/reload** to refresh settings UI

### Addon shows in wrong zones
- Review your `continentIDs` - you may have the wrong continent
- Check for overlapping IDs with other content

### City/subzone not detected
- Add the specific zone ID to `zoneIDs`
- Or rely on `continentIDs` parent chain matching

## Advanced: Multiple Expansion Support

You can create one addon that supports multiple expansions:

```lua
-- In data.lua
TMH.Data.AutoVisibilityZones = {
    displayName = "Current Content",
    
    -- Multiple continents
    continentIDs = {
        2537,  -- Quel'Thalas (Midnight)
        2274,  -- Khaz Algar (TWW)
    },
    
    -- All zones from both
    zoneIDs = {
        -- Midnight zones
        2395, 2393, 2437, 2413, 2405, 2424,
        -- TWW zones
        2248, 2214, 2215, 2213, 2339,
    },
    
    zoneNames = {
        -- Combined names
        ["Quel'Thalas"] = true,
        ["Khaz Algar"] = true,
        -- etc.
    }
}
```

Then your addon shows in either expansion's zones!

---

**Need more help?** See [FORKING_GUIDE.md](FORKING_GUIDE.md) for complete addon customization.
