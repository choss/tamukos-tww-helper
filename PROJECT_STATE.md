# Tamuko's TWW Helper - Project State Documentation
**Date:** November 9, 2025  
**Session:** WeakAura to WoW Addon Conversion Project

## Project Overview
Converting a comprehensive WeakAura (`Haldu.json`) into a native WoW addon with 1:1 functionality using modern WoW API (11.0.5+). The project follows an incremental, module-based development approach.

### Core Objective
"Convert the weak aura in the Haldu.json file to an wow addon" with "1 to 1 conversion first without any options" and "go section by section starting with the timers first" using "newest wow api first"

## Current Progress Status

### ✅ COMPLETED MODULES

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
  - Multiple bar support with unique IDs
  - Custom colors, text formatting, animations
  - Tooltip support with custom content
  - Glow effects for alerts
  - Transparent background with dark borders
  - Timer-specific progress calculations
- **Key Methods:** `Create()`, `UpdateProgress()`, `SetGlow()`, tooltip handling
- **Integration:** Works with both timer and indicator-style modules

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
  - All 12 TWW delves with proper coordinates
  - `C_AreaPoiInfo.GetAreaPOIInfo()` integration for "delves-bountiful" detection
  - Zone mapping: Isle of Dorn (2255), Ringing Deeps (2215), Hallowfall (2248), Azj-Kahet (2214)
  - Waypoint integration (TomTom + built-in support)
  - Color coding: Green (current zone), Yellow (other zones)
  - Zone filtering options
  - Debug commands: `/twwh delves`, `/twwh waypoint`
  - Auto-updates every 5 seconds + zone change events
- **Key Functions:** `Update()`, `SetWaypoint()`, `DebugDelves()`

### 🔄 IN PROGRESS

#### 5. Faction Progress Module
- **Status:** 🔄 Next priority
- **Planned Features:**
  - Track major TWW factions using `C_MajorFactions` API
  - Assembly of the Deeps, Council of Dornogal, Hallowfall Arathi, The Severed Threads
  - Progress bars with reputation levels and rewards
  - Renown system integration
  - Percentage and numeric progress display

### 📋 PENDING MODULES

#### 6. Great Vault Module
- **API:** `C_WeeklyRewards`
- **Features:** Mythic+, Delves, Raid progress tracking

#### 7. Module Management System
- **Features:** Enable/disable modules, positioning, configuration UI

## Technical Architecture

### File Structure
```
TamukosTwwHelper/
├── TamukosTwwHelper.toc        # Addon manifest
├── embeds.xml                  # External libraries
├── main.lua                    # Core framework
├── progressbar.lua             # UI component
└── modules/
    ├── TimerModule.lua         # Event timers
    └── BountifulDelvesModule.lua # Delve tracking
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

# Git status
git log --oneline -5    # Recent commits
git status             # Working tree status
```

## Next Steps for Continuation

### Immediate Priority: Faction Progress Module
1. **Research:** Check `Haldu.json` for faction implementation details
2. **API Investigation:** `C_MajorFactions.GetMajorFactionData()`
3. **Database:** Create faction mapping with IDs and configurations
4. **Progress Tracking:** Reputation levels, renown unlocks
5. **UI Integration:** Progress bars with percentage/level display

### Development Flow
1. Create `modules/FactionProgressModule.lua`
2. Add to `TamukosTwwHelper.toc`
3. Update `main.lua` default settings
4. Implement debug commands
5. Test in-game functionality
6. Git commit with descriptive message

### Module Template for Faction Progress
```lua
local FactionProgressModule = {}
function FactionProgressModule:Initialize()
    self.trackedFactions = {}
    self.updateInterval = 10 -- Check every 10 seconds
end
function FactionProgressModule:Enable()
    -- Register reputation change events
    THH:RegisterEvent("UPDATE_FACTION", function() self:Update() end)
end
-- ... implement Update(), GetFactionProgress(), etc.
THH:RegisterModule("factions", FactionProgressModule)
```

## Context Preservation Notes
- User prefers incremental development with testing phases
- 1:1 conversion priority over feature enhancements
- Module-based architecture allows independent development
- Git commits should document progress and functionality
- Debug commands essential for troubleshooting
- WeakAura source provides exact specifications for implementation

## Files Modified This Session
- `modules/BountifulDelvesModule.lua` (NEW)
- `TamukosTwwHelper.toc` (updated)
- `main.lua` (added delves config + debug commands)
- `PROJECT_STATE.md` (NEW - this file)

---
**End of Session State - Ready for Continuation**