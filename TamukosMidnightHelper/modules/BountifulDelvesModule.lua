local addonName, addon = ...
local TMH = TamukosMidnightHelper

--[[
===============================================================================
BOUNTIFUL DELVES MODULE
===============================================================================
Tracks bountiful delves across all TWW zones with waypoint support.

Features:
- Detects bountiful delves using C_AreaPoiInfo API
- Zone-based filtering and color coding
- Standard Blizzard waypoint integration
- Auto-updates on zone changes and periodic intervals
- Debug commands for troubleshooting

Author: Tamuko
Version: 1.0
===============================================================================
--]]

local BountifulDelvesModule = {}

-- Use delve database and zone mapping from TMH.Data
local DELVE_DATABASE = TMH.Data.Delves or {}

-- Build ZONE_IDS mapping from TMH.Data.DelveZones
local ZONE_IDS = {}
if TMH.Data.DelveZones then
    for zoneNum, zoneData in pairs(TMH.Data.DelveZones) do
        ZONE_IDS[zoneNum] = zoneData.zoneID
    end
end

function BountifulDelvesModule:Initialize()
    self.activeDelves = {}
    self.lastUpdate = 0
    self.updateInterval = 5 -- Update every 5 seconds
    self.headerCreated = false
end

function BountifulDelvesModule:Enable()
    -- Create module header
    if not self.headerCreated then
        TMH:CreateModuleHeader("delves", "Bountiful Delves")
        self.headerCreated = true
    end
    
    self:Update()
    -- Register for events that might affect delve status
    TMH:RegisterEvent("ZONE_CHANGED_NEW_AREA", function() self:Update() end)
    TMH:RegisterEvent("PLAYER_ENTERING_WORLD", function() self:Update() end)
    
    -- Start update timer
    self.updateTimer = TMH:ScheduleRepeatingTimer(function() self:Update() end, self.updateInterval)
end

function BountifulDelvesModule:Disable()
    if self.updateTimer then
        TMH:CancelTimer(self.updateTimer)
        self.updateTimer = nil
    end
    
    -- Hide all delve bars
    for delveID, delveInfo in pairs(self.activeDelves) do
        if delveInfo.bar then
            TMH:RemoveProgressBar("delve_" .. delveID)
        end
    end
    self.activeDelves = {}
    
    -- Remove header
    if self.headerCreated then
        TMH:RemoveProgressBar("header_delves")
        self.headerCreated = false
    end
end

function BountifulDelvesModule:Update()
    if not TMH.db.modules.delves.enabled then
        return
    end
    
    local currentTime = GetTime()
    if currentTime - self.lastUpdate < self.updateInterval then
        return
    end
    self.lastUpdate = currentTime
    
    local currentMap = C_Map.GetBestMapForUnit("player")
    local bountifulDelves = {}
    
    -- Check each delve for bountiful status
    for _, delveData in ipairs(DELVE_DATABASE) do
        local zoneMapID = ZONE_IDS[delveData.zone]
        if zoneMapID then
            local poiInfo = C_AreaPoiInfo.GetAreaPOIInfo(zoneMapID, delveData.delveID)
            
            if poiInfo and poiInfo.atlasName == "delves-bountiful" then
                local isInCurrentZone = (currentMap == zoneMapID)
                
                -- Check if we should show this delve based on settings
                local shouldShow = true
                if TMH.db.modules.delves.currentZoneOnly and not isInCurrentZone then
                    shouldShow = false
                end
                
                if shouldShow then
                    bountifulDelves[delveData.delveID] = {
                        data = delveData,
                        poiInfo = poiInfo,
                        isInCurrentZone = isInCurrentZone,
                        zoneMapID = zoneMapID
                    }
                end
            end
        end
    end
    
    -- Update display
    self:UpdateDisplay(bountifulDelves)
end

function BountifulDelvesModule:UpdateDisplay(bountifulDelves)
    -- Remove delves that are no longer bountiful
    for delveID, delveInfo in pairs(self.activeDelves) do
        if not bountifulDelves[delveID] then
            if delveInfo.bar then
                TMH:RemoveProgressBar("delve_" .. delveID)
            end
            self.activeDelves[delveID] = nil
        end
    end
    
    -- Add or update bountiful delves
    for delveID, delveInfo in pairs(bountifulDelves) do
        local barId = "delve_" .. delveID
        local bar = self.activeDelves[delveID] and self.activeDelves[delveID].bar
        
        if not bar then
            -- Create new progress bar
            local color = delveInfo.isInCurrentZone and 
                         TMH.Config:GetColorTable("modules", "current_zone") or
                         TMH.Config:GetColorTable("modules", "other_zone")
            
            bar = TMH:CreateProgressBar(barId, delveInfo.data.name, color)
            
            self.activeDelves[delveID] = {
                bar = bar,
                data = delveInfo.data
            }
        end
        
        -- Update bar content
        local zoneName = self:GetZoneName(delveInfo.zoneMapID)
        local statusText = delveInfo.isInCurrentZone and "Current Zone" or zoneName
        local tooltip = self:CreateTooltip(delveInfo)
        
        -- Progress is always 100% for bountiful delves (just an indicator)
        bar:UpdateProgress(100, delveInfo.data.name, statusText, 
                          delveInfo.isInCurrentZone and 
                          TMH.Config:GetColorTable("modules", "current_zone") or
                          TMH.Config:GetColorTable("modules", "other_zone"))
        
        -- Set tooltip
        bar.frame:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(delveInfo.data.name, 1, 1, 1)
            GameTooltip:AddLine(tooltip, nil, nil, nil, true)
            GameTooltip:AddLine(" ", 1, 1, 1)
            GameTooltip:AddLine("Ctrl + Left Click to set waypoint", 0.5, 0.5, 0.5)
            GameTooltip:Show()
        end)
        
        bar.frame:SetScript("OnLeave", function(self)
            GameTooltip:Hide()
        end)
        
        -- Handle click for waypoint setting
        bar.frame:SetScript("OnMouseUp", function(self, button)
            if button == "LeftButton" and IsControlKeyDown() then
                BountifulDelvesModule:SetWaypoint(delveInfo)
            end
        end)
        bar.frame:EnableMouse(true)
    end
