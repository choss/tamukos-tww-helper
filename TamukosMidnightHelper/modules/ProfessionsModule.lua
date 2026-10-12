local addonName, addon = ...
local TMH = TamukosMidnightHelper

--[[
===============================================================================
PROFESSIONS MODULE
===============================================================================
Tracks weekly profession knowledge sources in Midnight for the player's
two professions.

The activities per profession are listed in TMH.Data.Professions (data.lua).
Every activity belongs to a group that can be switched on or off:
- treatise: Midnight Treatise (crafted by scribes, once per week)
- weekly:   profession trainer weekly quest
- drops:    weekly knowledge drops (crafting drops, gathering, disenchanting)
- dmf:      Darkmoon Faire profession quest (monthly)

Features:
- Quest completion tracking via C_QuestLog.IsQuestFlaggedCompleted
- Progress for multi-quest activities (e.g. Drops 1/2)
- Hide completed activities option
- Per-profession ignore list
- Abbreviated profession names (AL, BS, EN, EG, HB, IS, JC, LW, MN, SK, TL)

Author: Tamuko
Version: 2.0
===============================================================================
--]]

local ProfessionsModule = {}

local PROFESSION_LIST = TMH.Data.Professions or {}
local UPDATE_INTERVAL = 5

-- skillLineID -> profession data
local PROFESSIONS = {}
for index, prof in ipairs(PROFESSION_LIST) do
    prof.order = index
    PROFESSIONS[prof.skillLineID] = prof
end

-- Activity groups (setting key = activity.type)
local ACTIVITY_GROUPS = {
    {key = "treatise", name = "Treatises", description = "Track the weekly Midnight Treatise",
     color = {r = 0.988, g = 0.953, b = 0.306, a = 0.8}},   -- Yellow
    {key = "weekly", name = "Trainer Weekly Quests", description = "Track the weekly profession trainer quest",
     color = {r = 0.863, g = 0.361, b = 0.384, a = 0.8}},   -- Red
    {key = "drops", name = "Knowledge Drops", description = "Track weekly knowledge drops from crafting, gathering and disenchanting",
     color = {r = 0.349, g = 0.776, b = 0.710, a = 0.8}},   -- Teal
    {key = "dmf", name = "Darkmoon Faire Quests", description = "Track the Darkmoon Faire profession quest",
     color = {r = 0.682, g = 0.282, b = 0.788, a = 0.8}},   -- Purple
}
local GROUP_COLORS = {}
for _, group in ipairs(ACTIVITY_GROUPS) do
    GROUP_COLORS[group.key] = group.color
end

function ProfessionsModule:Initialize()
    self.activeBars = {}
    self.headerCreated = false
    self.playerProfessions = {}
end

function ProfessionsModule:Enable()
    if not self.headerCreated then
        TMH:CreateModuleHeader("professions", "Professions")
        self.headerCreated = true
    end

    local profConfig = TMH.db.modules.professions
    if type(profConfig.ignoredProfessions) ~= "table" then
        profConfig.ignoredProfessions = {}
    end

    TMH:RegisterEvent("QUEST_TURNED_IN", function() self:Update() end)
    TMH:RegisterEvent("QUEST_LOG_UPDATE", function() self:Update() end)
    TMH:RegisterEvent("SKILL_LINES_CHANGED", function()
        self:UpdatePlayerProfessions()
        self:Update()
    end)

    self:UpdatePlayerProfessions()
    self:Update()
    self.updateTimer = TMH:ScheduleRepeatingTimer(function() self:Update() end, UPDATE_INTERVAL)
end

function ProfessionsModule:Disable()
    if self.updateTimer then
        TMH:CancelTimer(self.updateTimer)
        self.updateTimer = nil
    end

    for barId in pairs(self.activeBars) do
        TMH:RemoveProgressBar(barId)
    end
    self.activeBars = {}

    if self.headerCreated then
        TMH:RemoveProgressBar("header_professions")
        self.headerCreated = false
    end
end

function ProfessionsModule:UpdatePlayerProfessions()
    self.playerProfessions = {}

    local prof1, prof2 = GetProfessions()
    for _, profIndex in ipairs({prof1, prof2}) do
        if profIndex then
            -- 7th return value is the base profession skill line (e.g. 171 Alchemy)
            local skillLine = select(7, GetProfessionInfo(profIndex))
            if skillLine and PROFESSIONS[skillLine] then
                self.playerProfessions[skillLine] = true
            end
        end
    end
