local addonName, addon = ...
local TMH = TamukosMidnightHelper

--[[
===============================================================================
TIMER MODULE - EVENT TIMERS
===============================================================================
Shows Midnight's scheduled world events (Saltheril's Soiree, Stormarion Assault,
Abundance, Curse Surge, ...) with a countdown to the next start or the time left
while an event is active.

Schedule data comes from the game's event scheduler (C_EventScheduler), the same
source as the world map's Events list. That gives exact start/end times for the
player's region, so no hardcoded per-region epochs are needed.

TMH.Data.Timers groups the scheduler's map POIs into named events, provides the
setting toggles and sort order. Events the data doesn't know about are shown
under their own name when "Show Other Events" is on.

Features:
- Active events with time remaining, upcoming events with a countdown
- Hide events whose rewards were already claimed (game-provided flag)
- Optional sound alert shortly before an event starts
- 1-second updates

Author: Tamuko
Version: 2.0
===============================================================================
--]]

local TimerModule = {}

local TIMERS = TMH.Data.Timers or {}
local ALERT_SECONDS = 300          -- same lead time as the game's own event reminders
local COUNTDOWN_WINDOW = 3600      -- upcoming bars fill up over the last hour before start
local REQUEST_INTERVAL = 60        -- how often to ask the game for schedule data while it has none

-- POI ID -> timer key lookup
local POI_TO_KEY = {}
for key, timer in pairs(TIMERS) do
    for _, poiID in ipairs(timer.poiIDs or {}) do
        POI_TO_KEY[poiID] = key
    end
end

-- "curseSurge" -> "curse_surge" (theme color key)
local function ColorKey(key)
    return (key:gsub("(%u)", function(c) return "_" .. c:lower() end))
end

local function GetEventColor(key)
    if TIMERS[key] then
        return TMH.Config:GetColorTable("modules", ColorKey(key))
    end
    return TMH.Config:GetColorTable("modules", "other_event")
end

-- Name of an event POI as the game shows it
local function GetPOIName(areaPoiID)
    local uiMapID = C_EventScheduler.GetEventUiMapID and C_EventScheduler.GetEventUiMapID(areaPoiID)
    if uiMapID then
        local info = C_AreaPoiInfo.GetAreaPOIInfo(uiMapID, areaPoiID)
        if info and info.name then
            return info.name
        end
    end
    return "Event " .. areaPoiID
end

function TimerModule:Initialize()
    self.updateTimer = nil
    self.activeBars = {}
    self.alerted = {}          -- [eventKey .. startTime] = true, one alert per occurrence
    self.lastRequest = 0
    self.headerCreated = false
end

function TimerModule:Enable()
    if not self.headerCreated then
        TMH:CreateModuleHeader("activities", "Events")
        self.headerCreated = true
    end

    TMH:RegisterEvent("EVENT_SCHEDULER_UPDATE", function() self:Update() end)
    TMH:RegisterEvent("AREA_POIS_UPDATED", function() self:Update() end)
    TMH:RegisterEvent("PLAYER_ENTERING_WORLD", function() self:RequestSchedule(true) end)

    self:RequestSchedule(true)
    self:Update()
    -- Update every second for a smooth countdown
    self.updateTimer = TMH:ScheduleRepeatingTimer(function() self:Update() end, 1)
end

function TimerModule:Disable()
    if self.updateTimer then
        TMH:CancelTimer(self.updateTimer)
        self.updateTimer = nil
    end

    for key in pairs(self.activeBars) do
        TMH:RemoveProgressBar("timer_" .. key)
    end
    self.activeBars = {}

    if self.headerCreated then
        TMH:RemoveProgressBar("header_activities")
        self.headerCreated = false
    end
end

function TimerModule:RequestSchedule(force)
    if not (C_EventScheduler and C_EventScheduler.RequestEvents) then return end
    local now = GetTime()
    if force or now - self.lastRequest >= REQUEST_INTERVAL then
        self.lastRequest = now
        C_EventScheduler.RequestEvents()
    end
