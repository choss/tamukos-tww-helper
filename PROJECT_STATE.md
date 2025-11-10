# Tamuko's TWW Helper - Project State Documentation
**Date:** November 10, 2025  
**Session:** Database Extraction & Architecture Refactoring

## Project Overview
Converting a comprehensive WeakAura (`Haldu.json`) into a native WoW addon with 1:1 functionality using modern WoW API (11.0.5+). The project follows an incremental, module-based development approach.

### Core Objective
"Convert the weak aura in the Haldu.json file to an wow addon" with "1 to 1 conversion first without any options" and "go section by section starting with the timers first" using "newest wow api first"

## Current Progress Status

### ✅ COMPLETED MODULES

#### 0. Architecture - Three-Layer Separation
- **Status:** ✅ Complete - Major refactoring completed
- **Files:**
  - `theme.lua` - All visual styling (colors, fonts, spacing)
  - `data.lua` - All tracking configuration (quest IDs, currency IDs, coordinates)
  - `modules/*.lua` - Pure business logic referencing THH.Data and THH.Config
- **Key Achievement:** Separation of concerns - data, styling, and logic are independent
- **Benefits:**
  - Single source of truth for quest IDs, coordinates, etc.
  - Easy season updates (just modify data.lua)
  - Preparation for future configuration UI
  - Modules only contain logic, not hardcoded IDs

#### 1. Core Addon Framework (`main.lua`)
- **Status:** ✅ Complete and stable
- **Features:**
  - Simple event system replacing Ace3 dependencies
  - Module registration and lifecycle management
  - Timer system with repeating timers
  - Progress bar management with positioning
  - Saved variables system (`TamukosHelperSV`)
  - Debug commands: `/twwh debug`, `/twwh test`, `/twwh toggle`, `/twwh reset`
- **Key Functions:** `RegisterModule()`, `EnableModule()`, `CreateProgressBar()`, `UpdateTimers()`
- **Dependencies:** Optional LibSharedMedia-3.0 with fallbacks

#### 2. Progress Bar Component (`progressbar.lua`)
- **Status:** ✅ Complete with enhanced features
- **Features:**
  - Dual-layer StatusBar system (background + foreground)
  - Background bar: Always 100% filled with gray texture (0.333, 0.333, 0.333, 0.8)
  - Foreground bar: Shows colored progress overlay
  - Textured backgrounds using LibSharedMedia "Blizzard" texture
  - Text anchored BOTTOMLEFT/BOTTOMRIGHT at 2px above bar bottom
  - Bar dimensions: 8px height, 11px font, 200px width
  - Custom colors, animations, tooltip support
  - Border only on background bar (1px black)
- **Key Methods:** `Create()`, `UpdateProgress()`, `SetPosition()`, `SetGlow()`, tooltip handling
- **Integration:** Works with timer, indicator, and vault-style modules

#### 3. Timer Module (`modules/TimerModule.lua`)
- **Status:** ✅ Complete and tested
- **Features:**
  - **Beledar's Shadow:** 3-hour interval, 30-min active, region-based epochs
  - **Theater Troupe:** 1-hour interval, 10-min active, region-based epochs
  - Multi-language support (EN, CN, TW, FR, DE, KR, RU)
  - Region detection (NA, EU, KR, TW, CN) with manual override
  - Quest completion tracking and hiding
  - Alert system with sound notifications
  - 1-second update intervals for smooth countdown
  - Timer offset support for manual adjustments
- **Key Functions:** `UpdateEventTimer()`, `GetCurrentRegion()`, `FormatTime()`
- **Database:** Complete epoch times for all regions

#### 4. Bountiful Delves Module (`modules/BountifulDelvesModule.lua`)
- **Status:** ✅ Complete and committed
- **Features:**
  - All 15 TWW delves across 6 zones (updated for Season 3)
  - Core delves: 12 original + Excavation Site 9, Sidestreet Sluice, Archival Assault
  - `C_AreaPoiInfo.GetAreaPOIInfo()` integration for "delves-bountiful" detection
  - Zone mapping (corrected IDs): 
    * Isle of Dorn (2248), Ringing Deeps (2214), Hallowfall (2215)
    * Azj-Kahet (2255), Undermine (2346), K'aresh (2371)
  - Abbreviated zone names: IoD, Deeps, HFall, AK, UM, K'aresh
  - Waypoint integration (TomTom + built-in support)
  - Color coding: Green (current zone), Yellow (other zones)
  - Zone filtering options
  - Debug commands: `/twwh delves`, `/twwh waypoint`
  - Auto-updates every 5 seconds + zone change events
