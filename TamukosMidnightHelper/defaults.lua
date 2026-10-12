local addonName, TMH = ...

--[[
===============================================================================
DEFAULT SETTINGS
===============================================================================
Default configuration values for SavedVariables.
These are merged with saved settings on addon load using DeepMerge.

Module keys must match the names modules register with (TMH:RegisterModule).

Structure:
- modules: Per-module enable/disable and configuration
- ui: Frame positions and visibility

Author: Tamuko
Version: 2.0
===============================================================================
--]]

TMH.Defaults = {
    debug = false,  -- Enable/disable addon messages
    modules = {
        activities = {
            enabled = true,
            hideCompleted = false,  -- Hide events whose rewards were already claimed
            showOther = true,       -- Show scheduled events that aren't listed in data.lua
            -- Per-event toggles use the TMH.Data.Timers keys (nil = shown)
            eventAlerts = {}        -- [timerKey] = true plays a sound shortly before the start
        },
        delves = {
            enabled = true,
            currentZoneOnly = false,
            showCoordinates = true,
            autoWaypoints = false
        },
        factions = {
            enabled = true,
            showPercent = false,
            sortByType = false
            -- Individual faction tracking: [factionID string] = false hides it
        },
        vault = {
            enabled = true,
            raid = true,
            mythicPlus = true,
            delves = true
        },
        currency = {
            enabled = true,
            showCap = true,
            hideMissing = false,
            crests = {
                enabled = true
            },
            pvp = {
                enabled = false
            },
            tracked = {}  -- Individual currency tracking uses data.lua defaults (item.enabled)
        },
        weekly = {
            enabled = true,
            hideComplete = false,
            hideWeekends = false,
            quests = {}  -- [questKey] = false hides that activity (nil = shown)
        },
        professions = {
            enabled = false,
            hideComplete = false,
            ignoredProfessions = {},
            -- Activity groups (see TMH.Data.Professions)
            treatise = true,
            weekly = true,
            drops = true,
            dmf = false
        },
        mythicPlus = {
            enabled = false,
            ownKey = true,
            party = true,
            raid = false,
            guild = false
        },
        rares = {
            enabled = false,
            weekly = true,          -- Use the weekly reputation quest as "done" when a rare has one
            hideCompleted = false,
            currentZoneOnly = false,
            showZoneHeaders = true,
            showCoordinates = true
        },
        characterstats = {
            enabled = false,
            showPrimary = true,      -- Show primary stats category
            showSecondary = true,    -- Show secondary stats category
            showDurability = true,   -- Show equipment category
            -- Individual stat toggles (nil = use stat.enabled default from module)
            versatility = nil,
            crit = nil,
            haste = nil,
            mastery = nil,
            speed = nil,
            leech = nil,
            avoidance = nil,
            durability = nil
        }
    },
    ui = {
        mainFrame = {
            point = "CENTER",
            x = 0,
            y = 0,
            shown = true
        },
        macroButton = {
            enabled = true,
            point = "TOPRIGHT",
            x = -150,
            y = -10
        },
        autoVisibility = {
            enabled = false,
            showInTrackedZones = false,
            showInInstances = false,
            showWhenResting = false,
            showOutsideTrackedZones = false
        }
    }
}
