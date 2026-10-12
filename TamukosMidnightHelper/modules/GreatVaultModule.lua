local addonName, TMH = ...

--[[
===============================================================================
GREAT VAULT MODULE
===============================================================================
Tracks Great Vault progress for weekly rewards across three activity types:
- Mythic+ Dungeons
- Delves
- Raids

Display Format (Short Style):
- Shows 3 bars total (one per activity type)
- Each bar displays three tier indicators on the right
- Indicators show completion level/difficulty with color coding:
  * M+: +10 (orange), +6 (purple), +3 (blue), +2 (green), TW/H/0, X (red)
  * Delves: 11 (orange), 8-10 (purple), 4-7 (blue), 1-3 (green), X (red)
  * Raid: M (orange), H (purple), N (blue), LFR (green), X (red)
- "Claim your vault!" bar shown when rewards are ready

API Used:
- C_WeeklyRewards.GetActivities(activityType) - Get progress for activity type
- C_WeeklyRewards.CanClaimRewards() - Check if vault is claimable

Activity Types (Enum.WeeklyRewardChestThresholdType):
- 1 = World (Delves)
- 2 = Raid
- 3 = Dungeon (Mythic+)

Author: Tamuko
Version: 1.0
===============================================================================
--]]

-- Module table
local GreatVaultModule = {}

-- Activity type constants (Enum.WeeklyRewardChestThresholdType)
local ACTIVITY_TYPE = {
    DUNGEON = 1,  -- Mythic+ dungeons
    RAID = 3,     -- Raid bosses
    WORLD = 6,    -- Delves (World activities)
}

-- Activity display names
local ACTIVITY_NAMES = {
    [ACTIVITY_TYPE.DUNGEON] = "M+",
    [ACTIVITY_TYPE.RAID] = "Raid",
    [ACTIVITY_TYPE.WORLD] = "Delves",
}

-- Threshold requirements for each tier
local THRESHOLDS = {
    [ACTIVITY_TYPE.DUNGEON] = {1, 4, 8},  -- M+: 1/4/8 dungeons
    [ACTIVITY_TYPE.RAID] = {2, 4, 6},     -- Raid: 2/4/6 bosses
    [ACTIVITY_TYPE.WORLD] = {2, 4, 8},    -- Delves: 2/4/8
}

-- Format item level indicator for a tier
local function FormatItemLevel(activityInfo)
    if not activityInfo or activityInfo.level == 0 then
        return "|cFFc41e3aX|r"  -- Red X for not started
    end
    
    -- For M+ and Delves, show the level/key
    if activityInfo.type == ACTIVITY_TYPE.DUNGEON then
        local level = activityInfo.level
        if level >= 10 then
            return "|cFFff8000+" .. level .. "|r"  -- Orange for 10+
        elseif level >= 6 then
            return "|cFFa335ee+" .. level .. "|r"  -- Purple for 6-9
        elseif level >= 3 then
            return "|cFF0070dd+" .. level .. "|r"  -- Blue for 3-5
        elseif level >= 2 then
            return "|cFF1eff00+" .. level .. "|r"  -- Green for 2
        else
            -- Show activity tier IDs
            if activityInfo.activityTierID == 1 then
                return "|cFFffffffTW|r"  -- Timewalking
            elseif activityInfo.activityTierID == 2 then
                return "|cFFffffffH|r"   -- Heroic
            elseif activityInfo.activityTierID == 3 then
                return "|cFFffffff0|r"   -- M+0
            else
                return "|cFFc41e3aX|r"
            end
        end
    elseif activityInfo.type == ACTIVITY_TYPE.WORLD then
        local level = activityInfo.level
        if level == 11 then
            return "|cFFff800011|r"  -- Orange for tier 11
        elseif level >= 8 then
            return "|cFFa335ee" .. level .. "|r"  -- Purple for 8-10
        elseif level >= 4 then
            return "|cFF1979ff" .. level .. "|r"  -- Blue for 4-7
        elseif level > 0 then
            return "|cFF1eff00" .. level .. "|r"  -- Green for 1-3
        else
            return "|cFFc41e3aX|r"
        end
    elseif activityInfo.type == ACTIVITY_TYPE.RAID then
        -- Raid difficulties
        local level = activityInfo.level
        if level == 16 then
            return "|cFFff8000M|r"      -- Orange for Mythic
        elseif level == 15 then
            return "|cFFa335eeH|r"      -- Purple for Heroic
        elseif level == 14 then
            return "|cFF1979ffN|r"      -- Blue for Normal
        elseif level == 17 then
            return "|cFF1eff00LFR|r"    -- Green for LFR
        else
            return "|cFFc41e3aX|r"
        end
    end
    
    return "|cFFc41e3aX|r"
end

function GreatVaultModule:Initialize()
    self.bars = {}
    
    -- Register for vault update events
    TMH:RegisterEvent("WEEKLY_REWARDS_UPDATE", function()
        self:Update()
    end)
    TMH:RegisterEvent("WEEKLY_REWARDS_ITEM_CHANGED", function()
        self:Update()
    end)
end

function GreatVaultModule:Enable()
    self:Update()
end

function GreatVaultModule:Disable()
    -- Remove module header
    TMH:RemoveProgressBar("header_vault")
    self.headerCreated = false
    
    -- Remove all bars
    for id, _ in pairs(self.bars) do
        TMH:RemoveProgressBar(id)
    end
    self.bars = {}
end

