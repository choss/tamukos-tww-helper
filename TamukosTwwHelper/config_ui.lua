local addonName, THH = ...

--[[
===============================================================================
CONFIGURATION UI
===============================================================================
Integrates with WoW's standard Settings panel (Game Menu → Options → AddOns)
Uses the modern Settings API with subcategories for each module

Provides:
- Module enable/disable toggles
- Per-module subcategories with detailed settings
- Individual item/event tracking configuration
- Visual settings and display options
===============================================================================
--]]

THH.ConfigUI = {}
THH.ConfigUI.subcategories = {}

local function CreateActivitiesSubcategory(mainCategory)
    local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Event Timers")
    THH.ConfigUI.subcategories.activities = category
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Events"))
    
    -- Beledar's Shadow
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.activities.beledarShadow",
            Settings.VarType.Boolean, "Beledar's Shadow", true,
            function() return THH.db.modules.activities.beledarShadow end,
            function(value)
                THH.db.modules.activities.beledarShadow = value
                if THH.activeModules.activities then THH.activeModules.activities:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Beledar's Shadow event timer")
    end
    
    -- Theater Troupe
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.activities.theaterTroupe",
            Settings.VarType.Boolean, "Theater Troupe", true,
            function() return THH.db.modules.activities.theaterTroupe end,
            function(value)
                THH.db.modules.activities.theaterTroupe = value
                if THH.activeModules.activities then THH.activeModules.activities:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Theater Troupe event timer")
    end
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
    
    -- Hide completed
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.activities.hideCompleted",
            Settings.VarType.Boolean, "Hide Completed Events", false,
            function() return THH.db.modules.activities.hideCompleted end,
            function(value)
                THH.db.modules.activities.hideCompleted = value
                if THH.activeModules.activities then THH.activeModules.activities:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Hide events after completion")
    end
end

local function CreateDelvesSubcategory(mainCategory)
    local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Bountiful Delves")
    THH.ConfigUI.subcategories.delves = category
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
    
    -- Show coordinates
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.delves.showCoordinates",
            Settings.VarType.Boolean, "Show Coordinates", true,
            function() return THH.db.modules.delves.showCoordinates end,
            function(value)
                THH.db.modules.delves.showCoordinates = value
                if THH.activeModules.delves then THH.activeModules.delves:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Display coordinates on delve bars")
    end
    
    -- Current zone only
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.delves.currentZoneOnly",
            Settings.VarType.Boolean, "Current Zone Only", false,
            function() return THH.db.modules.delves.currentZoneOnly end,
            function(value)
                THH.db.modules.delves.currentZoneOnly = value
                if THH.activeModules.delves then THH.activeModules.delves:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Only show delves in your current zone")
    end
    
    -- Auto waypoints
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.delves.autoWaypoints",
            Settings.VarType.Boolean, "Auto Waypoints", false,
            function() return THH.db.modules.delves.autoWaypoints end,
            function(value)
                THH.db.modules.delves.autoWaypoints = value
                if THH.activeModules.delves then THH.activeModules.delves:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Automatically set waypoint to bountiful delves")
    end
end