- **Key Functions:** `Update()`, `SetWaypoint()`, `DebugDelves()`
- **Delve IDs:** 7779-7790 (original), 8181 (Excavation), 8246 (Sidestreet), 8273 (Archival)

#### 5. Faction Progress Module (`modules/FactionModule.lua`)
- **Status:** ✅ Complete and committed
- **Features:**
  - Tracks 8 TWW major and minor factions
  - Major: Assembly of the Deeps (2594), Council of Dornogal (2590), Hallowfall Arathi (2570), The Severed Threads (2600)
  - Minor: Brann Bronzebeard (2640), The General (2605), The Vizier (2607), The Weaver (2601)
  - Uses `C_MajorFactions.GetMajorFactionData()` API
  - Progress bars with percentage and renown levels
  - Color coding based on faction type
  - Sort by type (major/minor) option
  - Per-faction enable/disable
  - Auto-updates every 10 seconds + MAJOR_FACTION_RENOWN_LEVEL_CHANGED event
- **Key Functions:** `Update()`, `GetFactionProgress()`, `FormatProgress()`

#### 6. Great Vault Module (`modules/GreatVaultModule.lua`)
- **Status:** ✅ Complete with short style display
- **Features:**
  - Uses `C_WeeklyRewards` API (GetActivities, CanClaimRewards)
  - Shows 3 bars (one per activity type) with tier indicators
  - Activity types: M+ (code 1), Raid (code 3), Delves (code 6)
  - Tier indicators: Color-coded completion levels
    * M+: +10 (orange), +6 (purple), +3 (blue), +2 (green), TW/H/0, X (red)
    * Delves: 11 (orange), 8-10 (purple), 4-7 (blue), 1-3 (green), X (red)
    * Raid: M (orange), H (purple), N (blue), LFR (green), X (red)
  - "Claim your vault!" bar when ready (gold color)
  - Display order: Raid, M+, Delves
  - Light blue bars (0.4, 0.7, 1.0, 0.8)
  - Per-activity enable/disable (mythicPlus, delves, raid)
  - Auto-updates with WEEKLY_REWARDS_UPDATE events
- **Key Functions:** `Update()`, `FormatItemLevel()`

#### 7. Currency Tracking Module (`modules/CurrencyModule.lua`)
- **Status:** ✅ Complete with three display modes
- **Features:**
  - **Mode 1 - Crests (Compact Bar):**
    * Single bar showing all 4 crest types: Carved (2914), Weathered (2915), Runed (2916), Gilded (2917)
    * Color-coded quantities separated by " / "
    * Purple/Blue/Pink/Light Blue color scheme
  - **Mode 2 - PvP (Compact Bar):**
    * Single bar showing Honor (1792) and Conquest (1602)
    * Gold color scheme
    * Format: Honor / Conquest
  - **Mode 3 - Individual Tracking:**
    * Separate bars for each tracked currency/item
    * Default enabled: Valorstones (3008), Restored Coffer Key (3028), Spark of Omens (211296), Fractured Spark (211297)
    * Optional: Resonance Crystals (2815), Kej (3056), Algari Token of Merit (220769), Artisan's Acuity (210814), Coffer Key Shard (229899), Odd Glob of Wax (212493), Radiant Remnant (206350), Bloody Tokens (2123), Mark of Honor (137642)
  - Uses `C_CurrencyInfo.GetCurrencyInfo()` for currencies
  - Uses `C_Item.GetItemCount()` for items
  - Hide zero-count items option (`hideMissing`)
  - Show currency caps as percentages (`showCap`)
  - Custom colors per currency/item (RGB values from WeakAura)
  - Auto-updates with CHAT_MSG_CURRENCY, BAG_UPDATE, CURRENCY_DISPLAY_UPDATE events
  - Per-currency/item enable/disable in config
- **Key Functions:** `UpdateCrestsBar()`, `UpdatePvPBar()`, `UpdateIndividualBars()`
- **Configuration:** Extensive tracked currency config in `main.lua` defaults
- **Note:** Needs configuration UI for enabling/disabling optional currencies

