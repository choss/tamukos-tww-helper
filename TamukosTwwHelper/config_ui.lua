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

-- Registry for module config creators (initialize early so modules can register)
THH.ConfigUI.moduleConfigCreators = {}
THH.ConfigUI.moduleEnableCheckboxes = {}

local function CreateSettingsPanel()
    -- Create the main category
    local category, layout = Settings.RegisterVerticalLayoutCategory("Tamuko's TWW Helper")
    
    -- Store for later access
    THH.ConfigUI.category = category
    THH.ConfigUI.layout = layout
    
    -- UI Display Section
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display"))
    
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.debug",
            Settings.VarType.Boolean, "Debug Mode", false,
            function() return THH.db.debug end,
            function(value)
                THH.db.debug = value
                _G["TamukosTwwHelper"].debug = value
            end
        )
        Settings.CreateCheckbox(category, setting, "Show addon messages and debug output")
    end
    
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosTwwHelper.ui.macroButton.enabled",
            Settings.VarType.Boolean, "Show Toggle Button", true,
            function() return THH.db.ui.macroButton.enabled end,
            function(value)
                THH.db.ui.macroButton.enabled = value
                if value and THH.MacroButton then
                    THH.MacroButton:Create()
                    THH.MacroButton:Show()
                elseif not value and THH.MacroButton and THH.MacroButton.button then
                    THH.MacroButton:Hide()
                end
                _G["TamukosTwwHelper"].ui = THH.db.ui
            end
        )
        Settings.CreateCheckbox(category, setting, "Show the quick-toggle button on screen")
    end
    
    -- Register auto visibility settings
    if THH.AutoVisibility and THH.AutoVisibility.RegisterConfig then
        THH.AutoVisibility:RegisterConfig(category, layout)
    end
    
    -- Module Enable/Disable Section
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Modules"))
    
    -- Define module order for consistent sorting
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
    
    -- Create a sorted list of module names
    local sortedModules = {}
    for moduleName, _ in pairs(THH.ConfigUI.moduleEnableCheckboxes) do
        table.insert(sortedModules, moduleName)
    end
    table.sort(sortedModules, function(a, b)
        local aOrder = moduleOrder[a] or 99
        local bOrder = moduleOrder[b] or 99
        return aOrder < bOrder
    end)
    
    -- Dynamically create checkboxes for registered modules in sorted order
    for _, moduleName in ipairs(sortedModules) do
        local checkboxData = THH.ConfigUI.moduleEnableCheckboxes[moduleName]
        local variable = "TamukosTwwHelper.modules." .. moduleName .. ".enabled"
        local name = checkboxData.name
        local tooltip = checkboxData.tooltip
        local defaultValue = checkboxData.default
        
        -- Skip if module doesn't exist in db (safety check for custom addons)
        if not THH.db.modules[moduleName] then
            THH:Print("Warning: Module '" .. moduleName .. "' not found in database, skipping config")
        else
            local setting = Settings.RegisterProxySetting(category, variable,
                Settings.VarType.Boolean, name, defaultValue,
                function() return THH.db.modules[moduleName].enabled end,
                function(value)
                    THH.db.modules[moduleName].enabled = value
                    if value then
                        THH:EnableModule(moduleName)
                    else
                        THH:DisableModule(moduleName)
                    end
                end
            )
            
            Settings.CreateCheckbox(category, setting, tooltip)
        end
    end
    
    -- Register the main category
    Settings.RegisterAddOnCategory(category)
    
    -- Call registered module config creators in sorted order
    for _, moduleName in ipairs(sortedModules) do
        local createFunc = THH.ConfigUI.moduleConfigCreators[moduleName]
        if createFunc then
            -- Wrap in pcall to prevent one module's config error from breaking others
            local success, err = pcall(createFunc, category)
            if not success then
                THH:Print("Error creating config for module '" .. moduleName .. "': " .. tostring(err))
            end
        end
    end
    
    THH:Print("Configuration UI registered with per-module settings. Access via /twwh config")
end

-- Allow modules to register their own config subcategory creator
function THH.ConfigUI:RegisterModuleConfig(moduleName, createFunc)
    self.moduleConfigCreators[moduleName] = createFunc
end

-- Allow modules to register their enable/disable checkbox
function THH.ConfigUI:RegisterModuleCheckbox(moduleName, displayName, tooltip, defaultValue)
    self.moduleEnableCheckboxes[moduleName] = {
        name = displayName,
        tooltip = tooltip,
        default = defaultValue or false
    }
end

-- Initialize the config UI when the addon loads
function THH.ConfigUI:Initialize()
    -- Delay panel creation to allow modules to register first
    -- Modules register on ADDON_LOADED, so we wait a frame after that
    C_Timer.After(0.1, function()
        if Settings and Settings.RegisterVerticalLayoutCategory then
            CreateSettingsPanel()
        else
            THH:Print("Error: Settings API not available!")
        end
    end)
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
-- Config commands (read from data.lua for easy configuration)
if THH.Data and THH.Data.SlashCommands and THH.Data.SlashCommands.config then
    for i, cmd in ipairs(THH.Data.SlashCommands.config) do
        _G["SLASH_TWWHCONFIG" .. i] = cmd
    end
else
    -- Fallback if data.lua not loaded
    SLASH_TWWHCONFIG1 = "/twwhconfig"
    SLASH_TWWHCONFIG2 = "/twwh config"
end
SlashCmdList["TWWHCONFIG"] = function()
    if THH.ConfigUI and THH.ConfigUI.OpenSettings then
        THH.ConfigUI:OpenSettings()
    end
end