local function CreateFactionsSubcategory(mainCategory)
    local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Faction Progress")
    THH.ConfigUI.subcategories.factions = category
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
    
    -- Show percent
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.factions.showPercent",
            Settings.VarType.Boolean, "Show as Percentage", true,
            function() return THH.db.modules.factions.showPercent end,
            function(value)
                THH.db.modules.factions.showPercent = value
                if THH.activeModules.factions then THH.activeModules.factions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Display progress as percentage instead of current/max")
    end
    
    -- Sort by type
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.factions.sortByType",
            Settings.VarType.Boolean, "Group by Type", true,
            function() return THH.db.modules.factions.sortByType end,
            function(value)
                THH.db.modules.factions.sortByType = value
                if THH.activeModules.factions then THH.activeModules.factions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Group major and minor factions separately")
    end
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Factions"))
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Major Factions (Renown)"))
    
    -- Council of Dornogal
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.factions.2590",
            Settings.VarType.Boolean, "Council of Dornogal", true,
            function() return THH.db.modules.factions["2590"] end,
            function(value)
                THH.db.modules.factions["2590"] = value
                if THH.activeModules.factions then THH.activeModules.factions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Council of Dornogal reputation")
    end
    
    -- Hallowfall Arathi
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.factions.2570",
            Settings.VarType.Boolean, "Hallowfall Arathi", true,
            function() return THH.db.modules.factions["2570"] end,
            function(value)
                THH.db.modules.factions["2570"] = value
                if THH.activeModules.factions then THH.activeModules.factions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Hallowfall Arathi reputation")
    end
    
    -- Assembly of the Deeps
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.factions.2594",
            Settings.VarType.Boolean, "Assembly of the Deeps", true,
            function() return THH.db.modules.factions["2594"] end,
            function(value)
                THH.db.modules.factions["2594"] = value
                if THH.activeModules.factions then THH.activeModules.factions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Assembly of the Deeps reputation")
    end
    
    -- Severed Threads
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.factions.2600",
            Settings.VarType.Boolean, "Severed Threads", true,
            function() return THH.db.modules.factions["2600"] end,
            function(value)
                THH.db.modules.factions["2600"] = value
                if THH.activeModules.factions then THH.activeModules.factions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Severed Threads reputation")
    end
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Minor Factions (Friendship)"))
    
    -- Brann Bronzebeard
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.factions.2640",
            Settings.VarType.Boolean, "Brann Bronzebeard", true,
            function() return THH.db.modules.factions["2640"] end,
            function(value)
                THH.db.modules.factions["2640"] = value
                if THH.activeModules.factions then THH.activeModules.factions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Brann Bronzebeard friendship")
    end
    
    -- The Weaver
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.factions.2601",
            Settings.VarType.Boolean, "The Weaver", true,
            function() return THH.db.modules.factions["2601"] end,
            function(value)
                THH.db.modules.factions["2601"] = value
                if THH.activeModules.factions then THH.activeModules.factions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track The Weaver friendship")
    end
    
    -- The General
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.factions.2605",
            Settings.VarType.Boolean, "The General", true,
            function() return THH.db.modules.factions["2605"] end,
            function(value)
                THH.db.modules.factions["2605"] = value
                if THH.activeModules.factions then THH.activeModules.factions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track The General friendship")
    end
    
    -- The Vizier
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.factions.2607",
            Settings.VarType.Boolean, "The Vizier", true,
            function() return THH.db.modules.factions["2607"] end,
            function(value)
                THH.db.modules.factions["2607"] = value
                if THH.activeModules.factions then THH.activeModules.factions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track The Vizier friendship")
    end
end

local function CreateVaultSubcategory(mainCategory)
    local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Great Vault")
    THH.ConfigUI.subcategories.vault = category
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Activities"))
    
    -- Mythic+
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.vault.mythicPlus",
            Settings.VarType.Boolean, "Mythic+ Dungeons", true,
            function() return THH.db.modules.vault.mythicPlus end,
            function(value)
                THH.db.modules.vault.mythicPlus = value
                if THH.activeModules.vault then THH.activeModules.vault:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Mythic+ dungeon progress for vault")
    end
    
    -- Delves
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.vault.delves",
            Settings.VarType.Boolean, "Delves", true,
            function() return THH.db.modules.vault.delves end,
            function(value)
                THH.db.modules.vault.delves = value
                if THH.activeModules.vault then THH.activeModules.vault:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track delve progress for vault")
    end
    
    -- Raid
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.vault.raid",
            Settings.VarType.Boolean, "Raids", true,
            function() return THH.db.modules.vault.raid end,
            function(value)
                THH.db.modules.vault.raid = value
                if THH.activeModules.vault then THH.activeModules.vault:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track raid boss kills for vault")
    end
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
    
    -- Show icons
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.vault.showIcons",
            Settings.VarType.Boolean, "Show Icons", false,
            function() return THH.db.modules.vault.showIcons end,
            function(value)
                THH.db.modules.vault.showIcons = value
                if THH.activeModules.vault then THH.activeModules.vault:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Display activity type icons on vault bars")
    end
end