#### 8. Weekly Quests Module (`modules/WeeklyQuestsModule.lua`)
- **Status:** ✅ Complete with 10 activities
- **Features:**
  - Tracks 10 weekly activities with quest IDs
  - Activities: Spread the Light (83240), Delve Disruptions (83333), Weekly Awakening (83363), Theater Troupe (83229), Special Assignment (82659), PvP Weeklies (82653, 82679), Emissary Quests (82355), Archive Weekly (84370), Dungeon Weekly (84446)
  - Uses `C_QuestLog.IsQuestFlaggedCompleted()` for completion status
  - Progress bars show activity name with checkmark when complete
  - Green (incomplete) / Yellow (complete) color coding
  - `hideCompleted` config option to hide finished activities
  - Auto-updates with QUEST_LOG_UPDATE event
  - Per-activity enable/disable configuration
- **Key Functions:** `Update()`, `CheckQuestCompletion()`

#### 9. Professions Module (`modules/ProfessionsModule.lua`)
- **Status:** ✅ Complete with comprehensive tracking
- **Features:**
  - Tracks 11 professions: Alchemy, Blacksmithing, Enchanting, Engineering, Herbalism, Inscription, Jewelcrafting, Leatherworking, Mining, Skinning, Tailoring
  - 6 event types per profession:
    * Treasure/Chest tracking (quest completion)
    * Artisan's Consortium weekly orders (quest completion)
    * Darkmoon Faire profession quests (monthly, disabled by default)
    * Gathering drops (tradeskill events)
    * Profession trainer quests (quest completion)
    * Weekly treatises (crafting/item tracking)
  - Uses `C_TradeSkillUI` API for profession data
  - Knowledge Points tracking and display
  - Specialization progress (current/max)
  - Smart filtering: `hideCompleted`, `hideMax` (maxed specializations)
  - Per-profession ignore list (index-based 1-11)
  - Per-event-type enable/disable
  - Auto-updates with TRADE_SKILL_UPDATE, QUEST_LOG_UPDATE events
  - Extensive quest ID database for all profession activities
- **Key Functions:** `Update()`, `GetProfessionData()`, `CheckActivity()`

#### 10. Mythic+ Keystones Module (`modules/MythicPlusModule.lua`)
- **Status:** ✅ Complete with multi-library support
- **Features:**
  - **3-Tier Library System (runs simultaneously with deduplication):**
    * Priority 1: LibKeystone (DBM/BigWigs) - callback-based keystone tracking
    * Priority 2: LibOpenRaid-1.0 (Details) - synchronous keystone data
    * Priority 3: Native WoW API - player's own keystone only
  - **Library Integration:**
    * LibKeystone: Uses `Register(callback)` for event-driven updates, `Request("PARTY"/"GUILD")` for data requests
    * LibOpenRaid: Uses `GetAllKeystonesInfo()` for synchronous access
    * Both libraries requested simultaneously, player deduplication ensures single display
  - **Dungeon Abbreviations:**
    * 60+ dungeons from Legion through TWW Season 2+
    * Matches DBM naming conventions (max 6 characters)
    * Hardcoded DUNGEON_NAMES table with auto-generation fallback
    * Examples: ARAK (Ara-Kara), DAWN (Dawnbreaker), PRIORY, COT, SV, etc.
  - **Display Features:**
    * Class-colored player names using `C_ClassColor.GetClassColor()`
    * Format: "|cFFXXXXXXPlayerName|r | DUNGEON+LEVEL" (e.g., "Tamuko | ARAK+15")
    * Smart caching for dungeon name lookups
  - **Configuration:**
    * `ownKey` = true (show own keystone)
    * `party` = true (show party keystones) - **default enabled**
    * `raid` = false (show raid keystones)
    * `guild` = false (show guild keystones) - **default disabled**
  - **Debug Command:** `/twwh keys` shows "Tracking X keystones (LibKeystone + LibOpenRaid)" or single library
  - **Guild Roster Tracking:** Maintains guild member list for filtering
  - Auto-updates with CHALLENGE_MODE_COMPLETED, BAG_UPDATE, GROUP_ROSTER_UPDATE events
