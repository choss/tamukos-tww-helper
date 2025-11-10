local addonName, addon = ...
local THH = TamukosTwwHelper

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

-- Ordered list of weekly quest keys (defines display order)
local WEEKLY_QUEST_ORDER = {
    "adventureCache",
    "awakenMachine",
    "fishingDerby",
    "rollinDeep",
    "spreadLight",
    "theaterTroupe",
    "underworldOperative",
    "weeklyDungeon",
    "worldBoss",
    "worldSoul"
}

-- Weekly quest database with quest IDs and metadata
local WEEKLY_QUESTS = {
    adventureCache = {
        name = "Adventurer's Cache",
        questIDs = {84736, 84737, 84738, 84739},
        required = 4,
        showProgress = true,
        isWeekend = false,
        color = THH.Config:GetColorTable("modules", "pvp_weekly")
    },
    
    awakenMachine = {
        name = "Awaken the Machine",
        questIDs = {83333},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = THH.Config:GetColorTable("modules", "awakening_machine")
    },
    
    fishingDerby = {
        name = "Hallowfall Fishing Derby",
        questIDs = {83529, 83530, 83531, 83532, 82778},
        required = 1,
        showProgress = false,
        isWeekend = true,
        color = THH.Config:GetColorTable("modules", "worldsoul_weekly")
    },
    
    rollinDeep = {
        name = "Rollin' Down in the Deeps",
        questIDs = {82946},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = THH.Config:GetColorTable("modules", "rollin_down")
    },
    
    spreadLight = {
        name = "Spreading The Light",
        questIDs = {76586},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = THH.Config:GetColorTable("modules", "spreading_the_light")
    },
    
    theaterTroupe = {
        name = "Theater Troupe",
        questIDs = {83240},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = THH.Config:GetColorTable("modules", "delves")
    },
    
    underworldOperative = {
        name = "Underworld Operative",
        questIDs = {80670, 80671, 80672},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = THH.Config:GetColorTable("modules", "archives")
    },
    
    weeklyDungeon = {
        name = "Weekly Dungeon",
        questIDs = {83443, 83457, 83458, 83459, 83460},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = THH.Config:GetColorTable("modules", "dungeon_weekly")
    },
    
    worldBoss = {
        name = "World Boss",
        questIDs = {82653, 81653, 81630, 81624},
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = THH.Config:GetColorTable("modules", "severed_threads"),
        bossNames = {
            [82653] = "Aggregation of Horrors",
            [81653] = "Shurrai",
            [81630] = "Kordac",
            [81624] = "Orta"
        }
    },
    
    worldSoul = {
        name = "World Soul",
        questIDs = {
            82452, 82483, 82659, 82482, 82511, 82489, 82495, 82493, 82516, 82490, 82512,
            82510, 82485, 82491, 82509, 82453, 82501, 82486, 82494, 82502, 82500, 82487,
            82488, 82492, 82499, 82506, 82503, 82508, 82504, 82505, 82507, 82497, 82496, 82498
        },
        required = 1,
        showProgress = false,
        isWeekend = false,
        color = {r = 0.043, g = 0.714, b = 0.804, a = 0.8}  -- Cyan
    }
}

function WeeklyQuestsModule:Initialize()
    self.activeBars = {}
    self.lastUpdate = 0
    self.updateInterval = 5 -- Update every 5 seconds
    self.headerCreated = false
end

function WeeklyQuestsModule:Enable()
    -- Create module header
    if not self.headerCreated then
        THH:CreateModuleHeader("weekly", "Weekly")
        self.headerCreated = true
    end
    
    self:Update()
    
    -- Register for quest-related events
    THH:RegisterEvent("QUEST_TURNED_IN", function() self:Update() end)
    THH:RegisterEvent("QUEST_LOG_UPDATE", function() self:Update() end)
    THH:RegisterEvent("UNIT_QUEST_LOG_CHANGED", function() self:Update() end)
    
    -- Start update timer
    self.updateTimer = THH:ScheduleRepeatingTimer(function() self:Update() end, self.updateInterval)
end

function WeeklyQuestsModule:Disable()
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
        THH:RemoveProgressBar("header_weekly")
        self.headerCreated = false
    end
end

function WeeklyQuestsModule:Update()
    if not THH.db.modules.weekly.enabled then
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
    
    for _, questKey in ipairs(WEEKLY_QUEST_ORDER) do
        local questData = WEEKLY_QUESTS[questKey]
        -- Check if this quest is enabled in config
        if THH.db.modules.weekly[questKey] then
            local shouldShow = true
            
            -- Skip weekend events during weekdays if hideWeekends is enabled
            if questData.isWeekend and THH.db.modules.weekly.hideWeekends then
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
                if not (isComplete and THH.db.modules.weekly.hideComplete) then
                    -- Create/update bar
                    local barId = "weekly_" .. questKey
                    visibleBars[barId] = true
                    
                    local bar = self.activeBars[barId]
                    if not bar then
                        bar = THH:CreateProgressBar(barId, questData.name, questData.color)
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
        THH:RemoveProgressBar(barId)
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
THH:RegisterModule("weekly", WeeklyQuestsModule)
