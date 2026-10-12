local addonName, addon = ...
local TMH = TamukosMidnightHelper

--[[
===============================================================================
RARES MODULE
===============================================================================
Tracks rare spawn kills across the Midnight zones.
The rares and zones are listed in TMH.Data.Rares / TMH.Data.RareZones (data.lua).

Every rare has a kill-tracking quest (questID); most also have a once-per-week
reputation reward quest (weeklyQuestID). With "Weekly Reputation" on, a rare
counts as done once its weekly reward was earned.

Features:
- Per-zone grouping with optional zone headers
- Current zone filter
- Hide completed rares
- Coordinates and Ctrl + Left Click waypoints

Uses APIs:
- C_QuestLog.IsQuestFlaggedCompleted() for completion tracking
- C_Map.GetBestMapForUnit() for current zone detection

Author: Tamuko
Version: 2.0
===============================================================================
--]]

local RaresModule = {}

RaresModule.rares = TMH.Data.Rares or {}
RaresModule.zones = TMH.Data.RareZones or {}

local UPDATE_INTERVAL = 5
local ZONE_HEADER_COLOR = {r = 0.6, g = 0.6, b = 0.6, a = 0.8}

-- Rares in display order (manual sortOrder first, then zone, then name);
-- position = sortOrder for the bars so zone headers stay above their rares
local SORTED_RARES = {}
for _, rare in ipairs(RaresModule.rares) do
    table.insert(SORTED_RARES, rare)
end
table.sort(SORTED_RARES, function(a, b)
    if a.sortOrder and b.sortOrder then
        return a.sortOrder < b.sortOrder
    elseif a.sortOrder then
        return true
    elseif b.sortOrder then
        return false
    elseif a.zone ~= b.zone then
        return a.zone < b.zone
    else
        return a.name < b.name
    end
end)

function RaresModule:Initialize()
    self.activeBars = {}
    self.headerCreated = false
end

function RaresModule:Enable()
    if not self.headerCreated then
        TMH:CreateModuleHeader("rares", "Rare Spawns")
        self.headerCreated = true
    end

    TMH:RegisterEvent("QUEST_LOG_UPDATE", function() self:Update() end)
    TMH:RegisterEvent("ZONE_CHANGED", function() self:Update() end)
    TMH:RegisterEvent("ZONE_CHANGED_INDOORS", function() self:Update() end)
    TMH:RegisterEvent("ZONE_CHANGED_NEW_AREA", function() self:Update() end)

    self:Update()
    self.updateTimer = TMH:ScheduleRepeatingTimer(function() self:Update() end, UPDATE_INTERVAL)
end

function RaresModule:Disable()
    if self.updateTimer then
        TMH:CancelTimer(self.updateTimer)
        self.updateTimer = nil
    end

    for barId in pairs(self.activeBars) do
        TMH:RemoveProgressBar(barId)
    end
    self.activeBars = {}

    if self.headerCreated then
        TMH:RemoveProgressBar("header_rares")
        self.headerCreated = false
    end
end

function RaresModule:GetCurrentZone()
    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID then return nil end

    for zoneNum, zoneInfo in pairs(self.zones) do
        if zoneInfo.zoneID == mapID then
            return zoneNum
        end
    end

    return nil
end

-- Quest that decides "done": the weekly reputation quest when enabled and present
function RaresModule:GetTrackingQuest(rare)
    if TMH.db.modules.rares.weekly and rare.weeklyQuestID then
        return rare.weeklyQuestID
    end
    return rare.questID
end

function RaresModule:IsRareCompleted(rare)
    return C_QuestLog.IsQuestFlaggedCompleted(self:GetTrackingQuest(rare))
end

function RaresModule:SetWaypoint(rare)
    if not rare or not rare.x or not rare.y or not rare.zone then
        return
    end

    local zoneInfo = self.zones[rare.zone]
    if not zoneInfo or not C_Map.CanSetUserWaypointOnMap(zoneInfo.zoneID) then
        return
    end

    local point = UiMapPoint.CreateFromCoordinates(zoneInfo.zoneID, rare.x / 100, rare.y / 100)
    C_Map.SetUserWaypoint(point)
    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    TMH:Print(string.format("Waypoint set for %s at %.1f, %.1f", rare.name, rare.x, rare.y), true)
end

function RaresModule:ShowTooltip(frame, rare)
    GameTooltip:SetOwner(frame, "ANCHOR_RIGHT")
    GameTooltip:SetText(rare.name, 1, 1, 1)

    local zoneInfo = self.zones[rare.zone]
    if zoneInfo then
        GameTooltip:AddLine(string.format("Location: %s (%.1f, %.1f)", zoneInfo.name, rare.x, rare.y), 0.8, 0.8, 0.8, true)
    end

    local function StatusLine(label, questID)
        local done = C_QuestLog.IsQuestFlaggedCompleted(questID)
        GameTooltip:AddDoubleLine(label, done and "|cFF00FF00Done|r" or "|cFFFFFF00Not done|r", 1, 1, 1)
    end
    GameTooltip:AddLine(" ", 1, 1, 1)
    StatusLine("Killed", rare.questID)
    if rare.weeklyQuestID then
        StatusLine("Weekly reputation", rare.weeklyQuestID)
    end

    GameTooltip:AddLine(" ", 1, 1, 1)
    GameTooltip:AddLine(string.format("NPC ID: %d", rare.npcID), 0.6, 0.6, 0.6)
    GameTooltip:AddLine("Ctrl + Left Click to set waypoint", 0.5, 0.5, 0.5)
    GameTooltip:Show()