- **Key Functions:** `Initialize()`, `RequestKeystoneData()`, `GetKeystoneData()`, `GetDungeonAbbreviation()`, `GetStatus()`
- **Dependencies:** Optional LibKeystone (DBM/BigWigs) and LibOpenRaid-1.0 (Details) via LibStub

#### 11. Rares Module (`modules/RaresModule.lua`)
- **Status:** ✅ Complete with tooltips and waypoints
- **Features:**
  - Tracks 60+ rare spawns across 4 TWW zones
  - Zones: Azj-Kahet (2255), Hallowfall (2215), Isle of Dorn (2248), The Ringing Deeps (2214)
  - Uses `C_QuestLog.IsQuestFlaggedCompleted()` for completion tracking
  - **Interactive Tooltips:**
    * Rare name
    * Location with zone name and coordinates
    * NPC ID and Quest ID
    * Completion status (color-coded)
    * "Ctrl + Left Click to set waypoint" instruction
  - **Waypoint Integration:**
    * Ctrl+Click to set waypoint using `C_Map.SetUserWaypoint()`
    * `C_SuperTrack.SetSuperTrackedUserWaypoint()` for auto-tracking
  - **Display Options:**
    * Zone headers (optional grouping)
    * Current zone filtering
    * Hide completed rares
    * Show coordinates on bars
  - Color coding: Green (incomplete), Yellow (complete)
  - Auto-updates every 1 second + quest events
- **Key Functions:** `Update()`, `SetWaypoint()`, `IsRareCompleted()`, `GetCurrentZone()`
- **Database:** Complete rare spawn data from THH.Data.Rares
- **Configuration:** Zone filtering, completion hiding, coordinate display

### 🔄 IN PROGRESS

None - All 11 core modules complete + architecture refactoring done

### 📋 PENDING MODULES

#### 12. Currency Configuration UI
- **Features:** In-game interface to enable/disable optional currencies/items
- **Priority:** Medium - many currencies disabled by default
- **Note:** Currently requires manual `TamukosHelperSV` editing to enable optional items

#### 13. Module Management System
- **Features:** Enable/disable modules, positioning, configuration UI
- **Priority:** Low - functional defaults in place

## Technical Architecture

### File Structure
```
TamukosTwwHelper/
├── TamukosTwwHelper.toc        # Addon manifest
├── embeds.xml                  # External libraries
├── theme.lua                   # Visual configuration (colors, fonts)
├── data.lua                    # Database configuration (IDs, coordinates)
├── main.lua                    # Core framework
├── progressbar.lua             # UI component (dual-layer)
└── modules/
    ├── TimerModule.lua         # Event timers
    ├── BountifulDelvesModule.lua # Delve tracking
    ├── FactionModule.lua       # Faction progress
    ├── GreatVaultModule.lua    # Weekly vault progress
    ├── CurrencyModule.lua      # Currency/item tracking
    ├── WeeklyQuestsModule.lua  # Weekly activity tracking
    ├── ProfessionsModule.lua   # Profession knowledge & activities
    ├── MythicPlusModule.lua    # Keystone tracking
    └── RaresModule.lua         # Rare spawn tracking
```

### Data Architecture (New)
```lua
-- theme.lua: Visual styling only
THH.Config = {
    colors = {
        modules = {
            assembly_of_the_deeps = {r, g, b, a},
            weathered = {r, g, b, a},
            -- ... all module colors
        }
    },
    fonts = { ... },
    spacing = { ... }
}

-- data.lua: All tracking configuration
THH.Data = {
    Timers = {
        beledarShadow = { questID, interval, duration, epoch, ... },
        theaterTroupe = { ... }
    },
    Delves = {
        {name, delveID, zone, x, y},
        -- ... 15 delves
    },
    DelveZones = {
        [1] = {name, zoneID, abbr},
        -- ... 6 zones
    },
    Factions = {
        major = {{id, name, color}, ...},
        minor = {{id, name, color}, ...}
    },
    Currency = {
        crests = {name, items = {{id, name, color}, ...}},
        pvp = {name, items = {{id, name, color}, ...}},
        individual = {{id, name, type, color, enabled}, ...}
    },
    WeeklyQuests = {
        spreadLight = {name, questIDs, required, showProgress, isWeekend, color},
        -- ... 11 activities
    },
    Professions = {
        {id, name, skillLineID, activities = {chest, craftOrder, ...}},
        -- ... 11 professions
    },
    Rares = {
        {name, npcID, questID, zone, x, y},
        -- ... 60+ rares
    },
    RareZones = {
        [1] = {name, zoneID},
        -- ... 4 zones
    }
}

-- modules/*.lua: Business logic only
-- References: THH.Data.*, THH.Config.*
```