local function CreateCurrencySubcategory(mainCategory)
    local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Currency Tracking")
    THH.ConfigUI.subcategories.currency = category
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
    
    -- Hide missing
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.currency.hideMissing",
            Settings.VarType.Boolean, "Hide Zero-Count Items", true,
            function() return THH.db.modules.currency.hideMissing end,
            function(value)
                THH.db.modules.currency.hideMissing = value
                if THH.activeModules.currency then THH.activeModules.currency:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Hide currencies and items you don't have")
    end
    
    -- Show cap
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.currency.showCap",
            Settings.VarType.Boolean, "Show Cap Percentage", true,
            function() return THH.db.modules.currency.showCap end,
            function(value)
                THH.db.modules.currency.showCap = value
                if THH.activeModules.currency then THH.activeModules.currency:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Display percentage when near currency cap")
    end
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Categories"))
    
    -- Crests
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.currency.crests.enabled",
            Settings.VarType.Boolean, "Upgrade Crests", true,
            function() return THH.db.modules.currency.crests.enabled end,
            function(value)
                THH.db.modules.currency.crests.enabled = value
                if THH.activeModules.currency then THH.activeModules.currency:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Weathered/Carved/Runed/Gilded Crests")
    end
    
    -- PvP
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.currency.pvp.enabled",
            Settings.VarType.Boolean, "PvP Currencies", true,
            function() return THH.db.modules.currency.pvp.enabled end,
            function(value)
                THH.db.modules.currency.pvp.enabled = value
                if THH.activeModules.currency then THH.activeModules.currency:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Honor and Conquest points")
    end
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Individual Currencies"))
    
    -- Valorstones
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.currency.tracked.3008",
            Settings.VarType.Boolean, "Valorstones", true,
            function() return THH.db.modules.currency.tracked["3008"] end,
            function(value)
                THH.db.modules.currency.tracked["3008"] = value
                if THH.activeModules.currency then THH.activeModules.currency:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Valorstones")
    end
    
    -- Restored Coffer Key
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.currency.tracked.3028",
            Settings.VarType.Boolean, "Restored Coffer Key", true,
            function() return THH.db.modules.currency.tracked["3028"] end,
            function(value)
                THH.db.modules.currency.tracked["3028"] = value
                if THH.activeModules.currency then THH.activeModules.currency:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Restored Coffer Keys")
    end
    
    -- Resonance Crystals
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.currency.tracked.2815",
            Settings.VarType.Boolean, "Resonance Crystals", false,
            function() return THH.db.modules.currency.tracked["2815"] end,
            function(value)
                THH.db.modules.currency.tracked["2815"] = value
                if THH.activeModules.currency then THH.activeModules.currency:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Resonance Crystals")
    end
    
    -- Kej
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.currency.tracked.3056",
            Settings.VarType.Boolean, "Kej", false,
            function() return THH.db.modules.currency.tracked["3056"] end,
            function(value)
                THH.db.modules.currency.tracked["3056"] = value
                if THH.activeModules.currency then THH.activeModules.currency:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Kej")
    end
end

local function CreateWeeklySubcategory(mainCategory)
    local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Weekly Activities")
    THH.ConfigUI.subcategories.weekly = category
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
    
    -- Hide completed
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.weekly.hideComplete",
            Settings.VarType.Boolean, "Hide Completed", true,
            function() return THH.db.modules.weekly.hideComplete end,
            function(value)
                THH.db.modules.weekly.hideComplete = value
                if THH.activeModules.weekly then THH.activeModules.weekly:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Hide weekly activities after completion")
    end
    
    -- Hide weekends
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.weekly.hideWeekends",
            Settings.VarType.Boolean, "Hide Weekend Events", true,
            function() return THH.db.modules.weekly.hideWeekends end,
            function(value)
                THH.db.modules.weekly.hideWeekends = value
                if THH.activeModules.weekly then THH.activeModules.weekly:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Hide weekend events during weekdays (Mon-Fri)")
    end
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Activities"))
    
    -- World Soul
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.weekly.worldSoul",
            Settings.VarType.Boolean, "World Soul Weekly", true,
            function() return THH.db.modules.weekly.worldSoul end,
            function(value)
                THH.db.modules.weekly.worldSoul = value
                if THH.activeModules.weekly then THH.activeModules.weekly:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track World Soul memory weekly quest")
    end
    
    -- Spread the Light
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.weekly.spreadLight",
            Settings.VarType.Boolean, "Spread the Light", true,
            function() return THH.db.modules.weekly.spreadLight end,
            function(value)
                THH.db.modules.weekly.spreadLight = value
                if THH.activeModules.weekly then THH.activeModules.weekly:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Spread the Light weekly quest")
    end
    
    -- Rollin' Down in the Deeps
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.weekly.rollinDeep",
            Settings.VarType.Boolean, "Rollin' Down in the Deeps", true,
            function() return THH.db.modules.weekly.rollinDeep end,
            function(value)
                THH.db.modules.weekly.rollinDeep = value
                if THH.activeModules.weekly then THH.activeModules.weekly:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Rollin' Down in the Deeps weekly quest")
    end
    
    -- Theater Troupe
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.weekly.theaterTroupe",
            Settings.VarType.Boolean, "Theater Troupe", true,
            function() return THH.db.modules.weekly.theaterTroupe end,
            function(value)
                THH.db.modules.weekly.theaterTroupe = value
                if THH.activeModules.weekly then THH.activeModules.weekly:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Theater Troupe weekly quest")
    end