function GreatVaultModule:Update()
    -- Check if vault module is enabled
    if not TMH.db.modules.vault.enabled then
        return
    end
    
    -- Check if we can claim rewards
    if C_WeeklyRewards.CanClaimRewards() then
        -- Show claim indicator
        local barId = "vault_claim"
        if not self.bars[barId] then
            TMH:CreateModuleHeader("vault", "Great Vault")
            local bar = TMH:CreateProgressBar(barId, "Claim your vault!", TMH.Config:GetColorTable("modules", "claimable"))
            bar:UpdateProgress(100, "Claim your vault!", "")
            self.bars[barId] = bar
        end
        
        -- Hide individual progress bars when claimable
        for id, bar in pairs(self.bars) do
            if id ~= "vault_claim" then
                bar:SetShown(false)
            end
        end
        
        return
    end
    
    -- Hide claim bar if it exists
    if self.bars["vault_claim"] then
        self.bars["vault_claim"]:SetShown(false)
    end
    
    -- Create module header if first time
    if not self.headerCreated then
        TMH:CreateModuleHeader("vault", "Great Vault")
        self.headerCreated = true
    end
    
    -- Track which bars are active (to hide inactive ones later)
    local activeBars = {}
    
    -- Process each activity type (3 bars total, one per activity type)
    -- Order: Raid, M+, Delves (change order here to reorder bars)
    local activityOrder = {ACTIVITY_TYPE.RAID, ACTIVITY_TYPE.DUNGEON, ACTIVITY_TYPE.WORLD}
    
    for orderIndex, activityType in ipairs(activityOrder) do
        -- Check if this activity type is enabled in settings
        local enabled = false
        if activityType == ACTIVITY_TYPE.DUNGEON then
            enabled = TMH.db.modules.vault.mythicPlus
        elseif activityType == ACTIVITY_TYPE.WORLD then
            enabled = TMH.db.modules.vault.delves
        elseif activityType == ACTIVITY_TYPE.RAID then
            enabled = TMH.db.modules.vault.raid
        end
        
        if enabled then
            local activities = C_WeeklyRewards.GetActivities(activityType)
            
            -- Show bar even if not all tiers are available yet
            if activities and #activities > 0 then
                local barId = "vault_" .. activityType
                local activityName = ACTIVITY_NAMES[activityType]
                
                -- Build tier indicators string: "indicator1 indicator2 indicator3"
                -- Add type field to each activity for FormatItemLevel
                local tier1 = activities[1] or {level = 0, type = activityType}
                local tier2 = activities[2] or {level = 0, type = activityType}
                local tier3 = activities[3] or {level = 0, type = activityType}
                
                tier1.type = activityType
                tier2.type = activityType
                tier3.type = activityType
                
                local tierIndicators = FormatItemLevel(tier1) .. " " .. 
                                       FormatItemLevel(tier2) .. " " .. 
                                       FormatItemLevel(tier3)
                
                -- Create or update bar (always 100% full with blue color)
                -- Pass orderIndex as sortOrder to maintain desired order
                if not self.bars[barId] then
                    local bar = TMH:CreateProgressBar(barId, activityName, TMH.Config:GetColorTable("modules", "activity"), orderIndex)
                    bar:UpdateProgress(100, activityName, tierIndicators)
                    self.bars[barId] = bar
                else
                    local bar = self.bars[barId]
                    bar.sortOrder = orderIndex  -- Update sortOrder on existing bar
                    bar:SetShown(true)
                    bar:UpdateProgress(100, activityName, tierIndicators)
                end
                
                activeBars[barId] = true
            end
        end
    end
    
    -- Remove bars that are no longer active
    for barId, bar in pairs(self.bars) do
        if not activeBars[barId] and barId ~= "vault_claim" then
            TMH:RemoveProgressBar(barId)
            self.bars[barId] = nil
        end
    end
end

-- Register module
TMH:RegisterModule("vault", GreatVaultModule)

local function RegisterConfig()
    if not TMH.ConfigUI then
        TMH:Print("ConfigUI not loaded yet for GreatVaultModule")
        return
    end
    
    TMH.ConfigUI:RegisterModuleCheckbox("vault", "Great Vault", "Track weekly vault progress", true)
    
    TMH.ConfigUI:RegisterModuleConfig("vault", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Great Vault")
        TMH.ConfigUI.subcategories.vault = category
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Activities"))
        
        -- Mythic+
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.vault.mythicPlus",
                Settings.VarType.Boolean, "Mythic+ Dungeons", true,
                function() return TMH.db.modules.vault.mythicPlus end,
                function(value)
                    TMH.db.modules.vault.mythicPlus = value
                    if TMH.activeModules.vault then TMH.activeModules.vault:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track Mythic+ dungeon progress for vault")
        end
        
        -- Delves
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.vault.delves",
                Settings.VarType.Boolean, "Delves", true,
                function() return TMH.db.modules.vault.delves end,
                function(value)
                    TMH.db.modules.vault.delves = value
                    if TMH.activeModules.vault then TMH.activeModules.vault:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track delve progress for vault")
        end
        
        -- Raid
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.vault.raid",
                Settings.VarType.Boolean, "Raids", true,
                function() return TMH.db.modules.vault.raid end,
                function(value)
                    TMH.db.modules.vault.raid = value
                    if TMH.activeModules.vault then TMH.activeModules.vault:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track raid boss kills for vault")
        end
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
        
        -- Show icons
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.vault.showIcons",
                Settings.VarType.Boolean, "Show Icons", true,
                function() return TMH.db.modules.vault.showIcons end,
                function(value)
                    TMH.db.modules.vault.showIcons = value
                    if TMH.activeModules.vault then TMH.activeModules.vault:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Display activity icons on vault bars")
        end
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