### Configuration Schema
```lua
THH.db = {
    modules = {
        activities = {
            enabled = true,
            hideCompleted = false,
            beledarShadow = true,
            theaterTroupe = true,
            eventAlerts = { beledarShadow = false, theaterTroupe = false },
            timerOffset = { beledarShadow = 0, theaterTroupe = 0 }
        },
        delves = {
            enabled = true,
            currentZoneOnly = false,
            showCoordinates = true,
            autoWaypoints = false
        },
        factions = {
            enabled = true,
            showPercent = true,
            sortByType = true,
            ["2594"] = true, -- Assembly of the Deeps
            ["2590"] = true, -- Council of Dornogal
            ["2570"] = true, -- Hallowfall Arathi
            ["2600"] = true, -- The Severed Threads
            ["2640"] = true, -- Brann Bronzebeard
            ["2605"] = true, -- The General
            ["2607"] = true, -- The Vizier
            ["2601"] = true  -- The Weaver
        },
        vault = {
            enabled = true,
            mythicPlus = true,
            delves = true,
            raid = true
        },
        currency = {
            enabled = true,
            hideMissing = true,
            showCap = true,
            crests = { enabled = true, showIcons = false },
            pvp = { enabled = true, showIcons = false },
            tracked = {
                ["3008"] = true,     -- Valorstones
                ["3028"] = true,     -- Restored Coffer Key
                ["211296"] = true,   -- Spark of Omens
                ["211297"] = true,   -- Fractured Spark of Omens
                -- 9 optional currencies disabled by default
            }
        },
        weeklyQuests = {
            enabled = true,
            hideCompleted = true,
            -- Per-activity toggles
        },
        professions = {
            enabled = true,
            hideCompleted = true,
            hideMax = false,
            chest = true,
            craftOrder = true,
            dmfQuest = false,
            drops = true,
            profQuest = true,
            treatise = true,
            ignoredProfessions = {}
        },
        mythicPlus = {
            enabled = true,
            ownKey = true,
            party = true,    -- Default enabled
            raid = false,
            guild = false    -- Default disabled
        }
    },
    ui = {
        mainFrame = { point = "CENTER", x = 0, y = 0, shown = true }
    }
}
```

### Module Registration Pattern
```lua
local MyModule = {}
function MyModule:Initialize() end
function MyModule:Enable() end  
function MyModule:Disable() end
function MyModule:Update() end
THH:RegisterModule("moduleName", MyModule)
```

## Development Guidelines

### Code Standards
1. **WoW API 11.0.5+:** Use latest APIs, avoid deprecated functions
2. **No Hard Dependencies:** LibSharedMedia-3.0 optional, provide fallbacks
3. **Event-Driven:** Use event system for zone changes, quest updates
4. **Error Handling:** Graceful degradation, proper nil checks
5. **Performance:** Reasonable update intervals, efficient calculations

### Testing Protocol
1. **In-Game Testing:** Load addon, verify modules appear
2. **Debug Commands:** Use `/twwh debug` for module status
3. **Module-Specific:** Each module has dedicated debug commands
4. **Git Commits:** Regular commits with descriptive messages

### Localization Support
- Timer Module has full i18n support
- Pattern: `GetLocalizedText(key)` function with locale tables
- Fallback to enUS if locale not available

## API Reference

### Key WoW APIs Used
- **Timers:** `GetServerTime()`, `GetTime()`
- **Quests:** `C_QuestLog.IsQuestFlaggedCompleted()`
- **Map/Zones:** `C_Map.GetBestMapForUnit()`, `C_Map.GetMapInfo()`
- **Delves:** `C_AreaPoiInfo.GetAreaPOIInfo()`
- **Waypoints:** `C_Map.SetUserWaypoint()`, `C_Map.ClearUserWaypoint()`
- **Region:** `GetRealmName()`, `GetLocale()`
- **Factions:** `C_MajorFactions.GetMajorFactionData()`, `C_MajorFactions.HasMaximumRenown()`
- **Weekly Vault:** `C_WeeklyRewards.GetActivities()`, `C_WeeklyRewards.CanClaimRewards()`
- **Currencies:** `C_CurrencyInfo.GetCurrencyInfo()`
- **Items:** `C_Item.GetItemCount()`

