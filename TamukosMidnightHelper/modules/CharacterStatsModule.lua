local addonName, TMH = ...

--[[
===============================================================================
CHARACTER STATS MODULE
===============================================================================
Tracks character statistics and displays them as progress bars.

Stats Tracked:
- Primary Stats: Versatility, Critical Strike, Haste, Mastery
- Secondary Stats: Speed, Leech, Avoidance
- Equipment: Durability percentage

Uses APIs:
- GetCombatRatingBonus() for primary stats
- GetCombatRating() for secondary stats
- GetAverageItemLevel() for durability calculation
- GetInventoryItemDurability() for equipment condition
- C_Secrets.ShouldUnitStatsBeSecret() to pause stat updates while the game
  restricts stats (Midnight secret values); the last values stay visible

Author: Tamuko
Version: 1.0
===============================================================================
--]]

local CharacterStatsModule = {}

-- Get stat definitions from data.lua
local STATS = TMH.Data.CharacterStats

function CharacterStatsModule:Initialize()
    self.activeBars = {}
    self.lastUpdate = 0
    self.updateInterval = 2 -- Update every 2 seconds
    self.headerCreated = false
end

function CharacterStatsModule:Enable()
    -- Create module header
    if not self.headerCreated then
        TMH:CreateModuleHeader("characterstats", "Character Stats")
        self.headerCreated = true
    end
    
    self:Update()
    
    -- Register for stat change events
    TMH:RegisterEvent("UNIT_STATS", function(event, unit)
        if unit == "player" then
            self:Update()
        end
    end)
    TMH:RegisterEvent("COMBAT_RATING_UPDATE", function()
        self:Update()
    end)
    TMH:RegisterEvent("PLAYER_EQUIPMENT_CHANGED", function()
        self:Update()
    end)
    TMH:RegisterEvent("UPDATE_INVENTORY_DURABILITY", function()
        self:Update()
    end)
    
    -- Start update timer
    self.updateTimer = TMH:ScheduleRepeatingTimer(function() self:Update() end, self.updateInterval)
end

function CharacterStatsModule:Disable()
    if self.updateTimer then
        TMH:CancelTimer(self.updateTimer)
        self.updateTimer = nil
    end
    
    -- Hide all bars
    for barId, _ in pairs(self.activeBars) do
        TMH:RemoveProgressBar(barId)
    end
    self.activeBars = {}
    
    -- Remove header
    if self.headerCreated then
        TMH:RemoveProgressBar("header_characterstats")
        self.headerCreated = false
    end
end

function CharacterStatsModule:Update()
    if not TMH.db.modules.characterstats or not TMH.db.modules.characterstats.enabled then
        return
    end
    
    local currentTime = GetTime()
    if currentTime - self.lastUpdate < 1 then -- Throttle to once per second
        return
    end
    self.lastUpdate = currentTime
    
    local config = TMH.db.modules.characterstats
    
    -- Update primary stats (if they exist in data)
    if STATS.primary and config.showPrimary then
        for _, stat in ipairs(STATS.primary) do
            -- Check if individual stat is enabled (use default if not set)
            local isEnabled = config[stat.key]
            if isEnabled == nil then
                isEnabled = stat.enabled
            end
            
            if isEnabled then
                self:UpdateStatBar("primary", stat)
            else
                self:RemoveBar("stat_primary_" .. stat.id)
            end
        end
    elseif STATS.primary then
        -- Remove primary stat bars if disabled or category doesn't exist
        for _, stat in ipairs(STATS.primary) do
            self:RemoveBar("stat_primary_" .. stat.id)
        end
    end
    
    -- Update secondary stats (if they exist in data)
    if STATS.secondary and config.showSecondary then
        for _, stat in ipairs(STATS.secondary) do
            -- Check if individual stat is enabled (use default if not set)
            local isEnabled = config[stat.key]
            if isEnabled == nil then
                isEnabled = stat.enabled
            end
            
            if isEnabled then
                self:UpdateStatBar("secondary", stat)
            else
                self:RemoveBar("stat_secondary_" .. stat.id)
            end
        end
    elseif STATS.secondary then
        -- Remove secondary stat bars if disabled or category doesn't exist
        for _, stat in ipairs(STATS.secondary) do
            self:RemoveBar("stat_secondary_" .. stat.id)
        end
    end
    
    -- Update durability (if it exists in data)
    if STATS.equipment and STATS.equipment[1] and config.showDurability then
        local durStat = STATS.equipment[1]
        local isEnabled = config[durStat.key]
        if isEnabled == nil then
            isEnabled = durStat.enabled
        end
        
        if isEnabled then
            self:UpdateDurabilityBar()
        else
            self:RemoveBar("stat_durability")
        end
    else
        self:RemoveBar("stat_durability")
    end
end