end

function BountifulDelvesModule:CreateTooltip(delveInfo)
    local zoneName = self:GetZoneName(delveInfo.zoneMapID)
    local tooltip = string.format("Location: %s (%.1f, %.1f)", 
                                 zoneName, delveInfo.data.x, delveInfo.data.y)
    
    if delveInfo.isInCurrentZone then
        tooltip = tooltip .. "\nIn current zone"
    end
    
    return tooltip
end

function BountifulDelvesModule:GetZoneName(mapID)
    -- Use abbreviated zone names from TMH.Data
    if TMH.Data.DelveZones then
        for _, zoneData in pairs(TMH.Data.DelveZones) do
            if zoneData.zoneID == mapID then
                return zoneData.abbr
            end
        end
    end
    return "Unknown"
end

function BountifulDelvesModule:SetWaypoint(delveInfo)
    -- Use built-in Blizzard waypoint system
    local mapInfo = C_Map.GetMapInfo(delveInfo.zoneMapID)
    if mapInfo then
        local waypoint = {
            uiMapID = delveInfo.zoneMapID,
            position = {
                x = delveInfo.data.x / 100,
                y = delveInfo.data.y / 100
            }
        }
        C_Map.SetUserWaypoint(waypoint)
        TMH:Print(string.format("Waypoint set for %s at %.1f, %.1f", delveInfo.data.name, delveInfo.data.x, delveInfo.data.y))
    else
        TMH:Print("Failed to set waypoint - invalid map information")
    end
end

function BountifulDelvesModule:ClearWaypoints()
    -- Clear built-in Blizzard waypoint
    C_Map.ClearUserWaypoint()
    TMH:Print("Waypoint cleared")
end

function BountifulDelvesModule:GetStatus()
    local count = 0
    for _ in pairs(self.activeDelves) do
        count = count + 1
    end
    return string.format("Tracking %d bountiful delve(s)", count)
end

-- Debug function to list all delves and their status
function BountifulDelvesModule:DebugDelves()
    TMH:Print("=== Delve Status Debug ===")
    for _, delveData in ipairs(DELVE_DATABASE) do
        local zoneMapID = ZONE_IDS[delveData.zone]
        local poiInfo = C_AreaPoiInfo.GetAreaPOIInfo(zoneMapID, delveData.delveID)
        local status = "Unknown"
        
        if poiInfo then
            if poiInfo.atlasName == "delves-bountiful" then
                status = "BOUNTIFUL"
            else
                status = "Normal (" .. (poiInfo.atlasName or "no atlas") .. ")"
            end
        else
            status = "No POI Info"
        end
        
        TMH:Print(string.format("%s (ID: %d): %s", delveData.name, delveData.delveID, status))
    end
end

-- Register the module with the main addon
TMH:RegisterModule("delves", BountifulDelvesModule)
local function RegisterConfig()
    if not TMH.ConfigUI then
        TMH:Print("ConfigUI not loaded yet for BountifulDelvesModule")
        return
    end
    
    TMH.ConfigUI:RegisterModuleCheckbox("delves", "Bountiful Delves", "Track bountiful delves across all zones", true)
    
    TMH.ConfigUI:RegisterModuleConfig("delves", function(mainCategory)
        local category, layout = Settings.RegisterVerticalLayoutSubcategory(mainCategory, "Bountiful Delves")
        TMH.ConfigUI.subcategories.delves = category
        
        layout:AddInitializer(CreateSettingsListSectionHeaderInitializer("Display Options"))
        
        -- Show coordinates
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.delves.showCoordinates",
                Settings.VarType.Boolean, "Show Coordinates", true,
                function() return TMH.db.modules.delves.showCoordinates end,
                function(value)
                    TMH.db.modules.delves.showCoordinates = value
                    if TMH.activeModules.delves then TMH.activeModules.delves:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Display coordinates on delve bars")
        end
        
        -- Current zone only
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.delves.currentZoneOnly",
                Settings.VarType.Boolean, "Current Zone Only", false,
                function() return TMH.db.modules.delves.currentZoneOnly end,
                function(value)
                    TMH.db.modules.delves.currentZoneOnly = value
                    if TMH.activeModules.delves then TMH.activeModules.delves:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Only show delves in your current zone")
        end
        
        -- Auto waypoints
        do
            local setting = Settings.RegisterProxySetting(category, "TamukosMidnightHelper.modules.delves.autoWaypoints",
                Settings.VarType.Boolean, "Auto Waypoints", false,
                function() return TMH.db.modules.delves.autoWaypoints end,
                function(value)
                    TMH.db.modules.delves.autoWaypoints = value
                    if TMH.activeModules.delves then TMH.activeModules.delves:Update() end
                end
            )
            Settings.CreateCheckbox(category, setting, "Automatically set waypoint to bountiful delves")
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

