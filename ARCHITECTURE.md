# Tamuko's Midnight Helper - Architecture & Design Principles

## Overview
A modular World of Warcraft addon for tracking Midnight (12.1, Season 2) content using a unified progress bar system.

## Core Architecture

### 1. Module System
**Location:** `main.lua`, `modules/*.lua`

Each module is a self-contained unit that:
- Inherits from a base module structure
- Registers itself via `TMH:RegisterModule(name, module)`
- Implements standard lifecycle methods: `Initialize()`, `Enable()`, `Disable()`, `Update()`
- Creates its own progress bars using the centralized bar system

**Key Principles:**
- **Self-registration:** Modules register themselves, not hardcoded in main
- **Lifecycle management:** Enable/disable must properly clean up headers and bars
- **Independent:** Modules can be commented out of TOC without breaking the addon

**Module Naming Convention:**
```lua
-- Module registration name must match everywhere
TMH:RegisterModule("moduleName", ModuleObject)  -- Use this exact name in:
-- - Config registration: RegisterModuleCheckbox("moduleName", ...)
-- - Header creation: CreateModuleHeader("moduleName", ...)
-- - Header removal: RemoveProgressBar("header_moduleName")
```

### 2. Configuration System
**Location:** `config_ui.lua`, module `RegisterConfig()` functions

**Self-Registration Pattern:**
```lua
-- Each module includes this at the end of its file
local function RegisterConfig()
    if not TMH.ConfigUI then
        TMH:Print("ConfigUI not loaded yet for ModuleName")
        return
    end
    
    -- Register enable/disable checkbox
    TMH.ConfigUI:RegisterModuleCheckbox(
        "moduleName",           -- Must match module registration name
        "Display Name",
        "Tooltip description",
        true                    -- Default enabled state
    )
    
    -- Register settings subcategory
    TMH.ConfigUI:RegisterModuleConfig("moduleName", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Display Name")
        TMH.ConfigUI.subcategories.moduleName = category
        
        -- Add settings here using Settings.RegisterProxySetting and Settings.CreateCheckbox
    end)
end

-- Wait for ADDON_LOADED to ensure ConfigUI is available
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(_, event, addonName)
    if addonName == "TamukosMidnightHelper" then
        RegisterConfig()
        f:UnregisterEvent("ADDON_LOADED")
    end
end)
```

**Key Principles:**
- **Distributed config:** Each module owns its config code, not centralized in config_ui.lua
- **Dynamic generation:** config_ui.lua iterates registered modules to build UI
- **Sorted display:** Modules appear in order defined by `moduleOrder` table
- **Early initialization:** Registry tables (`moduleConfigCreators`, `moduleEnableCheckboxes`) must be initialized before modules load

### 3. Progress Bar System
**Location:** `main.lua` - `CreateProgressBar()`, `RemoveProgressBar()`

Centralized bar management with:
- Unique bar IDs (format: `"modulename_identifier"`)
- Module headers (format: `"header_modulename"`)
- Automatic positioning and layout
- Bar reuse (update existing bars instead of recreating)

**Bar Naming Convention:**
```lua
-- Headers: "header_" + module name
"header_activities"      -- Timer module header
"header_mythicPlus"      -- MythicPlus module header

-- Bars: module prefix + "_" + identifier
"timer_soiree"           -- Timer module bars (key from TMH.Data.Timers)
"key_12345"              -- Keystone bars (maps to mythicPlus via moduleMapping)
"rare_250841"            -- Rare spawn bars, by NPC ID (maps to rares via moduleMapping)
"stat_primary_29"        -- Character stat bars (maps to characterstats)
```

### 4. Bar Sorting System
**Location:** `main.lua` - `RepositionAllBars()`

**Two-level sorting:**
1. **Module level:** Groups bars by module using `moduleOrder`
2. **Within module:** Sorts by bar-specific logic

**moduleMapping table:**
Maps bar prefixes to canonical module names:
```lua
local moduleMapping = {
    timer = "activities",        -- timer_* bars → activities module
    key = "mythicPlus",          -- key_* bars → mythicPlus module
    rare = "rares",              -- rare_* bars → rares module
    stat = "characterstats",     -- stat_* bars → characterstats module
}
```

