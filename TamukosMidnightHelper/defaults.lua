local addonName, TMH = ...

--[[
===============================================================================
DEFAULT SETTINGS
===============================================================================
Default configuration values for SavedVariables.
These are merged with saved settings on addon load using DeepMerge.

Structure:
- modules: Per-module enable/disable and configuration
- ui: Frame positions and visibility

Author: Tamuko
Version: 1.0
===============================================================================
--]]

TMH.Defaults = {
    debug = false,  -- Enable/disable addon messages
    modules = {
        activities = {
            enabled = true,
            beledarShadow = true,
            theaterTroupe = true,
            -- Per-event manual offsets (minutes) and alert toggles
            timerOffset = {
                beledarShadow = 0,
                theaterTroupe = 0,
            },
            eventAlerts = {
                beledarShadow = false,
                theaterTroupe = false,
            }
        },
        delves = {
            enabled = true,
            autoWaypoints = false
        },
        factions = {
            enabled = true,
            showPercent = false,
            sortByType = false
            -- Individual faction tracking uses data.lua defaults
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
            hideWeekends = false
            -- Individual weekly quests use data.lua defaults
        },
        professions = {
            enabled = false,
            hideComplete = false,
            hideMax = false,
            ignoredProfessions = {},
            chest = true,
            craftOrder = true,
            dmfQuest = true,
            drops = true,
            profQuest = true,
            treatise = true
        },
        mythicplus = {
            enabled = false,
            ownKey = true,
            party = true,
            raid = false,
            guild = false
        },
        rares = {
            enabled = false,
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
            showInKhazAlgar = false,
            showInInstances = false,
            showWhenResting = false,
            showOutsideTrackedZones = false
        }
    }
}