-- Midnight: stat queries return secret values while stats are restricted (e.g. in
-- combat in instances). Secret values can't be compared or formatted by addons.
local function StatsAreSecret()
    return C_Secrets and C_Secrets.ShouldUnitStatsBeSecret and C_Secrets.ShouldUnitStatsBeSecret()
end

function CharacterStatsModule:UpdateStatBar(category, stat)
    local barId = "stat_" .. category .. "_" .. stat.id

    -- Keep showing the last known values until stats can be read again
    if StatsAreSecret() then
        return
    end

    -- Use the new stat calculation helper for accurate results
    local statData = TMH.StatCalculations:CalculateStat(stat.id)
    
    -- Format display text using the helper
    local displayText = TMH.StatCalculations:FormatStatValue(statData, 2)
    
    -- Get base color from theme
    local baseColor = TMH.Config:GetColorTable("modules", stat.key)
    
    -- Get appropriate color (handles special cases like negative values)
    local color = TMH.StatCalculations:GetStatColor(statData, baseColor)
    
    -- Create or get bar
    local bar = self.activeBars[barId]
    if not bar then
        bar = TMH:CreateProgressBar(barId, stat.name, color, stat.sortOrder)
        self.activeBars[barId] = bar
    else
        -- Update sortOrder on existing bar
        bar.sortOrder = stat.sortOrder
    end
    
    -- Store stat data for tooltip access
    bar.statData = statData
    
    -- Set up enhanced tooltip
    self:SetupStatTooltip(bar, stat, statData)
    
    -- Update bar (show as 100% filled, just display the percentage)
    bar:UpdateProgress(100, stat.name, displayText, color)
end

function CharacterStatsModule:UpdateDurabilityBar()
    local barId = "stat_durability"
    
    -- Calculate average durability across all equipped items
    local totalDurability = 0
    local totalMaxDurability = 0
    local itemCount = 0
    
    -- Check all equipment slots (1-18, excluding shirt/tabard)
    local slots = {1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17}
    
    for _, slot in ipairs(slots) do
        local current, max = GetInventoryItemDurability(slot)
        if current and max and max > 0 then
            totalDurability = totalDurability + current
            totalMaxDurability = totalMaxDurability + max
            itemCount = itemCount + 1
        end
    end
    
    -- Calculate percentage
    local percentage = 100
    if totalMaxDurability > 0 then
        percentage = (totalDurability / totalMaxDurability) * 100
    end
    
    -- Color based on durability level (use theme color as base, adjust by condition)
    local baseColor = TMH.Config:GetColorTable("modules", "durability")
    local color
    if percentage >= 75 then
        color = {r = 0.0, g = 1.0, b = 0.0, a = 0.8}  -- Green (good)
    elseif percentage >= 50 then
        color = {r = 1.0, g = 1.0, b = 0.0, a = 0.8}  -- Yellow (moderate)
    elseif percentage >= 25 then
        color = {r = 1.0, g = 0.5, b = 0.0, a = 0.8}  -- Orange (low)
    else
        color = {r = 1.0, g = 0.0, b = 0.0, a = 0.8}  -- Red (critical)
    end
    
    -- Format display text
    local displayText = string.format("%.1f%%", percentage)
    
    -- Get sortOrder from STATS table (fallback to default if not available)
    local sortOrder = 999 -- Default sort order
    if STATS.equipment and STATS.equipment[1] and STATS.equipment[1].sortOrder then
        sortOrder = STATS.equipment[1].sortOrder
    end
    
    -- Create or get bar
    local bar = self.activeBars[barId]
    if not bar then
        bar = TMH:CreateProgressBar(barId, "Durability", baseColor, sortOrder)
        self.activeBars[barId] = bar
    else
        -- Update sortOrder on existing bar
        bar.sortOrder = sortOrder
    end
    
    -- Update bar (use actual durability percentage for bar fill)
    bar:UpdateProgress(percentage, "Durability", displayText, color)
end

function CharacterStatsModule:RemoveBar(barId)
    if self.activeBars[barId] then
        TMH:RemoveProgressBar(barId)
        self.activeBars[barId] = nil
    end
end

function CharacterStatsModule:GetStatus()
    local count = 0
    for _ in pairs(self.activeBars) do
        count = count + 1
    end
    return string.format("Tracking %d stats", count)
end