**moduleOrder table:**
Defines module display order (1 = top):
```lua
local moduleOrder = {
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

**Key Principles:**
- Module headers always sort before their bars
- Within a module, bars with a `sortOrder` (number or string, the same type for all bars of a module) come first, then bar ID order. If a module changes `bar.sortOrder` on an existing bar it sets `TMH.needsReposition = true`
- Bar prefixes must be mapped in `moduleMapping` if different from module name
- Consistent ordering across config UI and bar display

### 5. Data Management
**Location:** `data.lua`

Centralized data storage for:
- Auto-visibility zones (`TMH.Data.AutoVisibilityZones`)
- Event timers: map POI IDs grouped into named events (`TMH.Data.Timers`); times come from `C_EventScheduler`
- Delve zones to scan (`TMH.Data.DelveZones`); the delves themselves come from `C_AreaPoiInfo.GetDelvesForMap`
- Faction lists (`TMH.Data.Factions`)
- Currency definitions (`TMH.Data.Currency`)
- Weekly quests (`TMH.Data.WeeklyQuests`)
- Profession activities (`TMH.Data.Professions`)
- Mythic+ dungeon abbreviations (`TMH.Data.DungeonAbbreviations`)
- Rare spawns and their zones (`TMH.Data.Rares`, `TMH.Data.RareZones`)
- Character stats (`TMH.Data.CharacterStats`)
- Slash commands (`TMH.Data.SlashCommands`)

**Key Principles:**
- Keep game data separate from logic
- Use consistent table structures within each data type
- Include metadata for UI (names, colors, sortOrder)

### 6. Settings & Defaults
**Location:** `defaults.lua`, `main.lua`

**Settings hierarchy:**
```
TMH.db.modules.moduleName = {
    enabled = true/false,     -- Module enable/disable
    ...moduleSpecificSettings
}
```

**Key Principles:**
- Use `nil` for settings that defer to module defaults
- Always check `TMH.db.modules.moduleName.enabled` in `Update()` functions
- Provide sensible defaults for first-time users

### 7. Theme System
**Location:** `theme.lua`

Centralized color definitions organized by:
- UI elements (background, border, text)
- States (complete, available, locked)
- Module-specific colors

**Key Principles:**
- No hardcoded colors in modules
- Use `TMH.Config:GetColorTable(category, key)` to retrieve colors
- Maintain consistent visual language across modules

## Module Lifecycle

### Enable Sequence
1. User enables module in config UI
2. `TMH:EnableModule(name)` called
3. The module is marked active, then its `Initialize()` and `Enable()` run:
   - Create header if `headerCreated` is false
   - Register event handlers with `TMH:RegisterEvent(event, callback)`
   - Call `Update()` to populate bars
   - Start any timers/polling

Event callbacks registered during `Initialize()`/`Enable()` belong to that module. `TMH:DisableModule()` removes them, and enabling again starts from a clean slate, so modules don't need to track or unregister their own callbacks.

### Disable Sequence
1. User disables module in config UI
2. `TMH:DisableModule(name)` called
3. Module's `Disable()` method executed:
   - Remove module header: `TMH:RemoveProgressBar("header_modulename")`
   - Reset `headerCreated` flag to `false`
   - Remove all module bars
   - Cancel timers
   (the module's event callbacks are removed by `TMH:DisableModule()`)

**Critical:** Always reset `headerCreated = false` in `Disable()` so header can be recreated on re-enable.

## Common Patterns

### Creating a Module Bar
```lua
local barId = "modulename_identifier"
if not self.bars[barId] then
    -- Create header first (only once)
    if not self.headerCreated then
        TMH:CreateModuleHeader("modulename", "Display Name")
        self.headerCreated = true
    end
    
    -- Create bar
    local bar = TMH:CreateProgressBar(barId, "Label Text", colorTable)
    self.bars[barId] = bar
end

-- Update bar
local bar = self.bars[barId]
bar:UpdateProgress(current, max, leftText, rightText)
```

### Config Settings Access
```lua
-- Get module-wide setting
local isEnabled = TMH.db.modules.modulename.enabled