end

-- Collect one entry per event key: the active occurrence, or the next one
function TimerModule:CollectEvents(now, config)
    local events = {}

    for _, info in ipairs(C_EventScheduler.GetScheduledEvents() or {}) do
        if info.endTime and info.endTime > now then
            local key = POI_TO_KEY[info.areaPoiID]
            if not key and config.showOther then
                key = "poi" .. info.areaPoiID
            end
            -- Keep the occurrence that started first: the active one, else the next one
            local existing = key and events[key]
            if key and (not existing or info.startTime < existing.startTime) then
                events[key] = {
                    key = key,
                    areaPoiID = info.areaPoiID,
                    startTime = info.startTime,
                    endTime = info.endTime,
                    rewardsClaimed = info.rewardsClaimed,
                }
            end
        end
    end

    -- Ongoing events have no times attached; show them if nothing better is known
    for _, info in ipairs(C_EventScheduler.GetOngoingEvents() or {}) do
        local key = POI_TO_KEY[info.areaPoiID]
        if not key and config.showOther then
            key = "poi" .. info.areaPoiID
        end
        if key and not events[key] then
            events[key] = {
                key = key,
                areaPoiID = info.areaPoiID,
                ongoing = true,
                rewardsClaimed = info.rewardsClaimed,
            }
        end
    end

    return events
end

function TimerModule:Update()
    local config = TMH.db.modules.activities
    if not config.enabled then
        return
    end

    if not (C_EventScheduler and C_EventScheduler.GetScheduledEvents) then
        return  -- client without an event scheduler
    end

    if C_EventScheduler.HasData and not C_EventScheduler.HasData() then
        self:RequestSchedule(false)
        return  -- keep the current bars until data arrives
    end

    local now = time()
    local events = self:CollectEvents(now, config)
    local visible = {}

    for key, event in pairs(events) do
        local timerData = TIMERS[key]
        local enabled = config[key] ~= false
        local hideClaimed = config.hideCompleted and event.rewardsClaimed

        if enabled and not hideClaimed then
            visible[key] = true
            self:UpdateEventBar(key, timerData, event, now, config)
        end
    end

    -- Remove bars for events that ended, were hidden or disabled
    for key in pairs(self.activeBars) do
        if not visible[key] then
            TMH:RemoveProgressBar("timer_" .. key)
            self.activeBars[key] = nil
        end
    end
end

function TimerModule:UpdateEventBar(key, timerData, event, now, config)
    local name = timerData and timerData.name or GetPOIName(event.areaPoiID)
    local color = GetEventColor(key)
    local sortOrder = timerData and timerData.sortOrder or 100

    local barId = "timer_" .. key
    local bar = self.activeBars[key]
    if not bar then
        bar = TMH:CreateProgressBar(barId, name, color, sortOrder)
        self.activeBars[key] = bar
    end

    local progress, status
    local isActive = false
    if event.ongoing then
        progress = 100
        status = "|cFF00FF00Ongoing|r"
        isActive = true
    elseif now >= event.startTime then
        -- Active: bar shows how much of the event has passed
        isActive = true
        local duration = math.max(1, event.endTime - event.startTime)
        progress = ((now - event.startTime) / duration) * 100
        status = "|cFF00FF00Active|r " .. self:FormatTime(event.endTime - now)
    else
        -- Upcoming: bar fills up during the last hour before the start
        local untilStart = event.startTime - now
        progress = (1 - math.min(untilStart, COUNTDOWN_WINDOW) / COUNTDOWN_WINDOW) * 100
        status = self:FormatTime(untilStart)
    end

    if event.rewardsClaimed then
        status = status .. " |cFFaad371✓|r"
    end

    bar:UpdateProgress(progress, name, status, color)

    -- Alert shortly before the start (once per occurrence)
    local alertsCfg = config.eventAlerts or {}
    local shouldAlert = alertsCfg[key] and not isActive and event.startTime
        and (event.startTime - now) <= ALERT_SECONDS
    if shouldAlert then
        local occurrence = key .. ":" .. event.startTime
        if not self.alerted[occurrence] then
            self.alerted[occurrence] = true
            self:PlayAlertSound()
            TMH:Print(string.format("%s starts in %s!", name, self:FormatTime(event.startTime - now)), true)
        end
    end
    bar:SetGlow(shouldAlert and true or false)