### External Integration
- **TomTom:** `_G.TomTom.AddWaypoint()` with safety checks
- **LibSharedMedia:** Font/texture support with fallbacks

## Source Material Analysis

### WeakAura Structure (`Haldu.json`)
- **Event Timers:** Only 2 events (both implemented)
- **Zone IDs:** `{[1] = 2255, [2] = 2215, [3] = 2248, [4] = 2214}`
- **Delve Database:** 12 delves with coordinates (all implemented)
- **Weekly Systems:** Progress tracking (not timer-based)
- **Great Vault:** Progress monitoring system
- **Faction Systems:** Reputation tracking features

## Current Session Commands
```bash
# Debug and testing
/twwh debug        # Module status and info
/twwh test         # Force timer update
/twwh delves       # Delve status debug
/twwh waypoint     # Clear all waypoints
/twwh toggle       # Show/hide main frame
/twwh reset        # Reset frame position
/twwh keys         # Mythic+ keystone debug (shows active library)

# Git status
git log --oneline -5    # Recent commits
git status             # Working tree status
```

## Next Steps for Continuation

### All Core Modules Complete
1. **Timer Module:** ✅ Beledar's Shadow & Theater Troupe tracking
2. **Bountiful Delves:** ✅ All 15 delves with waypoints (Season 3)
3. **Faction Progress:** ✅ 8 TWW factions (major + minor)
4. **Great Vault:** ✅ Short style with tier indicators
5. **Currency Tracking:** ✅ Crests, PvP, and 13 individual currencies/items
6. **Weekly Quests:** ✅ 11 weekly activities with completion tracking
7. **Professions:** ✅ 11 professions × 6 activity types
8. **Mythic+ Keystones:** ✅ Multi-library support with deduplication
9. **Rares Module:** ✅ 60+ rare spawns with tooltips and waypoints
10. **Architecture Refactoring:** ✅ Three-layer separation (theme.lua, data.lua, modules)

### Potential Enhancements (Low Priority)
1. **Rares Module:** Rare spawn tracking from WeakAura
2. **Currency Configuration UI:** In-game panel to enable optional currencies
3. **Module Configuration UI:** In-game options panel for all modules
4. **Visual Customization:** Bar colors, fonts, sizes
5. **Additional Features:** More timers, quests, special events
6. **Performance:** Optimization if needed
7. **User-Configurable Module Ordering:** Allow users to manually define the display order of modules (drag-and-drop or saved order preference). Currently modules are displayed in fixed order: Activities→Delves→Factions→Vault→Currency→Weekly→Professions→Mythic+→Rares. Feature would allow customization via SavedVariables override.

## Context Preservation Notes
- User prefers incremental development with testing phases
- 1:1 conversion priority over feature enhancements
- Module-based architecture allows independent development
- Git commits should document progress and functionality
- Debug commands essential for troubleshooting
- WeakAura source provides exact specifications for implementation

## Files Modified This Session
- `theme.lua` (created - visual configuration separation)
- `data.lua` (created - database centralization)
- `modules/TimerModule.lua` (refactored - uses THH.Data.Timers)
- `modules/BountifulDelvesModule.lua` (refactored - uses THH.Data.Delves, fixed coordinates)
- `modules/FactionModule.lua` (refactored - uses THH.Data.Factions)
- `modules/CurrencyModule.lua` (refactored - uses THH.Data.Currency)
- `modules/WeeklyQuestsModule.lua` (refactored - uses THH.Data.WeeklyQuests)
- `modules/ProfessionsModule.lua` (refactored - uses THH.Data.Professions)
- `modules/RaresModule.lua` (completed - tooltips, waypoints, uses THH.Data.Rares)
- `TamukosTwwHelper.toc` (updated - added theme.lua and data.lua load order)
- `PROJECT_STATE.md` (updated - architecture refactoring documentation)

---
**End of Session State - 11 Core Modules Complete + Architecture Refactoring**