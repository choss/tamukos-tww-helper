local addonName, addon = ...
local TMH = TamukosMidnightHelper

--[[
===============================================================================
RARES MODULE
===============================================================================
Tracks rare spawn completions across TWW zones.

Features:
- Daily/Weekly rare tracking
- Per-zone filtering
- Hide completed rares
- Coordinate display for waypoints
- Account-wide or per-character tracking

Zones:
- Azj-Kahet (2255)
- Hallowfall (2215)
- Isle of Dorn (2248)
- The Ringing Deeps (2214)

Uses APIs:
- C_QuestLog.IsQuestFlaggedCompleted() for completion tracking
- C_Map.GetBestMapForUnit() for current zone detection

Author: Tamuko
Version: 1.0
===============================================================================
--]]

local RaresModule = {}

-- Get rare spawn database from TMH.Data
RaresModule.rares = TMH.Data.Rares or {}

-- Get zone mapping from TMH.Data
RaresModule.zones = TMH.Data.RareZones or {}

function RaresModule:Initialize()
    self.activeBars = {}
    self.lastUpdate = 0
    self.updateInterval = 5 -- Update every 5 seconds
    self.headerCreated = false
end

function RaresModule:Enable()
    -- Create module header
    if not self.headerCreated then
        TMH:CreateModuleHeader("rares", "Rare Spawns")
        self.headerCreated = true
    end
    
    -- Register for events
    TMH:RegisterEvent("QUEST_LOG_UPDATE", function() self:Update() end)
    TMH:RegisterEvent("ZONE_CHANGED", function() self:Update() end)
    TMH:RegisterEvent("ZONE_CHANGED_INDOORS", function() self:Update() end)
    TMH:RegisterEvent("ZONE_CHANGED_NEW_AREA", function() self:Update() end)
    
    -- Initial update
    self:Update()
    
    -- Start update timer
    self.updateTimer = TMH:ScheduleRepeatingTimer(function() self:Update() end, self.updateInterval)
end

function RaresModule:Disable()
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
        TMH:RemoveProgressBar("header_rares")
        self.headerCreated = false
    end
end

function RaresModule:GetCurrentZone()
    local mapID = C_Map.GetBestMapForUnit("player")
    if not mapID then return nil end
    
    -- Map zone IDs to our zone numbers
    for zoneNum, zoneInfo in pairs(self.zones) do
        if zoneInfo.zoneID == mapID then
            return zoneNum
        end
    end
    
    return nil
end

function RaresModule:IsRareCompleted(rare)
    return C_QuestLog.IsQuestFlaggedCompleted(rare.questID)
end

function RaresModule:SetWaypoint(rare)
    if not rare or not rare.x or not rare.y or not rare.zone then
        return
    end
    
    local zoneInfo = self.zones[rare.zone]
    if not zoneInfo then
        return
    end
    
    C_Map.ClearUserWaypoint()
    local point = UiMapPoint.CreateFromCoordinates(zoneInfo.zoneID, rare.x / 100, rare.y / 100)
    C_Map.SetUserWaypoint(point)
    C_SuperTrack.SetSuperTrackedUserWaypoint(true)
end