end

function TimerModule:PlayAlertSound()
    if SOUNDKIT and SOUNDKIT.RAID_WARNING then
        PlaySound(SOUNDKIT.RAID_WARNING, "Master")
    end
end

function TimerModule:FormatTime(seconds)
    if not seconds or seconds <= 0 then
        return "0s"
    end

    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = math.floor(seconds % 60)

    if hours > 0 then
        return string.format("%dh %dm", hours, minutes)
    elseif minutes > 0 then
        return string.format("%dm %ds", minutes, secs)
    else
        return string.format("%ds", secs)
    end
end

function TimerModule:OnQuestComplete(event, questID)
    self:Update()
end

function TimerModule:OnQuestUpdate()
    self:Update()
end

-- Register the module with the main addon
TMH:RegisterModule("activities", TimerModule)

-- Timer keys sorted by sortOrder for the settings panel
local function SortedTimerKeys()
    local keys = {}
    for key in pairs(TIMERS) do
        table.insert(keys, key)
    end
    table.sort(keys, function(a, b)
        return (TIMERS[a].sortOrder or 99) < (TIMERS[b].sortOrder or 99)
    end)
    return keys
end

-- Register config UI
local function RegisterConfig()
    TMH.ConfigUI:RegisterModuleCheckbox(
        "activities",
        "Event Timers",
        "Track scheduled world events like Saltheril's Soiree and Stormarion Assault",
        true
    )

    TMH.ConfigUI:RegisterModuleConfig("activities", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Event Timers")
        TMH.ConfigUI.subcategories.activities = category

        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Events"))

        for _, timerKey in ipairs(SortedTimerKeys()) do
            local timerName = TIMERS[timerKey].name
            local setting = Settings.RegisterProxySetting(category,
                "TamukosMidnightHelper.modules.activities." .. timerKey,
                Settings.VarType.Boolean, timerName, true,
                function() return TMH.db.modules.activities[timerKey] ~= false end,
                function(value)
                    TMH.db.modules.activities[timerKey] = value
                    if TMH.activeModules.activities then TMH.activeModules.activities:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Show " .. timerName)
        end

        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.activities.showOther",
                Settings.VarType.Boolean, "Show Other Events", true,
                function() return TMH.db.modules.activities.showOther end,
                function(value)
                    TMH.db.modules.activities.showOther = value
                    if TMH.activeModules.activities then TMH.activeModules.activities:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Also show scheduled events that aren't in the list above")
        end

        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Alerts"))

        for _, timerKey in ipairs(SortedTimerKeys()) do
            local timerName = TIMERS[timerKey].name
            local setting = Settings.RegisterProxySetting(category,
                "TamukosMidnightHelper.modules.activities.eventAlerts." .. timerKey,
                Settings.VarType.Boolean, timerName .. " Alert", false,
                function() return TMH.db.modules.activities.eventAlerts[timerKey] == true end,
                function(value)
                    TMH.db.modules.activities.eventAlerts[timerKey] = value
                end
            )
            Settings.CreateCheckbox(category, setting, "Play a sound 5 minutes before " .. timerName .. " starts")
        end

        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))

        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.activities.hideCompleted",
                Settings.VarType.Boolean, "Hide Claimed Events", false,
                function() return TMH.db.modules.activities.hideCompleted end,
                function(value)
                    TMH.db.modules.activities.hideCompleted = value
                    if TMH.activeModules.activities then TMH.activeModules.activities:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Hide events whose rewards you already claimed")
        end
    end)
end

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