end

local function CreateProfessionsSubcategory(mainCategory)
    local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Professions")
    THH.ConfigUI.subcategories.professions = category
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
    
    -- Hide completed
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.professions.hideCompleted",
            Settings.VarType.Boolean, "Hide Completed", true,
            function() return THH.db.modules.professions.hideCompleted end,
            function(value)
                THH.db.modules.professions.hideCompleted = value
                if THH.activeModules.professions then THH.activeModules.professions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Hide completed profession activities")
    end
    
    -- Hide maxed
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.professions.hideMax",
            Settings.VarType.Boolean, "Hide Maxed Professions", false,
            function() return THH.db.modules.professions.hideMax end,
            function(value)
                THH.db.modules.professions.hideMax = value
                if THH.activeModules.professions then THH.activeModules.professions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Hide professions with maxed specializations")
    end
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Activities"))
    
    -- Treatises
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.professions.treatise",
            Settings.VarType.Boolean, "Treatises", true,
            function() return THH.db.modules.professions.treatise end,
            function(value)
                THH.db.modules.professions.treatise = value
                if THH.activeModules.professions then THH.activeModules.professions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track weekly craftable treatises")
    end
    
    -- Gathering drops
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.professions.drops",
            Settings.VarType.Boolean, "Gathering Drops", true,
            function() return THH.db.modules.professions.drops end,
            function(value)
                THH.db.modules.professions.drops = value
                if THH.activeModules.professions then THH.activeModules.professions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track gathering profession drops (Enchanting, Herbalism, Mining, Skinning)")
    end
    
    -- Profession quests
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.professions.profQuest",
            Settings.VarType.Boolean, "Profession Trainer Quests", true,
            function() return THH.db.modules.professions.profQuest end,
            function(value)
                THH.db.modules.professions.profQuest = value
                if THH.activeModules.professions then THH.activeModules.professions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track profession trainer quests")
    end
    
    -- Treasure chests
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.professions.chest",
            Settings.VarType.Boolean, "Treasure Chests", true,
            function() return THH.db.modules.professions.chest end,
            function(value)
                THH.db.modules.professions.chest = value
                if THH.activeModules.professions then THH.activeModules.professions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track treasure chest discoveries")
    end
    
    -- Craft orders
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.professions.craftOrder",
            Settings.VarType.Boolean, "Artisan's Consortium Weekly", true,
            function() return THH.db.modules.professions.craftOrder end,
            function(value)
                THH.db.modules.professions.craftOrder = value
                if THH.activeModules.professions then THH.activeModules.professions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track Artisan's Consortium weekly quest")
    end
end

