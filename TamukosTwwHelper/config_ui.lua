local addonName, THH = ...

--[[
===============================================================================
CONFIGURATION UI
===============================================================================
Integrates with WoW's standard Settings panel (Game Menu → Options → AddOns)
Uses the modern Settings API introduced in Dragonflight/TWW

Provides:
- Module enable/disable toggles
- Per-item configuration (currencies, factions, professions, etc.)
- Visual settings
- Easy-to-use interface following Blizzard's patterns
===============================================================================
--]]

THH.ConfigUI = {}

local function CreateSettingsPanel()
    -- Create the main category
    local category, layout = Settings.RegisterVerticalLayoutCategory("Tamuko's TWW Helper")
    
    -- Store for later access
    THH.ConfigUI.category = category
    THH.ConfigUI.layout = layout
    
    -- Add header
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("General Settings"))
    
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
    
    -- Display Options Section
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
    
    -- Hide completed items option
    do
        local variable = "TamukosHelperSV.modules.weekly.hideCompleted"
        local name = "Hide Completed Weekly Activities"
        local tooltip = "Hide weekly activities after completion"
        local defaultValue = true
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.weekly.hideCompleted end,
            function(value)
                THH.db.modules.weekly.hideCompleted = value
                if THH.modules.weekly then
                    THH.modules.weekly:Update()
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Hide missing currencies
    do
        local variable = "TamukosHelperSV.modules.currency.hideMissing"
        local name = "Hide Zero-Count Currencies"
        local tooltip = "Hide currencies and items you don't have"
        local defaultValue = true
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.currency.hideMissing end,
            function(value)
                THH.db.modules.currency.hideMissing = value
                if THH.modules.currency then
                    THH.modules.currency:Update()
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Show coordinates
    do
        local variable = "TamukosHelperSV.modules.delves.showCoordinates"
        local name = "Show Delve Coordinates"
        local tooltip = "Display coordinates on delve bars"
        local defaultValue = true
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.delves.showCoordinates end,
            function(value)
                THH.db.modules.delves.showCoordinates = value
                if THH.modules.delves then
                    THH.modules.delves:Update()
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Current zone only for delves
    do
        local variable = "TamukosHelperSV.modules.delves.currentZoneOnly"
        local name = "Show Only Current Zone Delves"
        local tooltip = "Filter delves to only show those in your current zone"
        local defaultValue = false
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.delves.currentZoneOnly end,
            function(value)
                THH.db.modules.delves.currentZoneOnly = value
                if THH.modules.delves then
                    THH.modules.delves:Update()
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Show faction percentages
    do
        local variable = "TamukosHelperSV.modules.factions.showPercent"
        local name = "Show Faction Progress as Percentage"
        local tooltip = "Display faction progress as percentage instead of current/max"
        local defaultValue = true
        
        local setting = Settings.RegisterProxySetting(category, variable,
            Settings.VarType.Boolean, name, defaultValue,
            function() return THH.db.modules.factions.showPercent end,
            function(value)
                THH.db.modules.factions.showPercent = value
                if THH.modules.factions then
                    THH.modules.factions:Update()
                end
            end
        )
        
        Settings.CreateCheckbox(category, setting, tooltip)
    end
    
    -- Register the category
    Settings.RegisterAddOnCategory(category)
    
    THH:Print("Configuration UI registered. Access via Game Menu → Options → AddOns → Tamuko's TWW Helper")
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