end

function ProfessionsModule:Update()
    local profConfig = TMH.db.modules.professions
    if not profConfig.enabled then
        return
    end

    local visibleBars = {}

    for skillLine in pairs(self.playerProfessions) do
        local prof = PROFESSIONS[skillLine]
        if not profConfig.ignoredProfessions[tostring(skillLine)] then
            for i, activity in ipairs(prof.activities) do
                if profConfig[activity.type] then
                    local completed = 0
                    for _, questID in ipairs(activity.questIDs) do
                        if C_QuestLog.IsQuestFlaggedCompleted(questID) then
                            completed = completed + 1
                        end
                    end
                    local isComplete = completed >= activity.required

                    if not (isComplete and profConfig.hideComplete) then
                        local barId = "prof_" .. skillLine .. "_" .. i
                        visibleBars[barId] = true

                        local color = GROUP_COLORS[activity.type]
                        local bar = self.activeBars[barId]
                        if not bar then
                            bar = TMH:CreateProgressBar(barId, "", color, prof.order * 100 + i)
                            self.activeBars[barId] = bar
                        end

                        local leftText = prof.abbr .. " - " .. activity.label
                        local rightText = ""
                        if activity.required > 1 then
                            rightText = completed .. "/" .. activity.required
                            if isComplete then
                                rightText = "|cFFaad371" .. rightText .. "|r"
                            end
                        elseif isComplete then
                            rightText = "|cFFaad371✓|r"
                        end

                        bar:UpdateProgress(100, leftText, rightText, color)
                    end
                end
            end
        end
    end

    for barId in pairs(self.activeBars) do
        if not visibleBars[barId] then
            self:RemoveBar(barId)
        end
    end
end

function ProfessionsModule:RemoveBar(barId)
    if self.activeBars[barId] then
        TMH:RemoveProgressBar(barId)
        self.activeBars[barId] = nil
    end
end

function ProfessionsModule:GetStatus()
    local count = 0
    for _ in pairs(self.activeBars) do
        count = count + 1
    end
    return string.format("Tracking %d profession activities", count)
end

-- Register the module with the main addon
TMH:RegisterModule("professions", ProfessionsModule)


local function RegisterConfig()
    if not TMH.ConfigUI then
        TMH:Print("ConfigUI not loaded yet for ProfessionsModule")
        return
    end

    TMH.ConfigUI:RegisterModuleCheckbox("professions", "Professions", "Track weekly profession knowledge sources", true)

    TMH.ConfigUI:RegisterModuleConfig("professions", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Professions")
        TMH.ConfigUI.subcategories.professions = category

        local function Refresh()
            if TMH.activeModules.professions then TMH.activeModules.professions:Update() end
        end

        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))

        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.professions.hideComplete",
                Settings.VarType.Boolean, "Hide Completed", false,
                function() return TMH.db.modules.professions.hideComplete end,
                function(value)
                    TMH.db.modules.professions.hideComplete = value
                    Refresh()
                end
            )
            Settings.CreateCheckbox(category, setting, "Hide completed profession activities")
        end

        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Activities"))

        for _, group in ipairs(ACTIVITY_GROUPS) do
            local key = group.key
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.professions." .. key,
                Settings.VarType.Boolean, group.name, TMH.Defaults.modules.professions[key] == true,
                function() return TMH.db.modules.professions[key] end,
                function(value)
                    TMH.db.modules.professions[key] = value
                    Refresh()
                end
            )
            Settings.CreateCheckbox(category, setting, group.description)
        end

        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Professions"))

        for _, prof in ipairs(PROFESSION_LIST) do
            local key = tostring(prof.skillLineID)
            local setting = Settings.RegisterProxySetting(category,
                "TamukosMidnightHelper.modules.professions.ignoredProfessions." .. key,
                Settings.VarType.Boolean, prof.name, true,
                function() return not TMH.db.modules.professions.ignoredProfessions[key] end,
                function(value)
                    TMH.db.modules.professions.ignoredProfessions[key] = (not value) or nil
                    Refresh()
                end
            )
            Settings.CreateCheckbox(category, setting, "Show " .. prof.name .. " when your character has it")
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