local function CreateMythicPlusSubcategory(mainCategory)
    local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Mythic+ Keystones")
    THH.ConfigUI.subcategories.mythicPlus = category
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Keystones"))
    
    -- Own key
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.mythicPlus.ownKey",
            Settings.VarType.Boolean, "Your Keystone", true,
            function() return THH.db.modules.mythicPlus.ownKey end,
            function(value)
                THH.db.modules.mythicPlus.ownKey = value
                if THH.activeModules.mythicPlus then THH.activeModules.mythicPlus:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Show your own keystone")
    end
    
    -- Party
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.mythicPlus.party",
            Settings.VarType.Boolean, "Party Keystones", true,
            function() return THH.db.modules.mythicPlus.party end,
            function(value)
                THH.db.modules.mythicPlus.party = value
                if THH.activeModules.mythicPlus then THH.activeModules.mythicPlus:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Show party member keystones")
    end
    
    -- Raid
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.mythicPlus.raid",
            Settings.VarType.Boolean, "Raid Keystones", false,
            function() return THH.db.modules.mythicPlus.raid end,
            function(value)
                THH.db.modules.mythicPlus.raid = value
                if THH.activeModules.mythicPlus then THH.activeModules.mythicPlus:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Show raid member keystones")
    end
    
    -- Guild
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.mythicPlus.guild",
            Settings.VarType.Boolean, "Guild Keystones", false,
            function() return THH.db.modules.mythicPlus.guild end,
            function(value)
                THH.db.modules.mythicPlus.guild = value
                if THH.activeModules.mythicPlus then THH.activeModules.mythicPlus:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Show guild member keystones")
    end
end

local function CreateRaresSubcategory(mainCategory)
    local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Rare Spawns")
    THH.ConfigUI.subcategories.rares = category
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
    
    -- Hide completed
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.rares.hideCompleted",
            Settings.VarType.Boolean, "Hide Completed", true,
            function() return THH.db.modules.rares.hideCompleted end,
            function(value)
                THH.db.modules.rares.hideCompleted = value
                if THH.activeModules.rares then THH.activeModules.rares:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Hide completed rare spawns")
    end
    
    -- Show zone headers
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.rares.showZoneHeaders",
            Settings.VarType.Boolean, "Show Zone Headers", true,
            function() return THH.db.modules.rares.showZoneHeaders end,
            function(value)
                THH.db.modules.rares.showZoneHeaders = value
                if THH.activeModules.rares then THH.activeModules.rares:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Show zone category headers")
    end
    
    -- Current zone only
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.rares.currentZoneOnly",
            Settings.VarType.Boolean, "Current Zone Only", false,
            function() return THH.db.modules.rares.currentZoneOnly end,
            function(value)
                THH.db.modules.rares.currentZoneOnly = value
                if THH.activeModules.rares then THH.activeModules.rares:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Only show rares in your current zone")
    end
    
    -- Show coordinates
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosHelperSV.modules.rares.showCoordinates",
            Settings.VarType.Boolean, "Show Coordinates", true,
            function() return THH.db.modules.rares.showCoordinates end,
            function(value)
                THH.db.modules.rares.showCoordinates = value
                if THH.activeModules.rares then THH.activeModules.rares:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Display coordinates on rare bars for waypoints")
    end
end

