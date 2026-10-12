local addonName, addon = ...
local TMH = TamukosMidnightHelper

--[[
===============================================================================
TIMER MODULE - EVENT TIMERS
===============================================================================
Tracks time-based events like Beledar's Shadow and Theater Troupe with precise
region-based calculations and alert notifications.

Features:
- Multi-region support (NA, EU, KR, TW, CN) with auto-detection
- Quest completion tracking and hiding options
- Sound alerts and visual notifications
- Multi-language support (8 locales)
- 1-second update intervals for smooth countdown
- Manual timer offset adjustments

Events Tracked:
- Beledar's Shadow: 3-hour cycle, 30-min active period
- Theater Troupe: 1-hour cycle, 10-min active period

Author: Tamuko
Version: 1.0
===============================================================================
--]]

local TimerModule = {}

-- Localization support
local L = {
    ["enUS"] = {
        ["Beledar's Shadow"] = "Beledar's Shadow",
        ["Theater Troupe"] = "Theater Troupe",
        ["Activities"] = "Activities"
    },
    ["zhCN"] = {
        ["Beledar's Shadow"] = "贝雷达尔之影",
        ["Theater Troupe"] = "剧场巡演",
        ["Activities"] = "活动"
    },
    ["zhTW"] = {
        ["Beledar's Shadow"] = "巴雷達爾之影", 
        ["Theater Troupe"] = "劇團開演",
        ["Activities"] = "活動"
    },
    ["frFR"] = {
        ["Beledar's Shadow"] = "Ombre de Beledar",
        ["Theater Troupe"] = "Troupe de Théâtre",
        ["Activities"] = "Activités"
    },
    ["deDE"] = {
        ["Beledar's Shadow"] = "Beledars Schatten",
        ["Theater Troupe"] = "Die Theatertruppe",
        ["Activities"] = "Aktivitäten"
    },
    ["koKR"] = {
        ["Beledar's Shadow"] = "벨레다르의 그림자",
        ["Theater Troupe"] = "극단",
        ["Activities"] = "활동"
    },
    ["ruRU"] = {
        ["Beledar's Shadow"] = "Тень Беледара",
        ["Theater Troupe"] = "Театральная труппа",
        ["Activities"] = "Деятельности"
    }
}

-- Get localized text
local function GetLocalizedText(key)
    local locale = GetLocale()
    -- Check if we have localized data in TMH.Data
    for eventKey, eventData in pairs(TMH.Data.Timers) do
        if eventData.name[locale] and eventData.name[locale] == key or eventData.name.enUS == key then
            return eventData.name[locale] or eventData.name.enUS
        end
    end
    -- Fallback to local L table
    return (L[locale] and L[locale][key]) or L["enUS"][key] or key
end

-- Build event database dynamically from TMH.Data.Timers
local function BuildEventDatabase()
    local eventDatabase = {}
    
    for eventKey, timerData in pairs(TMH.Data.Timers) do
        -- Get localized name (fallback to enUS)
        local localizedName
        if type(timerData.name) == "table" then
            local locale = GetLocale()
            localizedName = timerData.name[locale] or timerData.name.enUS or timerData.name
        else
            localizedName = timerData.name
        end
        
        -- Get color (fallback to default if not found)
        local colorKey = eventKey:gsub("(%u)", function(c) return "_" .. c:lower() end):gsub("^_", "")
        local color = TMH.Config:GetColorTable("modules", colorKey) or {r = 0.5, g = 0.5, b = 0.5, a = 0.8}
        
        eventDatabase[eventKey] = {
            name = localizedName,
            questID = timerData.questID,
            questRequired = timerData.questRequired or 1,
            color = color,
            interval = timerData.interval,
            duration = timerData.duration,
            alertTime = timerData.alertTime or 900, -- Default 15 min
            epoch = timerData.epoch
        }
    end
    
    return eventDatabase
end

-- Build event database on load
local eventDatabase = BuildEventDatabase()

function TimerModule:Initialize()
    self.updateTimer = nil
    self.activeBars = {}
    self.alertSounds = {}
    self.headerCreated = false
    
    -- No explicit event registration needed - main addon handles them
end

