local addonName, TMH = ...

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

TMH.ConfigUI = {}
TMH.ConfigUI.subcategories = {}

-- Registry for module config creators (initialize early so modules can register)
TMH.ConfigUI.moduleConfigCreators = {}
TMH.ConfigUI.moduleEnableCheckboxes = {}

local function CreateSettingsPanel()
    -- Create the main category
    local category, layout = Settings.RegisterVerticalLayoutCategory("Tamuko's Midnight Helper")
    
    -- Store for later access
    TMH.ConfigUI.category = category
    TMH.ConfigUI.layout = layout
    
    -- UI Display Section
    layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display"))
    
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.debug",
            Settings.VarType.Boolean, "Debug Mode", false,
            function() return TMH.db.debug end,
            function(value)
                TMH.db.debug = value
            end
        )
        Settings.CreateCheckbox(category, setting, "Show addon messages and debug output")
    end
    
    do
        local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.ui.macroButton.enabled",
            Settings.VarType.Boolean, "Show Toggle Button", true,
            function() return TMH.db.ui.macroButton.enabled end,
            function(value)
                TMH.db.ui.macroButton.enabled = value
                if value and TMH.MacroButton then
                    TMH.MacroButton:Create()
                    TMH.MacroButton:Show()
                elseif not value and TMH.MacroButton and TMH.MacroButton.button then
                    TMH.MacroButton:Hide()
                end
            end
        )
        Settings.CreateCheckbox(category, setting, "Show the quick-toggle button on screen")
    end
    
    -- Register auto visibility settings
    if TMH.AutoVisibility and TMH.AutoVisibility.RegisterConfig then
        TMH.AutoVisibility:RegisterConfig(category, layout)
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
    for moduleName, _ in pairs(TMH.ConfigUI.moduleEnableCheckboxes) do
        table.insert(sortedModules, moduleName)
    end
    table.sort(sortedModules, function(a, b)
        local aOrder = moduleOrder[a] or 99
        local bOrder = moduleOrder[b] or 99
        return aOrder < bOrder
    end)
    
    -- Dynamically create checkboxes for registered modules in sorted order
    for _, moduleName in ipairs(sortedModules) do
        local checkboxData = TMH.ConfigUI.moduleEnableCheckboxes[moduleName]
        local variable = "TamukosMidnightHelper.modules." .. moduleName .. ".enabled"
        local name = checkboxData.name
        local tooltip = checkboxData.tooltip
        local defaultValue = checkboxData.default
        
        -- Skip if module doesn't exist in db (safety check for custom addons)
        if not TMH.db.modules[moduleName] then
            TMH:Print("Warning: Module '" .. moduleName .. "' not found in database, skipping config")
        else
            local setting = Settings.RegisterProxySetting(category, variable,
                Settings.VarType.Boolean, name, defaultValue,
                function() return TMH.db.modules[moduleName].enabled end,
                function(value)
                    TMH.db.modules[moduleName].enabled = value
                    if value then
                        TMH:EnableModule(moduleName)
                    else
                        TMH:DisableModule(moduleName)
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
        local createFunc = TMH.ConfigUI.moduleConfigCreators[moduleName]
        if createFunc then
            -- Wrap in pcall to prevent one module's config error from breaking others
            local success, err = pcall(createFunc, category)
            if not success then
                TMH:Print("Error creating config for module '" .. moduleName .. "': " .. tostring(err))
            end
        end
    end
    
    TMH:Print("Configuration UI registered with per-module settings. Access via /tmh config")
end

-- Allow modules to register their own config subcategory creator
function TMH.ConfigUI:RegisterModuleConfig(moduleName, createFunc)
    self.moduleConfigCreators[moduleName] = createFunc
end

-- Allow modules to register their enable/disable checkbox
function TMH.ConfigUI:RegisterModuleCheckbox(moduleName, displayName, tooltip, defaultValue)
    self.moduleEnableCheckboxes[moduleName] = {
        name = displayName,
        tooltip = tooltip,
        default = defaultValue or false
    }
end

-- Initialize the config UI when the addon loads
function TMH.ConfigUI:Initialize()
    -- Delay panel creation to allow modules to register first
    -- Modules register on ADDON_LOADED, so we wait a frame after that
    C_Timer.After(0.1, function()
        if Settings and Settings.RegisterVerticalLayoutCategory then
            CreateSettingsPanel()
        else
            TMH:Print("Error: Settings API not available!")
        end
    end)
end

-- Method to open settings panel
function TMH.ConfigUI:OpenSettings()
    if InCombatLockdown() then
        TMH:Print("Settings can't be opened in combat", true)
    elseif self.category then
        Settings.OpenToCategory(self.category:GetID())
    else
        TMH:Print("Settings panel not yet initialized!", true)
    end
end

-- Slash command to open settings
-- Config commands (read from data.lua for easy configuration)
if TMH.Data and TMH.Data.SlashCommands and TMH.Data.SlashCommands.config then
    for i, cmd in ipairs(TMH.Data.SlashCommands.config) do
        _G["SLASH_TMHCONFIG" .. i] = cmd
    end
else
    -- Fallback if data.lua not loaded
    -- (slash commands can't contain spaces; "/tmh config" is handled by the main command)
    SLASH_TMHCONFIG1 = "/tmhconfig"
end
SlashCmdList["TMHCONFIG"] = function()
    if TMH.ConfigUI and TMH.ConfigUI.OpenSettings then
        TMH.ConfigUI:OpenSettings()
    end
end
