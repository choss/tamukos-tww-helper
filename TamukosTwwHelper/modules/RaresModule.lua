local addonName, addon = ...
local THH = TamukosTwwHelper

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

-- Rare spawn database
-- Format: { name, npcID, questID, zone (1=AK, 2=HF, 3=IoD, 4=RD), X, Y }
RaresModule.rares = {
    -- Azj-Kahet (zone 1 = 2255)
    {name = "Cha-tak", npcID = 216042, questID = 81704, zone = 1, x = 42.8, y = 21.9},
    {name = "Deepcrawler Tx'kesh", npcID = 222624, questID = 82077, zone = 1, x = 64.5, y = 6.7},
    {name = "Enduring Gutterface", npcID = 216045, questID = 81707, zone = 1, x = 58, y = 62.2},
    {name = "Kaheti Silk Hauler", npcID = 216050, questID = 82036, zone = 1, x = 56.6, y = 41},
    {name = "Maddened Siegebomber", npcID = 216048, questID = 82034, zone = 1, x = 43.8, y = 51.2},
    {name = "Murkshade", npcID = 221327, questID = 81702, zone = 1, x = 52.8, y = 10.3},
    {name = "Nazj-Tek", npcID = 216044, questID = 81706, zone = 1, x = 62.6, y = 52.7},
    {name = "Royal Acolyte Va'nax", npcID = 216043, questID = 81705, zone = 1, x = 43.6, y = 1.2},
    {name = "Umbraclaw Matra", npcID = 216052, questID = 82078, zone = 1, x = 69.4, y = 85.4},
    {name = "Vilewing", npcID = 216038, questID = 81634, zone = 1, x = 43.2, y = 51.6},
    {name = "Webspeaker Grik'ik", npcID = 216049, questID = 82035, zone = 1, x = 38.1, y = 73.1},
    {name = "Rik-Vik", npcID = 216051, questID = 82037, zone = 1, x = 52.2, y = 64.3},
    {name = "Abyssal Devourer", npcID = 216039, questID = 81701, zone = 1, x = 62.6, y = 71.8},
    {name = "Bloodstained Skinner", npcID = 216034, questID = 81703, zone = 1, x = 76.2, y = 61},
    
    -- Hallowfall (zone 2 = 2215)
    {name = "Beledar's Spawn", npcID = 207802, questID = 81763, zone = 2, x = 42.2, y = 25.6},
    {name = "Duskshadow", npcID = 206514, questID = 82558, zone = 2, x = 57.6, y = 66.7},
    {name = "Lytfang the Lost", npcID = 214757, questID = 82560, zone = 2, x = 29.4, y = 47.5},
    {name = "Murkspike", npcID = 206184, questID = 82559, zone = 2, x = 59.4, y = 64.4},
    {name = "Moth'ethk", npcID = 221753, questID = 81880, zone = 2, x = 63, y = 31.7},
    {name = "Deepfiend Azellix", npcID = 221179, questID = 82562, zone = 2, x = 62.5, y = 17.2},
    {name = "The Perchfather", npcID = 220492, questID = 82564, zone = 2, x = 47.4, y = 39.8},
    {name = "Strength of Beledar", npcID = 221767, questID = 81881, zone = 2, x = 56.6, y = 41.2},
    {name = "Grimslice", npcID = 221668, questID = 81836, zone = 2, x = 30.2, y = 39.8},
    {name = "Croakit", npcID = 221534, questID = 81881, zone = 2, x = 52, y = 49},
    {name = "Pride of Beledar", npcID = 221786, questID = 81882, zone = 2, x = 57, y = 43.8},
    {name = "Finclaw Bloodtide", npcID = 221648, questID = 81835, zone = 2, x = 35.2, y = 55.4},
    {name = "Sir Alastair Purefire", npcID = 218444, questID = 81853, zone = 2, x = 37.5, y = 42.5},
    {name = "Crazed Cabbage Smacker", npcID = 218426, questID = 81854, zone = 2, x = 57, y = 63.5},
    {name = "Horror of the Shallows", npcID = 221668, questID = 81791, zone = 2, x = 39.8, y = 66.5},
    
    -- Isle of Dorn (zone 3 = 2248)
    {name = "Twice-Stinger the Wretched", npcID = 219281, questID = 81923, zone = 3, x = 57.6, y = 22.8},
    {name = "Bloodmaw", npcID = 218458, questID = 81893, zone = 3, x = 45, y = 46.5},
    {name = "Clawbreaker K'zithix", npcID = 220265, questID = 81920, zone = 3, x = 48.6, y = 70.2},
    {name = "Tephratennae", npcID = 218452, questID = 81907, zone = 3, x = 59.2, y = 63.8},
    {name = "Springbubble", npcID = 218461, questID = 81905, zone = 3, x = 41.6, y = 78.6},
    {name = "Emperor Pitfang", npcID = 218455, questID = 81894, zone = 3, x = 38.6, y = 43.4},
    {name = "Kronolith, Might of the Mountain", npcID = 218425, questID = 81902, zone = 3, x = 57, y = 31},
    {name = "Plaguehart", npcID = 218426, questID = 81897, zone = 3, x = 55, y = 42.5},
    {name = "Shallowshell the Clacker", npcID = 218428, questID = 81903, zone = 3, x = 52.8, y = 58.2},
    {name = "Sweetspark the Oozeful", npcID = 220267, questID = 81921, zone = 3, x = 74.4, y = 28.6},
    {name = "Tempest Lord Incarnus", npcID = 218430, questID = 81904, zone = 3, x = 59.2, y = 30},
    {name = "Zovex", npcID = 220266, questID = 81922, zone = 3, x = 73.2, y = 42.4},
    {name = "Flamekeeper Graz", npcID = 220275, questID = 81906, zone = 3, x = 53.4, y = 19.8},
    {name = "Deathtide", npcID = 220269, questID = 81913, zone = 3, x = 42.4, y = 84.6},
    {name = "Warphorn", npcID = 221126, questID = 81895, zone = 3, x = 42.6, y = 25.4},
    
    -- The Ringing Deeps (zone 4 = 2214)
    {name = "Coalesced Monstrosity", npcID = 220286, questID = 81566, zone = 4, x = 49, y = 66.5},
    {name = "Charmonger", npcID = 220276, questID = 81700, zone = 4, x = 52.4, y = 19.8},
    {name = "Candleflyer Captain Zedrax", npcID = 220274, questID = 81562, zone = 4, x = 69.2, y = 37.2},
    {name = "Aquellion", npcID = 220285, questID = 80547, zone = 4, x = 49.8, y = 66.4},
    {name = "Automaxor", npcID = 220265, questID = 81674, zone = 4, x = 55.8, y = 55.6},
    {name = "Deathbound Husk", npcID = 220287, questID = 81648, zone = 4, x = 56.4, y = 69.4},
    {name = "Disturbed Earthgorger", npcID = 220268, questID = 81566, zone = 4, x = 56.5, y = 69.7},
    {name = "Hungerer of the Deeps", npcID = 220286, questID = 81648, zone = 4, x = 49.8, y = 66.1},
    {name = "Kelpmire", npcID = 220285, questID = 81485, zone = 4, x = 49.9, y = 66.4},
    {name = "Lurker of the Deeps", npcID = 220287, questID = 81633, zone = 4, x = 56.5, y = 69.5},
    {name = "Molten Bore-Machine 4000", npcID = 220267, questID = 80560, zone = 4, x = 57.4, y = 38.2},
    {name = "Rampaging Blight", npcID = 220286, questID = 81685, zone = 4, x = 56.3, y = 38.8},
    {name = "Spore-Infused Shalewing", npcID = 220273, questID = 81652, zone = 4, x = 69.2, y = 44.6},
    {name = "Sporecoated Noxbelch", npcID = 220270, questID = 81563, zone = 4, x = 67.4, y = 52.2},
    {name = "Spore-infused Shalewing", npcID = 220273, questID = 81564, zone = 4, x = 68, y = 48.8},
}