function RaresModule:Update()
    local config = TMH.db.modules.rares
    if not config.enabled then
        return
    end
    
    local currentTime = GetTime()
    if currentTime - self.lastUpdate < 1 then -- Throttle to once per second
        return
    end
    self.lastUpdate = currentTime
    
    local currentZone = self:GetCurrentZone()
    local visibleBars = {}
    
    -- Sort rares: manual sortOrder first (ascending), then by zone and name
    local sortedRares = {}
    for _, rare in ipairs(self.rares) do
        table.insert(sortedRares, rare)
    end
    
    table.sort(sortedRares, function(a, b)
        -- Manual sortOrder takes priority
        if a.sortOrder and b.sortOrder then
            return a.sortOrder < b.sortOrder
        elseif a.sortOrder then
            return true  -- Items with sortOrder come first
        elseif b.sortOrder then
            return false
        -- Default sorting: zone then name
        elseif a.zone ~= b.zone then
            return a.zone < b.zone
        else
            return a.name < b.name
        end
    end)
    
    -- Track zone headers
    local lastZone = nil
    
    for _, rare in ipairs(sortedRares) do
        -- Filter by current zone if enabled
        if not config.currentZoneOnly or rare.zone == currentZone then
            -- Check completion status
            local isCompleted = self:IsRareCompleted(rare)
            
            -- Hide completed if enabled
            if not config.hideCompleted or not isCompleted then
                -- Create zone header if needed
                if config.showZoneHeaders and rare.zone ~= lastZone then
                    local zoneHeaderId = "rare_zone_" .. rare.zone
                    local zoneInfo = self.zones[rare.zone]
                    if zoneInfo and not visibleBars[zoneHeaderId] then
                        -- Zone headers are just text bars
                        local zoneBar = TMH:CreateProgressBar(zoneHeaderId, zoneInfo.name, {r = 0.6, g = 0.6, b = 0.6, a = 0.8})
                        zoneBar:UpdateProgress(100, zoneInfo.name, "")
                        visibleBars[zoneHeaderId] = true
                        self.activeBars[zoneHeaderId] = zoneBar  -- Track zone headers too
                    end
                    lastZone = rare.zone
                end
                
                -- Create rare bar
                local barId = "rare_" .. rare.questID
                visibleBars[barId] = true
                
                local bar = self.activeBars[barId]
                if not bar then
                    local color = isCompleted and 
                        TMH.Config:GetColorTable("modules", "completed") or 
                        TMH.Config:GetColorTable("modules", "incomplete")
                    bar = TMH:CreateProgressBar(barId, rare.name, color)
                    self.activeBars[barId] = bar
                    
                    -- Add tooltip
                    bar.frame:SetScript("OnEnter", function(self)
                        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                        GameTooltip:SetText(rare.name, 1, 1, 1)
                        
                        local zoneInfo = RaresModule.zones[rare.zone]
                        if zoneInfo then
                            GameTooltip:AddLine(string.format("Location: %s (%.1f, %.1f)", 
                                                             zoneInfo.name, rare.x, rare.y), 
                                               0.8, 0.8, 0.8, true)
                        end
                        
                        GameTooltip:AddLine(string.format("NPC ID: %d", rare.npcID), 0.6, 0.6, 0.6)
                        GameTooltip:AddLine(string.format("Quest ID: %d", rare.questID), 0.6, 0.6, 0.6)
                        
                        local status = RaresModule:IsRareCompleted(rare) and 
                                      "|cFF00FF00Completed|r" or "|cFFFFFF00Not Completed|r"
                        GameTooltip:AddLine(" ", 1, 1, 1)
                        GameTooltip:AddLine("Status: " .. status, 1, 1, 1)
                        
                        GameTooltip:AddLine(" ", 1, 1, 1)
                        GameTooltip:AddLine("Ctrl + Left Click to set waypoint", 0.5, 0.5, 0.5)
                        GameTooltip:Show()
                    end)
                    
                    bar.frame:SetScript("OnLeave", function(self)
                        GameTooltip:Hide()
                    end)
                    
                    -- Add click handler for waypoint
                    bar.frame:SetScript("OnMouseUp", function(_, button)
                        if button == "LeftButton" and IsControlKeyDown() then
                            self:SetWaypoint(rare)
                        end
                    end)
                    bar.frame:EnableMouse(true)
                end
                
                -- Update bar
                local color = isCompleted and 
                    TMH.Config:GetColorTable("modules", "completed") or 
                    TMH.Config:GetColorTable("modules", "incomplete")
                bar:SetBarColor(color)
                
                local statusText = isCompleted and "✓" or ""
                local coordText = ""
                if config.showCoordinates then
                    coordText = string.format(" (%.1f, %.1f)", rare.x, rare.y)
                end
                
                local rightText = statusText .. coordText
                
                bar:UpdateProgress(100, rare.name, rightText)
            end
        end
    end
    
    -- Remove bars that should no longer be visible
    for barId, _ in pairs(self.activeBars) do
        if not visibleBars[barId] then
            TMH:RemoveProgressBar(barId)
            self.activeBars[barId] = nil
        end
    end
end

-- Register config UI
local function RegisterConfig()
    -- Register the module enable/disable checkbox
    TMH.ConfigUI:RegisterModuleCheckbox(
        "rares",
        "Rare Spawns",
        "Track rare spawn completion across TWW zones",
        true
    )
    
    -- Register the subcategory creator
    TMH.ConfigUI:RegisterModuleConfig("rares", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Rare Spawns")
        TMH.ConfigUI.subcategories.rares = category
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
        
        -- Hide completed
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.rares.hideCompleted",
                Settings.VarType.Boolean, "Hide Completed", true,
                function() return TMH.db.modules.rares.hideCompleted end,
                function(value)
                    TMH.db.modules.rares.hideCompleted = value
                    if TMH.activeModules.rares then TMH.activeModules.rares:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Hide completed rare spawns")
        end
        
        -- Show zone headers
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.rares.showZoneHeaders",
                Settings.VarType.Boolean, "Show Zone Headers", true,
                function() return TMH.db.modules.rares.showZoneHeaders end,
                function(value)
                    TMH.db.modules.rares.showZoneHeaders = value
                    if TMH.activeModules.rares then TMH.activeModules.rares:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Show zone category headers")
        end
        
        -- Current zone only
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.rares.currentZoneOnly",
                Settings.VarType.Boolean, "Current Zone Only", false,
                function() return TMH.db.modules.rares.currentZoneOnly end,
                function(value)
                    TMH.db.modules.rares.currentZoneOnly = value
                    if TMH.activeModules.rares then TMH.activeModules.rares:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Only show rares in your current zone")
        end
        
        -- Show coordinates
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.rares.showCoordinates",
                Settings.VarType.Boolean, "Show Coordinates", true,
                function() return TMH.db.modules.rares.showCoordinates end,
                function(value)
                    TMH.db.modules.rares.showCoordinates = value
                    if TMH.activeModules.rares then TMH.activeModules.rares:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Display coordinates on rare bars for waypoints")
        end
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