local function CreateSettingsPanel()
    -- Create the main category
    local category, layout = Settings.RegisterVerticalLayoutCategory("Tamuko's TWW Helper")
    
    -- Store for later access
    THH.ConfigUI.category = category
    THH.ConfigUI.layout = layout
    
    -- Module Enable/Disable Section
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Modules"))
    
    -- Activities/Timers Module
    do
        local variable = "TamukosHelperSV.modules.activities.enabled"
        local name = "Event Timers"
        local tooltip = "Track Beledar's Shadow and Theater Troupe timers"
        local defaultValue = true
        
        local setting = Settings.RegisterProxySetting(category, variable, 
            Settings.VarType.Boolean, name, defaultValue, 
            function() return THH.db.modules.activities.enabled end,
            function(value)
                THH.db.modules.activities.enabled = value
                if value then
                    THH:EnableModule("activities")
                else
                    THH:DisableModule("activities")
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Bountiful Delves Module
    do
        local variable = "TamukosHelperSV.modules.delves.enabled"
        local name = "Bountiful Delves"
        local tooltip = "Track bountiful delves across all zones"
        local defaultValue = true
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.delves.enabled end,
            function(value)
                THH.db.modules.delves.enabled = value
                if value then
                    THH:EnableModule("delves")
                else
                    THH:DisableModule("delves")
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Factions Module
    do
        local variable = "TamukosHelperSV.modules.factions.enabled"
        local name = "Faction Progress"
        local tooltip = "Track reputation with TWW factions"
        local defaultValue = true
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.factions.enabled end,
            function(value)
                THH.db.modules.factions.enabled = value
                if value then
                    THH:EnableModule("factions")
                else
                    THH:DisableModule("factions")
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Great Vault Module
    do
        local variable = "TamukosHelperSV.modules.vault.enabled"
        local name = "Great Vault"
        local tooltip = "Track weekly vault progress"
        local defaultValue = true
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.vault.enabled end,
            function(value)
                THH.db.modules.vault.enabled = value
                if value then
                    THH:EnableModule("vault")
                else
                    THH:DisableModule("vault")
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Currency Module
    do
        local variable = "TamukosHelperSV.modules.currency.enabled"
        local name = "Currency Tracking"
        local tooltip = "Track currencies and items (crests, valorstones, etc.)"
        local defaultValue = true
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.currency.enabled end,
            function(value)
                THH.db.modules.currency.enabled = value
                if value then
                    THH:EnableModule("currency")
                else
                    THH:DisableModule("currency")
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Weekly Quests Module
    do
        local variable = "TamukosHelperSV.modules.weekly.enabled"
        local name = "Weekly Activities"
        local tooltip = "Track weekly quests and activities"
        local defaultValue = true
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.weekly.enabled end,
            function(value)
                THH.db.modules.weekly.enabled = value
                if value then
                    THH:EnableModule("weekly")
                else
                    THH:DisableModule("weekly")
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Professions Module
    do
        local variable = "TamukosHelperSV.modules.professions.enabled"
        local name = "Professions"
        local tooltip = "Track profession knowledge and weekly activities"
        local defaultValue = true
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.professions.enabled end,
            function(value)
                THH.db.modules.professions.enabled = value
                if value then
                    THH:EnableModule("professions")
                else
                    THH:DisableModule("professions")
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Mythic+ Module
    do
        local variable = "TamukosHelperSV.modules.mythicPlus.enabled"
        local name = "Mythic+ Keystones"
        local tooltip = "Track keystones for you, party, and guild"
        local defaultValue = true
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.mythicPlus.enabled end,
            function(value)
                THH.db.modules.mythicPlus.enabled = value
                if value then
                    THH:EnableModule("mythicPlus")
                else
                    THH:DisableModule("mythicPlus")
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Rares Module
    do
        local variable = "TamukosHelperSV.modules.rares.enabled"
        local name = "Rare Spawns"
        local tooltip = "Track rare spawn completion across TWW zones"
        local defaultValue = true
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.rares.enabled end,
            function(value)
                THH.db.modules.rares.enabled = value
                if value then
                    THH:EnableModule("rares")
                else
                    THH:DisableModule("rares")
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Register the main category
    Settings.RegisterAddOnCategory(category)
    
    -- Create subcategories for each module
    CreateActivitiesSubcategory(category)
    CreateDelvesSubcategory(category)
    CreateFactionsSubcategory(category)
    CreateVaultSubcategory(category)
    CreateCurrencySubcategory(category)
    CreateWeeklySubcategory(category)
    CreateProfessionsSubcategory(category)
    CreateMythicPlusSubcategory(category)
    CreateRaresSubcategory(category)
    
    THH:Print("Configuration UI registered with per-module settings. Access via /twwh config")
end

-- Initialize the config UI when the addon loads
function THH.ConfigUI:Initialize()
    -- Wait for settings to be ready
    if Settings and Settings.RegisterVerticalLayoutCategory then
        CreateSettingsPanel()
    else
        -- Fallback: wait for ADDON_LOADED event
        local frame = CreateFrame("Frame")
        frame:RegisterEvent("ADDON_LOADED")
        frame:SetScript("OnEvent", function(self, event, loadedAddon)
            if loadedAddon == addonName then
                CreateSettingsPanel()
                self:UnregisterAllEvents()
            end
        end)
    end
end

-- Method to open settings panel
function THH.ConfigUI:OpenSettings()
    if self.category then
        Settings.OpenToCategory(self.category:GetID())
    else
        THH:Print("Settings panel not yet initialized!")
    end
end

-- Slash command to open settings
SLASH_TWWHCONFIG1 = "/twwhconfig"
SLASH_TWWHCONFIG2 = "/twwh config"
SlashCmdList["TWWHCONFIG"] = function()
    if THH.ConfigUI and THH.ConfigUI.OpenSettings then
        THH.ConfigUI:OpenSettings()
    end
end
