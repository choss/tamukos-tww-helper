local addonName, THH = ...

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

Author: Tamuko
Version: 1.0
===============================================================================
--]]

local CharacterStatsModule = {}

-- Stat definitions with default enabled state and sort order
local STATS = {
    primary = {
        {id = 29, key = "versatility", name = "Versatility", enabled = true, sortOrder = 1},  -- CR_VERSATILITY_DAMAGE_DONE
        {id = 9, key = "crit", name = "Crit", enabled = true, sortOrder = 2},                -- CR_CRIT_MELEE (unified in modern WoW)
        {id = 18, key = "haste", name = "Haste", enabled = true, sortOrder = 3},              -- CR_HASTE_MELEE
        {id = 26, key = "mastery", name = "Mastery", enabled = true, sortOrder = 4}           -- CR_MASTERY
    },
    secondary = {
        {id = 20, key = "speed", name = "Speed", enabled = true, sortOrder = 5},              -- CR_SPEED
        {id = 30, key = "leech", name = "Leech", enabled = true, sortOrder = 6},              -- CR_LIFESTEAL
        {id = 19, key = "avoidance", name = "Avoidance", enabled = true, sortOrder = 7}       -- CR_AVOIDANCE
    },
    equipment = {
        {key = "durability", name = "Durability", enabled = true, sortOrder = 8}
    }
}

function CharacterStatsModule:Initialize()
    self.activeBars = {}
    self.lastUpdate = 0
    self.updateInterval = 2 -- Update every 2 seconds
    self.headerCreated = false
end

function CharacterStatsModule:Enable()
    -- Create module header
    if not self.headerCreated then
        THH:CreateModuleHeader("characterstats", "Character Stats")
        self.headerCreated = true
    end
    
    self:Update()
    
    -- Register for stat change events
    THH:RegisterEvent("UNIT_STATS", function(event, unit)
        if unit == "player" then
            self:Update()
        end
    end)
    THH:RegisterEvent("COMBAT_RATING_UPDATE", function()
        self:Update()
    end)
    THH:RegisterEvent("PLAYER_EQUIPMENT_CHANGED", function()
        self:Update()
    end)
    THH:RegisterEvent("UPDATE_INVENTORY_DURABILITY", function()
        self:Update()
    end)
    
    -- Start update timer
    self.updateTimer = THH:ScheduleRepeatingTimer(function() self:Update() end, self.updateInterval)
end

function CharacterStatsModule:Disable()
    if self.updateTimer then
        THH:CancelTimer(self.updateTimer)
        self.updateTimer = nil
    end
    
    -- Hide all bars
    for barId, _ in pairs(self.activeBars) do
        THH:RemoveProgressBar(barId)
    end
    self.activeBars = {}
    
    -- Remove header
    if self.headerCreated then
        THH:RemoveProgressBar("header_characterstats")
        self.headerCreated = false
    end
end

function CharacterStatsModule:Update()
    if not THH.db.modules.characterstats or not THH.db.modules.characterstats.enabled then
        return
    end
    
    local currentTime = GetTime()
    if currentTime - self.lastUpdate < 1 then -- Throttle to once per second
        return
    end
    self.lastUpdate = currentTime
    
    local config = THH.db.modules.characterstats
    
    -- Update primary stats
    if config.showPrimary then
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
    else
        -- Remove primary stat bars if disabled
        for _, stat in ipairs(STATS.primary) do
            self:RemoveBar("stat_primary_" .. stat.id)
        end
    end
    
    -- Update secondary stats
    if config.showSecondary then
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
    else
        -- Remove secondary stat bars if disabled
        for _, stat in ipairs(STATS.secondary) do
            self:RemoveBar("stat_secondary_" .. stat.id)
        end
    end
    
    -- Update durability
    if config.showDurability then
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

function CharacterStatsModule:UpdateStatBar(category, stat)
    local barId = "stat_" .. category .. "_" .. stat.id
    
    -- Get stat percentage
    local rating = GetCombatRating(stat.id)
    local percentage = GetCombatRatingBonus(stat.id)
    
    -- Format display text
    local displayText = string.format("%.2f%%", percentage)
    
    -- Get color from theme
    local color = THH.Config:GetColorTable("modules", stat.key)
    
    -- Create or get bar
    local bar = self.activeBars[barId]
    if not bar then
        bar = THH:CreateProgressBar(barId, stat.name, color, stat.sortOrder)
        self.activeBars[barId] = bar
    else
        -- Update sortOrder on existing bar
        bar.sortOrder = stat.sortOrder
    end
    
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
    local baseColor = THH.Config:GetColorTable("modules", "durability")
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
    
    -- Get sortOrder from STATS table
    local durStat = STATS.equipment[1]
    
    -- Create or get bar
    local bar = self.activeBars[barId]
    if not bar then
        bar = THH:CreateProgressBar(barId, "Durability", baseColor, durStat.sortOrder)
        self.activeBars[barId] = bar
    else
        -- Update sortOrder on existing bar
        bar.sortOrder = durStat.sortOrder
    end
    
    -- Update bar (use actual durability percentage for bar fill)
    bar:UpdateProgress(percentage, "Durability", displayText, color)
end

function CharacterStatsModule:RemoveBar(barId)
    if self.activeBars[barId] then
        THH:RemoveProgressBar(barId)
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

-- Register the module with the main addon
THH:RegisterModule("characterstats", CharacterStatsModule)