end

function RaresModule:Update()
    local config = TMH.db.modules.rares
    if not config.enabled then
        return
    end

    local currentZone = self:GetCurrentZone()
    local visibleBars = {}
    local completedColor = TMH.Config:GetColorTable("modules", "completed")
    local incompleteColor = TMH.Config:GetColorTable("modules", "incomplete")

    for position, rare in ipairs(SORTED_RARES) do
        if not config.currentZoneOnly or rare.zone == currentZone then
            local isCompleted = self:IsRareCompleted(rare)

            if not config.hideCompleted or not isCompleted then
                -- Zone header (one per zone, placed before the zone's first visible rare)
                local zoneInfo = self.zones[rare.zone]
                local zoneHeaderId = "rare_zone_" .. rare.zone
                if config.showZoneHeaders and zoneInfo and not visibleBars[zoneHeaderId] then
                    visibleBars[zoneHeaderId] = true
                    local zoneBar = self.activeBars[zoneHeaderId]
                    if not zoneBar then
                        zoneBar = TMH:CreateProgressBar(zoneHeaderId, zoneInfo.name, ZONE_HEADER_COLOR, position * 2 - 1)
                        self.activeBars[zoneHeaderId] = zoneBar
                    end
                    if zoneBar.sortOrder ~= position * 2 - 1 then
                        zoneBar.sortOrder = position * 2 - 1
                        TMH.needsReposition = true
                    end
                    zoneBar:UpdateProgress(100, zoneInfo.name, "")
                end

                local barId = "rare_" .. rare.npcID
                visibleBars[barId] = true

                local color = isCompleted and completedColor or incompleteColor
                local bar = self.activeBars[barId]
                if not bar then
                    bar = TMH:CreateProgressBar(barId, rare.name, color, position * 2)
                    self.activeBars[barId] = bar

                    bar.frame:SetScript("OnEnter", function(frame)
                        RaresModule:ShowTooltip(frame, rare)
                    end)
                    bar.frame:SetScript("OnLeave", function()
                        GameTooltip:Hide()
                    end)
                    bar.frame:SetScript("OnMouseUp", function(_, button)
                        if button == "LeftButton" and IsControlKeyDown() then
                            RaresModule:SetWaypoint(rare)
                        end
                    end)
                    bar.frame:EnableMouse(true)
                end

                local rightText = isCompleted and "|cFFaad371✓|r" or ""
                if config.showCoordinates then
                    rightText = rightText .. string.format(" %.1f, %.1f", rare.x, rare.y)
                end

                bar:UpdateProgress(100, rare.name, rightText, color)
            end
        end
    end

    for barId in pairs(self.activeBars) do
        if not visibleBars[barId] then
            TMH:RemoveProgressBar(barId)
            self.activeBars[barId] = nil
        end
    end
end

-- Register config UI
local function RegisterConfig()
    TMH.ConfigUI:RegisterModuleCheckbox(
        "rares",
        "Rare Spawns",
        "Track rare kills across the Midnight zones",
        true
    )

    TMH.ConfigUI:RegisterModuleConfig("rares", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Rare Spawns")
        TMH.ConfigUI.subcategories.rares = category

        local function AddCheckbox(key, name, default, tooltip)
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.rares." .. key,
                Settings.VarType.Boolean, name, default,
                function() return TMH.db.modules.rares[key] end,
                function(value)
                    TMH.db.modules.rares[key] = value
                    if TMH.activeModules.rares then TMH.activeModules.rares:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, tooltip)
        end

        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracking"))
        AddCheckbox("weekly", "Weekly Reputation", true,
            "Count a rare as done once its weekly reputation reward was earned (off: once its kill-tracking quest is flagged)")

        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
        AddCheckbox("hideCompleted", "Hide Completed", false, "Hide completed rare spawns")
        AddCheckbox("showZoneHeaders", "Show Zone Headers", true, "Show zone category headers")
        AddCheckbox("currentZoneOnly", "Current Zone Only", false, "Only show rares in your current zone")
        AddCheckbox("showCoordinates", "Show Coordinates", true, "Display coordinates on rare bars")
    end)
end

-- Register the module with the main addon
TMH:RegisterModule("rares", RaresModule)

-- Register config when ConfigUI is available
if TMH.ConfigUI then
    RegisterConfig()
else
    local frame = CreateFrame("Frame")
    frame:RegisterEvent("ADDON_LOADED")
    frame:SetScript("OnEvent", function(self, event, loadedAddon)
        if loadedAddon == addonName and TMH.ConfigUI then
            RegisterConfig()
            self:UnregisterAllEvents()
        end
    end)
end