function TimerModule:Enable()
    -- Create module header
    if not self.headerCreated then
        TMH:CreateModuleHeader("activities", GetLocalizedText("Activities"))
        self.headerCreated = true
    end
    
    self:Update()
    -- Start update timer (update every 1 second for smooth countdown)
    self.updateTimer = TMH:ScheduleRepeatingTimer(function() self:Update() end, 1)
end

function TimerModule:Disable()
    if self.updateTimer then
        TMH:CancelTimer(self.updateTimer)
        self.updateTimer = nil
    end
    
    -- Hide all bars
    for eventKey, barInfo in pairs(self.activeBars) do
        if barInfo.bar then
            TMH:RemoveProgressBar("timer_" .. eventKey)
        end
    end
    self.activeBars = {}
    
    -- Remove header
    if self.headerCreated then
        TMH:RemoveProgressBar("header_activities")
        self.headerCreated = false
    end
end

function TimerModule:Update()
    if not TMH.db.modules.activities.enabled then
        return
    end
    
    local currentTime = GetServerTime()
    local currentRegion = self:GetCurrentRegion()
    
    for eventKey, eventData in pairs(eventDatabase) do
        -- Check if event is enabled (default to true if not set)
        local isEnabled = TMH.db.modules.activities[eventKey]
        if isEnabled == nil then
            isEnabled = true
        end
        
        if isEnabled then
            self:UpdateEventTimer(eventKey, eventData, currentTime, currentRegion)
        else
            -- Remove bar if event is disabled
            if self.activeBars[eventKey] then
                TMH:RemoveProgressBar("timer_" .. eventKey)
                self.activeBars[eventKey] = nil
            end
        end
    end
end

function TimerModule:UpdateEventTimer(eventKey, eventData, currentTime, region)
    -- Check if quest is completed and we should hide completed events
    if TMH.db.modules.activities.hideCompleted then
        local isComplete = self:IsEventCompleted(eventData)
        if isComplete then
            if self.activeBars[eventKey] then
                TMH:RemoveProgressBar("timer_" .. eventKey)
                self.activeBars[eventKey] = nil
            end
            return
        end
    end
    
    -- Calculate timing with offset (defensive against nil saved vars)
    local activitiesCfg = TMH.db.modules.activities or {}
    if type(activitiesCfg.timerOffset) ~= "table" then
        activitiesCfg.timerOffset = {}
        TMH.db.modules.activities.timerOffset = activitiesCfg.timerOffset
    end
    local offsetMinutes = activitiesCfg.timerOffset[eventKey] or 0
    local adjustedTime = currentTime + (offsetMinutes * 60)
    local epochTime = eventData.epoch[region]
    
    if not epochTime then
        return -- No epoch time for this region
    end
    
    -- Calculate when next event occurs
    local timeSinceEpoch = adjustedTime - epochTime
    local nextEventIn = eventData.interval - (timeSinceEpoch % eventData.interval)
    local isActive = nextEventIn > (eventData.interval - eventData.duration)
    local timeRemaining
    
    if isActive then
        -- Event is currently active
        timeRemaining = nextEventIn
    else
        -- Event is not active, show countdown to next
        timeRemaining = nextEventIn
    end
    
    -- Create or update progress bar
    local barId = "timer_" .. eventKey
    local bar = self.activeBars[eventKey] and self.activeBars[eventKey].bar
    
    if not bar then
        bar = TMH:CreateProgressBar(barId, eventData.name, eventData.color)
        self.activeBars[eventKey] = {
            bar = bar,
            lastAlertTime = 0
        }
    end
    
    -- Calculate progress percentage
    local progress = 0
    if isActive then
        -- Show progress during active period
        local activeTime = eventData.duration - timeRemaining
        progress = (activeTime / eventData.duration) * 100
    else
        -- Show countdown progress
        progress = ((eventData.interval - eventData.duration - timeRemaining) / (eventData.interval - eventData.duration)) * 100
    end
    
    -- Format time display
    local timeText = self:FormatTime(timeRemaining)
    local statusText = isActive and "|cFF00FF00Active|r" or timeText
    
    -- Update the bar
    bar:UpdateProgress(progress, eventData.name, statusText, eventData.color)
    
    -- Handle alerts
    -- Ensure eventAlerts table exists before indexing
    local alertsCfg = activitiesCfg.eventAlerts
    if type(alertsCfg) ~= "table" then
        alertsCfg = {}
        TMH.db.modules.activities.eventAlerts = alertsCfg
    end
    if alertsCfg[eventKey] and not isActive then
        self:CheckAlert(eventKey, timeRemaining, eventData.alertTime)
    end
    
    -- Set glow effect if approaching start time
    local shouldGlow = alertsCfg[eventKey] and 
                      not isActive and 
                      timeRemaining <= eventData.alertTime
    bar:SetGlow(shouldGlow)
