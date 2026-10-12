# Tamuko's Midnight Helper - Project State Documentation
**Date:** October 12, 2026  
**State:** Midnight fork (v2.0) for patch 12.1 / Season 2. Made by Claude Code, not tested in-game yet.

## Midnight Fork (v2.0)

Continues Tamuko's TWW Helper in the same repository. Everything below "TWW history" describes the TWW addon and is kept for reference.

### What changed
- **Rename:** `TamukosMidnightHelper` folder/TOC/global, namespace `TMH`, SavedVariables `TamukosMidnightHelperDB` (per character), slash commands `/tmh`, `/tamukosmidnight`, `/tmhconfig`. TOC Interface `120100, 120105`.
- **Data (`data.lua`):** all tables replaced with Midnight Season 2 data, checked against the game's data tables for build 12.1.0.69933 (UiMap, MapChallengeMode, CurrencyTypes, Faction, AreaPOI, QuestLabel, QuestV2CliTask, Vignette) and cross-checked with SavedInstances, WeeklyRewards, Midnight-Routine and HandyNotes: Midnight. Entries with only one source are marked in comments.
- **Event Timers:** rewritten on `C_EventScheduler` (the map's Events list). No epochs or region guessing; `TMH.Data.Timers` only groups event POI IDs. Unknown scheduled events can be shown under their own name. Alerts use a built-in game sound.
- **Bountiful Delves:** delves are read per zone from `C_AreaPoiInfo.GetDelvesForMap`; names and positions come from the game. Coordinates and auto-waypoint settings now work.
- **Professions:** data-driven from `TMH.Data.Professions` (treatise, trainer weekly, knowledge drops, Darkmoon Faire) with a per-profession ignore list in the settings.
- **Rares:** 103 rares in 10 zones; optional weekly reputation quest as "done" state.
- **Character Stats:** paused while `C_Secrets.ShouldUnitStatsBeSecret()` is true (Midnight secret values).

### Bugs fixed
- Event callbacks stacked up every time a module was toggled and kept running for disabled modules (now owned by the module and removed on disable)
- Weekly activity toggles were saved under `weekly.quests` but read from `weekly`, so turning one off did nothing
- Faction and currency checkboxes showed unticked for tracked entries (getter returned nil); "Group by Type" changed nothing
- Faction max renown was a fixed level 25 check (now `C_MajorFactions.HasMaximumRenown`)
- Auto-visibility required all enabled "Show in ..." options at once, so two options hid the frame almost everywhere
- Character stat tooltips errored (tooltip owner was the bar object, not its frame)
- Great Vault left empty gaps when the vault became claimable; "Show Icons" setting did nothing (removed)
- Rare zone headers sorted away from their rares
- Slash command output (`/tmh debug`, `/tmh keys`, ...) only printed with debug mode on; the `"/tmh config"` entry in the config slash list was invalid (slash commands can't contain spaces; `/tmh config` keeps working through the main command)
- Global `ProgressBar` table could collide with other addons (now `TMH.ProgressBar`)
- Macro button used `ActionButtonTemplate` and could error when Shift-dragging after locking
- `rename-addon.ps1` used stale names, missed `SavedVariablesPerCharacter`, frame names and the dynamic slash registration, and wrote files with a BOM; `package-addon.ps1` used the literal `@project-version@` as version

### Not verified yet
- Everything in game. In particular: event POI grouping, the Season 2 weekly quest IDs, the gathering/disenchanting knowledge quest IDs (single source) and the Captain Tokka friendship display.

---

# TWW history (pre-fork)
**Date:** November 12, 2025  
**Session:** Module Self-Registration & Config UI Refactoring

## Project Overview
Converting a comprehensive WeakAura (`Haldu.json`) into a native WoW addon with 1:1 functionality using modern WoW API (11.0.5+). The project follows an incremental, module-based development approach.

### Core Objective
"Convert the weak aura in the Haldu.json file to an wow addon" with "1 to 1 conversion first without any options" and "go section by section starting with the timers first" using "newest wow api first"

## Quick Cheatsheet

- Zones (Auto-Visibility): Edit in `data.lua` under `TMH.Data.AutoVisibilityZones` (`displayName`, `continentIDs`, `zoneIDs`, `zoneNames`). Labels in settings use `displayName`.
- Slash Commands: Edit in `data.lua` under `TMH.Data.SlashCommands` (`main`, `config`). Registered in `main.lua` and `config_ui.lua`.
- Defaults: Edit in `defaults.lua` (`ui.autoVisibility.*`, `modules.*`). Controls initial enabled state and options.
- Add/Remove Modules: Toggle load via `TamukosMidnightHelper.toc` (comment/uncomment). Modules self-register config; no core edits needed.
- Rename/Fork: Use `rename-addon.ps1` and see `FORKING_GUIDE.md`. Script updates namespace, SavedVariables, TOC, and slash commands in `data.lua`.
- Test & Settings: Use your configured `/tmh` (or custom) for commands; settings via `/tmhconfig` or Interface → AddOns.

## Current Progress Status

### ✅ COMPLETED MODULES

#### 0. Architecture - Self-Registration Pattern
- **Status:** ✅ Complete - Major refactoring completed (Nov 12, 2025)
- **Files:**
  - `config_ui.lua` - Generic config framework (125 lines, down from 610)
  - `defaults.lua` - Default settings structure
  - `modules/*.lua` - Each module registers its own config via `RegisterConfig()`
- **Key Achievement:** Modules are self-contained units that register themselves
- **Benefits:**
  - Zero hardcoding in config_ui.lua - fully dynamic
  - New modules require zero changes to core files
  - Each module owns its config code and settings
  - Proper module lifecycle management (Enable/Disable with headers)
  - Consistent sorting via `moduleOrder` table
- **Architecture Document:** `ARCHITECTURE.md` - comprehensive design guide for agent mode

**Self-Registration Pattern:**
```lua
-- Each module file ends with:
local function RegisterConfig()
    if not TMH.ConfigUI then return end
    
    -- Register enable/disable checkbox
    TMH.ConfigUI:RegisterModuleCheckbox("moduleName", "Display Name", "Tooltip", true)
    
    -- Register settings subcategory
    TMH.ConfigUI:RegisterModuleConfig("moduleName", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Display Name")
        -- Add settings here
    end)
end

-- Wait for ADDON_LOADED
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(_, event, addonName)
    if addonName == "TamukosMidnightHelper" then
        RegisterConfig()
        f:UnregisterEvent("ADDON_LOADED")
    end
end)
```

**Module Order (Display & Bar Sorting):**
```lua
moduleOrder = {
    activities = 1,
    delves = 2,
    factions = 3,
    vault = 4,
    currency = 5,
    weekly = 6,
    professions = 7,
    mythicPlus = 8,
    rares = 9,
    characterstats = 10,
}
```

#### 0a. Architecture - Three-Layer Separation
- **Status:** ✅ Complete - Major refactoring completed (Nov 10, 2025)
- **Files:**
  - `theme.lua` - All visual styling (colors, fonts, spacing)
  - `data.lua` - All tracking configuration (zones, slash commands, quest IDs, currency IDs, coordinates)
  - `modules/*.lua` - Pure business logic referencing TMH.Data and TMH.Config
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
  - Debug commands: `/tmh debug`, `/tmh test`, `/tmh toggle`, `/tmh reset`
  - Slash commands configurable via `data.lua` (`TMH.Data.SlashCommands`)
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
  - Debug commands: `/tmh delves`, `/tmh waypoint`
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
- **Status:** ✅ Complete with multi-library support (naming consistency fixed Nov 12)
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
  - **Debug Command:** `/tmh keys` shows "Tracking X keystones (LibKeystone + LibOpenRaid)" or single library
  - **Guild Roster Tracking:** Maintains guild member list for filtering
  - Auto-updates with CHALLENGE_MODE_COMPLETED, BAG_UPDATE, GROUP_ROSTER_UPDATE events
- **Key Functions:** `Initialize()`, `RequestKeystoneData()`, `GetKeystoneData()`, `GetDungeonAbbreviation()`, `GetStatus()`
- **Dependencies:** Optional LibKeystone (DBM/BigWigs) and LibOpenRaid-1.0 (Details) via LibStub
- **Note:** Module registered as "mythicPlus" (camelCase) - naming consistency critical for enable/disable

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
- **Database:** Complete rare spawn data from TMH.Data.Rares
- **Configuration:** Zone filtering, completion hiding, coordinate display

#### 12. Character Stats Module (`modules/CharacterStatsModule.lua`)
- **Status:** ✅ Complete with comprehensive stat display
- **Features:**
  - Displays 30+ character statistics organized into categories
  - **Primary Stats:** Strength, Agility, Intellect, Stamina
  - **Secondary Stats:** Critical Strike, Haste, Mastery, Versatility
  - **Defense Stats:** Armor, Avoidance, Leech, Speed
  - **Other Stats:** Item Level, Attack Power, Spell Power
  - Uses `UnitStat()`, `GetCombatRating()`, `GetCombatRatingBonus()` APIs
  - Per-stat enable/disable configuration
  - Color-coded bars matching stat type
  - Shows both rating values and percentage bonuses
  - Auto-updates with PLAYER_EQUIPMENT_CHANGED, UNIT_STATS events
- **Key Functions:** `Update()`, `GetStatValue()`, `FormatStatDisplay()`
- **Database:** Complete stat definitions in TMH.Data.CharacterStats
- **Configuration:** Individual stat toggles, category grouping

### 🔄 IN PROGRESS

None - All 12 core modules complete + architecture refactoring done

### 📋 PENDING MODULES

#### 13. Advanced Configuration UI Features
- **Features:** More granular configuration options, layout customization
- **Priority:** Low - functional config system in place
- **Note:** Basic enable/disable and per-item toggles already implemented

## Technical Architecture

### File Structure
```
TamukosMidnightHelper/
├── TamukosMidnightHelper.toc        # Addon manifest
├── embeds.xml                  # External libraries
├── theme.lua                   # Visual configuration (colors, fonts)
├── data.lua                    # Database configuration (IDs, coordinates)
├── defaults.lua                # Default settings structure
├── config_ui.lua               # Generic config framework (125 lines)
├── main.lua                    # Core framework, bar management, sorting
├── progressbar.lua             # UI component (dual-layer)
├── ARCHITECTURE.md             # Design guide for agent mode
└── modules/
    ├── TimerModule.lua         # Event timers
    ├── BountifulDelvesModule.lua # Delve tracking
    ├── FactionModule.lua       # Faction progress
    ├── GreatVaultModule.lua    # Weekly vault progress
    ├── CurrencyModule.lua      # Currency/item tracking
    ├── WeeklyQuestsModule.lua  # Weekly activity tracking
    ├── ProfessionsModule.lua   # Profession knowledge & activities
    ├── MythicPlusModule.lua    # Keystone tracking
    ├── RaresModule.lua         # Rare spawn tracking
    └── CharacterStatsModule.lua # Character stat display
```

### Data Architecture (New)
```lua
-- theme.lua: Visual styling only
TMH.Config = {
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
TMH.Data = {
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
-- References: TMH.Data.*, TMH.Config.*
```

### Configuration Schema
```lua
TMH.db = {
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
                -- 9 optional currencies available in config UI
            }
        },
        weeklyQuests = {
            enabled = true,
            hideCompleted = true,
            -- Per-activity toggles in config UI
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
        },
        rares = {
            enabled = true,
            currentZoneOnly = false,
            hideCompleted = true,
            showCoordinates = true,
            zoneHeaders = false,
            -- Per-rare toggles available
        },
        characterstats = {
            enabled = true,
            -- Per-stat toggles for 30+ stats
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
TMH:RegisterModule("moduleName", MyModule)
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
2. **Debug Commands:** Use `/tmh debug` for module status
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
/tmh debug        # Module status and info
/tmh test         # Force timer update
/tmh delves       # Delve status debug
/tmh waypoint     # Clear all waypoints
/tmh toggle       # Show/hide main frame
/tmh reset        # Reset frame position
/tmh keys         # Mythic+ keystone debug (shows active library)

# Git commands (recent work)
git log --oneline -5    # Recent commits
git status             # Working tree status
git add -A             # Stage all changes
git commit -m "msg"    # Commit with message
```

## Recent Git Commits
```
e12caec - Remove temp file (Nov 12, 2025)
e0ec92d - Fix: Correct MythicPlus module naming inconsistency (Nov 12, 2025)
fe4f21a - Refactor: Module self-registration pattern for config UI (Nov 12, 2025)
[Previous commits from Nov 10 session...]
```

## Next Steps for Continuation

### All Core Modules Complete ✅
1. **Timer Module:** ✅ Beledar's Shadow & Theater Troupe tracking
2. **Bountiful Delves:** ✅ All 15 delves with waypoints (Season 3)
3. **Faction Progress:** ✅ 8 TWW factions (major + minor)
4. **Great Vault:** ✅ Short style with tier indicators
5. **Currency Tracking:** ✅ Crests, PvP, and 13 individual currencies/items
6. **Weekly Quests:** ✅ 11 weekly activities with completion tracking
7. **Professions:** ✅ 11 professions × 6 activity types
8. **Mythic+ Keystones:** ✅ Multi-library support with deduplication
9. **Rares Module:** ✅ 60+ rare spawns with tooltips and waypoints
10. **Character Stats:** ✅ 30+ stats with category grouping
11. **Architecture Refactoring:** ✅ Self-registration pattern implemented
12. **Configuration UI:** ✅ All modules have enable/disable + detailed settings

### Recent Refactoring (Nov 12, 2025)
- **Config UI Refactoring:** Moved from centralized 610-line file to self-registration pattern (125 lines)
- **Module Self-Registration:** Each module registers its own config via `RegisterConfig()`
- **Bug Fixes:**
  - Fixed module registration timing (registry tables initialized early)
  - Fixed ProfessionsModule config (hardcoded activities instead of dynamic iteration)
  - Fixed MythicPlusModule naming consistency ("mythicPlus" everywhere)
  - Fixed GreatVaultModule header management (proper cleanup on disable)
  - Fixed bar sorting with moduleMapping (rare → rares, etc.)
- **Documentation:** Created ARCHITECTURE.md for agent mode guidance

### Potential Enhancements (Low Priority)
1. **Visual Customization:** Bar colors, fonts, sizes per module
2. **Additional Features:** More timers, quests, special events
3. **Performance:** Optimization if needed (currently performant)
4. **User-Configurable Module Ordering:** Allow drag-and-drop or saved order preference
5. **Advanced Filtering:** More granular show/hide options per module

## Context Preservation Notes
- User prefers incremental development with testing phases
- 1:1 conversion priority over feature enhancements
- Module-based architecture allows independent development
- Git commits should document progress and functionality
- Debug commands essential for troubleshooting
- WeakAura source provides exact specifications for implementation

## Files Modified This Session (Nov 12, 2025)
- `config_ui.lua` (refactored - self-registration pattern, 125 lines down from 610)
- `defaults.lua` (updated - added characterstats module defaults)
- `main.lua` (updated - moduleMapping, moduleOrder tables with mythicPlus consistency)
- `modules/TimerModule.lua` (added RegisterConfig function)
- `modules/BountifulDelvesModule.lua` (added RegisterConfig function)
- `modules/FactionModule.lua` (added RegisterConfig function)
- `modules/GreatVaultModule.lua` (added RegisterConfig, fixed header cleanup)
- `modules/CurrencyModule.lua` (added RegisterConfig function)
- `modules/WeeklyQuestsModule.lua` (added RegisterConfig function)
- `modules/ProfessionsModule.lua` (added RegisterConfig with hardcoded activities)
- `modules/MythicPlusModule.lua` (added RegisterConfig, fixed naming to "mythicPlus")
- `modules/RaresModule.lua` (added RegisterConfig function)
- `modules/CharacterStatsModule.lua` (completed - added RegisterConfig function)
- `ARCHITECTURE.md` (created - comprehensive design guide)
- `PROJECT_STATE.md` (updated - current session documentation)

## Files Modified Previous Session (Nov 10, 2025)
- `theme.lua` (created - visual configuration separation)
- `data.lua` (created - database centralization)
- `modules/TimerModule.lua` (refactored - uses TMH.Data.Timers)
- `modules/BountifulDelvesModule.lua` (refactored - uses TMH.Data.Delves, fixed coordinates)
- `modules/FactionModule.lua` (refactored - uses TMH.Data.Factions)
- `modules/CurrencyModule.lua` (refactored - uses TMH.Data.Currency)
- `modules/WeeklyQuestsModule.lua` (refactored - uses TMH.Data.WeeklyQuests)
- `modules/ProfessionsModule.lua` (refactored - uses TMH.Data.Professions)
- `modules/RaresModule.lua` (completed - tooltips, waypoints, uses TMH.Data.Rares)
- `TamukosMidnightHelper.toc` (updated - added theme.lua and data.lua load order)

---
**End of Session State - 12 Core Modules Complete + Self-Registration Architecture**