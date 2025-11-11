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
    
    -- Generate event timers dynamically from data.lua
    for timerKey, timerData in pairs(THH.Data.Timers) do
        local timerName = timerData.name.enUS or timerData.name
        local setting = Settings.RegisterProxySetting(category, 
            "TamukosTwwHelper.modules.activities." .. timerKey,
            Settings.VarType.Boolean, timerName, true,
            function() return THH.db.modules.activities[timerKey] end,
            function(value)
                THH.db.modules.activities[timerKey] = value
                if THH.activeModules.activities then THH.activeModules.activities:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track " .. timerName .. " event timer")
    end
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
    
    -- Hide completed
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.activities.hideCompleted",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.delves.showCoordinates",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.delves.currentZoneOnly",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.delves.autoWaypoints",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.factions.showPercent",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.factions.sortByType",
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
    
    -- Generate major factions dynamically from data.lua
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Major Factions (Renown)"))
    for _, faction in ipairs(THH.Data.Factions.major) do
        local factionId = tostring(faction.id)
        local setting = Settings.RegisterProxySetting(category, 
            "TamukosTwwHelper.modules.factions." .. factionId,
            Settings.VarType.Boolean, faction.name, true,
            function() return THH.db.modules.factions[factionId] end,
            function(value)
                THH.db.modules.factions[factionId] = value
                if THH.activeModules.factions then THH.activeModules.factions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track " .. faction.name .. " reputation")
    end
    
    -- Generate minor factions dynamically from data.lua
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Minor Factions (Friendship)"))
    for _, faction in ipairs(THH.Data.Factions.minor) do
        local factionId = tostring(faction.id)
        local setting = Settings.RegisterProxySetting(category, 
            "TamukosTwwHelper.modules.factions." .. factionId,
            Settings.VarType.Boolean, faction.name, true,
            function() return THH.db.modules.factions[factionId] end,
            function(value)
                THH.db.modules.factions[factionId] = value
                if THH.activeModules.factions then THH.activeModules.factions:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track " .. faction.name .. " friendship")
    end
end

local function CreateVaultSubcategory(mainCategory)
    local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Great Vault")
    THH.ConfigUI.subcategories.vault = category
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Activities"))
    
    -- Mythic+
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.vault.mythicPlus",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.vault.delves",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.vault.raid",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.vault.showIcons",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.currency.hideMissing",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.currency.showCap",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.currency.crests.enabled",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.currency.pvp.enabled",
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
    
    -- Group currencies by category
    local categories = {}
    for _, currency in ipairs(THH.Data.Currency.individual) do
        local cat = currency.category or "Other"
        if not categories[cat] then
            categories[cat] = {}
        end
        table.insert(categories[cat], currency)
    end
    
    -- Display Essential currencies first
    if categories["Essential"] then
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Essential"))
        for _, currency in ipairs(categories["Essential"]) do
            local setting = Settings.RegisterProxySetting(category, 
                "TamukosTwwHelper.modules.currency.tracked." .. currency.id,
                Settings.VarType.Boolean, currency.name, currency.enabled,
                function() return THH.db.modules.currency.tracked[tostring(currency.id)] end,
                function(value)
                    THH.db.modules.currency.tracked[tostring(currency.id)] = value
                    if THH.activeModules.currency then THH.activeModules.currency:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track " .. currency.name)
        end
    end
    
    -- Display Optional currencies
    if categories["Optional"] then
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Optional"))
        for _, currency in ipairs(categories["Optional"]) do
            local setting = Settings.RegisterProxySetting(category, 
                "TamukosTwwHelper.modules.currency.tracked." .. currency.id,
                Settings.VarType.Boolean, currency.name, currency.enabled,
                function() return THH.db.modules.currency.tracked[tostring(currency.id)] end,
                function(value)
                    THH.db.modules.currency.tracked[tostring(currency.id)] = value
                    if THH.activeModules.currency then THH.activeModules.currency:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track " .. currency.name)
        end
    end
end

local function CreateWeeklySubcategory(mainCategory)
    local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Weekly Activities")
    THH.ConfigUI.subcategories.weekly = category
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
    
    -- Hide completed
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.weekly.hideComplete",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.weekly.hideWeekends",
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
    
    -- Generate weekly quests dynamically from data.lua
    for questKey, questData in pairs(THH.Data.WeeklyQuests) do
        local setting = Settings.RegisterProxySetting(category, 
            "TamukosTwwHelper.modules.weekly." .. questKey,
            Settings.VarType.Boolean, questData.name, true,
            function() return THH.db.modules.weekly[questKey] end,
            function(value)
                THH.db.modules.weekly[questKey] = value
                if THH.activeModules.weekly then THH.activeModules.weekly:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Track " .. questData.name)
    end
end

local function CreateProfessionsSubcategory(mainCategory)
    local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Professions")
    THH.ConfigUI.subcategories.professions = category
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
    
    -- Hide completed
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.professions.hideCompleted",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.professions.hideMax",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.professions.treatise",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.professions.drops",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.professions.profQuest",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.professions.chest",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.professions.craftOrder",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.mythicPlus.ownKey",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.mythicPlus.party",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.mythicPlus.raid",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.mythicPlus.guild",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.rares.hideCompleted",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.rares.showZoneHeaders",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.rares.currentZoneOnly",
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
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.rares.showCoordinates",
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

local function CreateCharacterStatsSubcategory(mainCategory)
    local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Character Stats")
    THH.ConfigUI.subcategories.characterstats = category
    
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
    
    -- Show primary stats
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.characterstats.showPrimary",
            Settings.VarType.Boolean, "Show Primary Stats", true,
            function() return THH.db.modules.characterstats.showPrimary end,
            function(value)
                THH.db.modules.characterstats.showPrimary = value
                if THH.activeModules.characterstats then THH.activeModules.characterstats:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Show Versatility, Crit, Haste, Mastery")
    end
    
    -- Show secondary stats
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.characterstats.showSecondary",
            Settings.VarType.Boolean, "Show Secondary Stats", true,
            function() return THH.db.modules.characterstats.showSecondary end,
            function(value)
                THH.db.modules.characterstats.showSecondary = value
                if THH.activeModules.characterstats then THH.activeModules.characterstats:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Show Speed, Leech, Avoidance")
    end
    
    -- Show durability
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.modules.characterstats.showDurability",
            Settings.VarType.Boolean, "Show Durability", true,
            function() return THH.db.modules.characterstats.showDurability end,
            function(value)
                THH.db.modules.characterstats.showDurability = value
                if THH.activeModules.characterstats then THH.activeModules.characterstats:Update() end
            end
        )
        Settings.CreateCheckbox(category, setting, "Show equipment durability percentage")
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
        local variable = "TamukosTwwHelper.modules.activities.enabled"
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
        local variable = "TamukosTwwHelper.modules.delves.enabled"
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
        local variable = "TamukosTwwHelper.modules.factions.enabled"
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
        local variable = "TamukosTwwHelper.modules.vault.enabled"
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
        local variable = "TamukosTwwHelper.modules.currency.enabled"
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
        local variable = "TamukosTwwHelper.modules.weekly.enabled"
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
        local variable = "TamukosTwwHelper.modules.professions.enabled"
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
        local variable = "TamukosTwwHelper.modules.mythicPlus.enabled"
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
        local variable = "TamukosTwwHelper.modules.rares.enabled"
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
    
    -- Character Stats Module
    do
        local variable = "TamukosTwwHelper.modules.characterstats.enabled"
        local name = "Character Stats"
        local tooltip = "Track character statistics (Versatility, Crit, Haste, Mastery, Speed, Leech, Avoidance, Durability)"
        local defaultValue = false
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.characterstats.enabled end,
            function(value)
                THH.db.modules.characterstats.enabled = value
                if value then
                    THH:EnableModule("characterstats")
                else
                    THH:DisableModule("characterstats")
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
    CreateCharacterStatsSubcategory(category)
    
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