end

function TimerModule:IsEventCompleted(eventData)
    local completedCount = 0
    for _, questID in ipairs(eventData.questID) do
        if questID ~= 0 and C_QuestLog.IsQuestFlaggedCompleted(questID) then
            completedCount = completedCount + 1
        end
    end
    return completedCount >= eventData.questRequired
end

function TimerModule:GetCurrentRegion()
    if TMH.db.modules.activities.regionForce and TMH.db.modules.activities.regionForce.enable then
        return TMH.db.modules.activities.regionForce.region
    end
    
    -- Determine region based on server
    local realmName = GetRealmName()
    local locale = GetLocale()
    
    -- North America (1)
    if locale == "enUS" then
        return 1
    -- Korea (2)  
    elseif locale == "koKR" then
        return 2
    -- Europe (3)
    elseif locale == "enGB" or locale == "deDE" or locale == "frFR" or 
           locale == "esES" or locale == "ruRU" or locale == "ptBR" then
        return 3
    -- Taiwan (4)
    elseif locale == "zhTW" then
        return 4
    -- China (5)
    elseif locale == "zhCN" then
        return 5
    end
    
    -- Default to North America
    return 1
end

function TimerModule:CheckAlert(eventKey, timeRemaining, alertTime)
    if timeRemaining <= alertTime then
        local barInfo = self.activeBars[eventKey]
        local currentTime = GetTime()
        
        -- Only alert once per alert period (don't spam)
        if not barInfo.lastAlertTime or (currentTime - barInfo.lastAlertTime) > 60 then
            self:PlayAlertSound()
            barInfo.lastAlertTime = currentTime
            
            local eventData = eventDatabase[eventKey]
            TMH:Print(string.format("%s starts in %s!", eventData.name, self:FormatTime(timeRemaining)))
        end
    end
end

function TimerModule:PlayAlertSound()
    -- Play warning sound (same as WeakAura)
    PlaySoundFile("Interface\\Addons\\Details\\sounds\\Details Warning 100.ogg", "Master")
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
    -- Refresh when quests complete to update completion status
    self:Update()
end

function TimerModule:OnQuestUpdate()
    -- Refresh when quest log updates
    self:Update()
end

-- Register the module with the main addon
TMH:RegisterModule("activities", TimerModule)

-- Register config UI
local function RegisterConfig()
    TMH.ConfigUI:RegisterModuleCheckbox(
        "activities",
        "Event Timers",
        "Track timed world events like Beledar's Shadow and Theater Troupe",
        true
    )
    
    TMH.ConfigUI:RegisterModuleConfig("activities", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Event Timers")
        TMH.ConfigUI.subcategories.activities = category
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Tracked Events"))
        
        -- Generate event timers dynamically from data.lua
        for timerKey, timerData in pairs(TMH.Data.Timers) do
            local timerName = timerData.name.enUS or timerData.name
            local setting = Settings.RegisterProxySetting(category, 
                "TamukosMidnightHelper.modules.activities." .. timerKey,
                Settings.VarType.Boolean, timerName, true,
                function() return TMH.db.modules.activities[timerKey] end,
                function(value)
                    TMH.db.modules.activities[timerKey] = value
                    if TMH.activeModules.activities then TMH.activeModules.activities:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Track " .. timerName .. " event timer")
        end
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
        
        -- Hide completed
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.activities.hideCompleted",
                Settings.VarType.Boolean, "Hide Completed Events", false,
                function() return TMH.db.modules.activities.hideCompleted end,
                function(value)
                    TMH.db.modules.activities.hideCompleted = value
                    if TMH.activeModules.activities then TMH.activeModules.activities:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Hide events after completion")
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