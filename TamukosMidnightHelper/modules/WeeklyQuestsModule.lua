local addonName, addon = ...
local TMH = TamukosMidnightHelper

--[[
===============================================================================
WEEKLY QUESTS MODULE
===============================================================================
Tracks completion status of weekly quests and activities in Midnight.
The activities are listed in TMH.Data.WeeklyQuests (data.lua).

Features:
- Quest completion tracking via C_QuestLog.IsQuestFlaggedCompleted
- Shows which variant is active for rotating weeklies
  (Midnight weekly quest, world boss)
- Progress for multi-quest activities (Special Assignments)
- Optional weekend-only filtering (activities marked isWeekend)
- Hide completed quests option
- Color-coded bars per activity type

Author: Tamuko
Version: 2.0
===============================================================================
--]]

local WeeklyQuestsModule = {}

-- Get weekly quest database from TMH.Data
local WEEKLY_QUESTS = TMH.Data.WeeklyQuests or {}
local UPDATE_INTERVAL = 5
local DONE = "|cFFaad371%s|r"

-- Build sorted list of quest keys based on sortOrder (manual first, then by name)
local function GetSortedQuestKeys()
    local questList = {}
    for questKey, questData in pairs(WEEKLY_QUESTS) do
        table.insert(questList, {
            key = questKey,
            sortOrder = questData.sortOrder,
            name = questData.name
        })
    end

    table.sort(questList, function(a, b)
        if a.sortOrder and b.sortOrder then
            return a.sortOrder < b.sortOrder
        elseif a.sortOrder then
            return true  -- Items with sortOrder come first
        elseif b.sortOrder then
            return false
        else
            return a.name < b.name
        end
    end)

    local keys = {}
    for _, item in ipairs(questList) do
        table.insert(keys, item.key)
    end
    return keys
end

local SORTED_KEYS = GetSortedQuestKeys()

local function HasWeekendActivities()
    for _, questData in pairs(WEEKLY_QUESTS) do
        if questData.isWeekend then return true end
    end
    return false
end

function WeeklyQuestsModule:Initialize()
    self.activeBars = {}
    self.headerCreated = false
end

function WeeklyQuestsModule:Enable()
    if not self.headerCreated then
        TMH:CreateModuleHeader("weekly", "Weekly")
        self.headerCreated = true
    end

    TMH:RegisterEvent("QUEST_TURNED_IN", function() self:Update() end)
    TMH:RegisterEvent("QUEST_LOG_UPDATE", function() self:Update() end)
    TMH:RegisterEvent("UNIT_QUEST_LOG_CHANGED", function() self:Update() end)

    self:Update()
    self.updateTimer = TMH:ScheduleRepeatingTimer(function() self:Update() end, UPDATE_INTERVAL)
end

function WeeklyQuestsModule:Disable()
    if self.updateTimer then
        TMH:CancelTimer(self.updateTimer)
        self.updateTimer = nil
    end

    for barId in pairs(self.activeBars) do
        TMH:RemoveProgressBar(barId)
    end
    self.activeBars = {}

    if self.headerCreated then
        TMH:RemoveProgressBar("header_weekly")
        self.headerCreated = false
    end
end

-- Completed count and the name of the active variant (if the activity has variant names)
function WeeklyQuestsModule:GetQuestState(questData)
    local variantNames = questData.questNames or questData.bossNames
    local completed = 0
    local activeName, completedName

    for _, questID in ipairs(questData.questIDs) do
        local name = variantNames and variantNames[questID]
        if C_QuestLog.IsQuestFlaggedCompleted(questID) then
            completed = completed + 1
            completedName = completedName or name
        elseif name and not activeName then
            -- Picked up, or (world bosses) the boss world quest is up this week
            if C_QuestLog.IsOnQuest(questID) or C_TaskQuest.IsActive(questID) then
                activeName = name
            end
        end
    end

    return completed, completedName or activeName
end

function WeeklyQuestsModule:Update()
    local config = TMH.db.modules.weekly
    if not config.enabled then
        return
    end

    -- Day of week (1=Sunday, 2=Monday, ..., 7=Saturday)
    local dayOfWeek = C_DateAndTime.GetCurrentCalendarTime().weekday
    local isWeekday = dayOfWeek > 1 and dayOfWeek < 7

    local visibleBars = {}

    for _, questKey in ipairs(SORTED_KEYS) do
        local questData = WEEKLY_QUESTS[questKey]
        local isEnabled = config.quests[questKey] ~= false
        local hiddenWeekend = questData.isWeekend and config.hideWeekends and isWeekday

        if isEnabled and not hiddenWeekend then
            local completed, variantName = self:GetQuestState(questData)
            local isComplete = completed >= questData.required

            if not (isComplete and config.hideComplete) then
                local barId = "weekly_" .. questKey
                visibleBars[barId] = true

                local bar = self.activeBars[barId]
                if not bar then
                    bar = TMH:CreateProgressBar(barId, questData.name, questData.color, questData.sortOrder)
                    self.activeBars[barId] = bar
                end

                local info = ""
                if questData.showProgress then
                    info = completed .. "/" .. questData.required
                elseif variantName then
                    info = variantName
                end
                if isComplete then
                    info = DONE:format(info ~= "" and info or "✓")
                end

                bar:UpdateProgress(100, questData.name, info, questData.color)
            end
        end
    end

    -- Remove any bars that should no longer be visible
    for barId in pairs(self.activeBars) do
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

    TMH.ConfigUI:RegisterModuleCheckbox("weekly", "Weekly Activities", "Track Midnight weekly quests and activities", true)

    TMH.ConfigUI:RegisterModuleConfig("weekly", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Weekly Activities")
        TMH.ConfigUI.subcategories.weekly = category

        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))

        -- Hide completed
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.weekly.hideComplete",
                Settings.VarType.Boolean, "Hide Completed", false,
                function() return TMH.db.modules.weekly.hideComplete end,
                function(value)
                    TMH.db.modules.weekly.hideComplete = value
                    if TMH.activeModules.weekly then TMH.activeModules.weekly:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Hide weekly activities after completion")
        end

        -- Hide weekends (only when data.lua has weekend-only activities)
        if HasWeekendActivities() then
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.weekly.hideWeekends",
                Settings.VarType.Boolean, "Hide Weekend Events", false,
                function() return TMH.db.modules.weekly.hideWeekends end,
                function(value)
                    TMH.db.modules.weekly.hideWeekends = value
                    if TMH.activeModules.weekly then TMH.activeModules.weekly:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Hide weekend events during weekdays (Mon-Fri)")
        end

        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Activities"))

        for _, questKey in ipairs(SORTED_KEYS) do
            local questData = WEEKLY_QUESTS[questKey]
            local setting = Settings.RegisterProxySetting(category,
                "TamukosMidnightHelper.modules.weekly.quests." .. questKey,
                Settings.VarType.Boolean, questData.name, true,
                function() return TMH.db.modules.weekly.quests[questKey] ~= false end,
                function(value)
                    TMH.db.modules.weekly.quests[questKey] = value
                    if TMH.activeModules.weekly then TMH.activeModules.weekly:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track " .. questData.name)
        end
    end)
end

-- Wait for ADDON_LOADED to ensure ConfigUI is available
local f = CreateFrame("Frame")
f:RegisterEvent("ADDON_LOADED")
f:SetScript("OnEvent", function(_, event, loadedAddon)
    if loadedAddon == "TamukosMidnightHelper" then
        RegisterConfig()
        f:UnregisterEvent("ADDON_LOADED")
    end
end)