-- Zone mapping
RaresModule.zones = {
    [1] = {zoneID = 2255, name = "Azj-Kahet"},
    [2] = {zoneID = 2215, name = "Hallowfall"},
    [3] = {zoneID = 2248, name = "Isle of Dorn"},
    [4] = {zoneID = 2214, name = "The Ringing Deeps"},
}

function RaresModule:Initialize()
    self.activeBars = {}
    self.lastUpdate = 0
    self.updateInterval = 5 -- Update every 5 seconds
    self.headerCreated = false
end

function RaresModule:Enable()
    -- Create module header
    if not self.headerCreated then
        THH:CreateModuleHeader("rares", "Rare Spawns")
        self.headerCreated = true
    end
    
    -- Register for events
    THH:RegisterEvent("QUEST_LOG_UPDATE", function() self:Update() end)
    THH:RegisterEvent("ZONE_CHANGED", function() self:Update() end)
    THH:RegisterEvent("ZONE_CHANGED_INDOORS", function() self:Update() end)
    THH:RegisterEvent("ZONE_CHANGED_NEW_AREA", function() self:Update() end)
    
    -- Initial update
    self:Update()
    
    -- Start update timer
    self.updateTimer = THH:ScheduleRepeatingTimer(function() self:Update() end, self.updateInterval)
end

function RaresModule:Disable()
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
        THH:RemoveProgressBar("header_rares")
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
    local config = THH.db.modules.rares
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
    
    -- Sort rares by zone and name
    local sortedRares = {}
    for _, rare in ipairs(self.rares) do
        table.insert(sortedRares, rare)
    end
    
    table.sort(sortedRares, function(a, b)
        if a.zone ~= b.zone then
            return a.zone < b.zone
        end
        return a.name < b.name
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
                        local zoneBar = THH:CreateProgressBar(zoneHeaderId, zoneInfo.name, {r = 0.6, g = 0.6, b = 0.6, a = 0.8})
                        zoneBar:UpdateProgress(100, zoneInfo.name, "")
                        visibleBars[zoneHeaderId] = true
                    end
                    lastZone = rare.zone
                end
                
                -- Create rare bar
                local barId = "rare_" .. rare.questID
                visibleBars[barId] = true
                
                local bar = self.activeBars[barId]
                if not bar then
                    local color = isCompleted and 
                        THH.Config:GetColorTable("modules", "completed") or 
                        THH.Config:GetColorTable("modules", "incomplete")
                    bar = THH:CreateProgressBar(barId, rare.name, color)
                    self.activeBars[barId] = bar
                    
                    -- Add click handler for waypoint
                    bar.frame:SetScript("OnMouseUp", function(_, button)
                        if button == "LeftButton" then
                            self:SetWaypoint(rare)
                        end
                    end)
                    bar.frame:EnableMouse(true)
                end
                
                -- Update bar
                local color = isCompleted and 
                    THH.Config:GetColorTable("modules", "completed") or 
                    THH.Config:GetColorTable("modules", "incomplete")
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
            THH:RemoveProgressBar(barId)
            self.activeBars[barId] = nil
        end
    end
end

-- Register the module with the main addon
THH:RegisterModule("rares", RaresModule)
