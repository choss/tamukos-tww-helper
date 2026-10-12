local addonName, addon = ...
local TMH = TamukosMidnightHelper

--[[
===============================================================================
WEEKLY QUESTS MODULE
===============================================================================
Tracks completion status of weekly quests and activities in The War Within.

Features:
- 10 different weekly activities/quests
- Quest completion tracking via C_QuestLog.IsQuestFlaggedCompleted
- World boss tracking with active task detection
- Weekend-only event filtering (Fishing Derby)
- Hide completed quests option
- Color-coded bars per activity type
- Progress tracking for multi-quest activities (Adventurer's Cache)

Activities:
1. Adventurer's Cache (4 world quests)
2. Awaken the Machine (Hallowfall meta)
3. Hallowfall Fishing Derby (Weekend only)
4. Rollin' Down in the Deeps (Ringing Deeps meta)
5. Spreading The Light (Hallowfall)
6. Theater Troupe (quest completion only)
7. Underworld Operative (Azj-Kahet meta)
8. Weekly Dungeon (city capital quest)
9. World Boss (4 rotating bosses)
10. World Soul (weekly meta quest)

Author: Tamuko
Version: 1.0
===============================================================================
--]]

local WeeklyQuestsModule = {}

-- Get weekly quest database from TMH.Data
local WEEKLY_QUESTS = TMH.Data.WeeklyQuests or {}

-- Build sorted list of quest keys based on sortOrder (manual first, then default order)
local function GetSortedQuestKeys()
    local questList = {}
    for questKey, questData in pairs(WEEKLY_QUESTS) do
        table.insert(questList, {
            key = questKey,
            sortOrder = questData.sortOrder,
            name = questData.name
        })
    end
    
    -- Sort: manual sortOrder first (ascending), then by name
    table.sort(questList, function(a, b)
        if a.sortOrder and b.sortOrder then
            return a.sortOrder < b.sortOrder
        elseif a.sortOrder then
            return true  -- Items with sortOrder come first
        elseif b.sortOrder then
            return false
        else
            return a.name < b.name  -- Default: alphabetical by name
        end
    end)
    
    local keys = {}
    for _, item in ipairs(questList) do
        table.insert(keys, item.key)
    end
    return keys
end

function WeeklyQuestsModule:Initialize()
    self.activeBars = {}
    self.lastUpdate = 0
    self.updateInterval = 5 -- Update every 5 seconds
    self.headerCreated = false
end

function WeeklyQuestsModule:Enable()
    -- Create module header
    if not self.headerCreated then
        TMH:CreateModuleHeader("weekly", "Weekly")
        self.headerCreated = true
    end
    
    self:Update()
    
    -- Register for quest-related events
    TMH:RegisterEvent("QUEST_TURNED_IN", function() self:Update() end)
    TMH:RegisterEvent("QUEST_LOG_UPDATE", function() self:Update() end)
    TMH:RegisterEvent("UNIT_QUEST_LOG_CHANGED", function() self:Update() end)
    
    -- Start update timer
    self.updateTimer = TMH:ScheduleRepeatingTimer(function() self:Update() end, self.updateInterval)
end

function WeeklyQuestsModule:Disable()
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
        TMH:RemoveProgressBar("header_weekly")
        self.headerCreated = false
    end
end

function WeeklyQuestsModule:Update()
    if not TMH.db.modules.weekly.enabled then
        return
    end
    
    local currentTime = GetTime()
    if currentTime - self.lastUpdate < 1 then -- Throttle to once per second
        return
    end
    self.lastUpdate = currentTime
    
    -- Get current day of week (1=Sunday, 2=Monday, ..., 7=Saturday)
    local calendarTime = C_DateAndTime.GetCurrentCalendarTime()
    local dayOfWeek = calendarTime.weekday
    
    -- Track which bars should be visible
    local visibleBars = {}
    
    -- Get dynamically sorted quest keys
    local sortedQuestKeys = GetSortedQuestKeys()
    
    for _, questKey in ipairs(sortedQuestKeys) do
        local questData = WEEKLY_QUESTS[questKey]
        -- Check if this quest is enabled in config (default to true if not set)
        local isEnabled = TMH.db.modules.weekly[questKey]
        if isEnabled == nil then
            isEnabled = true
        end
        
        if isEnabled then
            local shouldShow = true
            
            -- Skip weekend events during weekdays if hideWeekends is enabled
            if questData.isWeekend and TMH.db.modules.weekly.hideWeekends then
                if dayOfWeek > 1 and dayOfWeek < 7 then -- Monday-Friday
                    self:RemoveBar("weekly_" .. questKey)
                    shouldShow = false
                end
            end
            
            if shouldShow then
                -- Check quest completion
                local completed = 0
                local activeBossName = nil
                
                for _, questID in ipairs(questData.questIDs) do
                    if C_QuestLog.IsQuestFlaggedCompleted(questID) then
                        completed = completed + 1
                        
                        -- Track which world boss is active
                        if questKey == "worldBoss" and questData.bossNames[questID] then
                            activeBossName = questData.bossNames[questID]
                        end
                    end
                    
                    -- For world bosses, also check if task quest is active
                    if questKey == "worldBoss" then
                        if C_TaskQuest.IsActive(questID) then
                            if not activeBossName and questData.bossNames[questID] then
                                activeBossName = questData.bossNames[questID]
                            end
                        end
                    end
                end
                
                local isComplete = completed >= questData.required
                
                -- Skip if complete and hideComplete is enabled
                if not (isComplete and TMH.db.modules.weekly.hideComplete) then
                    -- Create/update bar
                    local barId = "weekly_" .. questKey
                    visibleBars[barId] = true
                    
                    local bar = self.activeBars[barId]
                    if not bar then
                        bar = TMH:CreateProgressBar(barId, questData.name, questData.color)
                        self.activeBars[barId] = bar
                    end
                    
                    -- Build info text
                    local info = ""
                    if questData.showProgress then
                        -- Show progress for multi-quest activities
                        if isComplete then
                            info = "|cFFaad371" .. completed .. "/" .. questData.required .. "|r"
                        else
                            info = completed .. "/" .. questData.required
                        end
                    elseif questKey == "worldBoss" and activeBossName then
                        -- Show boss name for world boss
                        if isComplete then
                            info = "|cFFaad371" .. activeBossName .. "|r"
                        else
                            info = activeBossName
                        end
                    elseif isComplete then
                        -- Show green checkmark or completion indicator
                        info = "|cFFaad371✓|r"
                    end
                    
                    -- Update bar
                    bar:UpdateProgress(100, questData.name, info, questData.color)
                else
                    self:RemoveBar("weekly_" .. questKey)
                end
            end
        else
            -- Remove bar if disabled
            self:RemoveBar("weekly_" .. questKey)
        end
    end
    
    -- Remove any bars that should no longer be visible
    for barId, _ in pairs(self.activeBars) do
        if not visibleBars[barId] then
            self:RemoveBar(barId)
        end
    end
end

function WeeklyQuestsModule:RemoveBar(barId)
    if self.activeBars[barId] then
        TMH:RemoveProgressBar(barId)
        self.activeBars[barId] = nil
    end
end

function WeeklyQuestsModule:GetStatus()
    local count = 0
    for _ in pairs(self.activeBars) do
        count = count + 1
    end
    return string.format("Tracking %d weekly activities", count)
end

-- Register the module with the main addon
TMH:RegisterModule("weekly", WeeklyQuestsModule)


local function RegisterConfig()
    if not TMH.ConfigUI then
        TMH:Print("ConfigUI not loaded yet for WeeklyQuestsModule")
        return
    end
    
    TMH.ConfigUI:RegisterModuleCheckbox("weekly", "Weekly Activities", "Track weekly quests and activities", true)
    
    TMH.ConfigUI:RegisterModuleConfig("weekly", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Weekly Activities")
        TMH.ConfigUI.subcategories.weekly = category
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
        
        -- Hide completed
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.weekly.hideComplete",
                Settings.VarType.Boolean, "Hide Completed", true,
                function() return TMH.db.modules.weekly.hideComplete end,
                function(value)
                    TMH.db.modules.weekly.hideComplete = value
                    if TMH.activeModules.weekly then TMH.activeModules.weekly:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Hide weekly activities after completion")
        end
        
        -- Hide weekends
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.weekly.hideWeekends",
                Settings.VarType.Boolean, "Hide Weekend Events", true,
                function() return TMH.db.modules.weekly.hideWeekends end,
                function(value)
                    TMH.db.modules.weekly.hideWeekends = value
                    if TMH.activeModules.weekly then TMH.activeModules.weekly:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Hide weekend events during weekdays (Mon-Fri)")
        end
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Activities"))
        
        -- Generate weekly quests dynamically from data.lua
        if TMH.Data.WeeklyQuests then
            for questKey, questData in pairs(TMH.Data.WeeklyQuests) do
            local setting = Settings.RegisterProxySetting(category, 
                "TamukosMidnightHelper.modules.weekly.quests." .. questKey,
                Settings.VarType.Boolean, questData.name, true,
                function() return TMH.db.modules.weekly.quests[questKey] end,
                function(value)
                    TMH.db.modules.weekly.quests[questKey] = value
                    if TMH.activeModules.weekly then TMH.activeModules.weekly:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track " .. questData.name)
            end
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

