local addonName, addon = ...
local THH = TamukosTwwHelper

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

-- Zone ID mapping (TWW zones)
local ZONE_IDS = {
    [1] = 2248, -- Isle of Dorn
    [2] = 2214, -- The Ringing Deeps  
    [3] = 2215, -- Hallowfall
    [4] = 2255, -- Azj-Kahet
    [5] = 2346, -- Undermine (Season 2)
    [6] = 2371  -- K'aresh (Season 3)
}

-- Delve database with coordinates and information
local DELVE_DATABASE = {
    {
        name = "The Dread Pit",
        delveID = 7788,
        zone = 4, -- Azj-Kahet
        x = 74.2,
        y = 37.3
    },
    {
        name = "Earthcrawl Mines", 
        delveID = 7787,
        zone = 3, -- Hallowfall
        x = 38.6,
        y = 74.0
    },
    {
        name = "Fungal Folly",
        delveID = 7779,
        zone = 3, -- Hallowfall
        x = 52.03,
        y = 65.77
    },
    {
        name = "Kriegval's Rest",
        delveID = 7781,
        zone = 3, -- Hallowfall
        x = 62.19,
        y = 42.7
    },
    {
        name = "Mycomancer Cavern",
        delveID = 7780,
        zone = 2, -- The Ringing Deeps
        x = 71.3,
        y = 31.2
    },
    {
        name = "Nightfall Sanctum",
        delveID = 7785,
        zone = 2, -- The Ringing Deeps
        x = 34.32,
        y = 47.43
    },
    {
        name = "The Sinkhole",
        delveID = 7783,
        zone = 2, -- The Ringing Deeps
        x = 50.6,
        y = 53.3
    },
    {
        name = "Skittering Breach",
        delveID = 7789,
        zone = 2, -- The Ringing Deeps
        x = 65.48,
        y = 61.74
    },
    {
        name = "The Spiral Weave",
        delveID = 7783, -- Note: Same ID as The Sinkhole in original data
        zone = 1, -- Isle of Dorn
        x = 45.0,
        y = 19.0
    },
    {
        name = "Tak-Rethan Abyss",
        delveID = 7784,
        zone = 1, -- Isle of Dorn
        x = 55.0,
        y = 73.92
    },
    {
        name = "The Underkeep",
        delveID = 7786,
        zone = 1, -- Isle of Dorn
        x = 51.85,
        y = 88.3
    },
    {
        name = "The Waterworks",
        delveID = 7782,
        zone = 4, -- Azj-Kahet
        x = 46.42,
        y = 48.71
    },
    {
        name = "Excavation Site 9",
        delveID = 8181,
        zone = 2, -- The Ringing Deeps
        x = 79.0,
        y = 96.7
    },
    {
        name = "Sidestreet Sluice",
        delveID = 8246,
        zone = 5, -- Undermine
        x = 35.2,
        y = 52.6
    },
    {
        name = "Archival Assault",
        delveID = 8273,
        zone = 6, -- K'aresh
        x = 55.0,
        y = 48.0
    }
}

function BountifulDelvesModule:Initialize()
    self.activeDelves = {}
    self.lastUpdate = 0
    self.updateInterval = 5 -- Update every 5 seconds
    self.headerCreated = false
end

function BountifulDelvesModule:Enable()
    -- Create module header
    if not self.headerCreated then
        THH:CreateModuleHeader("delves", "Bountiful Delves")
        self.headerCreated = true
    end
    
    self:Update()
    -- Register for events that might affect delve status
    THH:RegisterEvent("ZONE_CHANGED_NEW_AREA", function() self:Update() end)
    THH:RegisterEvent("PLAYER_ENTERING_WORLD", function() self:Update() end)
    
    -- Start update timer
    self.updateTimer = THH:ScheduleRepeatingTimer(function() self:Update() end, self.updateInterval)
end

function BountifulDelvesModule:Disable()
    if self.updateTimer then
        THH:CancelTimer(self.updateTimer)
        self.updateTimer = nil
    end
    
    -- Hide all delve bars
    for delveID, delveInfo in pairs(self.activeDelves) do
        if delveInfo.bar then
            THH:RemoveProgressBar("delve_" .. delveID)
        end
    end
    self.activeDelves = {}
    
    -- Remove header
    if self.headerCreated then
        THH:RemoveProgressBar("header_delves")
        self.headerCreated = false
    end
end

function BountifulDelvesModule:Update()
    if not THH.db.modules.delves.enabled then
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
                if THH.db.modules.delves.currentZoneOnly and not isInCurrentZone then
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
                THH:RemoveProgressBar("delve_" .. delveID)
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
                         {r = 0, g = 1, b = 0, a = 0.8} or  -- Green for current zone
                         {r = 1, g = 1, b = 0, a = 0.8}     -- Yellow for other zones
            
            bar = THH:CreateProgressBar(barId, delveInfo.data.name, color)
            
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
                          {r = 0, g = 1, b = 0, a = 0.8} or 
                          {r = 1, g = 1, b = 0, a = 0.8})
        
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
    -- Abbreviated zone names for compact display
    local zoneAbbreviations = {
        [2248] = "IoD",      -- Isle of Dorn
        [2214] = "Deeps",    -- The Ringing Deeps
        [2215] = "HFall",    -- Hallowfall
        [2255] = "AK",       -- Azj-Kahet
        [2346] = "UM",       -- Undermine
        [2371] = "K'aresh"   -- K'aresh
    }
    
    return zoneAbbreviations[mapID] or "Unknown"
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
        THH:Print(string.format("Waypoint set for %s at %.1f, %.1f", delveInfo.data.name, delveInfo.data.x, delveInfo.data.y))
    else
        THH:Print("Failed to set waypoint - invalid map information")
    end
end

function BountifulDelvesModule:ClearWaypoints()
    -- Clear built-in Blizzard waypoint
    C_Map.ClearUserWaypoint()
    THH:Print("Waypoint cleared")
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
    THH:Print("=== Delve Status Debug ===")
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
        
        THH:Print(string.format("%s (ID: %d): %s", delveData.name, delveData.delveID, status))
    end
end

-- Register the module with the main addon
THH:RegisterModule("delves", BountifulDelvesModule)