-- Get item-specific setting (with fallback to data default)
local configValue = TMH.db.modules.modulename.tracked[itemId]
local isEnabled
if configValue == nil then isEnabled = item.enabled ~= false else isEnabled = configValue end
```

### Dynamic Config Options
```lua
-- Loop through data to create checkboxes
for _, item in ipairs(TMH.Data.Items) do
    local setting = Settings.RegisterProxySetting(
        category,
        "TamukosMidnightHelper.modules.modulename." .. item.id,
        Settings.VarType.Boolean,
        item.name,
        item.enabled,
        -- Return the effective state (nil = default), or unset items show as unticked
        function() return TMH.db.modules.modulename[tostring(item.id)] ~= false end,
        function(value)
            TMH.db.modules.modulename[tostring(item.id)] = value
            if TMH.activeModules.modulename then 
                TMH.activeModules.modulename:Update() 
            end
        end
    )
    Settings.CreateCheckbox(category, setting, "Track " .. item.name)
end
```

## File Structure

```
TamukosMidnightHelper/
├── main.lua              # Core addon, module system, bar management
├── config_ui.lua         # Config framework, registration APIs
├── defaults.lua          # Default settings structure
├── theme.lua            # Color definitions
├── data.lua             # Game data (zones, items, quests, etc.)
├── TamukosMidnightHelper.toc # TOC file
├── embeds.xml           # Library dependencies
├── modules/
│   ├── TimerModule.lua           # Scheduled world events (C_EventScheduler)
│   ├── BountifulDelvesModule.lua # Delve tracking
│   ├── FactionModule.lua         # Reputation tracking
│   ├── GreatVaultModule.lua     # Weekly vault progress
│   ├── CurrencyModule.lua       # Currency/items tracking
│   ├── WeeklyQuestsModule.lua   # Weekly activities
│   ├── ProfessionsModule.lua    # Profession knowledge
│   ├── MythicPlusModule.lua     # Keystone tracking
│   ├── RaresModule.lua          # Rare spawn tracking
│   ├── CharacterStatsModule.lua # Stats display
│   └── StatCalculations.lua     # Stat helpers for CharacterStatsModule
└── libs/                # Embedded libraries
```

## Design Principles Summary

1. **Modularity:** Each module is self-contained with its own logic, config, and data
2. **Self-registration:** Modules register themselves rather than being hardcoded
3. **Consistency:** Use consistent naming conventions across module registration, headers, and bars
4. **Separation of concerns:** Config in modules, data in data.lua, colors in theme.lua
5. **Lifecycle management:** Always clean up properly on disable (headers, bars, flags)
6. **Bar reuse:** Update existing bars rather than recreating
7. **Dynamic UI generation:** Config UI built from registered modules, not hardcoded
8. **Centralized systems:** Bar management, sorting, colors all centralized
9. **Fail-safe defaults:** Settings default to sensible values, nil defers to module defaults
10. **Maintainability:** New modules require zero changes to core files

## Adding a New Module - Checklist

1. Create `modules/NewModule.lua` with standard structure:
   - `Initialize()`, `Enable()`, `Disable()`, `Update()` methods
   - Bar tracking table: `self.bars = {}`
   - Header flag: `self.headerCreated = false`

2. Register module at end of file:
   ```lua
   TMH:RegisterModule("moduleName", NewModule)
   ```

3. Add `RegisterConfig()` function with checkbox and settings

4. Add module to `moduleOrder` tables in `main.lua` and `config_ui.lua`

5. Add any data to `data.lua` (optional)

6. Add module colors to `theme.lua` (optional)

7. Add default settings to `defaults.lua`

8. Test enable/disable, verify header appears/disappears

9. Add module to TOC file if not using embeds

## Common Pitfalls

- **Naming mismatch:** Module registration name must match everywhere (config, headers, moduleOrder)
- **Forgot header cleanup:** Must reset `headerCreated = false` in `Disable()`
- **Missing bar prefix mapping:** Add to `moduleMapping` if bar prefix differs from module name
- **Config timing:** Config registration must wait for `ADDON_LOADED` event
- **Bar ID conflicts:** Ensure bar IDs are unique across the addon
- **Settings access:** Always check if module is enabled before updating bars
- **Secret values (Midnight):** some APIs return secret values in restricted situations (e.g. stats in combat in instances). Check the matching `C_Secrets.Should...BeSecret()` predicate before comparing or formatting such values

## Version History

- **v1.0:** Initial modular architecture with 10 modules
- **v1.1:** Refactored to self-registration pattern (Nov 2025)
- **v2.0:** Midnight fork: Season 2 data, event timers from `C_EventScheduler`, delves read from the game, module-owned event callbacks, bug fixes (Oct 2026)