-- Register config UI (will be called after ConfigUI is initialized)
local function RegisterConfig()
    -- Register the module enable/disable checkbox
    TMH.ConfigUI:RegisterModuleCheckbox(
        "characterstats",
        "Character Stats",
        "Track character statistics (Versatility, Crit, Haste, Mastery, Speed, Leech, Avoidance, Durability)",
        false
    )
    
    -- Register the subcategory creator
    TMH.ConfigUI:RegisterModuleConfig("characterstats", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Character Stats")
        TMH.ConfigUI.subcategories.characterstats = category
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
        
        -- Show primary stats (if they exist in data)
        if STATS.primary and #STATS.primary > 0 then
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.characterstats.showPrimary",
                Settings.VarType.Boolean, "Show Primary Stats", true,
                function() return TMH.db.modules.characterstats.showPrimary end,
                function(value)
                    TMH.db.modules.characterstats.showPrimary = value
                    if TMH.activeModules.characterstats then TMH.activeModules.characterstats:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Show primary stats (Versatility, Crit, Haste, Mastery)")
        end
        
        -- Show secondary stats (if they exist in data)
        if STATS.secondary and #STATS.secondary > 0 then
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.characterstats.showSecondary",
                Settings.VarType.Boolean, "Show Secondary Stats", true,
                function() return TMH.db.modules.characterstats.showSecondary end,
                function(value)
                    TMH.db.modules.characterstats.showSecondary = value
                    if TMH.activeModules.characterstats then TMH.activeModules.characterstats:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Show secondary stats (Speed, Leech, Avoidance)")
        end
        
        -- Show durability (if it exists in data)
        if STATS.equipment and STATS.equipment[1] then
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.characterstats.showDurability",
                Settings.VarType.Boolean, "Show Durability", true,
                function() return TMH.db.modules.characterstats.showDurability end,
                function(value)
                    TMH.db.modules.characterstats.showDurability = value
                    if TMH.activeModules.characterstats then TMH.activeModules.characterstats:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Show equipment durability percentage")
        end
    end)
end

function CharacterStatsModule:SetupStatTooltip(bar, stat, statData)
    -- Enhanced tooltip with detailed stat information
    local function ShowTooltip()
        GameTooltip:SetOwner(bar.frame, "ANCHOR_RIGHT")
        GameTooltip:ClearLines()
        
        -- Main stat line
        GameTooltip:AddLine(stat.name, 1, 1, 1)
        
        -- Current value with detailed breakdown
        if statData.tooltip then
            GameTooltip:AddLine(statData.tooltip, 0.9, 0.9, 0.0, true)
        end
        
        -- Special handling for different stat types
        if stat.id == 29 then  -- Versatility
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine("Damage Bonus: " .. string.format("%.2f%%", statData.damageBonus), 0.0, 1.0, 0.0)
            GameTooltip:AddLine("Damage Taken Reduction: " .. string.format("%.2f%%", statData.damageTakenReduction), 0.0, 1.0, 0.0)
        elseif stat.id == 9 then  -- Critical Strike
            if statData.spellCrit ~= statData.meleeCrit or statData.rangedCrit ~= statData.meleeCrit then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("Melee Crit: " .. string.format("%.2f%%", statData.meleeCrit), 0.8, 0.8, 0.8)
                GameTooltip:AddLine("Ranged Crit: " .. string.format("%.2f%%", statData.rangedCrit), 0.8, 0.8, 0.8)
                GameTooltip:AddLine("Spell Crit: " .. string.format("%.2f%%", statData.spellCrit), 0.8, 0.8, 0.8)
            end
        elseif stat.id == 18 then  -- Haste
            if statData.classTooltip then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine(statData.classTooltip, 0.8, 0.8, 0.8, true)
            end
        elseif stat.id == 26 then  -- Mastery
            if statData.hasValidSpec and statData.masterySpells then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("Mastery Spells:", 0.5, 0.5, 1.0)
                for _, spellID in ipairs(statData.masterySpells) do
                    if C_Spell and C_Spell.GetSpellName then
                        local spellName = C_Spell.GetSpellName(spellID)
                        if spellName then
                            GameTooltip:AddLine("  " .. spellName, 0.8, 0.8, 0.8)
                        end
                    else
                        GameTooltip:AddLine("  Spell ID: " .. spellID, 0.8, 0.8, 0.8)
                    end
                end
            elseif not statData.hasValidSpec then
                GameTooltip:AddLine(" ")
                GameTooltip:AddLine("Learn a talent specialization to benefit from Mastery.", 0.6, 0.6, 0.6, true)
            end
        end
        
        GameTooltip:Show()
    end
    
    local function HideTooltip()
        GameTooltip:Hide()
    end
    
    -- Set up tooltip handlers
    bar.frame:SetScript("OnEnter", ShowTooltip)
    bar.frame:SetScript("OnLeave", HideTooltip)
    bar.frame:EnableMouse(true)
end

-- Register the module with the main addon
TMH:RegisterModule("characterstats", CharacterStatsModule)

-- Register config when ConfigUI is available
if TMH.ConfigUI then
    RegisterConfig()
else
    -- Wait for ConfigUI to be initialized
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("ADDON_LOADED")
    frame:SetScript("OnEvent", function(self, event, loadedAddon)
        if loadedAddon == addonName and TMH.ConfigUI then
            RegisterConfig()
            self:UnregisterAllEvents()
        end
    end)
end
